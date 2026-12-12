/// Lê o valor total de um cupom fiscal a partir do texto reconhecido na
/// foto (OCR). Só sugere: o técnico sempre confere antes de salvar.
///
/// Regras, nesta ordem:
/// 1. linha com "VALOR A PAGAR", "TOTAL" ou "VALOR TOTAL" (ignorando
///    "SUBTOTAL", "TOTAL DE ITENS", tributos e troco) — o valor da mesma
///    linha ou, se não houver, da linha seguinte;
/// 2. senão, o maior valor em dinheiro do texto (com centavos).
///
/// Devolve centavos ou `null` se não achar nada.
int? extrairValorDoCupom(String texto) {
  final linhas = texto
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  String normal(String s) => _semAcento(s.toUpperCase());

  bool ehTotal(String l) {
    final n = normal(l);
    if (RegExp(
      r'SUB\s*-?\s*TOTAL|TOTAL\s+(DE\s+)?ITENS|QTD|QUANT|TRIBUT|IMPOSTO|'
      r'TROCO|DESCONTO|ACRESCIMO|LEI\s*12',
    ).hasMatch(n)) {
      return false;
    }
    return RegExp(r'VALOR\s+A\s+PAGAR|TOTAL|VL\.?\s*TOTAL|A\s+PAGAR')
        .hasMatch(n);
  }

  // Prioridade: "VALOR A PAGAR" antes de "TOTAL".
  for (final prioridade in [true, false]) {
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i];
      if (!ehTotal(l)) continue;
      final aPagar = RegExp(r'A\s+PAGAR').hasMatch(normal(l));
      if (aPagar != prioridade) continue;
      final v = _valores(l);
      if (v.isNotEmpty) return v.last;
      if (i + 1 < linhas.length) {
        final prox = _valores(linhas[i + 1]);
        if (prox.isNotEmpty) return prox.first;
      }
    }
  }
  int? maior;
  for (final l in linhas) {
    for (final v in _valores(l)) {
      if (maior == null || v > maior) maior = v;
    }
  }
  return maior;
}

/// Valores em dinheiro (com 2 casas) de uma linha, em centavos.
List<int> _valores(String linha) {
  final r = RegExp(
    r'(?<![\d.,])(\d{1,3}(?:[.\s]\d{3})*|\d+)[,.](\d{2})(?![\d])',
  );
  return [
    for (final m in r.allMatches(linha))
      int.parse(m.group(1)!.replaceAll(RegExp(r'[.\s]'), '')) * 100 +
          int.parse(m.group(2)!),
  ];
}

String _semAcento(String s) {
  const de = 'ÁÀÂÃÉÊÍÓÔÕÚÇ';
  const para = 'AAAAEEIOOOUC';
  final b = StringBuffer();
  for (final c in s.split('')) {
    final i = de.indexOf(c);
    b.write(i < 0 ? c : para[i]);
  }
  return b.toString();
}
