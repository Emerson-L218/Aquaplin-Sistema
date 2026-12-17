import 'dart:convert';

/// Leitura do XML da NF-e (nota fiscal eletrônica de compra), sem acesso
/// ao banco. Serve para preencher a compra: quem confere é o usuário.

class ItemNfe {
  ItemNfe({
    required this.descricao,
    required this.quantidade,
    required this.unidade,
    required this.valorUnitario,
    required this.valorTotal,
    this.codigo,
    this.ean,
  });

  final String descricao;
  final double quantidade;

  /// Unidade como está na nota (UN, KG, CX, BD...).
  final String unidade;

  /// Centavos (pode ter frações de centavo na nota: arredondado).
  final int valorUnitario;
  final int valorTotal;
  final String? codigo;
  final String? ean;
}

class DuplicataNfe {
  DuplicataNfe({required this.vencimento, required this.valor, this.numero});
  final DateTime vencimento;
  final int valor;
  final String? numero;
}

class NotaFiscalLida {
  NotaFiscalLida({
    required this.chave,
    required this.numero,
    required this.emissao,
    required this.emitenteNome,
    required this.emitenteDocumento,
    required this.itens,
    required this.valorTotal,
    required this.duplicatas,
  });

  /// 44 dígitos.
  final String? chave;
  final String? numero;
  final DateTime? emissao;
  final String emitenteNome;

  /// CNPJ ou CPF do fornecedor (só números).
  final String? emitenteDocumento;
  final List<ItemNfe> itens;

  /// Valor total da nota (centavos).
  final int valorTotal;

  /// Parcelas (boletos) da nota, quando houver.
  final List<DuplicataNfe> duplicatas;
}

class ErroLeituraNfe implements Exception {
  ErroLeituraNfe(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

NotaFiscalLida lerNfe(List<int> bytes) {
  String texto;
  try {
    texto = utf8.decode(bytes);
  } on FormatException {
    texto = latin1.decode(bytes);
  }
  if (!texto.contains('<infNFe') && !texto.contains(':infNFe')) {
    throw ErroLeituraNfe(
      'Este arquivo não é o XML de uma NF-e. Peça ao fornecedor o arquivo '
      '.xml da nota.',
    );
  }
  // Ignora prefixos de namespace (ex.: <nfe:prod>).
  texto = texto.replaceAllMapped(
    RegExp(r'<(/?)[A-Za-z0-9_]+:'),
    (m) => '<${m.group(1)}',
  );

  String? bloco(String fonte, String tag) => RegExp(
    '<$tag(?:\\s[^>]*)?>(.*?)</$tag>',
    dotAll: true,
  ).firstMatch(fonte)?.group(1);
  Iterable<String> blocos(String fonte, String tag) => RegExp(
    '<$tag(?:\\s[^>]*)?>(.*?)</$tag>',
    dotAll: true,
  ).allMatches(fonte).map((m) => m.group(1)!);
  String? campo(String? fonte, String tag) {
    if (fonte == null) return null;
    final v = bloco(fonte, tag)?.trim();
    return (v == null || v.isEmpty) ? null : _entidades(v);
  }

  final inf = bloco(texto, 'infNFe') ?? texto;
  final chave =
      RegExp(r'Id="NFe(\d{44})"').firstMatch(texto)?.group(1) ??
      campo(texto, 'chNFe');
  final ide = bloco(inf, 'ide');
  final emit = bloco(inf, 'emit');
  final itens = <ItemNfe>[];
  for (final det in blocos(inf, 'det')) {
    final prod = bloco(det, 'prod');
    if (prod == null) continue;
    final q = double.tryParse(campo(prod, 'qCom') ?? '') ?? 0;
    final vu = double.tryParse(campo(prod, 'vUnCom') ?? '') ?? 0;
    final vt = double.tryParse(campo(prod, 'vProd') ?? '') ?? q * vu;
    final ean = campo(prod, 'cEAN');
    itens.add(
      ItemNfe(
        descricao: campo(prod, 'xProd') ?? 'Item',
        quantidade: q,
        unidade: (campo(prod, 'uCom') ?? '').toUpperCase(),
        valorUnitario: (vu * 100).round(),
        valorTotal: (vt * 100).round(),
        codigo: campo(prod, 'cProd'),
        ean: (ean == null || ean == 'SEM GTIN') ? null : ean,
      ),
    );
  }
  final total = bloco(inf, 'ICMSTot');
  final vnf = double.tryParse(campo(total, 'vNF') ?? '');
  final duplicatas = <DuplicataNfe>[];
  for (final d in blocos(inf, 'dup')) {
    final venc = DateTime.tryParse(campo(d, 'dVenc') ?? '');
    final v = double.tryParse(campo(d, 'vDup') ?? '');
    if (venc == null || v == null) continue;
    duplicatas.add(
      DuplicataNfe(
        vencimento: DateTime(venc.year, venc.month, venc.day),
        valor: (v * 100).round(),
        numero: campo(d, 'nDup'),
      ),
    );
  }
  final emissao = DateTime.tryParse(
    campo(ide, 'dhEmi') ?? campo(ide, 'dEmi') ?? '',
  );
  if (itens.isEmpty) throw ErroLeituraNfe('A nota não tem itens.');
  return NotaFiscalLida(
    chave: chave,
    numero: campo(ide, 'nNF'),
    emissao: emissao == null
        ? null
        : DateTime(emissao.year, emissao.month, emissao.day),
    emitenteNome: campo(emit, 'xFant') ?? campo(emit, 'xNome') ?? 'Fornecedor',
    emitenteDocumento: campo(emit, 'CNPJ') ?? campo(emit, 'CPF'),
    itens: itens,
    valorTotal: vnf == null
        ? itens.fold(0, (s, i) => s + i.valorTotal)
        : (vnf * 100).round(),
    duplicatas: duplicatas,
  );
}

String _entidades(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&#39;', "'");
