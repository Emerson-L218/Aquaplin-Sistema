import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../atualizacao/servico_atualizacao.dart';

import '../banco/banco.dart';
import '../servicos/servico_anexos.dart';
import '../seguranca/servico_autenticacao.dart';
import 'cifra.dart';
import 'foto_banco.dart';
import 'operacoes.dart';
import 'servidor_http.dart' show portaSincronizacao;

/// Chaves da configuração de sincronização guardadas no celular.
abstract final class ChavesSync {
  static const endereco = 'sync.endereco';
  static const dispositivoId = 'sync.dispositivo_id';
  static const chave = 'sync.chave';
  static const usuarioId = 'sync.usuario_id';
  static const ultima = 'sync.ultima';
}

/// Falha de comunicação com o PC (rede, PC desligado, celular revogado).
class FalhaSincronizacao implements Exception {
  const FalhaSincronizacao(this.mensagem, {this.revogado = false});
  final String mensagem;

  /// O PC desconectou este celular: é preciso parear de novo.
  final bool revogado;

  @override
  String toString() => mensagem;
}

/// Resultado de uma sincronização.
class ResultadoSincronizacao {
  ResultadoSincronizacao({
    required this.enviadas,
    required this.confirmadas,
    required this.rejeitadas,
    required this.pendentes,
    required this.horario,
  });

  final int enviadas;
  final int confirmadas;
  final List<(OperacaoFilaRow, String)> rejeitadas;

  /// Ficaram para a próxima (ex.: foto que não chegou).
  final int pendentes;
  final DateTime horario;
}

/// Estado mostrado no celular.
class EstadoSincronizacao {
  EstadoSincronizacao({
    required this.pareado,
    required this.endereco,
    required this.pendentes,
    required this.rejeitadas,
    required this.ultima,
  });

  final bool pareado;
  final String? endereco;
  final int pendentes;
  final int rejeitadas;
  final DateTime? ultima;
}

/// Versão do app do técnico disponível no PC do escritório.
class AtualizacaoNoPc {
  const AtualizacaoNoPc({
    required this.versao,
    required this.tamanho,
    required this.sha256,
  });

  final String versao;
  final int tamanho;
  final String sha256;

  bool maisNovaQue(String instalada) => compararVersoes(versao, instalada) > 0;
}

/// Lado do celular: pareia com o PC, envia a fila e recebe os dados.
class ClienteSincronizacao {
  ClienteSincronizacao(
    this._db, {
    required this.pastaAnexos,
    http.Client? cliente,
    DateTime Function()? relogio,
    this.tempoLimite = const Duration(seconds: 60),
  }) : _http = cliente ?? http.Client(),
       _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final String pastaAnexos;
  final http.Client _http;
  final DateTime Function() _agora;
  final Duration tempoLimite;

  late final _fila = FilaOperacoes(_db, relogio: _agora);
  late final _executor = ExecutorOperacoes(
    _db,
    pastaAnexos: pastaAnexos,
    relogio: _agora,
    noCelular: true,
  );
  late final _anexos = ServicoAnexos(_db, pasta: pastaAnexos);

  FilaOperacoes get fila => _fila;

  Future<EstadoSincronizacao> estado() async {
    final ultima = await _db.lerConfiguracao(ChavesSync.ultima);
    return EstadoSincronizacao(
      pareado: await _db.lerConfiguracao(ChavesSync.chave) != null,
      endereco: await _db.lerConfiguracao(ChavesSync.endereco),
      pendentes: await _fila.contarPendentes(),
      rejeitadas: (await _fila.rejeitadas()).length,
      ultima: ultima == null ? null : DateTime.parse(ultima),
    );
  }

  /// Técnico dono deste celular (definido no pareamento).
  Future<String?> usuarioDoCelular() =>
      _db.lerConfiguracao(ChavesSync.usuarioId);

  /// "192.168.0.10" → "http://192.168.0.10:47321".
  static Uri montarEndereco(String texto) {
    var t = texto.trim();
    if (!t.startsWith('http://') && !t.startsWith('https://')) {
      t = 'http://$t';
    }
    final u = Uri.parse(t);
    return u.hasPort ? u : u.replace(port: portaSincronizacao);
  }

  /// Conecta este celular ao PC com o código mostrado na tela do PC e já
  /// baixa os dados.
  Future<ResultadoSincronizacao> parear(
    String endereco,
    String codigo,
    String nomeCelular,
  ) async {
    final base = montarEndereco(endereco);
    final chaveCodigo = await CifraSync.chaveDoCodigo(codigo);
    final corpo = await CifraSync.cifrarJson({
      'nome': nomeCelular,
    }, chaveCodigo);
    final r = await _pedido(
      () => _http.post(base.resolve('/v1/parear'), body: corpo),
    );
    final resposta =
        ((await CifraSync.decifrarJson(r.bodyBytes, chaveCodigo))! as Map)
            .cast<String, Object?>();
    await _db.transaction(() async {
      await _gravar(ChavesSync.endereco, base.toString());
      await _gravar(
        ChavesSync.dispositivoId,
        resposta['dispositivoId']! as String,
      );
      await _gravar(ChavesSync.chave, resposta['chave']! as String);
      await _gravar(ChavesSync.usuarioId, resposta['usuarioId']! as String);
    });
    return sincronizar();
  }

  /// Envia as fotos e as operações pendentes e recebe os dados atualizados.
  Future<ResultadoSincronizacao> sincronizar() async {
    final endereco = await _db.lerConfiguracao(ChavesSync.endereco);
    final dispositivo = await _db.lerConfiguracao(ChavesSync.dispositivoId);
    final chaveB64 = await _db.lerConfiguracao(ChavesSync.chave);
    if (endereco == null || dispositivo == null || chaveB64 == null) {
      throw const FalhaSincronizacao(
        'Este celular ainda não está conectado ao computador.',
        revogado: true,
      );
    }
    final base = Uri.parse(endereco);
    final chave = base64Decode(chaveB64);
    final cabecalho = {'x-dispositivo': dispositivo};

    final enviar = await _fila.pendentes();
    // 1. Fotos e comprovantes primeiro (só os que o PC ainda não tem).
    for (final f in enviar) {
      final d = (jsonDecode(f.dados) as Map).cast<String, Object?>();
      final arquivo = arquivoDaOperacao(f.tipo, d);
      if (arquivo == null) continue;
      final (hash, ext) = arquivo;
      final url = base.resolve(
        '/v1/arquivos/$hash${ext.isEmpty ? '' : '.$ext'}',
      );
      final tem = await _pedido(
        () => _http.head(url, headers: cabecalho),
        aceitar404: true,
      );
      if (tem.statusCode == 200) continue;
      if (!await _anexos.temArquivo(hash, ext)) continue;
      final bytes = await _anexos.lerArquivo(hash, ext);
      await _pedido(
        () async => _http.put(
          url,
          headers: cabecalho,
          body: await CifraSync.cifrar(bytes, chave),
        ),
      );
    }

    // 2. Operações + retrato dos dados.
    final corpo = await CifraSync.cifrarJson({
      'operacoes': [
        for (final f in enviar) FilaOperacoes.paraOperacao(f).paraJson(),
      ],
    }, chave);
    final r = await _pedido(
      () => _http.post(
        base.resolve('/v1/sincronizar'),
        headers: cabecalho,
        body: corpo,
      ),
    );
    final resposta =
        ((await CifraSync.decifrarJson(r.bodyBytes, chave))! as Map)
            .cast<String, Object?>();
    final situacoes = {
      for (final x in (resposta['resultados']! as List).cast<Map>())
        x['opId'] as String: (x['situacao'] as String, x['erro'] as String?),
    };
    final agora = _agora();
    var confirmadas = 0;
    final rejeitadas = <(OperacaoFilaRow, String)>[];

    await _db.transaction(() async {
      for (final f in enviar) {
        final (situacao, erro) = situacoes[f.opId] ?? ('PENDENTE', null);
        if (situacao == 'APLICADA') {
          confirmadas++;
          await _marcar(f.opId, SituacaoOperacao.confirmada, agora, null);
        } else if (situacao == 'REJEITADA') {
          rejeitadas.add((f, erro ?? 'Recusada pelo computador.'));
          await _marcar(f.opId, SituacaoOperacao.rejeitada, agora, erro);
        }
      }
      await aplicarFoto(_db, (resposta['foto']! as Map).cast());
      // O que ainda não foi aceito pelo PC volta a valer no celular.
      for (final f in await _fila.pendentes()) {
        try {
          await _executor.executar(FilaOperacoes.paraOperacao(f));
        } on ErroRegra catch (e) {
          await _marcar(f.opId, SituacaoOperacao.rejeitada, agora, e.mensagem);
        }
      }
      await _gravar(ChavesSync.ultima, agora.toIso8601String());
    });
    return ResultadoSincronizacao(
      enviadas: enviar.length,
      confirmadas: confirmadas,
      rejeitadas: rejeitadas,
      pendentes: await _fila.contarPendentes(),
      horario: agora,
    );
  }

  /// Pergunta ao PC qual versão do app do técnico ele tem para entregar.
  /// `null` se o PC ainda não baixou nenhuma.
  Future<AtualizacaoNoPc?> verificarAtualizacao() async {
    final (base, chave, cabecalho) = await _conexao();
    final r = await _pedido(
      () => _http.post(
        base.resolve('/v1/atualizacao'),
        headers: cabecalho,
        body: const <int>[],
      ),
    );
    final resposta =
        ((await CifraSync.decifrarJson(r.bodyBytes, chave))! as Map)
            .cast<String, Object?>();
    final apk = (resposta['apk'] as Map?)?.cast<String, Object?>();
    if (apk == null) return null;
    return AtualizacaoNoPc(
      versao: apk['versao']! as String,
      tamanho: (apk['tamanho']! as num).toInt(),
      sha256: apk['sha256']! as String,
    );
  }

  /// Baixa do PC o app do técnico para [pasta] e confere a impressão
  /// digital. Retorna o caminho do arquivo.
  Future<String> baixarAtualizacao(
    AtualizacaoNoPc a,
    String pasta, {
    ProgressoDownload? progresso,
  }) async {
    final (base, _, cabecalho) = await _conexao();
    await Directory(pasta).create(recursive: true);
    final destino = p.join(pasta, 'AquaPlin-Tecnico-${a.versao}.apk');
    final arquivo = File(destino);
    if (await arquivo.exists() &&
        await arquivo.length() == a.tamanho &&
        await sha256DoArquivo(destino) == a.sha256) {
      progresso?.call(a.tamanho, a.tamanho);
      return destino;
    }
    final parcial = File('$destino.parcial');
    try {
      final pedido = http.Request('GET', base.resolve('/v1/atualizacao/apk'))
        ..headers.addAll(cabecalho);
      final r = await _http.send(pedido).timeout(tempoLimite);
      if (r.statusCode != 200) {
        await r.stream.drain<void>();
        throw FalhaSincronizacao(
          'O computador não entregou a atualização (${r.statusCode}).',
          revogado: r.statusCode == 403,
        );
      }
      final saida = parcial.openWrite();
      final coletor = _ColetorHash();
      final hash = sha256.startChunkedConversion(coletor);
      var recebidos = 0;
      try {
        await for (final parte in r.stream.timeout(tempoLimite)) {
          saida.add(parte);
          hash.add(parte);
          recebidos += parte.length;
          progresso?.call(recebidos, a.tamanho);
        }
      } finally {
        await saida.close();
        hash.close();
      }
      if ('${coletor.valor}' != a.sha256) {
        throw const FalhaSincronizacao(
          'A atualização chegou incompleta. Tente de novo.',
        );
      }
      if (await arquivo.exists()) await arquivo.delete();
      await parcial.rename(destino);
      return destino;
    } on TimeoutException {
      throw const FalhaSincronizacao(
        'O download parou. Confira o Wi-Fi do escritório e tente de novo.',
      );
    } on SocketException {
      throw const FalhaSincronizacao(
        'O Wi-Fi caiu durante o download. Tente de novo.',
      );
    } on http.ClientException {
      throw const FalhaSincronizacao(
        'O Wi-Fi caiu durante o download. Tente de novo.',
      );
    } finally {
      if (await parcial.exists()) await parcial.delete();
    }
  }

  Future<(Uri, Uint8List, Map<String, String>)> _conexao() async {
    final endereco = await _db.lerConfiguracao(ChavesSync.endereco);
    final dispositivo = await _db.lerConfiguracao(ChavesSync.dispositivoId);
    final chave = await _db.lerConfiguracao(ChavesSync.chave);
    if (endereco == null || dispositivo == null || chave == null) {
      throw const FalhaSincronizacao(
        'Este celular ainda não está conectado ao computador.',
        revogado: true,
      );
    }
    return (
      Uri.parse(endereco),
      base64Decode(chave),
      {'x-dispositivo': dispositivo},
    );
  }

  /// Esquece o PC (para conectar de novo, ex.: depois de revogado).
  Future<void> desconectar() => _db.transaction(() async {
    for (final c in [ChavesSync.dispositivoId, ChavesSync.chave]) {
      await (_db.delete(
        _db.configuracoes,
      )..where((x) => x.chave.equals(c))).go();
    }
  });

  // -------------------------------------------------------------------------

  Future<void> _marcar(
    String opId,
    String situacao,
    DateTime quando,
    String? erro,
  ) => (_db.update(_db.filaSincronizacao)..where((f) => f.opId.equals(opId)))
      .write(
        FilaSincronizacaoCompanion(
          situacao: Value(situacao),
          confirmadaEm: Value(quando),
          erro: Value(erro),
        ),
      );

  Future<void> _gravar(String chave, String valor) => _db
      .into(_db.configuracoes)
      .insertOnConflictUpdate(
        ConfiguracoesCompanion.insert(
          chave: chave,
          valor: valor,
          atualizadoEm: _agora(),
        ),
      );

  Future<http.Response> _pedido(
    Future<http.Response> Function() fazer, {
    bool aceitar404 = false,
  }) async {
    http.Response r;
    try {
      r = await fazer().timeout(tempoLimite);
    } on TimeoutException {
      throw const FalhaSincronizacao(
        'O computador não respondeu. Confira se o programa está aberto no '
        'computador e se o celular está no Wi-Fi do escritório.',
      );
    } on SocketException {
      throw const FalhaSincronizacao(
        'Não foi possível falar com o computador. Confira se o programa '
        'está aberto e se o celular está no Wi-Fi do escritório.',
      );
    } on http.ClientException {
      throw const FalhaSincronizacao(
        'Não foi possível falar com o computador. Confira o Wi-Fi.',
      );
    }
    if (r.statusCode == 403) {
      throw FalhaSincronizacao(
        r.body.isEmpty ? 'Celular não autorizado.' : r.body,
        revogado: true,
      );
    }
    if (r.statusCode == 404 && aceitar404) return r;
    if (r.statusCode != 200) {
      throw FalhaSincronizacao(
        'O computador recusou o pedido (${r.statusCode}). ${r.body}',
      );
    }
    return r;
  }
}

class _ColetorHash implements Sink<Digest> {
  Digest? valor;
  @override
  void add(Digest data) => valor = data;
  @override
  void close() {}
}
