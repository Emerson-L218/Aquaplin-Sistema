import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory pasta;
  late String caminho;

  setUp(() async {
    pasta = await Directory.systemTemp.createTemp('cifra');
    caminho = p.join(pasta.path, 'aquaplin.sqlite');
  });
  tearDown(() => pasta.delete(recursive: true));

  AquaplinDb abrir(String? chave) => AquaplinDb(
    NativeDatabase(
      File(caminho),
      setup: (db) {
        if (chave != null) db.execute(CifraBanco.comandoChave(chave));
        db.execute('PRAGMA journal_mode = WAL');
      },
    ),
  );

  test('o SQLite dos testes tem cifra', () {
    expect(CifraBanco.suportado(), isTrue);
    final c = CifraBanco.gerarChave();
    expect(c, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(CifraBanco.gerarChave(), isNot(c));
    expect(() => CifraBanco.comandoChave("x'; DROP"), throwsArgumentError);
  });

  test('banco novo nasce cifrado e só abre com a chave', () async {
    final chave = CifraBanco.gerarChave();
    expect(CifraBanco.preparar(caminho, chave), ResultadoCifra.novo);
    final db = abrir(chave);
    await criarUsuario(db, Perfil.tecnico, login: 'tec');
    await db.close();
    expect(CifraBanco.cifrado(caminho), isTrue);
    // O conteúdo não aparece no arquivo.
    expect(
      String.fromCharCodes(File(caminho).readAsBytesSync()),
      isNot(contains('usuarios')),
    );
    expect(CifraBanco.preparar(caminho, chave), ResultadoCifra.jaCifrado);
    final de2 = abrir(chave);
    expect((await de2.select(de2.usuarios).get()).length, 1);
    await de2.close();
  });

  test('banco antigo sem cifra é cifrado sem perder a fila de envio', () async {
    final antigo = abrir(null);
    final tec = await criarUsuario(antigo, Perfil.tecnico, login: 'tec');
    await FilaOperacoes(antigo).enfileirar('servico.registrar', tec, {'x': 1});
    await antigo.close();
    expect(CifraBanco.cifrado(caminho), isFalse);

    final chave = CifraBanco.gerarChave();
    expect(CifraBanco.preparar(caminho, chave), ResultadoCifra.cifradoAgora);
    expect(CifraBanco.cifrado(caminho), isTrue);
    expect(File('$caminho.antes-da-cifra').existsSync(), isFalse);
    final db = abrir(chave);
    expect((await db.select(db.usuarios).get()).length, 1);
    expect(await FilaOperacoes(db).pendentes(), hasLength(1));
    await db.close();
  });

  test('banco que não abre com a chave é posto de lado', () async {
    final db = abrir(CifraBanco.gerarChave());
    await criarUsuario(db, Perfil.tecnico, login: 'tec');
    await db.close();
    final outra = CifraBanco.gerarChave();
    expect(
      CifraBanco.preparar(caminho, outra, agora: DateTime(2026, 12, 19)),
      ResultadoCifra.recriado,
    );
    expect(File(caminho).existsSync(), isFalse);
    expect(
      pasta.listSync().map((f) => p.basename(f.path)),
      contains(startsWith('aquaplin.sqlite.ilegivel-')),
    );
    final novo = abrir(outra);
    expect((await novo.select(novo.usuarios).get()).length, 0);
    await novo.close();
  });

  test('cópia antes da atualização lê o banco cifrado', () async {
    final chave = CifraBanco.gerarChave();
    final db = abrir(chave);
    await db.customSelect('SELECT 1').get();
    await db.close();
    // Finge um banco de estrutura antiga.
    final velho = AquaplinDb(
      NativeDatabase(
        File(caminho),
        setup: (d) => d.execute(CifraBanco.comandoChave(chave)),
      ),
    );
    await velho.customStatement('PRAGMA user_version = 3');
    await velho.close();
    final copia = await ServicoBackup.backupPreMigracaoSeNecessario(
      caminhoBanco: caminho,
      pastaBackups: p.join(pasta.path, 'backups'),
      chave: chave,
    );
    expect(copia, isNotNull);
    expect(CifraBanco.cifrado(copia!), isTrue);
  });
}
