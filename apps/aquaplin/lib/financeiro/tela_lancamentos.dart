import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'detalhe_lancamento.dart';
import 'dialogo_lancamento.dart';

/// Financeiro › Lançamentos: receitas e despesas (uma linha por parcela),
/// com entradas e saídas em colunas separadas. Serve também como contas a
/// pagar e a receber (filtro "Em aberto" / "Vencidas").
class TelaLancamentos extends ConsumerStatefulWidget {
  const TelaLancamentos({super.key});

  @override
  ConsumerState<TelaLancamentos> createState() => _TelaLancamentosState();
}

class _TelaLancamentosState extends ConsumerState<TelaLancamentos> {
  DateTime _mes = inicioDoMes(DateTime.now());
  bool _todosOsMeses = false;
  CampoDataFiltro _campo = CampoDataFiltro.vencimento;
  TipoLancamento? _tipo;
  FiltroSituacao _situacao = FiltroSituacao.todas;
  ClassificacaoDespesa? _classificacao;
  Escolha? _cliente;
  Escolha? _fornecedor;
  final _texto = TextEditingController();

  List<LinhaFinanceira>? _linhas;
  Object? _erro;
  int _versaoCarregada = -1;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  FiltroLancamentos get _filtro => FiltroLancamentos(
    tipo: _tipo,
    de: _todosOsMeses ? null : _mes,
    ate: _todosOsMeses
        ? null
        : somarMeses(_mes, 1, dia: 1).subtract(const Duration(days: 1)),
    campoData: _campo,
    situacao: _situacao,
    clienteId: _cliente?.id,
    fornecedorId: _fornecedor?.id,
    classificacao: _classificacao,
    texto: _texto.text,
  );

  Future<void> _carregar() async {
    try {
      final r = await ref
          .read(servicoFinanceiroProvider)
          .pesquisar(ref.read(sessaoProvider)!.usuarioId, _filtro);
      if (mounted) {
        setState(() {
          _linhas = r;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _mudou(VoidCallback f) {
    setState(f);
    _carregar();
  }

  Future<void> _lancar(TipoLancamento tipo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: tipo),
    );
    if (ok == true && mounted) {
      mostrarAviso(
        context,
        tipo == TipoLancamento.despesa
            ? 'Despesa lançada.'
            : 'Receita lançada.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final sessao = ref.watch(sessaoProvider)!;
    return AtalhosLancamento(
      ativo: sessao.pode(P.financeiroLancar),
      aoLancar: _lancar,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Painel(
          titulo: 'Lançamentos · contas a pagar e a receber',
          icone: Icons.receipt_long_outlined,
          preencher: true,
          acoes: [
            if (sessao.pode(P.financeiroLancar)) ...[
              _BotaoCabecalho(
                chave: 'lancamentos.receita',
                icone: Icons.add_circle_outline,
                texto: 'Lançar receita (F2)',
                onPressed: () => _lancar(TipoLancamento.receita),
              ),
              const SizedBox(width: 6),
              _BotaoCabecalho(
                chave: 'lancamentos.despesa',
                icone: Icons.remove_circle_outline,
                texto: 'Lançar despesa (F3)',
                onPressed: () => _lancar(TipoLancamento.despesa),
              ),
            ],
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filtros(),
              const SizedBox(height: 8),
              if (_linhas != null) _Resumo(linhas: _linhas!),
              const SizedBox(height: 8),
              Expanded(child: _tabela()),
            ],
          ),
        ),
      ),
    );
  }

  /// Agilidade: pagar ou receber direto da lista, sem abrir o detalhe.
  Future<void> _quitar(LinhaFinanceira l) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoBaixa(parcela: l.parcela, tipo: l.tipo),
    );
    if (ok == true) ref.read(versaoFinanceiroProvider.notifier).alterou();
  }

  Widget _celulaAcao(LinhaFinanceira l, bool podeLancar) {
    if (l.parcela.faturaId != null) {
      return Text(
        'Fatura ${mesAno(l.parcela.vencimento)}',
        style: const TextStyle(
          fontSize: 12,
          color: CoresAquaplin.textoSecundario,
        ),
      );
    }
    final ativo =
        !l.cancelado &&
        l.lancamento.aprovacao != AprovacaoLancamento.recusado.codigo;
    if (!podeLancar || !ativo || l.emAberto <= 0) return const SizedBox();
    return TextButton(
      key: ValueKey('lancamentos.quitar.${l.parcela.id}'),
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: () => _quitar(l),
      child: Text(l.tipo == TipoLancamento.receita ? 'Receber' : 'Pagar'),
    );
  }

  Widget _filtros() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!_todosOsMeses)
              SeletorMes(mes: _mes, aoMudar: (m) => _mudou(() => _mes = m)),
            FilterChip(
              label: const Text('Todos os meses'),
              selected: _todosOsMeses,
              onSelected: (v) => _mudou(() => _todosOsMeses = v),
            ),
            SegmentedButton<CampoDataFiltro>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: CampoDataFiltro.vencimento,
                  label: Text('Por vencimento'),
                ),
                ButtonSegment(
                  value: CampoDataFiltro.competencia,
                  label: Text('Por competência'),
                ),
              ],
              selected: {_campo},
              onSelectionChanged: (s) => _mudou(() => _campo = s.first),
            ),
            SegmentedButton<TipoLancamento?>(
              key: const ValueKey('lancamentos.tipo'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: null, label: Text('Tudo')),
                ButtonSegment(
                  value: TipoLancamento.receita,
                  label: Text('Receitas'),
                ),
                ButtonSegment(
                  value: TipoLancamento.despesa,
                  label: Text('Despesas'),
                ),
              ],
              selected: {_tipo},
              onSelectionChanged: (s) => _mudou(() => _tipo = s.first),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<FiltroSituacao>(
                key: const ValueKey('lancamentos.situacao'),
                initialValue: _situacao,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Situação'),
                items: [
                  for (final s in FiltroSituacao.values)
                    DropdownMenuItem(value: s, child: Text(s.nome)),
                ],
                onChanged: (v) => _mudou(() => _situacao = v!),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<ClassificacaoDespesa?>(
                initialValue: _classificacao,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Classificação'),
                items: [
                  const DropdownMenuItem<ClassificacaoDespesa?>(
                    value: null,
                    child: Text('Todas'),
                  ),
                  for (final c in ClassificacaoDespesa.values)
                    DropdownMenuItem(value: c, child: Text(c.nome)),
                ],
                onChanged: (v) => _mudou(() => _classificacao = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CampoBusca(
                rotulo: 'Cliente',
                valor: _cliente,
                buscar: (t) => buscarClientes(ref, t),
                aoEscolher: (e) => _mudou(() => _cliente = e),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CampoBusca(
                rotulo: 'Fornecedor',
                valor: _fornecedor,
                buscar: (t) => buscarFornecedores(ref, t),
                aoEscolher: (e) => _mudou(() => _fornecedor = e),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const ValueKey('lancamentos.texto'),
                controller: _texto,
                decoration: const InputDecoration(
                  labelText: 'Procurar',
                  hintText: 'Descrição, finalidade, nº…',
                  suffixIcon: Icon(Icons.search, size: 18),
                ),
                onSubmitted: (_) => _carregar(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tabela() {
    if (_erro != null) return Text('Não foi possível carregar: $_erro');
    final linhas = _linhas;
    if (linhas == null) return const Center(child: CircularProgressIndicator());
    if (linhas.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum lançamento neste filtro.',
          style: TextStyle(color: CoresAquaplin.textoSecundario),
        ),
      );
    }
    final hoje = DateTime.now();
    final podeLancar = ref.read(sessaoProvider)!.pode(P.financeiroLancar);
    const cab = TextStyle(fontWeight: FontWeight.w700, fontSize: 12);
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: limites.maxWidth),
            child: DataTable(
              key: const ValueKey('lancamentos.tabela'),
              showCheckboxColumn: false,
              headingRowHeight: 34,
              dataRowMinHeight: 32,
              dataRowMaxHeight: 44,
              columnSpacing: 14,
              headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
              columns: [
                DataColumn(
                  label: Text(
                    _campo == CampoDataFiltro.vencimento
                        ? 'Vencimento'
                        : 'Competência',
                    style: cab,
                  ),
                ),
                const DataColumn(label: Text('Nº', style: cab)),
                const DataColumn(label: Text('Descrição', style: cab)),
                const DataColumn(label: Text('Categoria', style: cab)),
                const DataColumn(
                  label: Text('Cliente / Fornecedor', style: cab),
                ),
                const DataColumn(label: Text('Parcela', style: cab)),
                const DataColumn(
                  label: Text('Entradas (R\$)', style: cab),
                  numeric: true,
                ),
                const DataColumn(
                  label: Text('Saídas (R\$)', style: cab),
                  numeric: true,
                ),
                const DataColumn(label: Text('Situação', style: cab)),
                const DataColumn(label: Text('Ação', style: cab)),
              ],
              rows: [
                for (final l in linhas)
                  DataRow(
                    onSelectChanged: (_) =>
                        abrirDetalheLancamento(context, l.lancamento.id),
                    cells: [
                      DataCell(
                        Text(
                          _campo == CampoDataFiltro.vencimento
                              ? formatarData(l.parcela.vencimento)
                              : mesAno(l.parcela.competencia),
                        ),
                      ),
                      DataCell(Text('${l.lancamento.numero ?? '—'}')),
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: Text(
                            l.lancamento.descricao,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              decoration: l.cancelado
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          [?l.categoria, ?l.subcategoria].join(' › '),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            l.cliente ?? l.fornecedor ?? '—',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      DataCell(
                        Text('${l.parcela.numero}/${l.parcela.totalParcelas}'),
                      ),
                      DataCell(
                        Text(
                          l.tipo == TipoLancamento.receita
                              ? formatarCentavos(l.parcela.valor)
                              : '—',
                          style: const TextStyle(
                            color: CoresAquaplin.sucesso,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          l.tipo == TipoLancamento.despesa
                              ? formatarCentavos(l.parcela.valor)
                              : '—',
                          style: const TextStyle(
                            color: CoresAquaplin.erro,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(() {
                        final (t, c) = situacaoParcela(l, hoje);
                        return EtiquetaSituacao(t, c);
                      }()),
                      DataCell(_celulaAcao(l, podeLancar)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Totais da lista (sem contar cancelados, recusados e aguardando).
class _Resumo extends StatelessWidget {
  const _Resumo({required this.linhas});

  final List<LinhaFinanceira> linhas;

  @override
  Widget build(BuildContext context) {
    var entradas = 0, saidas = 0, emAberto = 0, aguardando = 0;
    for (final l in linhas) {
      if (l.cancelado ||
          l.lancamento.aprovacao == AprovacaoLancamento.recusado.codigo) {
        continue;
      }
      if (l.lancamento.aprovacao == AprovacaoLancamento.aguardando.codigo) {
        aguardando += l.parcela.valor;
        continue;
      }
      if (l.tipo == TipoLancamento.receita) {
        entradas += l.parcela.valor;
      } else {
        saidas += l.parcela.valor;
      }
      emAberto += l.emAberto * (l.tipo == TipoLancamento.receita ? 1 : -1);
    }
    return Wrap(
      spacing: 10,
      runSpacing: 6,
      children: [
        _Total('Entradas', entradas, CoresAquaplin.sucesso),
        _Total('Saídas', saidas, CoresAquaplin.erro),
        _Total(
          'Diferença',
          entradas - saidas,
          entradas >= saidas ? CoresAquaplin.marinho : CoresAquaplin.erro,
        ),
        _Total(
          'Em aberto (a receber − a pagar)',
          emAberto,
          CoresAquaplin.medio,
        ),
        if (aguardando > 0)
          _Total('Aguardando aprovação', aguardando, CoresAquaplin.alerta),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '${linhas.length} linha(s)',
            style: const TextStyle(color: CoresAquaplin.textoSecundario),
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rotulo,
            style: const TextStyle(
              fontSize: 11,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          Text(
            formatarDinheiro(valor),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoCabecalho extends StatelessWidget {
  const _BotaoCabecalho({
    required this.chave,
    required this.icone,
    required this.texto,
    required this.onPressed,
  });

  final String chave;
  final IconData icone;
  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: ValueKey(chave),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        visualDensity: VisualDensity.compact,
      ),
      onPressed: onPressed,
      icon: Icon(icone, size: 18),
      label: Text(texto),
    );
  }
}
