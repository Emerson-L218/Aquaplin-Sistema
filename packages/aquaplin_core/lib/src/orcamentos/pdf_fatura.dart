part of 'pdf_orcamento.dart';

/// PDF da fatura mensal, no mesmo modelo do orçamento. Mostra os ajustes e
/// o valor final; os motivos internos não aparecem. A [chavePix] só sai se
/// ainda houver o que pagar.
Future<Uint8List> gerarPdfFatura(
  DetalheFaturaCliente d,
  DadosEmpresa empresa, {
  Uint8List? logo,
  Uint8List? assinatura,
  String? chavePix,
  FontesPdf? fontes,
}) async {
  final m = _ModeloPdf(fontes);
  final f = d.fatura;
  final c = d.cliente;
  final numero = f.numero == null ? '' : ' ${formatarNumeroFatura(f.numero!)}';
  final competencia = mesAno(f.competencia);
  final whats = textoOuNulo(c.whatsapp) ?? textoOuNulo(c.telefone1);
  final endereco = _endereco(d.endereco);
  final documento = textoOuNulo(c.documento);
  final emissao = f.emitidaEm;
  final recebido = d.completa.recebido;
  final direita = pw.TextAlign.right;
  final cab = m.estilo(7.8, cor: _azul, forte: true);
  final linha = const pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(color: _linhaClara, width: 0.6)),
  );

  final doc = pw.Document(
    title: 'Fatura $competencia - ${c.nome}',
    author: empresa.nome,
    theme: m.tema,
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 18),
      footer: m.rodape,
      build: (ctx) => [
        m.cabecalho(empresa, logo, 'FATURA$numero', [
          if (d.completa.mensal) 'Mês: $competencia',
          if (emissao != null) 'Emissão: ${_data(emissao.toLocal())}',
          'Vencimento: ${_data(f.vencimento)}',
        ]),
        pw.SizedBox(height: 2),
        if (f.situacao == SituacaoFaturaCliente.cancelada.codigo)
          m.paragrafo('FATURA CANCELADA'),
        if (f.situacao == SituacaoFaturaCliente.rascunho.codigo)
          m.paragrafo('RASCUNHO - ainda não emitida'),
        m.secao('CLIENTE'),
        m.duasColunas(
          [('Nome', c.nome), if (endereco != null) ('Endereço', endereco)],
          [
            if (documento != null) ('CPF/CNPJ', formatarDocumento(documento)),
            if (whats != null) ('WhatsApp', formatarTelefone(whats)),
          ],
        ),
        m.secao('SERVIÇOS PRESTADOS'),
        pw.SizedBox(height: 4),
        pw.Table(
          columnWidths: const {
            0: pw.FlexColumnWidth(),
            1: pw.FixedColumnWidth(110),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _azulFundo),
              children: [
                m.celula('Descrição', s: cab),
                m.celula('Valor', s: cab, alinhar: direita),
              ],
            ),
            pw.TableRow(
              decoration: linha,
              children: [
                m.celula(
                  d.completa.mensal
                      ? '${f.descricao} - $competencia'
                      : f.descricao,
                ),
                m.celula(formatarDinheiro(f.valorOriginal), alinhar: direita),
              ],
            ),
            for (final a in d.ajustes)
              if (!a.desfeito)
                pw.TableRow(
                  decoration: linha,
                  children: [
                    m.celula(a.tipo.nomeNoPdf),
                    m.celula(
                      '${a.ajuste.valor < 0 ? '- ' : '+ '}'
                      '${formatarDinheiro(a.ajuste.valor.abs())}',
                      alinhar: direita,
                    ),
                  ],
                ),
          ],
        ),
        pw.SizedBox(height: 12),
        m.quadroTotal(f.valorFinal),
        if (recebido > 0)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6, right: 4),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Já recebido: ${formatarDinheiro(recebido)}   ·   Falta: '
                '${formatarDinheiro(d.completa.saldo)}',
                style: m.estilo(8.8, forte: true),
              ),
            ),
          ),
        pw.SizedBox(height: 6),
        if (textoOuNulo(chavePix) != null && d.completa.saldo > 0) ...[
          m.secao('PAGAMENTO'),
          m.paragrafo('Chave Pix: ${chavePix!.trim()}'),
        ],
        if (textoOuNulo(f.observacoes) != null) ...[
          m.secao('OBSERVAÇÕES'),
          m.paragrafo(f.observacoes!.trim()),
        ],
        pw.SizedBox(height: 14),
        pw.Center(
          child: pw.SizedBox(
            width: 240,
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
                    style: m.estilo(7.8, forte: true),
                  ),
                pw.Text(empresa.nome, style: m.pequeno),
              ],
            ),
          ),
        ),
      ],
    ),
  );
  return doc.save();
}
