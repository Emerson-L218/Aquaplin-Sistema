import 'dart:io';
import 'dart:math';

import 'package:sqlite3/sqlite3.dart' as sql;

/// O que [CifraBanco.preparar] encontrou e fez com o arquivo do banco.
enum ResultadoCifra {
  /// Ainda não existe banco: será criado já cifrado.
  novo,

  /// O banco já estava cifrado com esta chave.
  jaCifrado,

  /// O banco estava sem cifra e foi cifrado agora (nada se perde: a fila
  /// de envio continua lá).
  cifradoAgora,

  /// O banco não abre com esta chave (ex.: chave perdida, cópia de outro
  /// aparelho). Foi posto de lado; o celular começa vazio e é conectado de
  /// novo ao PC, que manda tudo outra vez.
  recriado,

  /// O SQLite deste aparelho não tem cifra: o banco segue sem cifra.
  semSuporte,
}

/// Banco do celular cifrado (SQLite3 Multiple Ciphers, compatível com o
/// SQLCipher). A chave é aleatória e fica no cofre do Android, nunca no
/// banco nem no PC.
abstract final class CifraBanco {
  /// Chave nova: 32 bytes aleatórios em hexadecimal.
  static String gerarChave() {
    final r = Random.secure();
    return [
      for (var i = 0; i < 32; i++)
        r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  /// Comando que destrava o banco (o primeiro a rodar ao abrir).
  static String comandoChave(String chave) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(chave)) {
      throw ArgumentError('Chave do banco inválida.');
    }
    return "PRAGMA key = '$chave'";
  }

  /// O SQLite carregado tem cifra?
  static bool suportado() {
    final db = sql.sqlite3.openInMemory();
    try {
      db.select('SELECT sqlite3mc_version()');
      return true;
    } on sql.SqliteException {
      return false;
    } finally {
      db.close();
    }
  }

  /// Deixa o arquivo em [caminho] pronto para abrir com [chave]: cifra um
  /// banco antigo sem cifra (sem perder nada) ou põe de lado um banco que
  /// não abre. Rodar antes de abrir o banco no aplicativo.
  static ResultadoCifra preparar(
    String caminho,
    String chave, {
    DateTime? agora,
  }) {
    final comando = comandoChave(chave);
    if (!suportado()) return ResultadoCifra.semSuporte;
    final arquivo = File(caminho);
    if (!arquivo.existsSync()) return ResultadoCifra.novo;
    if (_abre(caminho, comando)) return ResultadoCifra.jaCifrado;
    if (_abre(caminho, null)) {
      _cifrar(caminho, comando, chave);
      return ResultadoCifra.cifradoAgora;
    }
    final carimbo = (agora ?? DateTime.now()).millisecondsSinceEpoch;
    for (final sufixo in ['', '-wal', '-shm']) {
      final f = File('$caminho$sufixo');
      if (f.existsSync()) f.renameSync('$caminho.ilegivel-$carimbo$sufixo');
    }
    return ResultadoCifra.recriado;
  }

  /// O banco está cifrado? (sem chave não dá para ler).
  static bool cifrado(String caminho) =>
      File(caminho).existsSync() && !_abre(caminho, null);

  static bool _abre(String caminho, String? comando) {
    sql.Database? db;
    try {
      db = sql.sqlite3.open(caminho, mode: sql.OpenMode.readOnly);
      if (comando != null) db.execute(comando);
      db.select('SELECT count(*) FROM sqlite_master');
      return true;
    } on sql.SqliteException {
      return false;
    } finally {
      db?.close();
    }
  }

  static void _cifrar(String caminho, String comando, String chave) {
    // Cópia de segurança sem cifra só durante a troca; apagada no fim.
    final copia = '$caminho.antes-da-cifra';
    final db = sql.sqlite3.open(caminho);
    try {
      // A troca não funciona em modo WAL: junta o WAL no arquivo principal.
      db.execute('PRAGMA journal_mode = DELETE');
    } finally {
      db.close();
    }
    File(caminho).copySync(copia);
    try {
      final db = sql.sqlite3.open(caminho);
      try {
        db.execute("PRAGMA rekey = '$chave'");
      } finally {
        db.close();
      }
      if (!_abre(caminho, comando) || _abre(caminho, null)) {
        throw StateError('A cifra do banco não foi confirmada.');
      }
      File(copia).deleteSync();
    } catch (_) {
      File(copia).copySync(caminho);
      File(copia).deleteSync();
      rethrow;
    }
  }
}
