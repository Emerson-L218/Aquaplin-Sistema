import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'dialogos_estoque.dart';

/// Estoque de produtos do cliente, dentro da ficha: tabela com indicadores,
/// pendências, lançamentos e histórico de compras.
class SecaoEstoque extends ConsumerStatefulWidget {
  const SecaoEstoque({
    super.key,
    required this.clienteId,
    required this.clienteArquivado,
    this.aoAlterar,
    this.compras = false,
  });

  final String clienteId;
  final bool clienteArquivado;
  final VoidCallback? aoAlterar;

  /// Mostra a aba "Compras de produtos" (histórico de compras) em vez do
  /// estoque atual.
  final bool compras;

  @override
  ConsumerState<SecaoEstoque> createState() => _SecaoEstoqueState();
}

class _SecaoEstoqueState extends ConsumerState<SecaoEstoque> {
  List<LinhaEstoque>? _linhas;
  List<CompraDetalhe>? _compras;
  List<PendenciaDetalhe> _pendencias = const [];
  Object? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoEstoque get _servico => ref.read(servicoEstoqueProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final linhas = await _servico.estoqueDoCliente(
        _executor,
        widget.clienteId,
      );
      final compras = await _servico.compras(_executor, widget.clienteId);
      final pendencias = await _servico.pendencias(
        _executor,
        clienteId: widget.clienteId,
      );
      if (!mounted) return;
      setState(() {
        _linhas = linhas;
        _compras = compras;
        _pendencias = pendencias;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _avisar(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? CoresAquaplin.alerta : null,
      ),
    );
  }

  Future<void> _depois(String? mensagem, {bool alerta = false}) async {
    if (mensagem != null) _avisar(mensagem, erro: alerta);
    ref.read(versaoEstoqueProvider.notifier).alterou();
    await _carregar();
    widget.aoAlterar?.call();
  }

  Future<void> _compra() async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoCompra(clienteId: widget.clienteId),
    );
    if (ok == true) await _depois('Compra registrada e somada ao estoque.');
  }

  Future<void> _lancar(
    TipoLancamentoEstoque tipo, {
    ProdutoComCategoria? produto,
  }) async {
    final r = await showDialog<Object>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoLancamento(
        clienteId: widget.clienteId,
        tipo: tipo,
        produto: produto,
      ),
    );
    if (r == null) return;
    if (r is ResultadoSaida && r.gerouPendencia) {
      await _depois(
        'Saída registrada, mas passou do saldo. O estoque ficou em zero e a '
        'diferença virou uma pendência para o administrador.',
        alerta: true,
      );
    } else {
      await _depois(
        tipo == TipoLancamentoEstoque.saida
            ? 'Saída registrada.'
            : 'Entrada registrada.',
      );
    }
  }

  Future<void> _resolver(PendenciaDetalhe p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoPendencia(pendencia: p),
    );
    if (ok == true) await _depois('Pendência resolvida.');
  }

  Future<void> _abrirProduto(LinhaEstoque l) async {
    final alterou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoProdutoEstoque(
        clienteId: widget.clienteId,
        linha: l,
        clienteArquivado: widget.clienteArquivado,
      ),
    );
    if (alterou == true) await _depois(null);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final ativo = !widget.clienteArquivado;
    final linhas = _linhas;
    final compras = _compras;
    if (widget.compras) return _secaoCompras(sessao, compras);
    return Secao(
      titulo: 'Estoque de produtos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_erro != null)
            Text('$_erro', style: const TextStyle(color: CoresAquaplin.erro))
          else if (linhas == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (_pendencias.isNotEmpty)
              _AvisoPendencias(
                pendencias: _pendencias,
                aoResolver: sessao.pode(P.estoqueAjustar) ? _resolver : null,
              ),
            if (linhas.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Nenhum produto no estoque deste cliente. Comece pelo '
                  'estoque inicial (o que ele já tem) ou por uma compra.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              )
            else
              _TabelaEstoque(linhas: linhas, aoAbrir: _abrirProduto),
            if (ativo)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (sessao.pode(P.estoqueComprar))
                      FilledButton.icon(
                        key: const ValueKey('estoque.compra'),
                        onPressed: _compra,
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 18,
                        ),
                        label: const Text('Registrar compra'),
                      ),
                    if (sessao.pode(P.estoqueComprar))
                      OutlinedButton.icon(
                        key: const ValueKey('estoque.inicial'),
                        onPressed: () =>
                            _lancar(TipoLancamentoEstoque.estoqueInicial),
                        icon: const Icon(Icons.inventory_outlined, size: 18),
                        label: const Text('Estoque inicial'),
                      ),
                    if (sessao.pode(P.estoqueAplicar) ||
                        sessao.pode(P.estoqueAjustar))
                      OutlinedButton.icon(
                        key: const ValueKey('estoque.saida'),
                        onPressed: () => _lancar(TipoLancamentoEstoque.saida),
                        icon: const Icon(Icons.outbox_outlined, size: 18),
                        label: const Text('Lançar saída'),
                      ),
                    if (sessao.pode(P.estoqueComprar) ||
                        sessao.pode(P.estoqueAjustar))
                      OutlinedButton.icon(
                        key: const ValueKey('estoque.entrada'),
                        onPressed: () => _lancar(TipoLancamentoEstoque.entrada),
                        icon: const Icon(
                          Icons.move_to_inbox_outlined,
                          size: 18,
                        ),
                        label: const Text('Entrada avulsa'),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _secaoCompras(SessaoAtiva sessao, List<CompraDetalhe>? compras) {
    return Secao(
      titulo: 'Compras de produtos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_erro != null)
            Text('$_erro', style: const TextStyle(color: CoresAquaplin.erro))
          else if (compras == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (compras.isEmpty)
            const Text(
              'Nenhuma compra registrada.',
              style: TextStyle(color: CoresAquaplin.textoSecundario),
            )
          else
            _TabelaCompras(
              compras: compras,
              verValores: sessao.pode(P.estoqueValores),
            ),
          if (!widget.clienteArquivado && sessao.pode(P.estoqueComprar))
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FilledButton.icon(
                  key: const ValueKey('compras.registrar'),
                  onPressed: _compra,
                  icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                  label: const Text('Registrar compra'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvisoPendencias extends StatelessWidget {
  const _AvisoPendencias({required this.pendencias, required this.aoResolver});

  final List<PendenciaDetalhe> pendencias;
  final void Function(PendenciaDetalhe)? aoResolver;

  @override
  Widget build(BuildContext context) {
    final resolver = aoResolver;
    return Container(
      key: const ValueKey('estoque.pendencias'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        border: Border.all(color: CoresAquaplin.alerta),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: CoresAquaplin.alerta),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Saídas maiores que o saldo aguardam decisão do '
                  'administrador:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          for (final p in pendencias)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 32),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${p.produto.descricao}: '
                      '${MotivoMovimentacao.doCodigo(p.movimentacao.motivo).nome.toLowerCase()} de '
                      '${formatarQuantidade(p.movimentacao.quantidade, p.produto.produto.unidadeMedida)} '
                      'em ${formatarData(p.movimentacao.data)}, faltaram '
                      '${formatarQuantidade(p.pendencia.quantidadeExcedente, p.produto.produto.unidadeMedida)}.',
                    ),
                  ),
                  if (resolver != null)
                    TextButton(
                      key: ValueKey('estoque.resolver.${p.pendencia.id}'),
                      onPressed: () => resolver(p),
                      child: const Text('Resolver'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Cor e texto da situação do estoque.
class EtiquetaSituacaoEstoque extends StatelessWidget {
  const EtiquetaSituacaoEstoque(this.situacao, {super.key});

  final SituacaoEstoque situacao;

  @override
  Widget build(BuildContext context) {
    final cor = switch (situacao) {
      SituacaoEstoque.normal => CoresAquaplin.sucesso,
      SituacaoEstoque.vencendo => const Color(0xFF6D4C41),
      SituacaoEstoque.repor => CoresAquaplin.alerta,
      SituacaoEstoque.abaixoMinimo => CoresAquaplin.alerta,
      SituacaoEstoque.semEstoque => CoresAquaplin.erro,
      SituacaoEstoque.pendencia => CoresAquaplin.erro,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: .08),
        border: Border.all(color: cor.withValues(alpha: .6)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        situacao.nome,
        style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _TabelaEstoque extends StatelessWidget {
  const _TabelaEstoque({required this.linhas, required this.aoAbrir});

  final List<LinhaEstoque> linhas;
  final void Function(LinhaEstoque) aoAbrir;

  @override
  Widget build(BuildContext context) {
    String q(double? v, LinhaEstoque l) =>
        v == null ? '—' : formatarQuantidade(v, l.unidade);
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: limites.maxWidth),
          child: DataTable(
            key: const ValueKey('estoque.tabela'),
            showCheckboxColumn: false,
            columnSpacing: 14,
            horizontalMargin: 8,
            headingRowHeight: 40,
            dataRowMinHeight: 32,
            dataRowMaxHeight: 44,
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
            headingTextStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.marinho,
            ),
            columns: const [
              DataColumn(label: Text('Produto')),
              DataColumn(label: Text('Categoria')),
              DataColumn(label: Text('Estoque\ninicial'), numeric: true),
              DataColumn(label: Text('Comprado'), numeric: true),
              DataColumn(label: Text('Consumo\nno mês'), numeric: true),
              DataColumn(label: Text('Atual'), numeric: true),
              DataColumn(label: Text('Última\ncompra')),
              DataColumn(label: Text('Média\nmensal'), numeric: true),
              DataColumn(label: Text('Dura\n(meses)'), numeric: true),
              DataColumn(label: Text('Situação')),
              DataColumn(label: Text('Obs.')),
            ],
            rows: [
              for (final l in linhas)
                DataRow(
                  key: ValueKey('estoque.linha.${l.produto.produto.chave}'),
                  onSelectChanged: (_) => aoAbrir(l),
                  cells: [
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.produto.produto.nome,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              l.produto.produto.marca,
                              style: const TextStyle(
                                fontSize: 11,
                                color: CoresAquaplin.textoSecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DataCell(Text(l.produto.categoria.nome)),
                    DataCell(Text(q(l.estoqueInicial, l))),
                    DataCell(Text(q(l.comprado, l))),
                    DataCell(Text(q(l.consumidoMes, l))),
                    DataCell(
                      Text(
                        q(l.atual, l),
                        key: ValueKey(
                          'estoque.atual.${l.produto.produto.chave}',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    DataCell(
                      Text(
                        l.ultimaCompra == null
                            ? '—'
                            : formatarData(l.ultimaCompra!),
                      ),
                    ),
                    DataCell(
                      Tooltip(
                        message: l.consumoMedioMensal == null
                            ? 'Dados insuficientes (menos de 4 semanas)'
                            : 'Média real de aplicação por mês',
                        child: Text(q(l.consumoMedioMensal, l)),
                      ),
                    ),
                    DataCell(
                      Text(
                        l.saldoEmMeses == null
                            ? '—'
                            : formatarNumero(l.saldoEmMeses!, casas: 1),
                      ),
                    ),
                    DataCell(EtiquetaSituacaoEstoque(l.situacao)),
                    DataCell(
                      l.observacoes == null
                          ? const Text('')
                          : Tooltip(
                              message: l.observacoes!,
                              child: const Icon(
                                Icons.sticky_note_2_outlined,
                                size: 18,
                                color: CoresAquaplin.medio,
                              ),
                            ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabelaCompras extends StatelessWidget {
  const _TabelaCompras({required this.compras, required this.verValores});

  final List<CompraDetalhe> compras;
  final bool verValores;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: limites.maxWidth),
          child: DataTable(
            key: const ValueKey('estoque.compras'),
            showCheckboxColumn: false,
            columnSpacing: 18,
            horizontalMargin: 8,
            headingRowHeight: 32,
            dataRowMinHeight: 30,
            dataRowMaxHeight: 44,
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
            columns: [
              const DataColumn(label: Text('Data')),
              const DataColumn(label: Text('Produtos')),
              const DataColumn(label: Text('Fornecedor')),
              if (verValores)
                const DataColumn(label: Text('Valor'), numeric: true),
              const DataColumn(label: Text('Observações')),
            ],
            rows: [
              for (final c in compras)
                DataRow(
                  key: ValueKey('estoque.compra.${c.compra.id}'),
                  onSelectChanged: (_) => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        DialogoCompraDetalhe(compra: c, verValores: verValores),
                  ),
                  cells: [
                    DataCell(Text(formatarData(c.compra.data))),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Text(
                          c.itens
                              .map(
                                (i) =>
                                    '${i.produto.produto.nome} '
                                    '(${formatarQuantidade(i.item.quantidade, i.item.unidade)})',
                              )
                              .join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(Text(c.compra.fornecedor ?? '—')),
                    if (verValores)
                      DataCell(
                        Text(
                          c.compra.valorTotal == null
                              ? '—'
                              : formatarReais(c.compra.valorTotal!),
                        ),
                      ),
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          c.compra.observacoes ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detalhes de uma compra anterior, com saldo antes/depois e duração.
class DialogoCompraDetalhe extends StatelessWidget {
  const DialogoCompraDetalhe({
    super.key,
    required this.compra,
    required this.verValores,
  });

  final CompraDetalhe compra;
  final bool verValores;

  @override
  Widget build(BuildContext context) {
    final c = compra.compra;
    return AlertDialog(
      title: Text('Compra de ${formatarData(c.data)}'),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              LinhaInfo('Fornecedor', c.fornecedor ?? '—'),
              if (verValores)
                LinhaInfo(
                  'Valor total',
                  c.valorTotal == null ? '—' : formatarReais(c.valorTotal!),
                ),
              if (c.observacoes != null)
                LinhaInfo('Observações', c.observacoes!),
              const SizedBox(height: 10),
              for (final i in compra.itens)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(color: CoresAquaplin.borda),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        i.produto.descricao,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 18,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Quantidade: ${formatarQuantidade(i.item.quantidade, i.item.unidade)}',
                          ),
                          if (verValores && i.item.valorUnitario != null)
                            Text(
                              'Valor: ${formatarReais(i.item.valorUnitario!)} '
                              '/ ${i.item.unidade}',
                            ),
                          Text(
                            'Saldo anterior: '
                            '${formatarQuantidade(i.item.saldoAnterior, i.item.unidade)}',
                          ),
                          Text(
                            'Saldo após a compra: '
                            '${formatarQuantidade(i.item.saldoApos, i.item.unidade)}',
                          ),
                          if (i.item.validade != null)
                            Text('Validade: ${formatarData(i.item.validade!)}'),
                        ],
                      ),
                      if (i.lote case final lote?) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Restam ${formatarQuantidade(lote.restante, i.item.unidade)} '
                          'desta compra. ${lote.textoDuracao}',
                          style: const TextStyle(color: CoresAquaplin.medio),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

/// Detalhe de um produto no estoque do cliente: lotes com duração,
/// movimentações (estorno/correção pelo administrador) e mínimo/obs.
class DialogoProdutoEstoque extends ConsumerStatefulWidget {
  const DialogoProdutoEstoque({
    super.key,
    required this.clienteId,
    required this.linha,
    required this.clienteArquivado,
  });

  final String clienteId;
  final LinhaEstoque linha;
  final bool clienteArquivado;

  @override
  ConsumerState<DialogoProdutoEstoque> createState() =>
      _DialogoProdutoEstoqueState();
}

class _DialogoProdutoEstoqueState extends ConsumerState<DialogoProdutoEstoque> {
  List<LoteDetalhe>? _lotes;
  List<MovimentacaoDetalhe>? _movs;
  late final _minimo = TextEditingController(
    text: widget.linha.estoqueMinimo == null
        ? ''
        : formatarQuantidade(widget.linha.estoqueMinimo!),
  );
  late final _obs = TextEditingController(text: widget.linha.observacoes ?? '');
  bool _alterou = false;
  String? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoEstoque get _servico => ref.read(servicoEstoqueProvider);
  String get _produtoId => widget.linha.produto.id;
  String get _un => widget.linha.unidade;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _minimo.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final lotes = await _servico.lotes(_executor, widget.clienteId, _produtoId);
    final movs = await _servico.movimentacoes(
      _executor,
      widget.clienteId,
      produtoId: _produtoId,
    );
    if (mounted) {
      setState(() {
        _lotes = lotes;
        _movs = movs;
      });
    }
  }

  Future<void> _executar(Future<void> Function() acao) async {
    try {
      await acao();
      _alterou = true;
      setState(() => _erro = null);
      await _carregar();
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado catch (e) {
      setState(() => _erro = '$e');
    }
  }

  Future<void> _salvarItem() async {
    double? minimo;
    try {
      minimo = lerDecimal(_minimo.text);
    } on FormatException {
      setState(() => _erro = 'Estoque mínimo: digite só números.');
      return;
    }
    await _executar(
      () => _servico.definirItem(
        _executor,
        widget.clienteId,
        _produtoId,
        estoqueMinimo: minimo,
        observacoes: _obs.text,
      ),
    );
  }

  Future<void> _estornar(MovimentacaoDetalhe m) async {
    final motivo = await _pedirTexto(
      'Estornar lançamento',
      'O lançamento fica no histórico marcado como estornado e deixa de '
          'contar no saldo. Informe o motivo.',
      'Motivo *',
    );
    if (motivo == null) return;
    await _executar(
      () => _servico.estornar(_executor, m.movimentacao.id, motivo),
    );
  }

  Future<void> _corrigir(MovimentacaoDetalhe m) async {
    final texto = await _pedirTexto(
      'Corrigir quantidade',
      'A saída original é estornada e uma nova é lançada com a quantidade '
          'correta, ligada à original.',
      'Quantidade correta ($_un) *',
    );
    if (texto == null) return;
    double? q;
    try {
      q = lerDecimal(texto);
    } on FormatException {
      q = null;
    }
    if (q == null || q <= 0) {
      setState(() => _erro = 'Quantidade inválida.');
      return;
    }
    await _executar(
      () => _servico.corrigirSaida(_executor, m.movimentacao.id, q!),
    );
  }

  Future<String?> _pedirTexto(String titulo, String texto, String rotulo) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(texto),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('estoque.textoDialogo'),
                controller: c,
                autofocus: true,
                decoration: InputDecoration(labelText: rotulo),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const ValueKey('estoque.confirmarDialogo'),
            onPressed: () {
              if (c.text.trim().isNotEmpty) Navigator.of(ctx).pop(c.text);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    ).whenComplete(c.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final ajustar = sessao.pode(P.estoqueAjustar) && !widget.clienteArquivado;
    final editarItem =
        sessao.pode(P.estoqueComprar) && !widget.clienteArquivado;
    final l = widget.linha;
    final lotes = _lotes;
    final movs = _movs;
    return AlertDialog(
      title: Text(l.produto.descricao),
      content: SizedBox(
        width: 820,
        height: 520,
        child: lotes == null || movs == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 24,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Atual: ${formatarQuantidade(l.atual, _un)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Média mensal: ${l.consumoMedioMensal == null ? 'dados insuficientes' : formatarQuantidade(l.consumoMedioMensal!, _un)}',
                        ),
                        Text(
                          'Saldo para: ${l.saldoEmMeses == null ? '—' : '${formatarNumero(l.saldoEmMeses!, casas: 1)} meses'}',
                        ),
                        Text(
                          'Próxima validade: ${l.proximaValidade == null ? '—' : formatarData(l.proximaValidade!)}',
                        ),
                      ],
                    ),
                    if (_erro != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _erro!,
                          style: const TextStyle(color: CoresAquaplin.erro),
                        ),
                      ),
                    const SizedBox(height: 12),
                    const _Titulo('Entradas (lotes) — saem pelo FIFO'),
                    for (final lote in lotes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 90,
                              child: Text(formatarData(lote.lote.dataEntrada)),
                            ),
                            SizedBox(
                              width: 130,
                              child: Text(_origem(lote.lote.origem)),
                            ),
                            SizedBox(
                              width: 170,
                              child: Text(
                                '${formatarQuantidade(lote.lote.quantidadeInicial, _un)} · '
                                'restam ${formatarQuantidade(lote.restante, _un)}',
                              ),
                            ),
                            Expanded(
                              child: Text(
                                lote.textoDuracao,
                                style: TextStyle(
                                  color: lote.estornado
                                      ? CoresAquaplin.textoSecundario
                                      : CoresAquaplin.medio,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    const _Titulo('Movimentações'),
                    for (final m in movs)
                      _LinhaMovimentacao(
                        mov: m,
                        unidade: _un,
                        aoEstornar: ajustar && !m.estornada
                            ? () => _estornar(m)
                            : null,
                        aoCorrigir: ajustar && !m.estornada && !m.entrada
                            ? () => _corrigir(m)
                            : null,
                      ),
                    const SizedBox(height: 12),
                    const _Titulo('Controle'),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 170,
                          child: TextField(
                            key: const ValueKey('estoque.minimo'),
                            controller: _minimo,
                            enabled: editarItem,
                            decoration: InputDecoration(
                              labelText: 'Estoque mínimo',
                              suffixText: _un,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('estoque.observacoes'),
                            controller: _obs,
                            enabled: editarItem,
                            decoration: const InputDecoration(
                              labelText: 'Observações',
                            ),
                          ),
                        ),
                        if (editarItem) ...[
                          const SizedBox(width: 10),
                          FilledButton(
                            key: const ValueKey('estoque.salvarItem'),
                            onPressed: _salvarItem,
                            child: const Text('Salvar'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_alterou),
          child: const Text('Fechar'),
        ),
      ],
    );
  }

  static String _origem(String o) => switch (o) {
    'ESTOQUE_INICIAL' => 'Estoque inicial',
    'COMPRA' => 'Compra',
    'REPOSICAO' => 'Reposição',
    _ => 'Ajuste',
  };
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        texto,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: CoresAquaplin.marinho,
        ),
      ),
    );
  }
}

class _LinhaMovimentacao extends StatelessWidget {
  const _LinhaMovimentacao({
    required this.mov,
    required this.unidade,
    required this.aoEstornar,
    required this.aoCorrigir,
  });

  final MovimentacaoDetalhe mov;
  final String unidade;
  final VoidCallback? aoEstornar;
  final VoidCallback? aoCorrigir;

  @override
  Widget build(BuildContext context) {
    final m = mov.movimentacao;
    final cor = mov.estornada
        ? CoresAquaplin.textoSecundario
        : mov.entrada
        ? CoresAquaplin.sucesso
        : CoresAquaplin.erro;
    final estilo = TextStyle(
      color: mov.estornada ? CoresAquaplin.textoSecundario : null,
      decoration: mov.estornada ? TextDecoration.lineThrough : null,
    );
    return Padding(
      key: ValueKey('estoque.mov.${m.id}'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(formatarData(m.data), style: estilo)),
          SizedBox(width: 130, child: Text(mov.motivo.nome, style: estilo)),
          SizedBox(
            width: 90,
            child: Text(
              '${mov.entrada ? '+' : '−'}${formatarQuantidade(m.quantidade, unidade)}',
              style: estilo.copyWith(color: cor, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              [
                if (mov.usuarioNome != null) mov.usuarioNome!,
                if (mov.estornada) 'estornado: ${m.motivoEstorno ?? ''}',
                if (m.observacoes != null) m.observacoes!,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ),
          if (aoCorrigir != null)
            IconButton(
              tooltip: 'Corrigir quantidade',
              onPressed: aoCorrigir,
              icon: const Icon(Icons.edit_outlined, size: 16),
            ),
          if (aoEstornar != null)
            IconButton(
              key: ValueKey('estoque.estornar.${m.id}'),
              tooltip: 'Estornar',
              onPressed: aoEstornar,
              icon: const Icon(Icons.undo, size: 16),
            ),
        ],
      ),
    );
  }
}
