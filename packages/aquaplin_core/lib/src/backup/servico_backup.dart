import 'dart:io';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart' show ErroRegra;
import '../seguranca/servico_permissoes.dart';

/// Tipos de arquivo de backup, identificados pelo prefixo do nome.
enum TipoBackup {
  /// Backup diário automático ou feito pelo usuário.
  regular('aquaplin-'),

  /// Cópia feita antes de atualizar a estrutura do banco.
  preMigracao('pre-migracao-'),

  /// Cópia do banco que existia antes de uma restauração.
  antesRestauracao('antes-restauracao-');

  const TipoBackup(this.prefixo);
  final String prefixo;
}

@immutable
class ArquivoBackup {
  const ArquivoBackup(this.caminho, this.tipo, this.data, this.tamanho);

  final String caminho;
  final TipoBackup tipo;
  final DateTime data;
  final int tamanho;

  String get nome => p.basename(caminho);
}

@immutable
class ValidacaoBackup {
  const ValidacaoBackup({
    required this.valido,
    this.problema,
    this.versaoEsquema,
    this.idInstalacao,
    this.usuarios,
  });

  final bool valido;
  final String? problema;
  final int? versaoEsquema;
  final String? idInstalacao;
  final int? usuarios;
}

/// Backup e restauração do banco de dados.
///
/// O backup usa `VACUUM INTO`, que gera uma cópia consistente mesmo com o
/// programa em uso, e cada cópia é conferida com `PRAGMA integrity_check`.
class ServicoBackup {
  ServicoBackup(
    this._db, {
    required this.pastaBackups,
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final String pastaBackups;
  final DateTime Function() _agora;
  final String? dispositivoId;

  static const chaveUltimoBackup = 'backup.ultimo';
  static const chavePastaExtra = 'backup.pasta_extra';
  static const intervaloAutomatico = Duration(hours: 24);

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  /// Faz um backup agora. Com [executorId], exige a permissão de backup;
  /// sem ele, é o backup automático do sistema.
  Future<ArquivoBackup> fazerBackup({String? executorId}) async {
    if (executorId != null) {
      await _permissoes.exigir(executorId, P.backupExecutar);
    }
    final agora = _agora();
    await Directory(pastaBackups).create(recursive: true);
    final destino = p.join(
      pastaBackups,
      '${TipoBackup.regular.prefixo}${carimbo(agora)}.sqlite',
    );
    final arquivo = File(destino);
    if (await arquivo.exists()) await arquivo.delete();

    await _db.customStatement('VACUUM INTO ?', [destino]);

    final validacao = validarArquivo(destino);
    if (!validacao.valido) {
      await arquivo.delete();
      throw ErroRegra(
        'O backup gerado não passou na verificação: '
        '${validacao.problema}',
      );
    }

    await _db
        .into(_db.configuracoes)
        .insertOnConflictUpdate(
          ConfiguracoesCompanion.insert(
            chave: chaveUltimoBackup,
            valor: agora.toUtc().toIso8601String(),
            atualizadoEm: agora,
          ),
        );
    await _auditoria.registrarOperacao(
      tabela: 'sistema',
      registroId: p.basename(destino),
      operacao: OperacaoAuditoria.backup,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );

    await _copiarParaPastaExtra(destino);
    await aplicarRotacao();

    return ArquivoBackup(
      destino,
      TipoBackup.regular,
      agora,
      await arquivo.length(),
    );
  }

  /// Faz o backup automático se o último tiver mais de 24 horas.
  /// Retorna o backup feito, ou `null` se não era necessário.
  Future<ArquivoBackup?> backupAutomaticoSeNecessario() async {
    final ultimo = await ultimoBackup();
    if (ultimo != null && _agora().difference(ultimo) < intervaloAutomatico) {
      return null;
    }
    return fazerBackup();
  }

  Future<DateTime?> ultimoBackup() async {
    final v = await _db.lerConfiguracao(chaveUltimoBackup);
    return v == null ? null : DateTime.parse(v).toLocal();
  }

  /// Pasta adicional (pen drive, OneDrive, Google Drive…) que recebe uma
  /// cópia de cada backup.
  Future<String?> pastaExtra() => _db.lerConfiguracao(chavePastaExtra);

  Future<void> definirPastaExtra(String executorId, String? pasta) async {
    await _permissoes.exigir(executorId, P.configuracoesGerais);
    if (pasta == null || pasta.trim().isEmpty) {
      await (_db.delete(
        _db.configuracoes,
      )..where((c) => c.chave.equals(chavePastaExtra))).go();
      return;
    }
    if (!await Directory(pasta).exists()) {
      throw ErroRegra('A pasta "$pasta" não existe.');
    }
    await _db
        .into(_db.configuracoes)
        .insertOnConflictUpdate(
          ConfiguracoesCompanion.insert(
            chave: chavePastaExtra,
            valor: pasta,
            atualizadoEm: _agora(),
          ),
        );
  }

  /// Último erro ao copiar para a pasta extra (para avisar o usuário).
  String? erroPastaExtra;

  Future<void> _copiarParaPastaExtra(String arquivo) async {
    erroPastaExtra = null;
    final extra = await pastaExtra();
    if (extra == null) return;
    try {
      await File(arquivo).copy(p.join(extra, p.basename(arquivo)));
    } on FileSystemException catch (e) {
      erroPastaExtra =
          'Não foi possível copiar o backup para "$extra": '
          '${e.osError?.message ?? e.message}';
    }
  }

  /// Backups existentes na pasta, do mais recente para o mais antigo.
  Future<List<ArquivoBackup>> listar() => listarPasta(pastaBackups);

  static Future<List<ArquivoBackup>> listarPasta(String pasta) async {
    final dir = Directory(pasta);
    if (!await dir.exists()) return [];
    final lista = <ArquivoBackup>[];
    await for (final e in dir.list()) {
      if (e is! File || !e.path.endsWith('.sqlite')) continue;
      final nome = p.basename(e.path);
      for (final tipo in TipoBackup.values) {
        if (!nome.startsWith(tipo.prefixo)) continue;
        final data = lerCarimbo(
          nome.substring(tipo.prefixo.length, nome.length - '.sqlite'.length),
        );
        if (data != null) {
          lista.add(ArquivoBackup(e.path, tipo, data, await e.length()));
        }
      }
    }
    lista.sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  /// Remove backups antigos conforme a política de retenção.
  Future<List<String>> aplicarRotacao() async {
    final remover = selecionarParaRemover(await listar(), _agora());
    for (final b in remover) {
      await File(b.caminho).delete();
    }
    return remover.map((b) => b.caminho).toList();
  }

  /// Confere se o usuário pode restaurar (antes de fechar o banco).
  Future<void> autorizarRestauracao(String executorId) =>
      _permissoes.exigir(executorId, P.backupRestaurar);

  // -------------------------------------------------------------------------
  // Operações sobre arquivos (o banco precisa estar fechado)
  // -------------------------------------------------------------------------

  /// Confere a integridade e a estrutura de um arquivo de backup.
  static ValidacaoBackup validarArquivo(
    String caminho, {
    int versaoMaxima = versaoEsquemaAtual,
  }) {
    if (!File(caminho).existsSync()) {
      return const ValidacaoBackup(
        valido: false,
        problema: 'Arquivo não encontrado.',
      );
    }
    sql.Database? db;
    try {
      db = sql.sqlite3.open(caminho, mode: sql.OpenMode.readOnly);
      final integridade = db
          .select('PRAGMA integrity_check')
          .first
          .values
          .first;
      if (integridade != 'ok') {
        return ValidacaoBackup(
          valido: false,
          problema: 'Arquivo corrompido ($integridade).',
        );
      }
      final tabelas = db
          .select("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r['name'] as String)
          .toSet();
      if (!tabelas.containsAll(['usuarios', 'configuracoes', 'auditoria'])) {
        return const ValidacaoBackup(
          valido: false,
          problema: 'O arquivo não é um banco do AquaPlin Sistemas.',
        );
      }
      final versao = db.userVersion;
      if (versao > versaoMaxima) {
        return ValidacaoBackup(
          valido: false,
          versaoEsquema: versao,
          problema:
              'O backup é de uma versão mais nova do programa '
              '(estrutura $versao). Atualize o programa antes de restaurar.',
        );
      }
      final id = db.select('SELECT valor FROM configuracoes WHERE chave = ?', [
        ChavesConfig.idInstalacao,
      ]);
      final usuarios =
          db.select('SELECT COUNT(*) AS n FROM usuarios').first['n'] as int;
      return ValidacaoBackup(
        valido: true,
        versaoEsquema: versao,
        idInstalacao: id.isEmpty ? null : id.first['valor'] as String,
        usuarios: usuarios,
      );
    } on sql.SqliteException catch (e) {
      return ValidacaoBackup(
        valido: false,
        problema: 'Não é um banco de dados válido ($e).',
      );
    } finally {
      db?.close();
    }
  }

  /// Substitui o banco em [caminhoBanco] pelo backup [arquivoBackup].
  ///
  /// O banco deve estar FECHADO. Antes de substituir, guarda uma cópia do
  /// banco atual (`antes-restauracao-…`), então nada se perde.
  /// Retorna o caminho dessa cópia de segurança.
  static Future<String?> restaurarArquivo({
    required String arquivoBackup,
    required String caminhoBanco,
    required String pastaBackups,
    DateTime? agora,
  }) async {
    final validacao = validarArquivo(arquivoBackup);
    if (!validacao.valido) throw ErroRegra(validacao.problema!);

    await Directory(pastaBackups).create(recursive: true);
    String? copiaAtual;
    final atual = File(caminhoBanco);
    if (await atual.exists()) {
      copiaAtual = p.join(
        pastaBackups,
        '${TipoBackup.antesRestauracao.prefixo}${carimbo(agora ?? DateTime.now())}.sqlite',
      );
      // Consolida o WAL no arquivo principal antes de copiar.
      final db = sql.sqlite3.open(caminhoBanco);
      try {
        db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      } finally {
        db.close();
      }
      await atual.copy(copiaAtual);
    }

    final temporario = '$caminhoBanco.restaurando';
    await File(arquivoBackup).copy(temporario);
    for (final sufixo in ['-wal', '-shm']) {
      final f = File('$caminhoBanco$sufixo');
      if (await f.exists()) await f.delete();
    }
    await File(temporario).rename(caminhoBanco);
    return copiaAtual;
  }

  /// Antes de abrir um banco com estrutura antiga numa versão nova do
  /// programa, guarda uma cópia. Retorna o caminho da cópia, se feita.
  static Future<String?> backupPreMigracaoSeNecessario({
    required String caminhoBanco,
    required String pastaBackups,
    int versaoAtual = versaoEsquemaAtual,
    DateTime? agora,
    String? chave,
  }) async {
    if (!File(caminhoBanco).existsSync()) return null;
    final db = sql.sqlite3.open(caminhoBanco);
    final int versaoArquivo;
    try {
      // Celular: o banco é cifrado (a cópia também fica cifrada).
      if (chave != null) db.execute("PRAGMA key = '$chave'");
      versaoArquivo = db.userVersion;
      if (versaoArquivo == 0 || versaoArquivo >= versaoAtual) return null;
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } finally {
      db.close();
    }
    await Directory(pastaBackups).create(recursive: true);
    final destino = p.join(
      pastaBackups,
      '${TipoBackup.preMigracao.prefixo}${carimbo(agora ?? DateTime.now())}.sqlite',
    );
    await File(caminhoBanco).copy(destino);
    return destino;
  }

  // -------------------------------------------------------------------------
  // Regras puras (testáveis)
  // -------------------------------------------------------------------------

  /// Política de retenção dos backups regulares: o mais recente de cada um
  /// dos últimos 7 dias, de cada uma das últimas 4 semanas e de cada um dos
  /// últimos 12 meses. Cópias pré-migração e pré-restauração: as 5 mais
  /// recentes de cada tipo. O backup mais recente nunca é removido.
  static List<ArquivoBackup> selecionarParaRemover(
    List<ArquivoBackup> backups,
    DateTime agora,
  ) {
    final manter = <String>{};
    final regulares =
        backups.where((b) => b.tipo == TipoBackup.regular).toList()
          ..sort((a, b) => b.data.compareTo(a.data));
    if (regulares.isNotEmpty) manter.add(regulares.first.caminho);

    void manterMaisRecentePor(
      String Function(DateTime) chave,
      int quantos,
      Duration janela,
    ) {
      final vistos = <String>{};
      for (final b in regulares) {
        if (agora.difference(b.data) > janela) continue;
        final k = chave(b.data);
        if (vistos.contains(k)) continue;
        if (vistos.length >= quantos) break;
        vistos.add(k);
        manter.add(b.caminho);
      }
    }

    manterMaisRecentePor(
      (d) => '${d.year}-${d.month}-${d.day}',
      7,
      const Duration(days: 7),
    );
    manterMaisRecentePor(
      (d) {
        final inicioSemana = DateTime(
          d.year,
          d.month,
          d.day,
        ).subtract(Duration(days: d.weekday - 1));
        return '${inicioSemana.year}-${inicioSemana.month}-${inicioSemana.day}';
      },
      4,
      const Duration(days: 28),
    );
    manterMaisRecentePor(
      (d) => '${d.year}-${d.month}',
      12,
      const Duration(days: 366),
    );

    for (final tipo in [TipoBackup.preMigracao, TipoBackup.antesRestauracao]) {
      final doTipo = backups.where((b) => b.tipo == tipo).toList()
        ..sort((a, b) => b.data.compareTo(a.data));
      manter.addAll(doTipo.take(5).map((b) => b.caminho));
    }
    return backups.where((b) => !manter.contains(b.caminho)).toList();
  }

  static String carimbo(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${dois(d.month)}${dois(d.day)}-'
        '${dois(d.hour)}${dois(d.minute)}${dois(d.second)}';
  }

  static DateTime? lerCarimbo(String texto) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})-(\d{2})(\d{2})(\d{2})$')
        .firstMatch(texto);
    if (m == null) return null;
    final v = [for (var i = 1; i <= 6; i++) int.parse(m.group(i)!)];
    return DateTime(v[0], v[1], v[2], v[3], v[4], v[5]);
  }
}
