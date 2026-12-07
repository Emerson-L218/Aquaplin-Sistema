/// Validações e formatações de dados de clientes (CPF/CNPJ, CEP, e-mail,
/// telefones) e normalização de texto para pesquisa.
library;

const _acentos = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n',
};

/// Minúsculo, sem acentos e com espaços simples — base da pesquisa.
String normalizarTexto(String texto) {
  final b = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    b.write(_acentos[c] ?? c);
  }
  return b.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

String somenteDigitos(String? texto) =>
    (texto ?? '').replaceAll(RegExp(r'\D'), '');

/// Texto aparado, ou `null` se vazio.
String? textoOuNulo(String? texto) {
  final t = texto?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

bool _todosIguais(String d) => d.split('').toSet().length == 1;

bool cpfValido(String cpf) {
  final d = somenteDigitos(cpf);
  if (d.length != 11 || _todosIguais(d)) return false;
  int dv(int n) {
    var soma = 0;
    for (var i = 0; i < n; i++) {
      soma += int.parse(d[i]) * (n + 1 - i);
    }
    final r = (soma * 10) % 11;
    return r == 10 ? 0 : r;
  }

  return dv(9) == int.parse(d[9]) && dv(10) == int.parse(d[10]);
}

bool cnpjValido(String cnpj) {
  final d = somenteDigitos(cnpj);
  if (d.length != 14 || _todosIguais(d)) return false;
  int dv(int n) {
    const pesos = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    final p = pesos.sublist(13 - n);
    var soma = 0;
    for (var i = 0; i < n; i++) {
      soma += int.parse(d[i]) * p[i];
    }
    final r = soma % 11;
    return r < 2 ? 0 : 11 - r;
  }

  return dv(12) == int.parse(d[12]) && dv(13) == int.parse(d[13]);
}

/// Mensagem de erro, ou `null` se o CPF/CNPJ for válido (ou vazio).
String? validarDocumento(String? documento) {
  final d = somenteDigitos(documento);
  if (d.isEmpty) return null;
  if (d.length == 11) return cpfValido(d) ? null : 'CPF inválido.';
  if (d.length == 14) return cnpjValido(d) ? null : 'CNPJ inválido.';
  return 'Informe um CPF (11 dígitos) ou CNPJ (14 dígitos).';
}

String formatarDocumento(String? documento) {
  final d = somenteDigitos(documento);
  if (d.length == 11) {
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.'
        '${d.substring(6, 9)}-${d.substring(9)}';
  }
  if (d.length == 14) {
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
        '${d.substring(8, 12)}-${d.substring(12)}';
  }
  return documento ?? '';
}

String? validarEmail(String? email) {
  final e = email?.trim() ?? '';
  if (e.isEmpty) return null;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)
      ? null
      : 'E-mail inválido.';
}

String? validarCep(String? cep) {
  final d = somenteDigitos(cep);
  if (d.isEmpty) return null;
  return d.length == 8 ? null : 'O CEP tem 8 dígitos.';
}

String formatarCep(String? cep) {
  final d = somenteDigitos(cep);
  return d.length == 8 ? '${d.substring(0, 5)}-${d.substring(5)}' : cep ?? '';
}

String? validarTelefone(String? telefone) {
  final d = somenteDigitos(telefone);
  if (d.isEmpty) return null;
  return (d.length == 10 || d.length == 11)
      ? null
      : 'Informe o telefone com DDD (10 ou 11 dígitos).';
}

String formatarTelefone(String? telefone) {
  final d = somenteDigitos(telefone);
  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return telefone ?? '';
}

/// Siglas dos estados brasileiros.
const ufsBrasil = [
  'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO', 'MA', 'MT', 'MS', //
  'MG', 'PA', 'PB', 'PR', 'PE', 'PI', 'RJ', 'RN', 'RS', 'RO', 'RR', 'SC', //
  'SP', 'SE', 'TO',
];

String? validarUf(String? uf) {
  final u = uf?.trim().toUpperCase() ?? '';
  if (u.isEmpty) return null;
  return ufsBrasil.contains(u) ? null : 'Estado (UF) inválido.';
}

/// Semelhança entre dois nomes, de 0 (nada) a 1 (iguais), ignorando
/// acentos e maiúsculas (distância de Levenshtein normalizada).
double semelhancaNomes(String a, String b) {
  final x = normalizarTexto(a);
  final y = normalizarTexto(b);
  if (x.isEmpty || y.isEmpty) return 0;
  if (x == y) return 1;
  var anterior = List<int>.generate(y.length + 1, (i) => i);
  for (var i = 1; i <= x.length; i++) {
    final atual = List<int>.filled(y.length + 1, 0)..[0] = i;
    for (var j = 1; j <= y.length; j++) {
      final custo = x[i - 1] == y[j - 1] ? 0 : 1;
      atual[j] = [
        anterior[j] + 1,
        atual[j - 1] + 1,
        anterior[j - 1] + custo,
      ].reduce((m, v) => v < m ? v : m);
    }
    anterior = atual;
  }
  final maior = x.length > y.length ? x.length : y.length;
  return 1 - anterior[y.length] / maior;
}
