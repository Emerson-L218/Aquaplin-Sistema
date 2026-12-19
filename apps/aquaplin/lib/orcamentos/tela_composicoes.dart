import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'campos_precos.dart';
import 'tela_orcamentos.dart';

/// Composições de preço: a lista (aba "Outros serviços" + a visita) e a
/// composição aberta (aba CPU).
class TelaComposicoes extends ConsumerStatefulWidget {
  const TelaComposicoes({
    super.key,
    required this.abas,
    required this.modelo,
    required this.aoMudar,
    required this.botaoSalvar,
    required this.salvarAntes,
    required this.irParaOrcamentos,
  });

  final Widget abas;
  final ModeloPrecos modelo;
  final ValueChanged<ModeloPrecos> aoMudar;
  final Widget botaoSalvar;

  /// Salva (com a prévia) antes de usar no orçamento; `false` se não.
  final Future<bool> Function() salvarAntes;
  final VoidCallback irParaOrcamentos;

  @override
  ConsumerState<TelaComposicoes> createState() => _TelaComposicoesState();
}

class _TelaComposicoesState extends ConsumerState<TelaComposicoes> {
  String? _aberta;
  final _busca = TextEditingController();

  /// Simulação para um cliente (não muda a composição salva).
  Escolha? _cliente;
  DadosClientePreco? _dadosCliente;
  Composicao? _simulacao;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ModeloPrecos get _m => widget.modelo;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  void _trocar(Composicao n) => widget.aoMudar(
    _m.copiar(
      composicoes: [for (final c in _m.composicoes) c.id == n.id ? n : c],
    ),
  );

  void _duplicar(Composicao c) {
    var nome = '${c.nome} (cópia)';
    var n = 2;
    while (_m.composicoes.any(
      (x) => x.nome.toLowerCase() == nome.toLowerCase(),
    )) {
      nome = '${c.nome} (cópia $n)';
      n++;
    }
    final nova = c.copiar(
      id: 'comp.${DateTime.now().microsecondsSinceEpoch}',
      nome: nome,
    );
    widget.aoMudar(_m.copiar(composicoes: [..._m.composicoes, nova]));
    _abrir(nova.id);
  }

  void _nova() {
    final id = 'comp.${DateTime.now().microsecondsSinceEpoch}';
    var nome = 'Nova composição';
    var n = 2;
    while (_m.composicoes.any((x) => x.nome == nome)) {
      nome = 'Nova composição $n';
      n++;
    }
    widget.aoMudar(
      _m.copiar(
        composicoes: [
          ..._m.composicoes,
          Composicao(id: id, nome: nome),
        ],
      ),
    );
    _abrir(id);
  }

  void _abrir(String? id) => setState(() {
    _aberta = id;
    _cliente = null;
    _dadosCliente = null;
    _simulacao = null;
  });

  Future<void> _apagar(Composicao c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tirar a composição?'),
        content: Text(
          '"${c.nome}" sai da lista quando você salvar. Orçamentos já feitos '
          'não mudam.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tirar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    widget.aoMudar(
      _m.copiar(
        composicoes: [
          for (final x in _m.composicoes)
            if (x.id != c.id) x,
        ],
      ),
    );
    _abrir(null);
  }

  Future<void> _escolherCliente(Escolha? e, Composicao c) async {
    if (e == null) {
      setState(() {
        _cliente = null;
        _dadosCliente = null;
        _simulacao = null;
      });
      return;
    }
    try {
      final d = await ref.read(servicoPrecosProvider).dadosDoCliente(_u, e.id);
      if (!mounted) return;
      setState(() {
        _cliente = e;
        _dadosCliente = d;
        _simulacao = c.copiar(
          volumeM3: d.volumeM3,
          visitasPorMes: d.visitasPorMes,
        );
      });
    } on Object catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// Abre um orçamento novo com esta composição (salva antes, se preciso).
  Future<void> _inserirEmOrcamento(Composicao c) async {
    if (!await widget.salvarAntes()) return;
    if (!mounted) return;
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoEditarOrcamento(
        itensIniciais: [itemDaComposicao(_m, c)],
        clienteInicial: _cliente,
        tituloInicial: c.ehVisita ? 'Manutenção e limpeza de piscina' : c.nome,
      ),
    );
    if (id == null || !mounted) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    mostrarAviso(context, 'Orçamento criado na aba Orçamentos.');
    widget.irParaOrcamentos();
  }

  @override
  Widget build(BuildContext context) {
    final aberta = _aberta == null ? null : _m.composicao(_aberta!);
    final acoes = <Widget>[
      if (aberta == null)
        TextButton.icon(
          key: const ValueKey('composicoes.nova'),
          onPressed: _nova,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Nova composição',
            style: TextStyle(color: Colors.white),
          ),
        )
      else ...[
        TextButton.icon(
          key: const ValueKey('composicao.inserir'),
          onPressed: () => _inserirEmOrcamento(_simulacao ?? aberta),
          icon: const Icon(Icons.request_quote_outlined, color: Colors.white),
          label: const Text(
            'Inserir em orçamento',
            style: TextStyle(color: Colors.white),
          ),
        ),
        TextButton.icon(
          key: const ValueKey('composicao.duplicar'),
          onPressed: () => _duplicar(aberta),
          icon: const Icon(Icons.copy_outlined, color: Colors.white),
          label: const Text('Duplicar', style: TextStyle(color: Colors.white)),
        ),
      ],
      widget.botaoSalvar,
    ];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Orçamentos',
        icone: Icons.request_quote_outlined,
        preencher: true,
        acoes: acoes,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.abas,
            const SizedBox(height: 10),
            Expanded(child: aberta == null ? _lista() : _composicao(aberta)),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // Lista
  // -------------------------------------------------------------------

  static final _botaoPequeno = OutlinedButton.styleFrom(
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    minimumSize: const Size(0, 30),
    textStyle: const TextStyle(fontSize: 12),
  );

  static const _cab = TextStyle(
    fontWeight: FontWeight.w700,
    color: CoresAquaplin.marinho,
    fontSize: 12,
  );

  Widget _lista() {
    final calc = _m.calculo;
    final termo = normalizarTexto(_busca.text);
    final lista = [
      for (final c in _m.composicoes)
        if (termo.isEmpty || normalizarTexto(c.nome).contains(termo)) c,
    ];
    const larguras = [80.0, 80.0, 90.0, 60.0, 90.0, 80.0, 120.0, 200.0];
    Widget celula(int n, Widget w) => SizedBox(width: larguras[n], child: w);
    Widget cab(int n, String t) =>
        celula(n, Text(t, style: _cab, textAlign: TextAlign.right));
    final p = _m.parametros;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                controller: _busca,
                decoration: const InputDecoration(
                  labelText: 'Procurar composição',
                  suffixIcon: Icon(Icons.search, size: 18),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: QuadroValor(
                'Hora técnica',
                reais(calc.horaTecnica),
                chave: 'composicoes.horaTecnica',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: QuadroValor('Custo por km', reais(calc.custoPorKm)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: QuadroValor(
                'Imprevistos + margem',
                pct(p.imprevistos + p.margem, casas: 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: QuadroValor(
                'Taxas + inadimplência',
                pct(calc.taxasPadrao, casas: 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          color: const Color(0xFFEEF2F8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              const Expanded(child: Text('Composição', style: _cab)),
              cab(0, 'Cobrança'),
              cab(1, 'Horas serviço'),
              cab(2, 'Horas desloc.'),
              cab(3, 'Km'),
              cab(4, 'Materiais R\$'),
              cab(5, 'Custo R\$'),
              cab(6, 'PREÇO DE VENDA'),
              celula(7, const SizedBox()),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final c in lista)
                Builder(
                  builder: (context) {
                    final r = calc.preco(c);
                    return Container(
                      key: ValueKey('composicao.linha.${c.id}'),
                      color: c.ehVisita ? const Color(0xFFF3F7FF) : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: c.ehVisita
                          ? null
                          : const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Color(0xFFEDF0F5)),
                              ),
                            ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.nome,
                                  style: TextStyle(
                                    fontWeight: c.ehVisita
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                                if (c.ehVisita)
                                  Text(
                                    'Por visita · '
                                    '${formatarNumero(c.volumeM3, casas: 0)} m³'
                                    ' · ${formatarNumero(c.visitasPorMes, casas: 0)}'
                                    '/mês',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: CoresAquaplin.textoSecundario,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          celula(
                            0,
                            Text(
                              c.tipo.nome,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: CoresAquaplin.textoSecundario,
                              ),
                            ),
                          ),
                          celula(
                            1,
                            Align(
                              alignment: Alignment.centerRight,
                              child: CampoNumero(
                                key: ValueKey('composicao.horas.${c.id}'),
                                valor: c.horasServico,
                                largura: 64,
                                aoMudar: (v) =>
                                    _trocar(c.copiar(horasServico: v)),
                              ),
                            ),
                          ),
                          celula(
                            2,
                            Align(
                              alignment: Alignment.centerRight,
                              child: CampoNumero(
                                valor: c.horasDeslocamento,
                                largura: 64,
                                aoMudar: (v) =>
                                    _trocar(c.copiar(horasDeslocamento: v)),
                              ),
                            ),
                          ),
                          celula(
                            3,
                            Align(
                              alignment: Alignment.centerRight,
                              child: CampoNumero(
                                valor: c.km,
                                largura: 50,
                                casas: 1,
                                aoMudar: (v) => _trocar(c.copiar(km: v)),
                              ),
                            ),
                          ),
                          celula(
                            4,
                            Align(
                              alignment: Alignment.centerRight,
                              child: c.ehVisita
                                  ? Tooltip(
                                      message:
                                          'Produtos + materiais de apoio '
                                          '(calculados nos Custos da empresa)',
                                      child: Text(formatarNumero(r.materiais)),
                                    )
                                  : CampoNumero(
                                      dinheiro: true,
                                      valor: c.materiais,
                                      largura: 76,
                                      aoMudar: (v) =>
                                          _trocar(c.copiar(materiais: v)),
                                    ),
                            ),
                          ),
                          celula(
                            5,
                            Text(
                              formatarNumero(r.custo),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          celula(
                            6,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  reais(r.preco),
                                  key: ValueKey('composicao.preco.${c.id}'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: CoresAquaplin.marinho,
                                  ),
                                ),
                                if (c.ehVisita)
                                  Text(
                                    '${reais(r.precoMensal)}/mês',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: CoresAquaplin.textoSecundario,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          celula(
                            7,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  key: ValueKey('composicao.abrir.${c.id}'),
                                  style: _botaoPequeno,
                                  onPressed: () => _abrir(c.id),
                                  child: const Text('Abrir'),
                                ),
                                const SizedBox(width: 4),
                                OutlinedButton(
                                  key: ValueKey('composicao.duplicar.${c.id}'),
                                  style: _botaoPequeno,
                                  onPressed: () => _duplicar(c),
                                  child: const Text('Duplicar'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // Composição aberta (aba CPU)
  // -------------------------------------------------------------------

  Widget _composicao(Composicao salva) {
    final c = _simulacao ?? salva;
    final simulando = _simulacao != null;
    void mudar(Composicao n) {
      if (simulando) {
        setState(() => _simulacao = n);
      } else {
        _trocar(n);
      }
    }

    final calc = _m.calculo;
    final r = calc.preco(c);
    final p = _m.parametros;
    Widget linhaCampo(
      String rotulo,
      double valor,
      ValueChanged<double> f,
      String unidade, {
      int casas = 2,
      String? chave,
      bool dinheiro = false,
    }) => LinhaParametro(
      rotulo: rotulo,
      campo: CampoNumero(
        key: chave == null ? null : ValueKey(chave),
        valor: valor,
        aoMudar: f,
        largura: dinheiro ? 90 : 70,
        casas: casas,
        dinheiro: dinheiro,
      ),
      unidade: unidade,
      larguraUnidade: 48,
    );

    final esquerda = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              key: const ValueKey('composicao.voltar'),
              onPressed: () => _abrir(null),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Lista'),
            ),
            const Spacer(),
            if (_m.composicoes.length > 1)
              IconButton(
                tooltip: 'Tirar esta composição',
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () => _apagar(salva),
              ),
          ],
        ),
        CartaoPreco(
          titulo: 'Composição',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoTexto(
                key: ValueKey('composicao.nome.${salva.id}'),
                valor: salva.nome,
                aoMudar: (t) => _trocar(salva.copiar(nome: t)),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<TipoComposicao>(
                key: ValueKey('composicao.tipo.${salva.id}'),
                isExpanded: true,
                initialValue: salva.tipo,
                decoration: const InputDecoration(
                  labelText: 'Cobrança',
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(
                    value: TipoComposicao.visita,
                    child: Text('Visita (por m³ e visitas/mês)'),
                  ),
                  DropdownMenuItem(
                    value: TipoComposicao.servico,
                    child: Text('Serviço avulso'),
                  ),
                ],
                onChanged: (t) {
                  if (t != null) _trocar(salva.copiar(tipo: t));
                },
              ),
              if (c.ehVisita) ...[
                const SizedBox(height: 8),
                CampoBusca(
                  key: const ValueKey('composicao.cliente'),
                  rotulo: 'Puxar dados de um cliente (opcional)',
                  buscar: (t) => buscarClientes(ref, t),
                  valor: _cliente,
                  aoEscolher: (e) => _escolherCliente(e, salva),
                ),
              ],
              const SizedBox(height: 6),
              if (c.ehVisita) ...[
                linhaCampo(
                  'Volume da piscina',
                  c.volumeM3,
                  (v) => mudar(c.copiar(volumeM3: v)),
                  'm³',
                  chave: 'composicao.volume',
                ),
                linhaCampo(
                  'Visitas por mês',
                  c.visitasPorMes,
                  (v) => mudar(c.copiar(visitasPorMes: v)),
                  'visitas',
                  casas: 0,
                  chave: 'composicao.visitas',
                ),
              ],
              linhaCampo(
                'Tempo de serviço',
                c.horasServico,
                (v) => mudar(c.copiar(horasServico: v)),
                'h',
              ),
              linhaCampo(
                'Tempo de deslocamento',
                c.horasDeslocamento,
                (v) => mudar(c.copiar(horasDeslocamento: v)),
                'h',
              ),
              linhaCampo(
                'Distância ida e volta',
                c.km,
                (v) => mudar(c.copiar(km: v)),
                'km',
                casas: 1,
              ),
              if (!c.ehVisita)
                linhaCampo(
                  'Materiais e produtos',
                  c.materiais,
                  (v) => mudar(c.copiar(materiais: v)),
                  'R\$',
                  dinheiro: true,
                ),
              const SizedBox(height: 6),
              Text(
                simulando
                    ? 'Simulação para ${_cliente!.nome}'
                          '${_dadosCliente?.piscina == null ? '' : ' · ${_dadosCliente!.piscina}'}'
                          ': o volume vem da piscina e as visitas da '
                          'frequência na Agenda. A composição salva não muda.'
                    : c.ehVisita
                    ? 'Escolha um cliente para usar o volume da piscina dele '
                          'e as visitas por mês da Agenda.'
                    : 'Use as horas e km de um serviço típico.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    const titulo = TextStyle(
      fontWeight: FontWeight.w700,
      color: CoresAquaplin.marinho,
      fontSize: 12,
    );
    TableRow linha(List<Widget> celulas, {Color? fundo}) => TableRow(
      decoration: BoxDecoration(
        color: fundo,
        border: const Border(bottom: BorderSide(color: Color(0xFFEDF0F5))),
      ),
      children: [
        for (final w in celulas)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: w,
          ),
      ],
    );
    Widget barra(double fracao) => Row(
      children: [
        SizedBox(
          width: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fracao.clamp(0, 1),
              minHeight: 8,
              backgroundColor: const Color(0xFFE6EBF3),
              color: CoresAquaplin.medio,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(child: Text(pct(fracao), overflow: TextOverflow.clip)),
      ],
    );
    Widget dir(String t, {bool negrito = false, String? chave}) => Text(
      t,
      key: chave == null ? null : ValueKey(chave),
      textAlign: TextAlign.right,
      style: TextStyle(fontWeight: negrito ? FontWeight.w700 : null),
    );
    Widget pctComposicao(
      double? proprio,
      double padrao,
      Composicao Function(double? v) f,
      String chave,
    ) => Align(
      alignment: Alignment.centerRight,
      child: CampoNumero(
        key: ValueKey(chave),
        valor: (proprio ?? padrao) * 100,
        largura: 60,
        casas: 1,
        aoMudar: (v) =>
            mudar(f((v / 100 - padrao).abs() < 1e-9 ? null : v / 100)),
      ),
    );

    final tabela = Table(
      columnWidths: const {
        0: FixedColumnWidth(46),
        1: FlexColumnWidth(3),
        2: FixedColumnWidth(70),
        3: FixedColumnWidth(56),
        4: FixedColumnWidth(100),
        5: FixedColumnWidth(100),
        6: FixedColumnWidth(130),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        linha(const [
          Text('Cód.', style: titulo),
          Text('Item', style: titulo),
          Text('Qtd.', style: titulo, textAlign: TextAlign.right),
          Text('Unid.', style: titulo),
          Text('Custo unit. R\$', style: titulo, textAlign: TextAlign.right),
          Text('Subtotal R\$', style: titulo, textAlign: TextAlign.right),
          Text('% do preço', style: titulo),
        ], fundo: const Color(0xFFEEF2F8)),
        for (final l in r.linhas)
          linha([
            Text(l.codigo),
            Text(l.item),
            dir(formatarQuantidade(l.quantidade)),
            Text(l.unidade),
            dir(formatarNumero(l.custoUnitario)),
            dir(formatarNumero(l.subtotal)),
            barra(r.parte(l.subtotal)),
          ]),
        linha([
          const SizedBox(),
          const Text(
            'Subtotal de custos',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(),
          const SizedBox(),
          const SizedBox(),
          dir(formatarNumero(r.custo), negrito: true, chave: 'cpu.custo'),
          Text(pct(r.parte(r.custo))),
        ], fundo: const Color(0xFFF7F9FC)),
        linha([
          const SizedBox(),
          const Text('Imprevistos / reserva'),
          pctComposicao(
            c.imprevistos,
            p.imprevistos,
            (v) => c.copiar(imprevistos: () => v),
            'cpu.imprevistos',
          ),
          const Text('%'),
          const SizedBox(),
          dir(formatarNumero(r.valorImprevistos)),
          Text(pct(r.parte(r.valorImprevistos))),
        ]),
        linha([
          const SizedBox(),
          const Text('Margem de lucro'),
          pctComposicao(
            c.margem,
            p.margem,
            (v) => c.copiar(margem: () => v),
            'cpu.margem',
          ),
          const Text('%'),
          const SizedBox(),
          dir(formatarNumero(r.valorMargem)),
          Text(pct(r.parte(r.valorMargem))),
        ]),
        linha([
          const SizedBox(),
          const Text('Taxas de pagamento + inadimplência'),
          pctComposicao(
            c.taxas,
            calc.taxasPadrao,
            (v) => c.copiar(taxas: () => v),
            'cpu.taxas',
          ),
          const Text('%'),
          const SizedBox(),
          dir(formatarNumero(r.valorTaxas)),
          Text(pct(r.parte(r.valorTaxas))),
        ]),
        linha([
          const SizedBox(),
          Text(
            c.ehVisita ? 'PREÇO UNITÁRIO POR VISITA' : 'PREÇO DO SERVIÇO',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(),
          const SizedBox(),
          const SizedBox(),
          Text(
            reais(r.preco),
            key: const ValueKey('cpu.preco'),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: CoresAquaplin.marinho,
            ),
          ),
          const Text('100%'),
        ], fundo: const Color(0xFFDDE6F5)),
      ],
    );

    final teto = calc.teto(c);
    final mensalidade = _dadosCliente?.mensalidade;
    final resultados = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: CartaoPreco(
            titulo: 'Resultados',
            child: Column(
              children: [
                if (c.ehVisita) ...[
                  _par(
                    'Preço mensal (${formatarNumero(c.visitasPorMes, casas: 0)} visitas)',
                    reais(r.precoMensal),
                    chave: 'cpu.mensal',
                    negrito: true,
                  ),
                  _par('Preço por m³ por mês', reais(r.precoPorM3)),
                  if (mensalidade != null)
                    _par(
                      'Mensalidade atual de ${_cliente!.nome.split(' (').first}',
                      '${reais(mensalidade)} '
                          '(${mensalidade >= r.precoMensal ? '+' : ''}'
                          '${pct(r.precoMensal == 0 ? 0 : mensalidade / r.precoMensal - 1, casas: 0)})',
                      cor: mensalidade >= r.precoMensal
                          ? CoresAquaplin.sucesso
                          : CoresAquaplin.erro,
                      chave: 'cpu.mensalidadeAtual',
                    ),
                ] else ...[
                  _par('Custo do serviço', reais(r.custo)),
                  _par(
                    'Lucro previsto',
                    reais(r.preco - r.valorTaxas - r.custo),
                  ),
                  _par('Hora técnica', reais(calc.horaTecnica)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: CartaoPreco(
            titulo: 'Teto do MEI',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _par(
                  'Atendimentos máximos/mês (agenda cheia)',
                  formatarNumero(teto.visitasMaximas, casas: 0),
                ),
                _par(
                  'Faturamento com agenda cheia',
                  reais(teto.faturamentoAgendaCheia),
                ),
                _par('Limite médio mensal', reais(teto.limiteMensal)),
                const SizedBox(height: 6),
                Faixa(
                  teto.dentro
                      ? 'Dentro do teto do MEI.'
                      : 'ATENÇÃO: com a agenda cheia passaria do teto do MEI.',
                  key: const ValueKey('cpu.teto'),
                  tipo: teto.dentro ? 2 : 1,
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 320, child: esquerda),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [tabela, const SizedBox(height: 10), resultados],
            ),
          ),
        ],
      ),
    );
  }

  Widget _par(
    String rotulo,
    String valor, {
    bool negrito = false,
    Color? cor,
    String? chave,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(rotulo)),
        Text(
          valor,
          key: chave == null ? null : ValueKey(chave),
          style: TextStyle(
            fontWeight: negrito ? FontWeight.w700 : null,
            color: cor,
          ),
        ),
      ],
    ),
  );
}

/// "Inserir da composição de preço" dentro do orçamento: escolhe uma
/// composição e devolve o item pronto. A visita é ajustada para a piscina
/// do cliente do orçamento (volume e visitas por mês).
class DialogoInserirComposicao extends ConsumerStatefulWidget {
  const DialogoInserirComposicao({super.key, this.clienteId, this.piscinaId});

  final String? clienteId;
  final String? piscinaId;

  @override
  ConsumerState<DialogoInserirComposicao> createState() =>
      _DialogoInserirComposicaoState();
}

class _DialogoInserirComposicaoState
    extends ConsumerState<DialogoInserirComposicao> {
  ModeloPrecos? _m;
  DadosClientePreco? _cliente;
  String _texto = '';
  String? _escolhida;
  Object? _erro;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final srv = ref.read(servicoPrecosProvider);
      final m = await srv.carregar(_u);
      final cliente = widget.clienteId == null
          ? null
          : await srv.dadosDoCliente(
              _u,
              widget.clienteId!,
              piscinaId: widget.piscinaId,
            );
      if (mounted) {
        setState(() {
          _m = m;
          _cliente = cliente;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Composicao _ajustada(Composicao c) {
    final d = _cliente;
    if (!c.ehVisita || d == null) return c;
    return c.copiar(volumeM3: d.volumeM3, visitasPorMes: d.visitasPorMes);
  }

  @override
  Widget build(BuildContext context) {
    final m = _m;
    final termo = normalizarTexto(_texto);
    return AlertDialog(
      title: const Text('Inserir da composição de preço'),
      content: SizedBox(
        width: 520,
        height: 420,
        child: m == null
            ? Center(
                child: _erro == null
                    ? const CircularProgressIndicator()
                    : Text('Não foi possível carregar: $_erro'),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Procurar',
                      suffixIcon: Icon(Icons.search, size: 18),
                    ),
                    onChanged: (t) => setState(() => _texto = t),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final c in m.composicoes)
                          if (termo.isEmpty ||
                              normalizarTexto(c.nome).contains(termo))
                            Builder(
                              builder: (context) {
                                final a = _ajustada(c);
                                final preco = m.calculo.preco(a).preco;
                                return ListTile(
                                  key: ValueKey('inserir.${c.id}'),
                                  dense: true,
                                  selected: _escolhida == c.id,
                                  selectedTileColor: const Color(0xFFEEF6FF),
                                  title: Text(
                                    c.nome,
                                    style: TextStyle(
                                      fontWeight: c.ehVisita
                                          ? FontWeight.w700
                                          : null,
                                    ),
                                  ),
                                  subtitle: c.ehVisita
                                      ? Text(
                                          _cliente == null
                                              ? 'Padrão: '
                                                    '${formatarNumero(a.volumeM3, casas: 0)} m³, '
                                                    '${formatarNumero(a.visitasPorMes, casas: 0)}/mês'
                                              : 'Ajustada para o cliente: '
                                                    '${formatarNumero(a.volumeM3, casas: 1)} m³, '
                                                    '${formatarNumero(a.visitasPorMes, casas: 0)}/mês',
                                        )
                                      : null,
                                  trailing: Text(reais(preco)),
                                  onTap: () =>
                                      setState(() => _escolhida = c.id),
                                );
                              },
                            ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        FilledButton(
          key: const ValueKey('inserir.confirmar'),
          onPressed: m == null || _escolhida == null
              ? null
              : () => Navigator.pop(
                  context,
                  itemDaComposicao(m, _ajustada(m.composicao(_escolhida!)!)),
                ),
          child: const Text('Inserir'),
        ),
      ],
    );
  }
}
