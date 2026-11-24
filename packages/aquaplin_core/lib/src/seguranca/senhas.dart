import 'dart:convert';
import 'dart:math';

import 'package:cryptography/dart.dart';
import 'package:cryptography/cryptography.dart';
import 'package:meta/meta.dart';

/// Parâmetros do Argon2id.
@immutable
class ParametrosArgon2 {
  const ParametrosArgon2({
    required this.memoriaKiB,
    required this.iteracoes,
    required this.paralelismo,
  });

  /// Recomendação OWASP (19 MiB, 2 iterações, paralelismo 1).
  static const padrao = ParametrosArgon2(
    memoriaKiB: 19456,
    iteracoes: 2,
    paralelismo: 1,
  );

  /// Parâmetros leves, apenas para testes automáticos.
  @visibleForTesting
  static const testes = ParametrosArgon2(
    memoriaKiB: 64,
    iteracoes: 1,
    paralelismo: 1,
  );

  final int memoriaKiB;
  final int iteracoes;
  final int paralelismo;
}

/// Gera e confere hashes de senha com Argon2id, no formato PHC:
/// `$argon2id$v=19$m=19456,t=2,p=1$<sal>$<hash>`.
///
/// Os parâmetros ficam gravados no próprio hash, então senhas antigas
/// continuam válidas se os parâmetros padrão forem reforçados no futuro.
class HasherSenha {
  HasherSenha({this.parametros = ParametrosArgon2.padrao, Random? aleatorio})
    : _aleatorio = aleatorio ?? Random.secure();

  final ParametrosArgon2 parametros;
  final Random _aleatorio;

  static const _tamanhoHash = 32;
  static const _tamanhoSal = 16;

  Future<String> gerarHash(String senha) async {
    final sal = List<int>.generate(_tamanhoSal, (_) => _aleatorio.nextInt(256));
    final hash = await _derivar(senha, sal, parametros);
    final p = parametros;
    return '\$argon2id\$v=19\$m=${p.memoriaKiB},t=${p.iteracoes},'
        'p=${p.paralelismo}\$${_b64(sal)}\$${_b64(hash)}';
  }

  /// Confere a senha com o hash armazenado (comparação em tempo constante).
  Future<bool> conferir(String senha, String hashArmazenado) async {
    final partes = hashArmazenado.split(r'$');
    // ['', 'argon2id', 'v=19', 'm=..,t=..,p=..', sal, hash]
    if (partes.length != 6 || partes[1] != 'argon2id') return false;
    final params = <String, int>{};
    for (final kv in partes[3].split(',')) {
      final i = kv.indexOf('=');
      if (i <= 0) return false;
      final v = int.tryParse(kv.substring(i + 1));
      if (v == null) return false;
      params[kv.substring(0, i)] = v;
    }
    final m = params['m'], t = params['t'], p = params['p'];
    if (m == null || t == null || p == null) return false;
    final List<int> sal, esperado;
    try {
      sal = _deB64(partes[4]);
      esperado = _deB64(partes[5]);
    } on FormatException {
      return false;
    }
    final obtido = await _derivar(
      senha,
      sal,
      ParametrosArgon2(memoriaKiB: m, iteracoes: t, paralelismo: p),
      tamanho: esperado.length,
    );
    if (obtido.length != esperado.length) return false;
    var diferenca = 0;
    for (var i = 0; i < obtido.length; i++) {
      diferenca |= obtido[i] ^ esperado[i];
    }
    return diferenca == 0;
  }

  static Future<List<int>> _derivar(
    String senha,
    List<int> sal,
    ParametrosArgon2 p, {
    int tamanho = _tamanhoHash,
  }) async {
    final algoritmo = DartArgon2id(
      parallelism: p.paralelismo,
      memory: p.memoriaKiB,
      iterations: p.iteracoes,
      hashLength: tamanho,
    );
    final chave = await algoritmo.deriveKey(
      secretKey: SecretKey(utf8.encode(senha)),
      nonce: sal,
    );
    return chave.extractBytes();
  }

  static String _b64(List<int> bytes) =>
      base64.encode(bytes).replaceAll('=', '');

  static List<int> _deB64(String texto) =>
      base64.decode(base64.normalize(texto));
}

/// Regras mínimas de senha. Retorna a mensagem do problema ou `null`.
String? validarPoliticaSenha(String senha) {
  if (senha.length < 8) return 'A senha deve ter pelo menos 8 caracteres.';
  if (!senha.contains(RegExp(r'[A-Za-zÀ-ÿ]'))) {
    return 'A senha deve ter pelo menos uma letra.';
  }
  if (!senha.contains(RegExp(r'[0-9]'))) {
    return 'A senha deve ter pelo menos um número.';
  }
  return null;
}
