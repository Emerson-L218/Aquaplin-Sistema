import 'dart:convert';

/// Leitura de extratos bancários (OFX e CSV), sem acesso ao banco de
/// dados. Só interpreta o arquivo: quem grava é o ServicoExtratos.

/// Uma movimentação lida do arquivo.
class LinhaExtrato {
  LinhaExtrato({
    required this.data,
    required this.descricao,
    required this.valor,
    this.identificacao,
    this.saldo,
    this.codigoBanco,
  });

  final DateTime data;
  final String descricao;

  /// Centavos com sinal: positivo = entrada, negativo = saída.
  final int valor;

  /// Tipo da operação ou documento (PIX, DEBIT, TED, nº do documento...).
  final String? identificacao;

  /// Saldo após a movimentação, quando o arquivo traz (centavos).
  final int? saldo;

  /// Código da transação dado pelo banco (FITID no OFX).
  final String? codigoBanco;

  bool get entrada => valor > 0;
}

/// O arquivo inteiro lido.
class ExtratoLido {
  ExtratoLido({
    required this.formato,
    required this.linhas,
    this.contaNoArquivo,
    this.inicio,
    this.fim,
    this.saldoInicial,
    this.saldoFinal,
    this.saldoFinalEm,
  });

  /// `OFX` ou `CSV`.
  final String formato;
  final List<LinhaExtrato> linhas;

  /// Número da conta que o arquivo informa (OFX), para conferir.
  final String? contaNoArquivo;
  final DateTime? inicio;
  final DateTime? fim;
  final int? saldoInicial;
  final int? saldoFinal;
  final DateTime? saldoFinalEm;

  int get totalEntradas =>
      linhas.where((l) => l.valor > 0).fold(0, (s, l) => s + l.valor);
  int get totalSaidas =>
      linhas.where((l) => l.valor < 0).fold(0, (s, l) => s - l.valor);
}

/// Erro de leitura com mensagem para o usuário.
class ErroLeituraExtrato implements Exception {
  ErroLeituraExtrato(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

/// Decide pelo conteúdo (e pela extensão) se é OFX ou CSV.
ExtratoLido lerExtrato(String nomeArquivo, List<int> bytes) {
  final texto = _decodificar(bytes);
  final nome = nomeArquivo.toLowerCase();
  final pareceOfx =
      nome.endsWith('.ofx') ||
      nome.endsWith('.qfx') ||
      texto.contains('<OFX>') ||
      texto.contains('OFXHEADER');
  final r = pareceOfx ? lerOfx(texto) : lerCsv(texto);
  if (r.linhas.isEmpty) {
    throw ErroLeituraExtrato(
      'Não encontrei movimentações neste arquivo. Confira se é o extrato '
      'em OFX ou CSV exportado pelo banco.',
    );
  }
  return r;
}

String _decodificar(List<int> bytes) {
  var b = bytes;
  if (b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) {
    b = b.sublist(3);
  }
  try {
    return utf8.decode(b);
  } on FormatException {
    // Muitos bancos exportam em Windows-1252 / ISO-8859-1.
    return latin1.decode(b);
  }
}

// ---------------------------------------------------------------------------
// OFX (1.x em SGML ou 2.x em XML)
// ---------------------------------------------------------------------------

ExtratoLido lerOfx(String texto) {
  String? campo(String bloco, String tag) {
    final m = RegExp(
      '<$tag>([^<\\r\\n]*)',
      caseSensitive: false,
    ).firstMatch(bloco);
    final v = m?.group(1)?.trim();
    return (v == null || v.isEmpty) ? null : _desfazerEntidades(v);
  }

  final linhas = <LinhaExtrato>[];
  for (final m in RegExp(
    r'<STMTTRN>(.*?)(?=</STMTTRN>|<STMTTRN>|</BANKTRANLIST>)',
    caseSensitive: false,
    dotAll: true,
  ).allMatches(texto)) {
    final b = m.group(1)!;
    final data = _dataOfx(campo(b, 'DTPOSTED'));
    final bruto = campo(b, 'TRNAMT');
    final valor = _valor(bruto, decimalPonto: !_soVirgula(bruto));
    if (data == null || valor == null || valor == 0) continue;
    final nome = campo(b, 'NAME');
    final memo = campo(b, 'MEMO');
    final descricao = [
      ?nome,
      if (memo != null && memo != nome) memo,
    ].join(' · ');
    final tipo = campo(b, 'TRNTYPE');
    final doc = campo(b, 'CHECKNUM') ?? campo(b, 'REFNUM');
    linhas.add(
      LinhaExtrato(
        data: data,
        descricao: descricao.isEmpty ? (tipo ?? 'Movimentação') : descricao,
        valor: valor,
        identificacao: [
          if (tipo != null) _tipoOfx(tipo),
          ?doc,
        ].join(' ').trim().ifEmpty(),
        codigoBanco: campo(b, 'FITID'),
      ),
    );
  }
  final saldoBloco = RegExp(
    r'<LEDGERBAL>(.*?)(?:</LEDGERBAL>|<AVAILBAL>|</STMTRS>)',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(texto)?.group(1);
  linhas.sort((a, b) => a.data.compareTo(b.data));
  return ExtratoLido(
    formato: 'OFX',
    linhas: linhas,
    contaNoArquivo: campo(texto, 'ACCTID'),
    inicio: _dataOfx(campo(texto, 'DTSTART')),
    fim: _dataOfx(campo(texto, 'DTEND')),
    saldoFinal: saldoBloco == null
        ? null
        : _valor(
            campo(saldoBloco, 'BALAMT'),
            decimalPonto: !_soVirgula(campo(saldoBloco, 'BALAMT')),
          ),
    saldoFinalEm: saldoBloco == null
        ? null
        : _dataOfx(campo(saldoBloco, 'DTASOF')),
  );
}

bool _soVirgula(String? v) => v != null && v.contains(',') && !v.contains('.');

String _tipoOfx(String t) => switch (t.toUpperCase()) {
  'CREDIT' || 'DEP' || 'DIRECTDEP' => 'Crédito',
  'DEBIT' || 'PAYMENT' || 'POS' => 'Débito',
  'XFER' => 'Transferência',
  'CHECK' => 'Cheque',
  'ATM' => 'Saque',
  'FEE' || 'SRVCHG' => 'Tarifa',
  'INT' || 'DIV' => 'Rendimento',
  _ => t,
};

String _desfazerEntidades(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'");

DateTime? _dataOfx(String? v) {
  if (v == null) return null;
  final m = RegExp(r'^(\d{4})(\d{2})(\d{2})').firstMatch(v);
  if (m == null) return null;
  return DateTime(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
}

// ---------------------------------------------------------------------------
// CSV (planilha exportada pelo banco)
// ---------------------------------------------------------------------------

ExtratoLido lerCsv(String texto) {
  final brutas = texto
      .split(RegExp(r'\r?\n'))
      .where((l) => l.trim().isNotEmpty)
      .toList();
  if (brutas.isEmpty) return ExtratoLido(formato: 'CSV', linhas: const []);
  final sep = _separador(brutas);
  final tabela = [for (final l in brutas) _dividir(l, sep)];

  // Procura a linha de cabeçalho nas primeiras linhas.
  var cab = -1;
  for (var i = 0; i < tabela.length && i < 15; i++) {
    final n = tabela[i].map(_normal).toList();
    if (n.any((c) => c.startsWith('data')) &&
        n.any(
          (c) =>
              c.contains('valor') ||
              c.contains('credito') ||
              c.contains('debito') ||
              c.contains('entrada') ||
              c.contains('saida'),
        )) {
      cab = i;
      break;
    }
  }
  if (cab < 0) {
    throw ErroLeituraExtrato(
      'Não reconheci as colunas desta planilha. Ela precisa ter pelo menos '
      'as colunas Data e Valor (ou Crédito e Débito).',
    );
  }
  final nomes = tabela[cab].map(_normal).toList();
  int col(bool Function(String) teste) => nomes.indexWhere(teste);
  final cData = col((c) => c.startsWith('data'));
  final cDesc = col(
    (c) =>
        c.contains('descri') ||
        c.contains('historico') ||
        c.contains('lancamento') ||
        c.contains('estabelecimento') ||
        c.contains('detalhe'),
  );
  final cIdent = col(
    (c) =>
        c.contains('document') ||
        c.contains('identifica') ||
        c.contains('tipo') ||
        c.contains('categoria'),
  );
  final cValor = col((c) => c.startsWith('valor') || c == 'quantia');
  final cCred = col((c) => c.contains('credito') || c.contains('entrada'));
  final cDeb = col((c) => c.contains('debito') || c.contains('saida'));
  final cSaldo = col((c) => c.startsWith('saldo'));
  final cId = col((c) => c == 'id' || c.contains('identificador'));
  if (cValor < 0 && cCred < 0 && cDeb < 0) {
    throw ErroLeituraExtrato('A planilha não tem coluna de valor.');
  }

  // Valores com vírgula decimal (1.234,56) ou ponto (1234.56)?
  final amostra = <String>[
    for (final r in tabela.skip(cab + 1))
      for (final c in [cValor, cCred, cDeb, cSaldo])
        if (c >= 0 && c < r.length && r[c].trim().isNotEmpty) r[c],
  ];
  final decimalPonto =
      amostra.isNotEmpty &&
      amostra.every((v) => !RegExp(r',\d{1,2}\s*$').hasMatch(v.trim())) &&
      amostra.any((v) => RegExp(r'\.\d{1,2}\s*$').hasMatch(v.trim()));

  String? cel(List<String> r, int c) =>
      (c >= 0 && c < r.length && r[c].trim().isNotEmpty) ? r[c].trim() : null;

  final linhas = <LinhaExtrato>[];
  int? saldoInicial;
  for (final r in tabela.skip(cab + 1)) {
    final data = _dataBr(cel(r, cData));
    final desc = cel(r, cDesc) ?? '';
    final nDesc = _normal(desc);
    final saldo = _valor(cel(r, cSaldo), decimalPonto: decimalPonto);
    if (nDesc.startsWith('saldo')) {
      // "Saldo anterior" / "Saldo do dia": não é movimentação.
      if (nDesc.contains('anterior') && saldo != null) saldoInicial ??= saldo;
      continue;
    }
    if (data == null) continue;
    int? valor;
    if (cValor >= 0 && cel(r, cValor) != null) {
      valor = _valor(cel(r, cValor), decimalPonto: decimalPonto);
      final tipo = _normal(cel(r, cIdent) ?? '');
      // Alguns bancos trazem valor sem sinal e uma coluna "D"/"C".
      if (valor != null && valor > 0 && (tipo == 'd' || tipo == 'debito')) {
        valor = -valor;
      }
    } else {
      final c = _valor(cel(r, cCred), decimalPonto: decimalPonto);
      final d = _valor(cel(r, cDeb), decimalPonto: decimalPonto);
      if (c != null && c != 0) {
        valor = c.abs();
      } else if (d != null && d != 0) {
        valor = -d.abs();
      }
    }
    if (valor == null || valor == 0) continue;
    linhas.add(
      LinhaExtrato(
        data: data,
        descricao: desc.isEmpty ? 'Movimentação' : desc,
        valor: valor,
        identificacao: cel(r, cIdent),
        saldo: saldo,
        codigoBanco: cel(r, cId),
      ),
    );
  }
  final ordenadas = [...linhas]..sort((a, b) => a.data.compareTo(b.data));
  final comSaldo = linhas.where((l) => l.saldo != null).toList();
  // O saldo final é o da última linha na ordem do arquivo (alguns bancos
  // listam do mais novo para o mais antigo).
  LinhaExtrato? ultima;
  if (comSaldo.isNotEmpty) {
    final crescente = !comSaldo.first.data.isAfter(comSaldo.last.data);
    ultima = crescente ? comSaldo.last : comSaldo.first;
  }
  return ExtratoLido(
    formato: 'CSV',
    linhas: ordenadas,
    inicio: ordenadas.isEmpty ? null : ordenadas.first.data,
    fim: ordenadas.isEmpty ? null : ordenadas.last.data,
    saldoInicial: saldoInicial,
    saldoFinal: ultima?.saldo,
    saldoFinalEm: ultima?.data,
  );
}

String _separador(List<String> linhas) {
  final amostra = linhas.take(10).join('\n');
  int conta(String c) => c.allMatches(amostra).length;
  final sc = conta(';');
  final tab = conta('\t');
  final vir = conta(',');
  if (sc >= tab && sc > 0 && sc * 2 >= vir) return ';';
  if (tab > 0 && tab >= vir) return '\t';
  return ',';
}

List<String> _dividir(String linha, String sep) {
  final r = <String>[];
  final atual = StringBuffer();
  var aspas = false;
  for (var i = 0; i < linha.length; i++) {
    final ch = linha[i];
    if (ch == '"') {
      if (aspas && i + 1 < linha.length && linha[i + 1] == '"') {
        atual.write('"');
        i++;
      } else {
        aspas = !aspas;
      }
    } else if (ch == sep && !aspas) {
      r.add(atual.toString());
      atual.clear();
    } else {
      atual.write(ch);
    }
  }
  r.add(atual.toString());
  return r;
}

String _normal(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
  const para = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
  final b = StringBuffer();
  for (final ch in s.trim().split('')) {
    final i = de.indexOf(ch);
    b.write(i >= 0 ? para[i] : ch);
  }
  return b.toString().toLowerCase();
}

DateTime? _dataBr(String? v) {
  if (v == null) return null;
  final t = v.trim();
  var m = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})').firstMatch(t);
  if (m != null) {
    var ano = int.parse(m.group(3)!);
    if (ano < 100) ano += 2000;
    return _dataValida(ano, int.parse(m.group(2)!), int.parse(m.group(1)!));
  }
  m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(t);
  if (m != null) {
    return _dataValida(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  return null;
}

DateTime? _dataValida(int a, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final r = DateTime(a, m, d);
  return r.month == m ? r : null;
}

/// Converte "1.234,56", "-250,00", "R$ 10,00 D", "(80,00)" ou "1234.56"
/// em centavos com sinal.
int? _valor(String? v, {required bool decimalPonto}) {
  if (v == null) return null;
  var t = v.trim().toUpperCase().replaceAll('R\$', '').replaceAll(' ', '');
  if (t.isEmpty) return null;
  var negativo = false;
  if (t.startsWith('(') && t.endsWith(')')) {
    negativo = true;
    t = t.substring(1, t.length - 1);
  }
  if (t.endsWith('D')) {
    negativo = true;
    t = t.substring(0, t.length - 1);
  } else if (t.endsWith('C')) {
    t = t.substring(0, t.length - 1);
  }
  if (t.endsWith('-')) {
    negativo = true;
    t = t.substring(0, t.length - 1);
  }
  if (t.startsWith('-')) {
    negativo = !negativo;
    t = t.substring(1);
  } else if (t.startsWith('+')) {
    t = t.substring(1);
  }
  if (decimalPonto) {
    t = t.replaceAll(',', '');
  } else {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  }
  final n = double.tryParse(t);
  if (n == null) return null;
  final c = (n * 100).round();
  return negativo ? -c : c;
}

extension on String {
  String? ifEmpty() => isEmpty ? null : this;
}
