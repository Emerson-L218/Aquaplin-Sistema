import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../financeiro/calculos_financeiros.dart';
import 'servico_orcamentos.dart';

const _marinho = PdfColor.fromInt(0xFF183769);
const _azulClaro = PdfColor.fromInt(0xFFA9C1E8);
const _cinza = PdfColor.fromInt(0xFF5F6B7A);

String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

String _qtd(double v) {
  final t = v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return t.replaceAll('.', ',');
}

String _telefone(String? t) {
  if (t == null) return '';
  final d = t.replaceAll(RegExp(r'\D'), '');
  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return t;
}

/// PDF do orçamento para enviar ao cliente (sem custos nem margem).
/// [logo] é a imagem PNG da marca (opcional). [fonte] e [fonteNegrito]
/// (TTF) garantem os acentos e símbolos; sem elas, usa a Helvetica.
Future<Uint8List> gerarPdfOrcamento(
  OrcamentoDetalhe d,
  DadosEmpresa empresa, {
  Uint8List? logo,
  ByteData? fonte,
  ByteData? fonteNegrito,
}) async {
  final doc = pw.Document(
    title: '${d.numero} - ${d.orcamento.titulo}',
    author: empresa.nome,
    theme: fonte == null
        ? null
        : pw.ThemeData.withFont(
            base: pw.Font.ttf(fonte),
            bold: pw.Font.ttf(fonteNegrito ?? fonte),
          ),
  );
  final o = d.orcamento;
  final c = d.cliente;
  const pequeno = pw.TextStyle(fontSize: 9, color: _cinza);
  const rotulo = pw.TextStyle(
    fontSize: 9,
    color: _marinho,
    fontWeight: pw.FontWeight.bold,
  );

  pw.Widget bloco(String titulo, String texto) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 10),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(titulo, style: rotulo),
        pw.SizedBox(height: 2),
        pw.Text(texto, style: const pw.TextStyle(fontSize: 10)),
      ],
    ),
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 36),
      header: (ctx) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _marinho, width: 2)),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logo != null)
              pw.Container(
                width: 130,
                height: 46,
                child: pw.Image(pw.MemoryImage(logo), fit: pw.BoxFit.contain),
              ),
            if (logo != null) pw.SizedBox(width: 14),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    empresa.nome,
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: _marinho,
                    ),
                  ),
                  pw.Text(
                    [
                      if (empresa.documento != null) empresa.documento!,
                      if (empresa.telefone != null) _telefone(empresa.telefone),
                      if (empresa.email != null) empresa.email!,
                    ].join('  ·  '),
                    style: pequeno,
                  ),
                  if (empresa.endereco != null)
                    pw.Text(empresa.endereco!, style: pequeno),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'ORÇAMENTO',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _marinho,
                  ),
                ),
                pw.Text(d.numero, style: const pw.TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('${empresa.nome} · ${d.numero}', style: pequeno),
          pw.Text(
            'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
            style: pequeno,
          ),
        ],
      ),
      build: (ctx) => [
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: const pw.BoxDecoration(
            color: PdfColor.fromInt(0xFFF1F5FC),
            border: pw.Border(left: pw.BorderSide(color: _azulClaro, width: 4)),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Cliente', style: rotulo),
                    pw.Text(
                      c.nome,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (c.documento != null)
                      pw.Text(c.documento!, style: pequeno),
                    if ((c.whatsapp ?? c.telefone1) != null)
                      pw.Text(
                        _telefone(c.whatsapp ?? c.telefone1),
                        style: pequeno,
                      ),
                    if (c.email != null) pw.Text(c.email!, style: pequeno),
                  ],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Data: ${_data(o.data)}'),
                  if (o.validoAte != null)
                    pw.Text('Válido até: ${_data(o.validoAte!)}'),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          o.titulo,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _marinho,
          ),
        ),
        pw.Text(d.tipo.nome, style: pequeno),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['Descrição', 'Qtd.', 'Unid.', 'Valor unit.', 'Total'],
          data: [
            for (final i in d.itens)
              [
                i.descricao,
                _qtd(i.quantidade),
                i.unidade ?? '',
                formatarDinheiro(i.valorUnitario),
                formatarDinheiro((i.quantidade * i.valorUnitario).round()),
              ],
          ],
          headerStyle: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 9.5,
          ),
          headerDecoration: const pw.BoxDecoration(color: _marinho),
          cellStyle: const pw.TextStyle(fontSize: 9.5),
          oddRowDecoration: const pw.BoxDecoration(
            color: PdfColor.fromInt(0xFFF5F7FB),
          ),
          columnWidths: {
            0: const pw.FlexColumnWidth(5),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(1.6),
            4: const pw.FlexColumnWidth(1.6),
          },
          cellAlignments: {
            1: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerRight,
          },
        ),
        pw.SizedBox(height: 8),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Container(
            width: 220,
            child: pw.Column(
              children: [
                if (o.desconto > 0) ...[
                  _linhaTotal('Subtotal', formatarDinheiro(d.subtotal)),
                  _linhaTotal('Desconto', '- ${formatarDinheiro(o.desconto)}'),
                ],
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 6,
                  ),
                  color: _marinho,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'TOTAL',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        formatarDinheiro(d.total),
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (o.condicoesPagamento != null)
          bloco('Condições de pagamento', o.condicoesPagamento!),
        if (o.prazoExecucao != null)
          bloco('Prazo de execução', o.prazoExecucao!),
        if (o.observacoes != null) bloco('Observações', o.observacoes!),
        pw.SizedBox(height: 40),
        pw.Row(
          children: [
            pw.Expanded(child: _assinatura(empresa.nome)),
            pw.SizedBox(width: 40),
            pw.Expanded(child: _assinatura('De acordo: ${c.nome}')),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}

pw.Widget _linhaTotal(String rotulo, String valor) => pw.Padding(
  padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 6),
  child: pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [pw.Text(rotulo), pw.Text(valor)],
  ),
);

pw.Widget _assinatura(String nome) => pw.Column(
  children: [
    pw.Container(height: 1, color: _cinza),
    pw.SizedBox(height: 3),
    pw.Text(nome, style: const pw.TextStyle(fontSize: 9, color: _cinza)),
  ],
);
