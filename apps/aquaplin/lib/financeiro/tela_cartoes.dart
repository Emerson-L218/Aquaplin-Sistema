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

/// Financeiro › Cartões e faturas: cartões da empresa, limite usado,
/// faturas (atual, futuras, fechadas, pagas) e pagamento da fatura.
class TelaCartoes extends ConsumerStatefulWidget {
  const TelaCartoes({super.key});

  @override
  ConsumerState<TelaCartoes> createState() => _TelaCartoesState();
}

class _TelaCartoesState extends ConsumerState<TelaCartoes> {
  List<ResumoCartao>? _cartoes;
  String? _selecionado;
  bool _inativos = false;
  Object? _erro;
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  Future<void> _carregar() async {
    try {
      final r = await ref
          .read(servicoFinanceiroProvider)
          .resumoCartoes(_u, incluirInativos: _inativos);
      if (!mounted) return;
      setState(() {
        _cartoes = r;
        _erro = null;
        if (!r.any((c) => c.cartao.id == _selecionado)) {
          _selecionado = r.firstOrNull?.cartao.id;
        }
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _editarCartao([CartaoCreditoRow? c]) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoCartao(existente: c),
    );
    if (ok == true && mounted) {
      mostrarAviso(context, c == null ? 'Cartão cadastrado.' : 'Cartão salvo.');
    }
  }

  Future<void> _lancarCompra() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          const DialogoLancamento(tipo: TipoLancamento.despesa, noCartao: true),
    );
    if (ok == true && mounted) mostrarAviso(context, 'Compra lançada.');
  }

  Future<void> _lancar(TipoLancamento tipo) async {
    if (tipo == TipoLancamento.despesa) return _lancarCompra();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: tipo),
    );
    if (ok == true && mounted) mostrarAviso(context, 'Receita lançada.');
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final sessao = ref.watch(sessaoProvider)!;
    final cartoes = _cartoes;
    final sel = cartoes?.where((c) => c.cartao.id == _selecionado).firstOrNull;
    return AtalhosLancamento(
      ativo: sessao.pode(P.financeiroLancar),
      aoLancar: _lancar,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Painel(
          titulo: 'Cartões de crédito e faturas',
          icone: Icons.credit_card,
          preencher: true,
          acoes: [
            if (sessao.pode(P.financeiroLancar) &&
                (cartoes?.isNotEmpty ?? false))
              TextButton.icon(
                key: const ValueKey('cartoes.compra'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: _lancarCompra,
                icon: const Icon(Icons.add_shopping_cart, size: 18),
                label: const Text('Lançar compra no cartão (F8)'),
              ),
            if (sessao.pode(P.financeiroContas))
              TextButton.icon(
                key: const ValueKey('cartoes.novo'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: _editarCartao,
                icon: const Icon(Icons.add_card, size: 18),
                label: const Text('Novo cartão'),
              ),
          ],
          child: _erro != null
              ? Text('Não foi possível carregar: $_erro')
              : cartoes == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _inativos,
                          onChanged: (v) {
                            setState(() => _inativos = v ?? false);
                            _carregar();
                          },
                        ),
                        const Text('Mostrar cartões desativados'),
                      ],
                    ),
                    if (cartoes.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Nenhum cartão cadastrado. O administrador cadastra '
                          'em "Novo cartão": nome, dia de fechamento, dia de '
                          'vencimento e a conta que paga a fatura.',
                          style: TextStyle(
                            color: CoresAquaplin.textoSecundario,
                          ),
                        ),
                      )
                    else ...[
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final c in cartoes)
                            _CartaoResumo(
                              resumo: c,
                              selecionado: c.cartao.id == _selecionado,
                              aoTocar: () =>
                                  setState(() => _selecionado = c.cartao.id),
                              aoEditar: sessao.pode(P.financeiroContas)
                                  ? () => _editarCartao(c.cartao)
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (sel != null) Expanded(child: _Faturas(resumo: sel)),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _CartaoResumo extends StatelessWidget {
  const _CartaoResumo({
    required this.resumo,
    required this.selecionado,
    required this.aoTocar,
    this.aoEditar,
  });

  final ResumoCartao resumo;
  final bool selecionado;
  final VoidCallback aoTocar;
  final VoidCallback? aoEditar;

  @override
  Widget build(BuildContext context) {
    final c = resumo.cartao;
    final atual = resumo.atual;
    const pequeno = TextStyle(fontSize: 12);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: ValueKey('cartoes.cartao.${c.id}'),
        onTap: aoTocar,
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selecionado ? const Color(0xFFE6EEF9) : Colors.white,
            border: Border.all(
              color: selecionado ? CoresAquaplin.marinho : CoresAquaplin.borda,
              width: selecionado ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.credit_card, color: CoresAquaplin.marinho),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      c.finalDigitos == null
                          ? c.nome
                          : '${c.nome} · final ${c.finalDigitos}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!c.ativo)
                    const EtiquetaSituacao(
                      'Desativado',
                      CoresAquaplin.textoSecundario,
                    ),
                  if (aoEditar != null)
                    IconButton(
                      tooltip: 'Editar cartão',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      onPressed: aoEditar,
                    ),
                ],
              ),
              Text(
                [
                  ?c.instituicao,
                  'fecha dia ${c.diaFechamento}',
                  'vence dia ${c.diaVencimento}',
                ].join(' · '),
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                atual == null
                    ? 'Fatura atual: nenhuma compra'
                    : 'Fatura atual (${mesAno(atual.fatura.referencia)}): '
                          '${formatarDinheiro(atual.total)}',
                style: pequeno,
              ),
              Text(
                'Comprometido: ${formatarDinheiro(resumo.comprometido)}'
                '${resumo.disponivel == null ? '' : ' · disponível ${formatarDinheiro(resumo.disponivel!)}'}',
                key: ValueKey('cartoes.comprometido.${c.id}'),
                style: pequeno,
              ),
              if (c.limite != null && c.limite! > 0) ...[
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (resumo.comprometido / c.limite!).clamp(0, 1),
                  color: resumo.comprometido > c.limite!
                      ? CoresAquaplin.erro
                      : CoresAquaplin.medio,
                  backgroundColor: CoresAquaplin.borda,
                ),
              ],
              if (resumo.contaPagamento != null)
                Text(
                  'Paga pela conta ${resumo.contaPagamento}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Color corDaFatura(SituacaoFatura s) => switch (s) {
  SituacaoFatura.paga => CoresAquaplin.sucesso,
  SituacaoFatura.vencida => CoresAquaplin.erro,
  SituacaoFatura.parcial || SituacaoFatura.fechada => CoresAquaplin.alerta,
  SituacaoFatura.aberta => CoresAquaplin.medio,
  SituacaoFatura.futura => CoresAquaplin.textoSecundario,
};

/// Tabela das faturas do cartão escolhido.
class _Faturas extends ConsumerWidget {
  const _Faturas({required this.resumo});

  final ResumoCartao resumo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podePagar = ref.watch(sessaoProvider)!.pode(P.financeiroLancar);
    final faturas = resumo.faturas.reversed.toList();
    if (faturas.isEmpty) {
      return const Text(
        'Ainda não há compras neste cartão.',
        style: TextStyle(color: CoresAquaplin.textoSecundario),
      );
    }
    const cab = TextStyle(fontWeight: FontWeight.w700, fontSize: 12);
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: limites.maxWidth),
            child: DataTable(
              key: const ValueKey('cartoes.faturas'),
              showCheckboxColumn: false,
              headingRowHeight: 34,
              dataRowMinHeight: 32,
              dataRowMaxHeight: 44,
              columnSpacing: 16,
              headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
              columns: const [
                DataColumn(label: Text('Fatura', style: cab)),
                DataColumn(label: Text('Fecha', style: cab)),
                DataColumn(label: Text('Vence', style: cab)),
                DataColumn(label: Text('Compras', style: cab), numeric: true),
                DataColumn(
                  label: Text('Total (R\$)', style: cab),
                  numeric: true,
                ),
                DataColumn(
                  label: Text('Pago (R\$)', style: cab),
                  numeric: true,
                ),
                DataColumn(
                  label: Text('Em aberto (R\$)', style: cab),
                  numeric: true,
                ),
                DataColumn(label: Text('Situação', style: cab)),
                DataColumn(label: Text('Ação', style: cab)),
              ],
              rows: [
                for (final f in faturas)
                  DataRow(
                    onSelectChanged: (_) => abrirFatura(context, f.fatura.id),
                    cells: [
                      DataCell(Text(mesAno(f.fatura.referencia))),
                      DataCell(Text(formatarData(f.fatura.fechamento))),
                      DataCell(Text(formatarData(f.fatura.vencimento))),
                      DataCell(Text('${f.quantidade}')),
                      DataCell(Text(formatarCentavos(f.total))),
                      DataCell(Text(formatarCentavos(f.pago))),
                      DataCell(
                        Text(
                          formatarCentavos(f.emAberto),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(
                        EtiquetaSituacao(
                          f.situacao.nome,
                          corDaFatura(f.situacao),
                        ),
                      ),
                      DataCell(
                        podePagar &&
                                f.emAberto > 0 &&
                                f.situacao != SituacaoFatura.futura
                            ? TextButton(
                                key: ValueKey(
                                  'cartoes.pagar.${mesAno(f.fatura.referencia)}',
                                ),
                                onPressed: () => pagarFatura(context, ref, f),
                                child: const Text('Pagar fatura'),
                              )
                            : const SizedBox(),
                      ),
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

/// Abre o detalhe da fatura: compras que caem nela e pagamentos.
Future<void> abrirFatura(BuildContext context, String faturaId) =>
    showDialog<void>(
      context: context,
      builder: (_) => DetalheFaturaDialogo(faturaId: faturaId),
    );

/// Pede data, valor e conta e paga a fatura. Devolve `true` se pagou.
Future<bool> pagarFatura(
  BuildContext context,
  WidgetRef ref,
  ResumoFatura f,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => DialogoPagarFatura(fatura: f),
  );
  if (ok == true) {
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    if (context.mounted) {
      mostrarAviso(
        context,
        'Fatura paga. As compras já estavam nas despesas: nada foi lançado '
        'em dobro.',
      );
    }
  }
  return ok == true;
}

class DetalheFaturaDialogo extends ConsumerStatefulWidget {
  const DetalheFaturaDialogo({super.key, required this.faturaId});

  final String faturaId;

  @override
  ConsumerState<DetalheFaturaDialogo> createState() =>
      _DetalheFaturaDialogoState();
}

class _DetalheFaturaDialogoState extends ConsumerState<DetalheFaturaDialogo> {
  DetalheFatura? _d;
  Object? _erro;

  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final d = await _fin.detalheFatura(_sessao.usuarioId, widget.faturaId);
      if (mounted) setState(() => _d = d);
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _estornar(PagamentoFaturaRow p) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Estornar pagamento de ${formatarDinheiro(p.valor)}',
      rotulo: 'Motivo do estorno *',
      explicacao:
          'As compras da fatura voltam a ficar em aberto. O pagamento '
          'continua guardado, marcado como estornado.',
      confirmar: 'Estornar',
    );
    if (motivo == null) return;
    try {
      await _fin.estornarPagamentoFatura(_sessao.usuarioId, p.id, motivo);
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      await _carregar();
      if (mounted) mostrarAviso(context, 'Pagamento estornado.');
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    final r = d?.resumo;
    return AlertDialog(
      title: Text(
        r == null
            ? 'Fatura'
            : 'Fatura de ${mesAno(r.fatura.referencia)} · ${r.cartao.nome}',
      ),
      content: SizedBox(
        width: 820,
        height: 520,
        child: _erro != null
            ? Text('Não foi possível abrir: $_erro')
            : d == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(child: _corpo(d)),
      ),
      actions: [
        if (r != null &&
            r.emAberto > 0 &&
            r.situacao != SituacaoFatura.futura &&
            _sessao.pode(P.financeiroLancar))
          FilledButton(
            key: const ValueKey('fatura.pagar'),
            onPressed: () async {
              if (await pagarFatura(context, ref, r)) await _carregar();
            },
            child: const Text('Pagar fatura'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }

  Widget _corpo(DetalheFatura d) {
    final r = d.resumo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EtiquetaSituacao(r.situacao.nome, corDaFatura(r.situacao)),
            Text('Fecha ${formatarData(r.fatura.fechamento)}'),
            Text('Vence ${formatarData(r.fatura.vencimento)}'),
            Text(
              'Total ${formatarDinheiro(r.total)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text('Pago ${formatarDinheiro(r.pago)}'),
            Text('Em aberto ${formatarDinheiro(r.emAberto)}'),
          ],
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Compras nesta fatura (${d.linhas.length})',
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                if (d.linhas.isEmpty)
                  const Text(
                    'Nenhuma compra.',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  ),
                for (final l in d.linhas)
                  ListTile(
                    dense: true,
                    onTap: () =>
                        abrirDetalheLancamento(context, l.lancamento.id),
                    title: Text(
                      l.lancamento.descricao,
                      style: TextStyle(
                        decoration: l.cancelado
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      [
                        formatarNumeroLancamento(l.lancamento.numero),
                        'compra de ${formatarData(l.lancamento.dataOperacao)}',
                        'parcela ${l.parcela.numero}/${l.parcela.totalParcelas}',
                        ?l.categoria,
                        ?(l.cliente ?? l.fornecedor),
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatarDinheiro(l.parcela.valor)),
                        const SizedBox(width: 8),
                        () {
                          final (t, c) = situacaoParcela(l, DateTime.now());
                          return EtiquetaSituacao(t, c);
                        }(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Pagamentos da fatura (${d.pagamentos.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.pagamentos.isEmpty)
                const Text(
                  'Nenhum pagamento registrado.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              for (final p in d.pagamentos)
                Row(
                  children: [
                    Icon(
                      p.estornadoEm == null ? Icons.check : Icons.undo,
                      size: 16,
                      color: p.estornadoEm == null
                          ? CoresAquaplin.sucesso
                          : CoresAquaplin.textoSecundario,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        [
                          '${formatarDinheiro(p.valor)} em '
                              '${formatarData(p.data)}',
                          ?d.nomes['conta:${p.id}'],
                          if (d.nomes['usuario:${p.id}'] != null)
                            'por ${d.nomes['usuario:${p.id}']}',
                          if (p.estornadoEm != null)
                            'ESTORNADO: ${p.motivoEstorno ?? ''}',
                        ].join(' · '),
                        style: TextStyle(
                          decoration: p.estornadoEm == null
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                    if (p.estornadoEm == null &&
                        _sessao.pode(P.financeiroLancar))
                      TextButton(
                        onPressed: () => _estornar(p),
                        child: const Text('Estornar'),
                      ),
                  ],
                ),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'O pagamento da fatura só quita as compras acima (saída do '
                  'banco no dia do pagamento). Ele não é uma despesa nova.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pagamento da fatura (total já preenchido; parte também é aceita).
class DialogoPagarFatura extends ConsumerStatefulWidget {
  const DialogoPagarFatura({super.key, required this.fatura});

  final ResumoFatura fatura;

  @override
  ConsumerState<DialogoPagarFatura> createState() => _DialogoPagarFaturaState();
}

class _DialogoPagarFaturaState extends ConsumerState<DialogoPagarFatura> {
  final _form = GlobalKey<FormState>();
  late final _valor = TextEditingController(
    text: formatarCentavos(widget.fatura.emAberto),
  );
  late final _data = TextEditingController(
    text: formatarData(
      DateTime.now().isAfter(widget.fatura.fatura.vencimento)
          ? DateTime.now()
          : widget.fatura.fatura.vencimento,
    ),
  );
  final _obs = TextEditingController();
  List<ContaFinanceiraRow> _contas = const [];
  late String? _contaId = widget.fatura.cartao.contaPagamentoId;
  String? _erro;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(servicoFinanceiroProvider)
        .contas(ref.read(sessaoProvider)!.usuarioId)
        .then((c) {
          if (mounted) setState(() => _contas = c);
        });
  }

  @override
  void dispose() {
    _valor.dispose();
    _data.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .pagarFatura(
            ref.read(sessaoProvider)!.usuarioId,
            widget.fatura.fatura.id,
            data: lerData(_data.text)!,
            valor: lerReais(_valor.text)!,
            contaId: _contaId,
            observacoes: _obs.text,
          );
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para esta ação.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fatura;
    return AlertDialog(
      title: Text(
        'Pagar fatura de ${mesAno(f.fatura.referencia)} · ${f.cartao.nome}',
      ),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Em aberto: ${formatarDinheiro(f.emAberto)} · vence '
                '${formatarData(f.fatura.vencimento)}',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('pagarFatura.valor'),
                      controller: _valor,
                      decoration: const InputDecoration(
                        labelText: 'Valor pago (R\$) *',
                      ),
                      validator: validarReais,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CampoData(
                      controller: _data,
                      rotulo: 'Data do pagamento',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _contaId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Conta de onde saiu o dinheiro',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('—'),
                  ),
                  for (final c in _contas)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.nome)),
                ],
                onChanged: (v) => setState(() => _contaId = v),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _obs,
                decoration: const InputDecoration(labelText: 'Observações'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Isto não cria despesa nova: só quita as compras da fatura, '
                'das mais antigas para as mais novas.',
                style: TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              if (_erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _erro!,
                    style: const TextStyle(color: CoresAquaplin.erro),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('pagarFatura.confirmar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Pagar'),
        ),
      ],
    );
  }
}

/// Cadastro ou alteração de um cartão (só administrador).
class DialogoCartao extends ConsumerStatefulWidget {
  const DialogoCartao({super.key, this.existente});

  final CartaoCreditoRow? existente;

  @override
  ConsumerState<DialogoCartao> createState() => _DialogoCartaoState();
}

class _DialogoCartaoState extends ConsumerState<DialogoCartao> {
  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.existente?.nome);
  late final _instituicao = TextEditingController(
    text: widget.existente?.instituicao,
  );
  late final _final = TextEditingController(
    text: widget.existente?.finalDigitos,
  );
  late final _limite = TextEditingController(
    text: widget.existente?.limite == null
        ? ''
        : formatarCentavos(widget.existente!.limite!),
  );
  late final _fecha = TextEditingController(
    text: '${widget.existente?.diaFechamento ?? ''}',
  );
  late final _vence = TextEditingController(
    text: '${widget.existente?.diaVencimento ?? ''}',
  );
  List<ContaFinanceiraRow> _contas = const [];
  late String? _contaId = widget.existente?.contaPagamentoId;
  late bool _ativo = widget.existente?.ativo ?? true;
  String? _erro;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(servicoFinanceiroProvider)
        .contas(ref.read(sessaoProvider)!.usuarioId)
        .then((c) {
          if (!mounted) return;
          setState(() {
            _contas = c;
            // Agilidade: sugere a primeira conta bancária.
            _contaId ??= c
                .where((x) => x.tipo == TipoConta.banco.codigo)
                .firstOrNull
                ?.id;
          });
        });
  }

  @override
  void dispose() {
    for (final c in [_nome, _instituicao, _final, _limite, _fecha, _vence]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validarDia(String? v) {
    final n = int.tryParse(v ?? '');
    return n == null || n < 1 || n > 31 ? 'De 1 a 31' : null;
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .salvarCartao(
            ref.read(sessaoProvider)!.usuarioId,
            DadosCartao(
              nome: _nome.text,
              instituicao: _instituicao.text,
              finalDigitos: _final.text,
              limite: lerReais(_limite.text),
              diaFechamento: int.parse(_fecha.text),
              diaVencimento: int.parse(_vence.text),
              contaPagamentoId: _contaId,
              ativo: _ativo,
            ),
            id: widget.existente?.id,
          );
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para esta ação.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 10);
    return AlertDialog(
      title: Text(widget.existente == null ? 'Novo cartão' : 'Editar cartão'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('cartao.nome'),
                  controller: _nome,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nome do cartão *',
                    hintText: 'Ex.: Cartão empresa',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Informe o nome' : null,
                ),
                espaco,
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _instituicao,
                        decoration: const InputDecoration(
                          labelText: 'Banco / instituição',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('cartao.final'),
                        controller: _final,
                        maxLength: 4,
                        decoration: const InputDecoration(
                          labelText: '4 últimos números',
                          counterText: '',
                        ),
                      ),
                    ),
                  ],
                ),
                espaco,
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('cartao.fecha'),
                        controller: _fecha,
                        decoration: const InputDecoration(
                          labelText: 'Dia do fechamento *',
                        ),
                        validator: _validarDia,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('cartao.vence'),
                        controller: _vence,
                        decoration: const InputDecoration(
                          labelText: 'Dia do vencimento *',
                        ),
                        validator: _validarDia,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _limite,
                        decoration: const InputDecoration(
                          labelText: 'Limite (R\$)',
                        ),
                        validator: (v) => validarReais(v, obrigatorio: false),
                      ),
                    ),
                  ],
                ),
                espaco,
                DropdownButtonFormField<String?>(
                  key: ValueKey('cartao.conta.$_contaId'),
                  initialValue: _contaId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Conta que paga a fatura',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('—'),
                    ),
                    for (final c in _contas)
                      DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.nome),
                      ),
                  ],
                  onChanged: (v) => setState(() => _contaId = v),
                ),
                if (widget.existente != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cartão ativo'),
                    value: _ativo,
                    onChanged: (v) => setState(() => _ativo = v),
                  ),
                const SizedBox(height: 6),
                const Text(
                  'Compras a partir do dia do fechamento vão para a fatura '
                  'seguinte. Nunca digite o número inteiro do cartão.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
                if (_erro != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _erro!,
                      style: const TextStyle(color: CoresAquaplin.erro),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('cartao.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
