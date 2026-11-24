import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

final hasher = HasherSenha(parametros: ParametrosArgon2.testes);

void main() {
  late Directory tmp;
  late String caminhoBanco;
  late String pastaBackups;
  late DateTime agora;

  AquaplinDb abrir() => AquaplinDb(NativeDatabase(File(caminhoBanco)));

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('aquaplin_backup_');
    caminhoBanco = p.join(tmp.path, 'aquaplin.sqlite');
    pastaBackups = p.join(tmp.path, 'backups');
    agora = DateTime(2026, 11, 24, 10, 0, 0);
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<(AquaplinDb, String, ServicoBackup)> bancoComAdmin() async {
    final db = abrir();
    final adm = await ServicoAutenticacao(db, hasher: hasher)
        .criarAdministradorInicial(
          nome: 'Emerson',
          login: 'emerson',
          senha: 'Aquaplin1',
        );
    final backup = ServicoBackup(
      db,
      pastaBackups: pastaBackups,
      relogio: () => agora,
    );
    return (db, adm, backup);
  }

  test('backup gera cópia íntegra e verificada do banco', () async {
    final (db, adm, backup) = await bancoComAdmin();
    final arquivo = await backup.fazerBackup(executorId: adm);
    await db.close();

    expect(p.basename(arquivo.caminho), 'aquaplin-20261124-100000.sqlite');
    final v = ServicoBackup.validarArquivo(arquivo.caminho);
    expect(v.valido, isTrue);
    expect(v.usuarios, 1);
    expect(v.versaoEsquema, versaoEsquemaAtual);
  });

  test(
    'técnico não pode fazer backup; gestor pode; restaurar só admin',
    () async {
      final (db, adm, backup) = await bancoComAdmin();
      final usuarios = ServicoUsuarios(db, hasher: hasher);
      final tec = await usuarios.criar(
        executorId: adm,
        nome: 'João',
        login: 'joao',
        perfil: Perfil.tecnico,
        senhaProvisoria: 'Provisoria1',
      );
      final ges = await usuarios.criar(
        executorId: adm,
        nome: 'Maria',
        login: 'maria',
        perfil: Perfil.gestor,
        senhaProvisoria: 'Provisoria1',
      );
      await expectLater(
        backup.fazerBackup(executorId: tec),
        throwsA(isA<AcessoNegado>()),
      );
      await backup.fazerBackup(executorId: ges);
      await expectLater(
        backup.autorizarRestauracao(ges),
        throwsA(isA<AcessoNegado>()),
      );
      await backup.autorizarRestauracao(adm);
      await db.close();
    },
  );

  test('backup automático só roda depois de 24 horas', () async {
    final (db, _, backup) = await bancoComAdmin();
    expect(await backup.backupAutomaticoSeNecessario(), isNotNull);
    agora = agora.add(const Duration(hours: 5));
    expect(await backup.backupAutomaticoSeNecessario(), isNull);
    agora = agora.add(const Duration(hours: 20));
    expect(await backup.backupAutomaticoSeNecessario(), isNotNull);
    expect(await backup.listar(), hasLength(2));
    await db.close();
  });

  test('backup é copiado para a pasta extra configurada', () async {
    final (db, adm, backup) = await bancoComAdmin();
    final extra = await Directory(p.join(tmp.path, 'pendrive')).create();
    await backup.definirPastaExtra(adm, extra.path);
    final b = await backup.fazerBackup(executorId: adm);
    expect(File(p.join(extra.path, b.nome)).existsSync(), isTrue);
    expect(backup.erroPastaExtra, isNull);
    await db.close();
  });

  test('restauração volta os dados e guarda o banco anterior', () async {
    var (db, adm, backup) = await bancoComAdmin();
    final b = await backup.fazerBackup(executorId: adm);
    // Depois do backup, cria um usuário que não está no backup.
    await ServicoUsuarios(db, hasher: hasher).criar(
      executorId: adm,
      nome: 'Maria',
      login: 'maria',
      perfil: Perfil.gestor,
      senhaProvisoria: 'Provisoria1',
    );
    await backup.autorizarRestauracao(adm);
    await db.close();

    final copia = await ServicoBackup.restaurarArquivo(
      arquivoBackup: b.caminho,
      caminhoBanco: caminhoBanco,
      pastaBackups: pastaBackups,
      agora: agora.add(const Duration(minutes: 1)),
    );

    db = abrir();
    expect(await db.usuarios.count().getSingle(), 1);
    await db.close();
    // O banco anterior (com 2 usuários) foi preservado.
    expect(ServicoBackup.validarArquivo(copia!).usuarios, 2);
  });

  test('arquivo inválido ou corrompido não é restaurado', () async {
    final (db, _, _) = await bancoComAdmin();
    await db.close();
    final lixo = File(p.join(tmp.path, 'lixo.sqlite'))
      ..writeAsStringSync('isto não é um banco');
    expect(ServicoBackup.validarArquivo(lixo.path).valido, isFalse);
    await expectLater(
      ServicoBackup.restaurarArquivo(
        arquivoBackup: lixo.path,
        caminhoBanco: caminhoBanco,
        pastaBackups: pastaBackups,
      ),
      throwsA(isA<ErroRegra>()),
    );
    // O banco original continua intacto.
    expect(ServicoBackup.validarArquivo(caminhoBanco).valido, isTrue);
  });

  test('backup de versão mais nova do programa é recusado', () async {
    final (db, adm, backup) = await bancoComAdmin();
    final b = await backup.fazerBackup(executorId: adm);
    await db.close();
    final v = ServicoBackup.validarArquivo(
      b.caminho,
      versaoMaxima: versaoEsquemaAtual - 1,
    );
    expect(v.valido, isFalse);
  });

  test(
    'cópia pré-migração só quando a estrutura do arquivo é antiga',
    () async {
      final (db, _, _) = await bancoComAdmin();
      await db.close();
      expect(
        await ServicoBackup.backupPreMigracaoSeNecessario(
          caminhoBanco: caminhoBanco,
          pastaBackups: pastaBackups,
        ),
        isNull,
      );
      final copia = await ServicoBackup.backupPreMigracaoSeNecessario(
        caminhoBanco: caminhoBanco,
        pastaBackups: pastaBackups,
        versaoAtual: versaoEsquemaAtual + 1,
      );
      expect(copia, isNotNull);
      expect(p.basename(copia!), startsWith('pre-migracao-'));
      expect(ServicoBackup.validarArquivo(copia).valido, isTrue);
    },
  );

  group('rotação', () {
    ArquivoBackup b(DateTime d, [TipoBackup t = TipoBackup.regular]) =>
        ArquivoBackup(
          '${t.prefixo}${ServicoBackup.carimbo(d)}.sqlite',
          t,
          d,
          1,
        );

    test('mantém 1 por dia (7 dias), por semana (4) e por mês (12)', () {
      final hoje = DateTime(2026, 11, 24, 12);
      final todos = [
        // 3 backups por dia nos últimos 400 dias
        for (var dia = 0; dia < 400; dia++)
          for (final h in [9, 13, 18]) b(DateTime(2026, 11, 24 - dia, h)),
      ];
      final remover = ServicoBackup.selecionarParaRemover(
        todos,
        hoje,
      ).map((x) => x.caminho).toSet();
      final mantidos = todos
          .where((x) => !remover.contains(x.caminho))
          .toList();
      // 7 diários + até 4 semanais + até 12 mensais (com sobreposição).
      expect(mantidos.length, inInclusiveRange(12, 23));
      expect(mantidos.length, lessThan(todos.length));
      // o mais recente sempre fica
      expect(mantidos.map((x) => x.data), contains(DateTime(2026, 11, 24, 18)));
      // nada com mais de ~1 ano
      expect(
        mantidos.every((x) => hoje.difference(x.data).inDays <= 366),
        isTrue,
      );
    });

    test('mantém as 5 cópias mais recentes de pré-migração', () {
      final hoje = DateTime(2026, 11, 24);
      final lista = [
        for (var i = 0; i < 8; i++)
          b(hoje.subtract(Duration(days: i * 40)), TipoBackup.preMigracao),
      ];
      expect(ServicoBackup.selecionarParaRemover(lista, hoje), hasLength(3));
    });

    test('carimbo de data vai e volta', () {
      final d = DateTime(2026, 1, 2, 3, 4, 5);
      expect(ServicoBackup.lerCarimbo(ServicoBackup.carimbo(d)), d);
      expect(ServicoBackup.lerCarimbo('xyz'), isNull);
    });
  });
}
