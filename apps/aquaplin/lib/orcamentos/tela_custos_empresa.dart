import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../estoque/seletor_produto.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'campos_precos.dart';

/// Sub-abas de Custos da empresa (as abas Parâmetros e Custos A..E da
/// planilha).
enum SubabaCustos {
  parametros('Parâmetros'),
  fixos('A. Custos fixos'),
  equipamentos('B. Equipamentos'),
  veiculo('C. Veículo'),
  produtos('D. Produtos químicos'),
  materiais('E. Materiais de apoio');

  const SubabaCustos(this.nome);
  final String nome;
}

List<ItemCusto> _trocar(List<ItemCusto> l, ItemCusto novo) => [
  for (final i in l) i.id == novo.id ? novo : i,
];

/// Custos da empresa: os campos amarelos da planilha, com os dados reais
/// do app ao lado (média do Financeiro, último abastecimento, ocupação
/// da agenda e última compra dos produtos).
class TelaCustosEmpresa extends ConsumerStatefulWidget {
  const TelaCustosEmpresa({
    super.key,
    required this.abas,
    required this.modelo,
    required this.aoMudar,
    required this.botaoSalvar,
  });

  final Widget abas;
  final ModeloPrecos modelo;
  final ValueChanged<ModeloPrecos> aoMudar;
  final Widget botaoSalvar;

  @override
  ConsumerState<TelaCustosEmpresa> createState() => _TelaCustosEmpresaState();
}

class _TelaCustosEmpresaState extends ConsumerState<TelaCustosEmpresa> {
  SubabaCustos _sub = SubabaCustos.parametros;
  Map<String, MediaFinanceiro> _medias = const {};
  Map<String, PrecoDaCompra> _compras = const {};
  Abastecimento? _abastecimento;
  OcupacaoReal? _ocupacao;
  bool _buscouReais = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoPrecos get _srv => ref.read(servicoPrecosProvider);
  ModeloPrecos get _m => widget.modelo;
  ParametrosPreco get _p => _m.parametros;

  @override
  void initState() {
    super.initState();
    _dadosReais();
  }

  /// Busca os dados reais do app (sem mudar nada no modelo).
  Future<void> _dadosReais() async {
    try {
      final medias = await _srv.mediasFinanceiro(_u, _m);
      final compras = await _srv.precosDasCompras(_u, _m);
      final abast = await _srv.ultimoAbastecimento(_u);
      final ocup = await _srv.ocupacaoReal(_u, _m);
      if (!mounted) return;
      setState(() {
        _medias = medias;
        _compras = compras;
        _abastecimento = abast;
        _ocupacao = ocup;
        _buscouReais = true;
      });
    } on Object {
      if (mounted) setState(() => _buscouReais = true);
    }
  }

  void _param(ParametrosPreco p) => widget.aoMudar(_m.copiar(parametros: p));

  // -------------------------------------------------------------------
  // Ações do cabeçalho
  // -------------------------------------------------------------------

  /// Copia a média do Financeiro para todos os custos ligados.
  void _usarTodasAsMedias() {
    if (_medias.isEmpty) {
      mostrarAviso(
        context,
        'Nenhum custo fixo está ligado a uma categoria do Financeiro. Use o '
        'ícone de corrente ao lado do item.',
      );
      return;
    }
    widget.aoMudar(
      _m.copiar(
        custosFixos: [
          for (final i in _m.custosFixos)
            _medias[i.id] == null
                ? i
                : i.copiar(
                    valor: (_medias[i.id]!.media * 100).roundToDouble() / 100,
                  ),
        ],
      ),
    );
  }

  /// "Atualizar custos": preços das embalagens pela última compra.
  Future<void> _atualizarCustos() async {
    final compras = await _srv.precosDasCompras(_u, _m);
    if (!mounted) return;
    setState(() => _compras = compras);
    if (compras.isEmpty) {
      mostrarAviso(
        context,
        'Nenhum produto ligado à Base de produtos tem compra registrada. '
        'Ligue cada produto com o botão "Base".',
      );
      return;
    }
    final novo = ServicoPrecos.aplicarPrecosDasCompras(_m, compras);
    final ok = await mostrarPreviaPrecos(
      context,
      compararPrecos(_m, novo),
      titulo: 'Atualizar custos pelas compras',
    );
    if (ok) widget.aoMudar(novo);
  }

  Future<void> _ligarCategorias(ItemCusto i) async {
    final cats = await _srv.categoriasDespesa(_u);
    if (!mounted) return;
    final escolhidas = {...i.categoriasFinanceiras};
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Categorias do Financeiro para "${i.nome}"'),
          content: SizedBox(
            width: 460,
            height: 420,
            child: ListView(
              children: [
                const Text(
                  'A média dos últimos 12 meses destas categorias aparece '
                  'ao lado do valor.',
                ),
                for (final c in cats)
                  CheckboxListTile(
                    dense: true,
                    value: escolhidas.contains(c.id),
                    title: Text(c.nome),
                    onChanged: (v) => setLocal(() {
                      if (v ?? false) {
                        escolhidas.add(c.id);
                      } else {
                        escolhidas.remove(c.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Voltar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Usar'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final novo = _m.copiar(
      custosFixos: _trocar(
        _m.custosFixos,
        i.copiar(categoriasFinanceiras: escolhidas.toList()),
      ),
    );
    widget.aoMudar(novo);
    final medias = await _srv.mediasFinanceiro(_u, novo);
    if (mounted) setState(() => _medias = medias);
  }

  // -------------------------------------------------------------------
  // Tela
  // -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final acoes = <Widget>[
      if (_sub == SubabaCustos.fixos)
        TextButton.icon(
          key: const ValueKey('custos.puxarFinanceiro'),
          onPressed: _usarTodasAsMedias,
          icon: const Icon(Icons.sync, color: Colors.white),
          label: const Text(
            'Usar as médias do Financeiro',
            style: TextStyle(color: Colors.white),
          ),
        ),
      if (_sub == SubabaCustos.produtos)
        TextButton.icon(
          key: const ValueKey('custos.atualizarCompras'),
          onPressed: _atualizarCustos,
          icon: const Icon(Icons.sync, color: Colors.white),
          label: const Text(
            'Atualizar custos pelas compras',
            style: TextStyle(color: Colors.white),
          ),
        ),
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
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in SubabaCustos.values)
                  ChoiceChip(
                    key: ValueKey('custos.sub.${s.name}'),
                    label: Text(s.nome),
                    selected: s == _sub,
                    onSelected: (_) => setState(() => _sub = s),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (_sub) {
                SubabaCustos.parametros => _parametros(),
                SubabaCustos.fixos => _fixos(),
                SubabaCustos.equipamentos => _equipamentos(),
                SubabaCustos.veiculo => _veiculo(),
                SubabaCustos.produtos => _produtos(),
                SubabaCustos.materiais => _materiais(),
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Campo amarelo. Por padrão é dinheiro (2 casas); com [casas] é um
  /// número comum (dias, horas, km…).
  Widget _num(
    double v,
    ValueChanged<double> f, {
    double largura = 90,
    int? casas,
  }) => CampoNumero(
    valor: v,
    aoMudar: f,
    largura: largura,
    casas: casas ?? 2,
    dinheiro: casas == null,
  );

  Widget _pctCampo(double fracao, ValueChanged<double> f) =>
      _num(fracao * 100, (v) => f(v / 100), largura: 70, casas: 2);

  Widget _usar(String chave, VoidCallback f) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: OutlinedButton(
      key: ValueKey(chave),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      onPressed: f,
      child: const Text('Usar'),
    ),
  );

  Widget _parametros() {
    final c = _m.calculo;
    final hoje = DateTime.now();
    final abast = _abastecimento;
    final ocup = _ocupacao;
    final esquerda = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hoje.year > _p.anoValoresMei)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Faixa(
              'Os valores do MEI são de ${_p.anoValoresMei}. Atualize o '
              'salário mínimo de ${hoje.year} (o DAS é calculado sozinho).',
              tipo: 1,
              acao: TextButton(
                key: const ValueKey('custos.anoConferido'),
                onPressed: () => _param(_p.copiar(anoValoresMei: hoje.year)),
                child: Text('Já atualizei para ${hoje.year}'),
              ),
            ),
          ),
        CartaoPreco(
          titulo: 'MEI: valores de ${_p.anoValoresMei} (atualize em janeiro)',
          child: Column(
            children: [
              LinhaParametro(
                rotulo: 'Salário mínimo vigente',
                campo: _num(
                  _p.salarioMinimo,
                  (v) => _param(_p.copiar(salarioMinimo: v)),
                  largura: 100,
                ),
                unidade: 'R\$',
              ),
              LinhaParametro(
                rotulo: 'INSS do MEI',
                campo: _pctCampo(
                  _p.inssMei,
                  (v) => _param(_p.copiar(inssMei: v)),
                ),
                unidade: '% do sal. mín.',
              ),
              LinhaParametro(
                rotulo: 'ISS fixo (serviços)',
                campo: _num(_p.issFixo, (v) => _param(_p.copiar(issFixo: v))),
                unidade: 'R\$',
              ),
              LinhaParametro(
                rotulo: 'DAS-MEI mensal (calculado)',
                campo: ValorCalculado(
                  formatarNumero(_p.das),
                  key: const ValueKey('custos.das'),
                ),
                unidade: 'R\$',
              ),
              LinhaParametro(
                rotulo: 'Limite de faturamento anual',
                campo: _num(
                  _p.limiteAnualMei,
                  (v) => _param(_p.copiar(limiteAnualMei: v)),
                  largura: 100,
                ),
                unidade:
                    'R\$ (média ${formatarNumero(_p.limiteMensalMei, casas: 0)}/mês)',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CartaoPreco(
          titulo: 'Mão de obra e agenda',
          child: Column(
            children: [
              LinhaParametro(
                rotulo: 'Retirada (pró-labore) desejada',
                campo: _num(
                  _p.retirada,
                  (v) => _param(_p.copiar(retirada: v)),
                  largura: 100,
                ),
                unidade: 'R\$/mês',
              ),
              LinhaParametro(
                rotulo: 'Provisão de férias + 13º',
                campo: _pctCampo(
                  _p.provisaoFerias,
                  (v) => _param(_p.copiar(provisaoFerias: v)),
                ),
                unidade: '% da retirada',
              ),
              LinhaParametro(
                rotulo: 'Dias trabalhados por mês',
                campo: _num(
                  _p.diasPorMes,
                  (v) => _param(_p.copiar(diasPorMes: v)),
                  largura: 70,
                  casas: 1,
                ),
                unidade: 'dias',
              ),
              LinhaParametro(
                rotulo: 'Horas por dia',
                campo: _num(
                  _p.horasPorDia,
                  (v) => _param(_p.copiar(horasPorDia: v)),
                  largura: 70,
                  casas: 1,
                ),
                unidade: 'h',
              ),
              LinhaParametro(
                rotulo: 'Ocupação da agenda',
                campo: _pctCampo(
                  _p.ocupacao,
                  (v) => _param(_p.copiar(ocupacao: v)),
                ),
                unidade: '%',
                extra: ocup == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message:
                                '${ocup.visitas} visitas nos últimos 30 dias, '
                                '${formatarNumero(ocup.horas, casas: 1)} h com '
                                'deslocamento, de '
                                '${formatarNumero(ocup.horasDisponiveis, casas: 0)}'
                                ' h de trabalho no mês.',
                            child: Text(
                              'Agenda real: ${pct(ocup.ocupacao, casas: 0)}',
                              key: const ValueKey('custos.ocupacaoReal'),
                              style: const TextStyle(
                                color: CoresAquaplin.sucesso,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _usar(
                            'custos.usarOcupacao',
                            () => _param(
                              _p.copiar(
                                ocupacao:
                                    (ocup.ocupacao.clamp(0.01, 1) * 100)
                                        .roundToDouble() /
                                    100,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              LinhaParametro(
                rotulo: 'Horas faturáveis por mês',
                campo: ValorCalculado(
                  formatarNumero(_p.horasFaturaveis, casas: 1),
                ),
                unidade: 'h',
              ),
            ],
          ),
        ),
      ],
    );
    final direita = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CartaoPreco(
          titulo: 'Precificação',
          child: Column(
            children: [
              LinhaParametro(
                rotulo: 'Imprevistos / reserva',
                campo: _pctCampo(
                  _p.imprevistos,
                  (v) => _param(_p.copiar(imprevistos: v)),
                ),
                unidade: '% do custo',
              ),
              LinhaParametro(
                rotulo: 'Margem de lucro',
                campo: _pctCampo(
                  _p.margem,
                  (v) => _param(_p.copiar(margem: v)),
                ),
                unidade: '% do custo',
              ),
              LinhaParametro(
                rotulo: 'Taxa de cartão / maquininha',
                campo: _pctCampo(
                  _p.taxaCartao,
                  (v) => _param(_p.copiar(taxaCartao: v)),
                ),
                unidade: '% do preço',
              ),
              LinhaParametro(
                rotulo: 'Inadimplência prevista',
                campo: _pctCampo(
                  _p.inadimplencia,
                  (v) => _param(_p.copiar(inadimplencia: v)),
                ),
                unidade: '% do preço',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CartaoPreco(
          titulo: 'Veículo',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinhaParametro(
                rotulo: 'Preço do combustível',
                campo: _num(
                  _p.precoCombustivel,
                  (v) => _param(_p.copiar(precoCombustivel: v)),
                  largura: 70,
                ),
                unidade: 'R\$/litro',
                extra: abast == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message:
                                '${abast.descricao}: '
                                '${reais(abast.valor)} ÷ '
                                '${formatarQuantidade(abast.litros)} L',
                            child: Text(
                              'Últ. abastec. ${formatarData(abast.data)}: '
                              '${formatarNumero(abast.precoLitro)}',
                              key: const ValueKey('custos.abastecimento'),
                              style: const TextStyle(
                                color: CoresAquaplin.sucesso,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _usar(
                            'custos.usarCombustivel',
                            () => _param(
                              _p.copiar(
                                precoCombustivel:
                                    (abast.precoLitro * 100).roundToDouble() /
                                    100,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              LinhaParametro(
                rotulo: 'Consumo médio do veículo',
                campo: _num(
                  _p.consumoKmPorLitro,
                  (v) => _param(_p.copiar(consumoKmPorLitro: v)),
                  largura: 70,
                  casas: 1,
                ),
                unidade: 'km/litro',
              ),
              if (_buscouReais && abast == null)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Dica: escreva os litros na despesa de Combustível (ex.: '
                    '"Gasolina 30 L") e o app mostra aqui o preço do último '
                    'abastecimento.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CartaoPreco(
          titulo: 'Resultado (vale para todas as composições)',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: QuadroValor(
                      'Custo por hora',
                      reais(c.custoPorHora),
                      chave: 'custos.custoHora',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: QuadroValor(
                      'Hora técnica (preço)',
                      reais(c.horaTecnica),
                      chave: 'custos.horaTecnica',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: QuadroValor(
                      'Custo por km',
                      reais(c.custoPorKm),
                      chave: 'custos.custoKm',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: QuadroValor(
                      'Produtos por m³/mês',
                      reais(c.produtosPorM3Mes),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: esquerda),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: direita),
            ],
          ),
          const SizedBox(height: 10),
          const Faixa(
            'Campos amarelos você pode alterar, como na planilha. Os demais '
            'são calculados. Nada muda até você clicar em Salvar, e antes de '
            'salvar o app mostra quanto muda o preço de cada composição.',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Tabelas A..E
  // ---------------------------------------------------------------------

  static const _cab = TextStyle(
    fontWeight: FontWeight.w700,
    color: CoresAquaplin.marinho,
    fontSize: 12,
  );

  Widget _tabela({
    required List<(String, double?)> colunas,
    required List<List<Widget>> linhas,
    required List<Widget> rodape,
    Widget? botaoNovo,
    String? dica,
  }) {
    Widget linha(List<Widget> celulas, {Color? fundo}) => Container(
      color: fundo,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: fundo != null
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEDF0F5))),
            ),
      child: Row(
        children: [
          for (final (n, (_, w)) in colunas.indexed)
            w == null
                ? Expanded(child: celulas[n])
                : SizedBox(width: w, child: celulas[n]),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: const Color(0xFFEEF2F8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              for (final (t, w) in colunas)
                w == null
                    ? Expanded(child: Text(t, style: _cab))
                    : SizedBox(
                        width: w,
                        child: Text(
                          t,
                          style: _cab,
                          textAlign: TextAlign.center,
                        ),
                      ),
            ],
          ),
        ),
        Expanded(child: ListView(children: [for (final l in linhas) linha(l)])),
        linha(rodape, fundo: const Color(0xFFF2F5FA)),
        const SizedBox(height: 8),
        Row(
          children: [
            ?botaoNovo,
            const SizedBox(width: 10),
            if (dica != null) Expanded(child: Faixa(dica)),
          ],
        ),
      ],
    );
  }

  Widget _incluir(ItemCusto i, ValueChanged<ItemCusto> trocar) => Center(
    child: Switch(
      key: ValueKey('custos.incluir.${i.id}'),
      value: i.incluir,
      onChanged: (v) => trocar(i.copiar(incluir: v)),
    ),
  );

  Widget _nome(ItemCusto i, ValueChanged<ItemCusto> trocar) {
    final novo = i.id.contains('.novo');
    return Opacity(
      opacity: i.incluir ? 1 : 0.55,
      child: novo
          ? CampoTexto(
              valor: i.nome,
              aoMudar: (t) => trocar(i.copiar(nome: t)),
            )
          : Tooltip(message: i.observacao ?? '', child: Text(i.nome)),
    );
  }

  Widget _apagar(ItemCusto i, VoidCallback f) => i.id.contains('.novo')
      ? IconButton(
          tooltip: 'Tirar este item',
          icon: const Icon(Icons.close, size: 16),
          onPressed: f,
        )
      : const SizedBox();

  String _novoId(String prefixo) =>
      '$prefixo.novo.${DateTime.now().microsecondsSinceEpoch}';

  Widget _fixos() {
    final c = _m.calculo;
    void trocar(ItemCusto n) =>
        widget.aoMudar(_m.copiar(custosFixos: _trocar(_m.custosFixos, n)));
    return _tabela(
      colunas: const [
        ('Item', null),
        ('Classificação', 120),
        ('Valor mensal (R\$)', 120),
        ('Incluir', 70),
        ('Média real no Financeiro (12 meses)', 320),
        ('', 40),
      ],
      linhas: [
        for (final i in _m.custosFixos)
          [
            _nome(i, trocar),
            Center(child: EtiquetaClassificacao(i.classificacao)),
            Align(
              alignment: Alignment.centerRight,
              child: i.calculo == CalculoCustoFixo.manual
                  ? _num(i.valor, (v) => trocar(i.copiar(valor: v)))
                  : ValorCalculado(formatarNumero(c.valorFixo(i))),
            ),
            _incluir(i, trocar),
            _mediaFinanceiro(i, trocar),
            _apagar(
              i,
              () => widget.aoMudar(
                _m.copiar(
                  custosFixos: [
                    for (final x in _m.custosFixos)
                      if (x.id != i.id) x,
                  ],
                ),
              ),
            ),
          ],
      ],
      rodape: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'TOTAL CONSIDERADO   ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    'mão de obra ${formatarNumero(c.maoDeObra)} · DAS '
                    '${formatarNumero(c.dasConsiderado)} · demais '
                    '${formatarNumero(c.demaisFixos)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(),
        ValorCalculado(
          formatarNumero(c.totalFixos),
          key: const ValueKey('custos.totalFixos'),
        ),
        const SizedBox(),
        const SizedBox(),
        const SizedBox(),
      ],
      botaoNovo: OutlinedButton.icon(
        key: const ValueKey('custos.novoFixo'),
        onPressed: () => widget.aoMudar(
          _m.copiar(
            custosFixos: [
              ..._m.custosFixos,
              ItemCusto(
                id: _novoId('fixo'),
                nome: 'Novo custo fixo',
                classificacao: ClassificacaoItem.naoEssencial,
              ),
            ],
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Novo custo fixo'),
      ),
      dica:
          'A coluna verde vem das despesas lançadas no Financeiro (ligue a '
          'categoria pelo ícone de corrente). "Usar" copia o valor real.',
    );
  }

  Widget _mediaFinanceiro(ItemCusto i, ValueChanged<ItemCusto> trocar) {
    if (i.calculo != CalculoCustoFixo.manual) {
      return const Text(
        'calculado',
        textAlign: TextAlign.right,
        style: TextStyle(color: CoresAquaplin.textoSecundario),
      );
    }
    final m = _medias[i.id];
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (m != null)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  reais(m.media),
                  key: ValueKey('custos.media.${i.id}'),
                  style: const TextStyle(
                    color: CoresAquaplin.sucesso,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  m.nomes,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        if (m != null)
          _usar(
            'custos.usarMedia.${i.id}',
            () =>
                trocar(i.copiar(valor: (m.media * 100).roundToDouble() / 100)),
          ),
        IconButton(
          key: ValueKey('custos.ligar.${i.id}'),
          tooltip: 'Ligar a categorias do Financeiro',
          icon: Icon(
            Icons.link,
            size: 18,
            color: i.categoriasFinanceiras.isEmpty
                ? CoresAquaplin.textoSecundario
                : CoresAquaplin.marinho,
          ),
          onPressed: () => _ligarCategorias(i),
        ),
      ],
    );
  }

  Widget _equipamentos() {
    final c = _m.calculo;
    void trocar(ItemCusto n) =>
        widget.aoMudar(_m.copiar(equipamentos: _trocar(_m.equipamentos, n)));
    return _tabela(
      colunas: const [
        ('Item', null),
        ('Classificação', 120),
        ('Valor de compra (R\$)', 130),
        ('Incluir', 70),
        ('Vida útil (meses)', 120),
        ('Depreciação mensal', 130),
        ('', 40),
      ],
      linhas: [
        for (final i in _m.equipamentos)
          [
            _nome(i, trocar),
            Center(child: EtiquetaClassificacao(i.classificacao)),
            Center(child: _num(i.valor, (v) => trocar(i.copiar(valor: v)))),
            _incluir(i, trocar),
            Center(
              child: _num(
                i.vidaUtilMeses,
                (v) => trocar(i.copiar(vidaUtilMeses: v)),
                largura: 70,
                casas: 0,
              ),
            ),
            Text(formatarNumero(c.depreciacao(i)), textAlign: TextAlign.right),
            _apagar(
              i,
              () => widget.aoMudar(
                _m.copiar(
                  equipamentos: [
                    for (final x in _m.equipamentos)
                      if (x.id != i.id) x,
                  ],
                ),
              ),
            ),
          ],
      ],
      rodape: [
        const Text(
          'TOTAL DA DEPRECIAÇÃO MENSAL',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(),
        const SizedBox(),
        const SizedBox(),
        const SizedBox(),
        ValorCalculado(formatarNumero(c.totalDepreciacao), largura: 130),
        const SizedBox(),
      ],
      botaoNovo: OutlinedButton.icon(
        onPressed: () => widget.aoMudar(
          _m.copiar(
            equipamentos: [
              ..._m.equipamentos,
              ItemCusto(
                id: _novoId('equip'),
                nome: 'Novo equipamento',
                classificacao: ClassificacaoItem.naoEssencial,
                vidaUtilMeses: 24,
              ),
            ],
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Novo equipamento'),
      ),
      dica: 'Depreciação = valor de compra ÷ vida útil em meses.',
    );
  }

  Widget _veiculo() {
    final c = _m.calculo;
    void trocar(ItemCusto n) =>
        widget.aoMudar(_m.copiar(veiculo: _trocar(_m.veiculo, n)));
    return _tabela(
      colunas: const [
        ('Item', null),
        ('Classificação', 120),
        ('Valor (R\$/km)', 120),
        ('Incluir', 70),
        ('Considerado (R\$/km)', 140),
        ('', 40),
      ],
      linhas: [
        for (final i in _m.veiculo)
          [
            _nome(i, trocar),
            Center(child: EtiquetaClassificacao(i.classificacao)),
            Center(
              child: i.id == 'km.combustivel'
                  ? ValorCalculado(formatarNumero(c.valorKm(i), casas: 4))
                  : _num(i.valor, (v) => trocar(i.copiar(valor: v)), casas: 4),
            ),
            _incluir(i, trocar),
            Text(
              formatarNumero(i.incluir ? c.valorKm(i) : 0, casas: 4),
              textAlign: TextAlign.right,
            ),
            _apagar(
              i,
              () => widget.aoMudar(
                _m.copiar(
                  veiculo: [
                    for (final x in _m.veiculo)
                      if (x.id != i.id) x,
                  ],
                ),
              ),
            ),
          ],
      ],
      rodape: [
        const Text(
          'CUSTO TOTAL POR KM',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(),
        const SizedBox(),
        const SizedBox(),
        ValorCalculado(formatarNumero(c.custoPorKm, casas: 4), largura: 140),
        const SizedBox(),
      ],
      botaoNovo: OutlinedButton.icon(
        onPressed: () => widget.aoMudar(
          _m.copiar(
            veiculo: [
              ..._m.veiculo,
              ItemCusto(
                id: _novoId('km'),
                nome: 'Novo custo por km',
                classificacao: ClassificacaoItem.condicional,
              ),
            ],
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Novo custo por km'),
      ),
      dica:
          'Combustível = preço do litro ÷ km por litro (aba Parâmetros, com o '
          'último abastecimento ao lado).',
    );
  }

  Future<void> _ligarProduto(ItemCusto i) async {
    final p = await escolherProduto(
      context,
      titulo: 'Ligar "${i.nome}" a um produto da base',
    );
    if (p == null) return;
    final novo = _m.copiar(
      produtos: _trocar(
        _m.produtos,
        i.copiar(
          produtoId: p.id,
          nome: i.id.contains('.novo') ? p.produto.nome : null,
        ),
      ),
    );
    widget.aoMudar(novo);
    final compras = await _srv.precosDasCompras(_u, novo);
    if (mounted) setState(() => _compras = compras);
  }

  Widget _produtos() {
    final c = _m.calculo;
    void trocar(ItemCusto n) =>
        widget.aoMudar(_m.copiar(produtos: _trocar(_m.produtos, n)));
    final diferentes = _m.produtos.where((i) {
      final cp = _compras[i.id];
      return cp != null && (cp.precoEmbalagem - i.valor).abs() >= 0.01;
    }).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _tabela(
            colunas: const [
              ('Produto', null),
              ('Incluir', 70),
              ('Preço da embalagem', 110),
              ('Conteúdo (kg ou L)', 110),
              ('Dose g ou mL/m³ por mês', 120),
              ('Custo por m³/mês', 110),
              ('Última compra', 150),
              ('', 40),
            ],
            linhas: [
              for (final i in _m.produtos)
                [
                  Row(
                    children: [
                      Expanded(child: _nome(i, trocar)),
                      TextButton(
                        key: ValueKey('custos.base.${i.id}'),
                        onPressed: () => _ligarProduto(i),
                        child: Text(
                          i.produtoId == null ? 'Base' : 'Base ✓',
                          style: TextStyle(
                            color: i.produtoId == null
                                ? CoresAquaplin.textoSecundario
                                : CoresAquaplin.sucesso,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _incluir(i, trocar),
                  Center(
                    child: _num(i.valor, (v) => trocar(i.copiar(valor: v))),
                  ),
                  Center(
                    child: _num(
                      i.conteudo,
                      (v) => trocar(i.copiar(conteudo: v)),
                      largura: 70,
                      casas: 3,
                    ),
                  ),
                  Center(
                    child: _num(
                      i.dose,
                      (v) => trocar(i.copiar(dose: v)),
                      largura: 70,
                      casas: 2,
                    ),
                  ),
                  Text(
                    formatarNumero(c.custoProdutoM3(i), casas: 4),
                    textAlign: TextAlign.right,
                  ),
                  _compras[i.id] == null
                      ? const Text('–', textAlign: TextAlign.right)
                      : Text(
                          '${reais(_compras[i.id]!.precoEmbalagem)} '
                          '${formatarData(_compras[i.id]!.data).substring(0, 5)}',
                          key: ValueKey('custos.compra.${i.id}'),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: CoresAquaplin.sucesso,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  _apagar(
                    i,
                    () => widget.aoMudar(
                      _m.copiar(
                        produtos: [
                          for (final x in _m.produtos)
                            if (x.id != i.id) x,
                        ],
                      ),
                    ),
                  ),
                ],
            ],
            rodape: [
              const Text(
                'CUSTO TOTAL DE PRODUTOS POR m³ POR MÊS',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              ValorCalculado(
                formatarNumero(c.produtosPorM3Mes, casas: 4),
                largura: 110,
              ),
              const SizedBox(),
              const SizedBox(),
            ],
            botaoNovo: OutlinedButton.icon(
              onPressed: () => widget.aoMudar(
                _m.copiar(
                  produtos: [
                    ..._m.produtos,
                    ItemCusto(
                      id: _novoId('prod'),
                      nome: 'Novo produto',
                      classificacao: ClassificacaoItem.condicional,
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Adicionar produto'),
            ),
            dica: diferentes > 0
                ? '$diferentes ${diferentes == 1 ? 'produto está' : 'produtos estão'}'
                      ' com preço diferente da última compra. "Atualizar custos '
                      'pelas compras" troca de uma vez e mostra antes quanto '
                      'muda cada composição.'
                : 'Ligue cada produto à Base de produtos ("Base") para o app '
                      'buscar o preço da última compra. Doses de exemplo: '
                      'confirme na bula.',
          ),
        ),
      ],
    );
  }

  Widget _materiais() {
    final c = _m.calculo;
    void trocar(ItemCusto n) =>
        widget.aoMudar(_m.copiar(materiais: _trocar(_m.materiais, n)));
    return _tabela(
      colunas: const [
        ('Item', null),
        ('Classificação', 120),
        ('Valor por visita (R\$)', 140),
        ('Incluir', 70),
        ('', 40),
      ],
      linhas: [
        for (final i in _m.materiais)
          [
            _nome(i, trocar),
            Center(child: EtiquetaClassificacao(i.classificacao)),
            Center(child: _num(i.valor, (v) => trocar(i.copiar(valor: v)))),
            _incluir(i, trocar),
            _apagar(
              i,
              () => widget.aoMudar(
                _m.copiar(
                  materiais: [
                    for (final x in _m.materiais)
                      if (x.id != i.id) x,
                  ],
                ),
              ),
            ),
          ],
      ],
      rodape: [
        const Text(
          'TOTAL POR VISITA',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(),
        ValorCalculado(formatarNumero(c.materiaisPorVisita), largura: 140),
        const SizedBox(),
        const SizedBox(),
      ],
      botaoNovo: OutlinedButton.icon(
        onPressed: () => widget.aoMudar(
          _m.copiar(
            materiais: [
              ..._m.materiais,
              ItemCusto(id: _novoId('mat'), nome: 'Novo material'),
            ],
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Novo material'),
      ),
      dica: 'Consumo pequeno que se repete em toda visita de manutenção.',
    );
  }
}
