import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Cifra da comunicação PC ⇄ celular: AES-256-GCM (confidencialidade e
/// integridade). Formato: nonce (12 bytes) + texto cifrado + MAC (16 bytes).
abstract final class CifraSync {
  static final _aes = AesGcm.with256bits();

  static Future<Uint8List> cifrar(List<int> dados, List<int> chave) async {
    final caixa = await _aes.encrypt(
      dados,
      secretKey: SecretKey(chave),
      nonce: _aes.newNonce(),
    );
    return caixa.concatenation();
  }

  /// Decifra; lança [ChaveInvalida] se a chave não confere ou os dados
  /// foram alterados no caminho.
  static Future<Uint8List> decifrar(List<int> dados, List<int> chave) async {
    try {
      final caixa = SecretBox.fromConcatenation(
        dados,
        nonceLength: 12,
        macLength: 16,
      );
      final claro = await _aes.decrypt(caixa, secretKey: SecretKey(chave));
      return Uint8List.fromList(claro);
    } on SecretBoxAuthenticationError {
      throw const ChaveInvalida();
    } on ArgumentError {
      throw const ChaveInvalida();
    }
  }

  static Future<Uint8List> cifrarJson(Object? json, List<int> chave) =>
      cifrar(utf8.encode(jsonEncode(json)), chave);

  static Future<Object?> decifrarJson(List<int> dados, List<int> chave) async =>
      jsonDecode(utf8.decode(await decifrar(dados, chave)));

  /// Nova chave aleatória de 32 bytes.
  static Uint8List novaChave() {
    final r = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => r.nextInt(256)));
  }

  /// Letras e números sem os que se confundem (0/O, 1/I/L).
  static const _alfabeto = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  /// Código de pareamento mostrado no PC, ex.: "K7P2Q-RM4XA".
  static String novoCodigo() {
    final r = Random.secure();
    final c = List.generate(10, (_) => _alfabeto[r.nextInt(_alfabeto.length)]);
    return '${c.take(5).join()}-${c.skip(5).join()}';
  }

  /// Ignora espaços, traço e maiúsculas/minúsculas.
  static String normalizarCodigo(String codigo) =>
      codigo.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  /// Chave derivada do código de pareamento (PBKDF2-SHA256).
  static Future<Uint8List> chaveDoCodigo(String codigo) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 20000,
      bits: 256,
    );
    final k = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(normalizarCodigo(codigo))),
      nonce: utf8.encode('aquaplin-pareamento-v1'),
    );
    return Uint8List.fromList(await k.extractBytes());
  }
}

/// A chave não confere (celular não pareado, revogado ou dados alterados).
class ChaveInvalida implements Exception {
  const ChaveInvalida();

  @override
  String toString() => 'Chave de comunicação inválida.';
}
