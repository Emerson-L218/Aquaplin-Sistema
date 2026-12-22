import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../financeiro/calculos_financeiros.dart';
import '../financeiro/servico_financeiro.dart';
import 'servico_orcamentos.dart';

part 'pdf_fatura.dart';

// Cores do modelo de orçamento da AquaPlin (Orcam_0017).
const _azul = PdfColor.fromInt(0xFF0A6FB4);
const _azulFundo = PdfColor.fromInt(0xFFEAF4FB);
const _texto = PdfColor.fromInt(0xFF0B2A3F);
const _cinza = PdfColor.fromInt(0xFF5B6B78);
const _linhaClara = PdfColor.fromInt(0xFFD5E3EE);
const _linhaSecao = PdfColor.fromInt(0xFF7D8F9E);

/// Fontes do PDF (TTF). Sem elas, usa a Helvetica (sem acentos garantidos).
class FontesPdf {
  const FontesPdf({required this.normal, this.media, this.negrito});
  final ByteData normal;
  final ByteData? media;
  final ByteData? negrito;
}

String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

String _qtd(double v) {
  final t = v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return t.replaceAll('.', ',');
}

String _milhar(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

String? _endereco(EnderecoRow? e) {
  if (e == null) return null;
  final rua = [
    if (textoOuNulo(e.logradouro) != null) e.logradouro!.trim(),
    if (textoOuNulo(e.numero) != null) e.numero!.trim(),
  ].join(', ');
  final cidade = [
    if (textoOuNulo(e.cidade) != null) e.cidade!.trim(),
    if (textoOuNulo(e.uf) != null) e.uf!.trim(),
  ].join('/');
  final partes = [
    if (rua.isNotEmpty) rua,
    if (textoOuNulo(e.bairro) != null) e.bairro!.trim(),
    if (cidade.isNotEmpty) cidade,
  ];
  return partes.isEmpty ? null : partes.join(' - ');
}

// Ícones simples (círculo colorido com desenho branco).
const _caminhoTelefone =
    'M6.62 10.79c1.44 2.83 3.76 5.14 6.59 6.59l2.2-2.2c.27-.27.67-.36 '
    '1.02-.24 1.12.37 2.33.57 3.57.57.55 0 1 .45 1 1V20c0 .55-.45 1-1 1'
    '-9.39 0-17-7.61-17-17 0-.55.45-1 1-1h3.5c.55 0 1 .45 1 1 0 1.25.2 '
    '2.45.57 3.57.11.35.03.74-.25 1.02l-2.2 2.2z';
const _caminhoEmail =
    'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6'
    'c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z';

String _svgCirculo(String cor, String desenho) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
    '<circle cx="12" cy="12" r="12" fill="$cor"/>'
    '<g transform="translate(5.6 5.6) scale(0.533)">$desenho</g></svg>';

final _svgTelefone = _svgCirculo(
  '#0A6FB4',
  '<path fill="#FFFFFF" d="$_caminhoTelefone"/>',
);
final _svgWhatsApp = _svgCirculo(
  '#28D368',
  '<path fill="#FFFFFF" d="$_caminhoTelefone"/>',
);
final _svgEmail = _svgCirculo(
  '#00A3A3',
  '<path fill="#FFFFFF" d="$_caminhoEmail"/>',
);
const _svgInstagram =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
    '<circle cx="12" cy="12" r="12" fill="#C13584"/>'
    '<rect x="6.3" y="6.3" width="11.4" height="11.4" rx="3.3" fill="none" '
    'stroke="#FFFFFF" stroke-width="1.6"/>'
    '<circle cx="12" cy="12" r="2.7" fill="none" stroke="#FFFFFF" '
    'stroke-width="1.6"/>'
    '<circle cx="15.3" cy="8.7" r="0.9" fill="#FFFFFF"/></svg>';

/// Peças comuns dos PDFs da AquaPlin (orçamento e fatura).
class _ModeloPdf {
  factory _ModeloPdf(FontesPdf? fontes) {
    final normal = fontes == null ? null : pw.Font.ttf(fontes.normal);
    final media = fontes?.media == null ? normal : pw.Font.ttf(fontes!.media!);
    final negrito = fontes?.negrito == null
        ? media
        : pw.Font.ttf(fontes!.negrito!);
    return _ModeloPdf._(normal, media, negrito);
  }
  _ModeloPdf._(this.normal, this.media, this.negrito);

  final pw.Font? normal;
  final pw.Font? media;
  final pw.Font? negrito;

  pw.ThemeData? get tema => normal == null
      ? null
      : pw.ThemeData.withFont(base: normal, bold: negrito);

  pw.TextStyle estilo(
    double tamanho, {
    PdfColor cor = _texto,
    bool forte = false,
    bool medio = false,
  }) => pw.TextStyle(
    fontSize: tamanho,
    color: cor,
    font: forte ? negrito : (medio ? media : normal),
    fontWeight: forte ? pw.FontWeight.bold : pw.FontWeight.normal,
    lineSpacing: 2.2,
  );

  pw.TextStyle get pequeno => estilo(7.3, cor: _cinza);

  pw.Widget contato(String svg, String texto) => pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.SvgImage(svg: svg, width: 7.2, height: 7.2),
      pw.SizedBox(width: 4),
      pw.Text(texto, style: estilo(7.3)),
    ],
  );

  pw.Widget secao(String titulo) => pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(top: 4, bottom: 5),
    padding: const pw.EdgeInsets.only(bottom: 3),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _linhaSecao, width: 0.5)),
    ),
    child: pw.Text(titulo, style: estilo(9.6, cor: _azul, forte: true)),
  );

  pw.Widget campo(String rotulo, String valor) => pw.Padding(
    padding: const pw.EdgeInsets.only(left: 4, bottom: 4.5),
    child: pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$rotulo: ',
            style: estilo(8.8, cor: _cinza, medio: true),
          ),
          pw.TextSpan(text: valor, style: estilo(8.8)),
        ],
      ),
    ),
  );

  pw.Widget duasColunas(
    List<(String, String)> esquerda,
    List<(String, String)> direita,
  ) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [for (final (r, v) in esquerda) campo(r, v)],
        ),
      ),
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [for (final (r, v) in direita) campo(r, v)],
        ),
      ),
    ],
  );

  pw.Widget paragrafo(String texto) => pw.Padding(
    padding: const pw.EdgeInsets.only(left: 4, bottom: 2),
    child: pw.Text(texto, style: estilo(8.8)),
  );

  pw.Widget celula(
    String t, {
    pw.TextAlign alinhar = pw.TextAlign.left,
    pw.TextStyle? s,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4.5),
    child: pw.Text(t, style: s ?? estilo(8.8), textAlign: alinhar),
  );

  /// Logo, dados da empresa e quadro azul com o [titulo] e as [linhas].
  pw.Widget cabecalho(
    DadosEmpresa empresa,
    Uint8List? logo,
    String titulo,
    List<String> linhas,
  ) {
    final telefoneEmpresa = textoOuNulo(empresa.telefone);
    final whatsEmpresa = textoOuNulo(empresa.whatsapp);
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _azul, width: 1.6)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logo != null)
            pw.Container(
              width: 103,
              height: 73,
              alignment: pw.Alignment.centerLeft,
              child: pw.Image(pw.MemoryImage(logo), fit: pw.BoxFit.contain),
            ),
          if (logo != null) pw.SizedBox(width: 11),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  empresa.nome,
                  style: estilo(14, cor: _azul, forte: true),
                ),
                pw.SizedBox(height: 2),
                if (textoOuNulo(empresa.documento) != null)
                  pw.Text(
                    'CNPJ: ${formatarDocumento(empresa.documento)}',
                    style: pequeno,
                  ),
                pw.SizedBox(height: 3),
                if (telefoneEmpresa != null || whatsEmpresa != null)
                  pw.Row(
                    children: [
                      if (telefoneEmpresa != null)
                        contato(
                          _svgTelefone,
                          formatarTelefone(telefoneEmpresa),
                        ),
                      if (telefoneEmpresa != null && whatsEmpresa != null)
                        pw.SizedBox(width: 13),
                      if (whatsEmpresa != null)
                        contato(_svgWhatsApp, formatarTelefone(whatsEmpresa)),
                    ],
                  ),
                if (textoOuNulo(empresa.email) != null) ...[
                  pw.SizedBox(height: 3),
                  contato(_svgEmail, empresa.email!.trim()),
                ],
                if (textoOuNulo(empresa.instagram) != null) ...[
                  pw.SizedBox(height: 3),
                  contato(_svgInstagram, empresa.instagram!.trim()),
                ],
                if (textoOuNulo(empresa.endereco) != null) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(empresa.endereco!.trim(), style: pequeno),
                ],
              ],
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Container(
            width: 160,
            decoration: pw.BoxDecoration(
              color: _azulFundo,
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  height: 22,
                  alignment: pw.Alignment.center,
                  decoration: const pw.BoxDecoration(
                    color: _azul,
                    borderRadius: pw.BorderRadius.only(
                      topLeft: pw.Radius.circular(5),
                      topRight: pw.Radius.circular(5),
                    ),
                  ),
                  child: pw.Text(
                    titulo,
                    style: estilo(9.6, cor: PdfColors.white, forte: true),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.fromLTRB(10, 7, 10, 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      for (final (n, l) in linhas.indexed) ...[
                        if (n > 0) pw.SizedBox(height: 4),
                        pw.Text(l, style: estilo(9, forte: true)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Quadro azul com o total.
  pw.Widget quadroTotal(int total, {String rotulo = 'TOTAL'}) => pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Container(
      width: 240,
      height: 28,
      padding: const pw.EdgeInsets.symmetric(horizontal: 10),
      decoration: pw.BoxDecoration(
        color: _azul,
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            rotulo,
            style: estilo(11.5, cor: PdfColors.white, forte: true),
          ),
          pw.Text(
            formatarDinheiro(total),
            style: estilo(13.5, cor: PdfColors.white, forte: true),
          ),
        ],
      ),
    ),
  );

  pw.Widget rodape(pw.Context ctx) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 8),
    padding: const pw.EdgeInsets.only(top: 4),
    decoration: const pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _linhaClara, width: 0.6)),
    ),
    child: pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
        style: pequeno,
      ),
    ),
  );
}

/// PDF do orçamento para enviar ao cliente, no modelo que a AquaPlin já
/// usa (sem custos nem margem). [logo] e [assinatura] são imagens PNG
/// (opcionais).
Future<Uint8List> gerarPdfOrcamento(
  OrcamentoDetalhe d,
  DadosEmpresa empresa, {
  Uint8List? logo,
  Uint8List? assinatura,
  FontesPdf? fontes,
}) async {
  final m = _ModeloPdf(fontes);
  final estilo = m.estilo;
  final secao = m.secao;
  final duasColunas = m.duasColunas;
  final paragrafo = m.paragrafo;
  final celula = m.celula;
  final pequeno = m.pequeno;
  final doc = pw.Document(
    title: 'Orçamento ${d.numeroCurto} - ${d.cliente.nome}',
    author: empresa.nome,
    theme: m.tema,
  );
  final o = d.orcamento;
  final c = d.cliente;
  final p = d.piscina;

  // Itens agrupados como no modelo: mão de obra, materiais, equipamentos.
  final grupos = <(String, String, List<OrcamentoItemRow>)>[
    (
      'MÃO DE OBRA',
      'mão de obra',
      [
        for (final i in d.itens)
          if (i.tipo == TipoItemOrcamento.servico.codigo) i,
      ],
    ),
    (
      'MATERIAIS',
      'materiais',
      [
        for (final i in d.itens)
          if (i.tipo == TipoItemOrcamento.produto.codigo ||
              i.tipo == TipoItemOrcamento.material.codigo)
            i,
      ],
    ),
    (
      'EQUIPAMENTOS',
      'equipamentos',
      [
        for (final i in d.itens)
          if (i.tipo == TipoItemOrcamento.equipamento.codigo) i,
      ],
    ),
  ];

  List<pw.Widget> tabela(
    String titulo,
    String nomeSubtotal,
    List<OrcamentoItemRow> itens,
  ) {
    final cab = estilo(7.8, cor: _azul, forte: true);
    final subtotal = itens.fold<int>(
      0,
      (s, i) => s + (i.quantidade * i.valorUnitario).round(),
    );
    return [
      pw.Padding(
        padding: const pw.EdgeInsets.only(left: 2, top: 14, bottom: 4),
        child: pw.Text(titulo, style: estilo(8.4, cor: _azul, forte: true)),
      ),
      pw.Table(
        columnWidths: const {
          0: pw.FixedColumnWidth(26),
          1: pw.FlexColumnWidth(),
          2: pw.FixedColumnWidth(34),
          3: pw.FixedColumnWidth(30),
          4: pw.FixedColumnWidth(78),
          5: pw.FixedColumnWidth(78),
        },
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: _azulFundo),
            children: [
              celula('Item', s: cab),
              celula('Descrição', s: cab),
              celula('Qtd.', s: cab, alinhar: pw.TextAlign.right),
              celula('Un.', s: cab),
              celula('Valor', s: cab, alinhar: pw.TextAlign.right),
              celula('Total', s: cab, alinhar: pw.TextAlign.right),
            ],
          ),
          for (final (n, i) in itens.indexed)
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: _linhaClara, width: 0.6),
                ),
              ),
              children: [
                celula('${n + 1}'),
                celula(i.descricao),
                celula(_qtd(i.quantidade), alinhar: pw.TextAlign.right),
                celula(i.unidade ?? 'un'),
                celula(
                  formatarDinheiro(i.valorUnitario),
                  alinhar: pw.TextAlign.right,
                ),
                celula(
                  formatarDinheiro((i.quantidade * i.valorUnitario).round()),
                  alinhar: pw.TextAlign.right,
                  s: estilo(8.8, forte: true),
                ),
              ],
            ),
        ],
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 5, right: 4),
        child: pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Subtotal $nomeSubtotal: ${formatarDinheiro(subtotal)}',
            style: estilo(8.4, forte: true),
          ),
        ),
      ),
    ];
  }

  final whatsCliente = textoOuNulo(c.whatsapp) ?? textoOuNulo(c.telefone1);
  final enderecoCliente = _endereco(d.endereco);
  final validade = o.validoAte;
  final diasValidade = d.diasValidade;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 18),
      footer: m.rodape,
      build: (ctx) => [
        m.cabecalho(empresa, logo, 'ORÇAMENTO Nº ${d.numeroCurto}', [
          'Data: ${_data(o.data)}',
          if (validade != null) 'Validade: ${_data(validade)}',
        ]),
        pw.SizedBox(height: 2),
        secao('CLIENTE'),
        duasColunas(
          [
            ('Nome', c.nome),
            if (whatsCliente != null)
              ('WhatsApp', formatarTelefone(whatsCliente)),
            ?(enderecoCliente == null ? null : ('Endereço', enderecoCliente)),
          ],
          [if (textoOuNulo(p?.tipo) != null) ('Tipo', p!.tipo!.trim())],
        ),
        if (p != null) ...[
          secao('LOCAL DO SERVIÇO'),
          duasColunas(
            [
              ('Piscina', p.identificacao),
              if (p.volumeM3 > 0)
                (
                  'Volume',
                  '${_milhar((p.volumeM3 * 1000).round())} litros (aprox.)',
                ),
            ],
            [if (textoOuNulo(p.material) != null) ('Tipo', p.material!.trim())],
          ),
        ],
        secao('SERVIÇOS'),
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 4, top: 4),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 4.5, right: 7),
                child: pw.Container(
                  width: 3,
                  height: 3,
                  decoration: const pw.BoxDecoration(
                    color: _texto,
                    shape: pw.BoxShape.circle,
                  ),
                ),
              ),
              pw.Expanded(
                child: pw.Text(o.titulo, style: estilo(11, medio: true)),
              ),
            ],
          ),
        ),
        for (final (titulo, nome, itens) in grupos)
          if (itens.isNotEmpty) ...tabela(titulo, nome, itens),
        pw.SizedBox(height: 10),
        if (o.desconto > 0)
          pw.Padding(
            padding: const pw.EdgeInsets.only(right: 4, bottom: 6),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Desconto: - ${formatarDinheiro(o.desconto)}',
                style: estilo(8.4, forte: true),
              ),
            ),
          ),
        m.quadroTotal(d.total),
        pw.SizedBox(height: 6),
        if (textoOuNulo(o.condicoesPagamento) != null) ...[
          secao('CONDIÇÕES DE PAGAMENTO'),
          paragrafo(o.condicoesPagamento!.trim()),
        ],
        if (textoOuNulo(o.prazoExecucao) != null) ...[
          secao('PRAZO / EXECUÇÃO'),
          paragrafo(o.prazoExecucao!.trim()),
        ],
        if (validade != null) ...[
          secao('VALIDADE DO ORÇAMENTO'),
          paragrafo(
            'Este orçamento é válido por $diasValidade '
            '${diasValidade == 1 ? 'dia' : 'dias'}, até ${_data(validade)}.',
          ),
        ],
        if (textoOuNulo(o.observacoes) != null) ...[
          secao('OBSERVAÇÕES'),
          paragrafo(o.observacoes!.trim()),
        ],
        pw.SizedBox(height: 14),
        // Assinaturas.
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Column(
                children: [
                  if (assinatura != null)
                    pw.Container(
                      height: 48,
                      child: pw.Image(
                        pw.MemoryImage(assinatura),
                        fit: pw.BoxFit.contain,
                      ),
                    )
                  else
                    pw.SizedBox(height: 40),
                  pw.Container(height: 0.6, color: _linhaSecao),
                  pw.SizedBox(height: 4),
                  if (textoOuNulo(empresa.responsavel) != null)
                    pw.Text(
                      empresa.responsavel!.trim(),
                      style: estilo(7.8, forte: true),
                    ),
                  pw.SizedBox(height: 1.5),
                  pw.Text(empresa.nome, style: pequeno),
                  if (textoOuNulo(empresa.documento) != null) ...[
                    pw.SizedBox(height: 1.5),
                    pw.Text(
                      'CNPJ: ${formatarDocumento(empresa.documento)}',
                      style: pequeno,
                    ),
                  ],
                ],
              ),
            ),
            pw.SizedBox(width: 40),
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.Container(height: 0.6, color: _linhaSecao),
                  pw.SizedBox(height: 4),
                  pw.Text('De acordo — ${c.nome}', style: pequeno),
                  pw.SizedBox(height: 22),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}
