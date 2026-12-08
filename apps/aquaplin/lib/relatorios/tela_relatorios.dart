import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../estoque/estoque_cliente.dart' show EtiquetaSituacaoEstoque;
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Relatórios → Consumo de produtos (documento, itens 9.6 e 9.7). Só para o
/// administrador (permissão restrita de relatórios de consumo).
class TelaRelatoriosConsumo extends ConsumerStatefulWidget {
  const TelaRelatoriosConsumo({super.key});

  @override
  ConsumerState<TelaRelatoriosConsumo> createState() =>
      _TelaRelatoriosConsumoState();
}

class _TelaRelatoriosConsumoState extends ConsumerState<TelaRelatoriosConsumo> {
  List<(String, String)> _clientes = const [];
  String? _clienteId;
  RelatorioConsumo? _relatorio;
  String? _produtoId;
  List<Comparacao>? _comparativo;
  Object? _erro;
  bool _carregando = true;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoRelatorios get _servico => ref.read(servicoRelatoriosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    try {
      final clientes = await _servico.clientesComEstoque(_executor);
      final r = await _servico.consumo(_executor, clienteId: _clienteId);
      final produtoId = r.produtos.any((p) => p.produto.id == _produtoId)
          ? _produtoId
          : r.produtos.firstOrNull?.produto.id;
      final comp = produtoId == null
          ? null
          : await _servico.comparativo(
              _executor,
              produtoId,
              clienteId: _clienteId,
            );
      if (!mounted) return;
      setState(() {
        _clientes = clientes;
        _relatorio = r;
        _produtoId = produtoId;
        _comparativo = comp;
        _erro = null;
        _carregando = false;
      });
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _erro = e;
          _carregando = false;
        });
      }
    }
  }

  Future<void> _escolherProduto(String id) async {
    setState(() => _produtoId = id);
    final comp = await _servico.comparativo(
      _executor,
      id,
      clienteId: _clienteId,
    );
    if (mounted) setState(() => _comparativo = comp);
  }

  @override
  Widget build(BuildContext context) {
    final r = _relatorio;
    final selecionado = r?.produtos
        .where((p) => p.produto.id == _produtoId)
        .firstOrNull;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Relatórios de consumo de produtos',
        icone: Icons.bar_chart_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 360,
                  child: DropdownButtonFormField<String?>(
                    key: const ValueKey('relatorios.cliente'),
                    initialValue: _clienteId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Cliente'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todos os clientes'),
                      ),
                      for (final (id, nome) in _clientes)
                        DropdownMenuItem(value: id, child: Text(nome)),
                    ],
                    onChanged: (v) {
                      _clienteId = v;
                      _carregar();
                    },
                  ),
                ),
                const Text(
                  'Consumo = produtos aplicados nos serviços (saídas de '
                  'aplicação). Cada produto na sua unidade. Visível só '
                  'para o administrador.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_erro != null)
              Text('$_erro', style: const TextStyle(color: CoresAquaplin.erro))
            else if (r == null || _carregando && r.produtos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (r.produtos.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Ainda não há consumo registrado nos últimos 12 meses. '
                  'Os relatórios aparecem quando houver produtos aplicados.',
                  key: ValueKey('relatorios.vazio'),
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              ),
              _Reposicoes(itens: r.reposicoes),
            ] else ...[
              Secao(
                titulo: 'Produtos mais e menos consumidos (últimos 12 meses)',
                child: _TabelaProdutos(
                  produtos: r.produtos,
                  selecionado: _produtoId,
                  aoEscolher: _escolherProduto,
                ),
              ),
              if (selecionado != null) ...[
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, limites) {
                    final grafico = Secao(
                      titulo:
                          'Evolução do consumo — '
                          '${selecionado.produto.descricao}',
                      child: _Evolucao(consumo: selecionado, meses: r.meses),
                    );
                    final comparativo = Secao(
                      titulo:
                          'Comparativo — ${selecionado.produto.produto.nome}',
                      child: _Comparativo(
                        itens: _comparativo,
                        unidade: selecionado.unidade,
                      ),
                    );
                    if (limites.maxWidth < 1000) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          grafico,
                          const SizedBox(height: 10),
                          comparativo,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: grafico),
                        const SizedBox(width: 10),
                        Expanded(flex: 4, child: comparativo),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, limites) {
                  final repor = _Reposicoes(itens: r.reposicoes);
                  final variacao = _MaiorVariacao(produtos: r.maiorVariacao);
                  if (limites.maxWidth < 1000) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [repor, const SizedBox(height: 10), variacao],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: repor),
                      const SizedBox(width: 10),
                      Expanded(flex: 4, child: variacao),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _cab = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: CoresAquaplin.marinho,
);
const _cinza = TextStyle(fontSize: 12, color: CoresAquaplin.textoSecundario);

Widget _celula(Widget filho, int flex) => Expanded(
  flex: flex,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    child: filho,
  ),
);

Text _t(String s, {TextStyle? estilo, TextAlign? alinhar}) =>
    Text(s, textAlign: alinhar, style: estilo ?? const TextStyle(fontSize: 13));

/// Médias com no máximo 2 casas (ex.: 4,18 kg).
String _media(double v, String unidade) =>
    formatarQuantidade(arredondar(v, 2), unidade);

String _pct(double? v) {
  if (v == null) return '—';
  final s = formatarNumero(v.abs(), casas: 1);
  if (v > 0) return '+$s%';
  if (v < 0) return '−$s%';
  return '0%';
}

class _TabelaProdutos extends StatelessWidget {
  const _TabelaProdutos({
    required this.produtos,
    required this.selecionado,
    required this.aoEscolher,
  });

  final List<ConsumoProduto> produtos;
  final String? selecionado;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: const Color(0xFFE8EEF8),
          child: Row(
            children: [
              _celula(_t('#', estilo: _cab), 1),
              _celula(_t('Produto', estilo: _cab), 7),
              _celula(_t('Média mensal', estilo: _cab), 3),
              _celula(_t('Últimos 12 meses', estilo: _cab), 3),
              _celula(_t('Mês atual (até hoje)', estilo: _cab), 3),
              _celula(_t('Variação entre meses', estilo: _cab), 3),
            ],
          ),
        ),
        for (final (i, p) in produtos.indexed)
          InkWell(
            key: ValueKey('relatorios.produto.${p.produto.produto.nome}'),
            onTap: () => aoEscolher(p.produto.id),
            child: Container(
              decoration: BoxDecoration(
                color: p.produto.id == selecionado
                    ? const Color(0xFFF1F5FC)
                    : null,
                border: const Border(
                  top: BorderSide(color: CoresAquaplin.borda),
                ),
              ),
              child: Row(
                children: [
                  _celula(_t('${i + 1}', estilo: _cinza), 1),
                  _celula(
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.produto.descricao,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (produtos.length > 1 && i == 0)
                          const _Marca('mais consumido'),
                        if (produtos.length > 1 && i == produtos.length - 1)
                          const _Marca('menos consumido'),
                      ],
                    ),
                    7,
                  ),
                  _celula(
                    _t(
                      p.mediaMensal == null
                          ? 'Ainda sem mês inteiro'
                          : '${_media(p.mediaMensal!, p.unidade)}/mês',
                      estilo: p.mediaMensal == null ? _cinza : null,
                    ),
                    3,
                  ),
                  _celula(_t(formatarQuantidade(p.total12Meses, p.unidade)), 3),
                  _celula(
                    _t(
                      formatarQuantidade(
                        p.mensal[Mes.de(p.hoje)] ?? 0,
                        p.unidade,
                      ),
                    ),
                    3,
                  ),
                  _celula(
                    _t(
                      p.variacao == null
                          ? '—'
                          : '${formatarNumero(p.variacao!, casas: 0)}%',
                    ),
                    3,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: const Color(0xFFE6EEF9),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      texto,
      style: const TextStyle(fontSize: 11, color: CoresAquaplin.medio),
    ),
  );
}

/// Gráfico de barras do consumo mensal (uma série, uma cor). Passe o mouse
/// sobre a barra para ver o valor; o maior e o menor mês já vêm rotulados.
class _Evolucao extends StatelessWidget {
  const _Evolucao({required this.consumo, required this.meses});

  final ConsumoProduto consumo;
  final List<Mes> meses;

  @override
  Widget build(BuildContext context) {
    final c = consumo;
    final maior = c.mesMaior;
    final menor = c.mesMenor;
    final valores = c.mensal.values;
    final topo = valores.isEmpty
        ? 1.0
        : valores.reduce((a, b) => a > b ? a : b).clamp(0.001, double.infinity);
    const altura = 170.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: altura + 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, m) in meses.indexed)
                Expanded(
                  child: _Barra(
                    key: ValueKey('relatorios.barra.${m.rotulo}'),
                    mes: m,
                    valor: c.mensal[m],
                    unidade: c.unidade,
                    altura: altura,
                    topo: topo,
                    atual: m == Mes.de(c.hoje),
                    mostrarAno: i == 0 || m.mes == 1,
                    rotular:
                        (maior != null && m == maior.key) ||
                        (menor != null && m == menor.key),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            _Indicador(
              'Mês de maior consumo',
              maior == null
                  ? 'precisa de 2 meses inteiros'
                  : '${maior.key.rotulo} · ${formatarQuantidade(maior.value, c.unidade)}',
            ),
            _Indicador(
              'Mês de menor consumo',
              menor == null
                  ? 'precisa de 2 meses inteiros'
                  : '${menor.key.rotulo} · ${formatarQuantidade(menor.value, c.unidade)}',
            ),
            _Indicador(
              'Consumo médio mensal',
              c.mediaMensal == null
                  ? 'ainda sem mês inteiro'
                  : _media(c.mediaMensal!, c.unidade),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Dados desde ${formatarData(c.inicioDados)}. O mês atual (barra '
          'mais clara) conta até hoje e fica fora da média.',
          style: _cinza,
        ),
      ],
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({
    super.key,
    required this.mes,
    required this.valor,
    required this.unidade,
    required this.altura,
    required this.topo,
    required this.atual,
    required this.mostrarAno,
    required this.rotular,
  });

  final Mes mes;
  final double? valor;
  final String unidade;
  final double altura;
  final double topo;
  final bool atual;
  final bool mostrarAno;
  final bool rotular;

  @override
  Widget build(BuildContext context) {
    final v = valor;
    final h = v == null
        ? 0.0
        : (v / topo * altura).clamp(v > 0 ? 2.0 : 0.0, altura).toDouble();
    return Tooltip(
      message: v == null
          ? '${mes.rotulo}: sem dados (antes do início)'
          : '${mes.rotulo}: ${formatarQuantidade(v, unidade)}'
                '${atual ? ' (até hoje)' : ''}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (rotular && v != null)
              Text(
                formatarQuantidade(v),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: CoresAquaplin.marinho,
                ),
              ),
            Container(
              height: h,
              constraints: const BoxConstraints(maxWidth: 28),
              decoration: BoxDecoration(
                color: atual ? CoresAquaplin.claro : CoresAquaplin.medio,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
            Container(height: 1, color: CoresAquaplin.borda),
            const SizedBox(height: 4),
            Text(v == null ? '·' : mes.rotulo.substring(0, 3), style: _cinza),
            Text(
              mostrarAno ? '${mes.ano}' : '',
              style: const TextStyle(
                fontSize: 10,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$rotulo: ', style: _cinza),
        TextSpan(
          text: valor,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _Comparativo extends StatelessWidget {
  const _Comparativo({required this.itens, required this.unidade});

  final List<Comparacao>? itens;
  final String unidade;

  @override
  Widget build(BuildContext context) {
    final lista = itens;
    if (lista == null) return const Center(child: CircularProgressIndicator());
    String q(double? v) =>
        v == null ? 'Dados insuficientes' : formatarQuantidade(v, unidade);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: const Color(0xFFE8EEF8),
          child: Row(
            children: [
              _celula(_t('Período', estilo: _cab), 4),
              _celula(_t('Consumo', estilo: _cab), 3),
              _celula(_t('Antes', estilo: _cab), 3),
              _celula(_t('Diferença', estilo: _cab), 3),
              _celula(_t('%', estilo: _cab), 2),
            ],
          ),
        ),
        for (final c in lista)
          DecoratedBox(
            key: ValueKey('comparativo.${c.periodo.name}'),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CoresAquaplin.borda)),
            ),
            child: Row(
              children: [
                _celula(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _t(
                        c.periodo.nome,
                        estilo: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        c.mediaMensal == null
                            ? 'desde ${formatarData(c.inicio)}'
                            : 'média ${_media(c.mediaMensal!, unidade)}/mês',
                        style: _cinza,
                      ),
                    ],
                  ),
                  4,
                ),
                _celula(
                  _t(q(c.atual), estilo: c.atual == null ? _cinza : null),
                  3,
                ),
                _celula(
                  _t(q(c.anterior), estilo: c.anterior == null ? _cinza : null),
                  3,
                ),
                _celula(
                  _t(
                    c.diferenca == null
                        ? '—'
                        : '${c.diferenca! > 0 ? '+' : ''}'
                              '${formatarQuantidade(c.diferenca!, unidade)}',
                  ),
                  3,
                ),
                _celula(
                  _t(
                    _pct(c.percentual),
                    estilo: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: (c.percentual ?? 0) > 0
                          ? CoresAquaplin.alerta
                          : (c.percentual ?? 0) < 0
                          ? CoresAquaplin.sucesso
                          : null,
                    ),
                  ),
                  2,
                ),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Cada período inclui o mês atual (até hoje) e é comparado com o '
            'mesmo número de meses logo antes. Sem registros cobrindo o '
            'período inteiro, aparece "Dados insuficientes".',
            style: _cinza,
          ),
        ),
      ],
    );
  }
}

class _Reposicoes extends ConsumerWidget {
  const _Reposicoes({required this.itens});

  final List<ReposicaoNecessaria> itens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Secao(
      titulo: 'Produtos que precisam de reposição',
      child: itens.isEmpty
          ? const Text(
              'Nenhum produto precisando de reposição.',
              style: TextStyle(color: CoresAquaplin.textoSecundario),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: const Color(0xFFE8EEF8),
                  child: Row(
                    children: [
                      _celula(_t('Cliente', estilo: _cab), 4),
                      _celula(_t('Produto', estilo: _cab), 5),
                      _celula(_t('Estoque atual', estilo: _cab), 3),
                      _celula(_t('Dura mais', estilo: _cab), 3),
                      _celula(_t('Situação', estilo: _cab), 3),
                    ],
                  ),
                ),
                for (final r in itens)
                  InkWell(
                    onTap: () => ref
                        .read(paginaAtivaProvider.notifier)
                        .abrirCliente(r.clienteId),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: CoresAquaplin.borda),
                        ),
                      ),
                      child: Row(
                        children: [
                          _celula(_t(r.clienteNome), 4),
                          _celula(_t(r.linha.produto.descricao), 5),
                          _celula(
                            _t(
                              formatarQuantidade(
                                r.linha.atual,
                                r.linha.unidade,
                              ),
                            ),
                            3,
                          ),
                          _celula(
                            _t(
                              r.linha.saldoEmMeses == null
                                  ? '—'
                                  : '${formatarNumero(r.linha.saldoEmMeses!, casas: 1)} mês(es)',
                            ),
                            3,
                          ),
                          _celula(
                            Align(
                              alignment: Alignment.centerLeft,
                              child: EtiquetaSituacaoEstoque(r.linha.situacao),
                            ),
                            3,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _MaiorVariacao extends StatelessWidget {
  const _MaiorVariacao({required this.produtos});

  final List<ConsumoProduto> produtos;

  @override
  Widget build(BuildContext context) {
    return Secao(
      titulo: 'Produtos com maior variação de consumo',
      child: produtos.isEmpty
          ? const Text(
              'Precisa de pelo menos 3 meses inteiros de consumo.',
              style: TextStyle(color: CoresAquaplin.textoSecundario),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in produtos.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(child: _t(p.produto.descricao)),
                        Text(
                          '${formatarNumero(p.variacao!, casas: 0)}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: CoresAquaplin.marinho,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Quanto maior o número, mais o consumo muda de um mês '
                    'para outro (0% = sempre igual).',
                    style: _cinza,
                  ),
                ),
              ],
            ),
    );
  }
}
