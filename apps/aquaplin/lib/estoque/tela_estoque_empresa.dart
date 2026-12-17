import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'seletor_produto.dart';

/// Abre a janela "Abrir arquivo" para escolher o XML da nota fiscal. Os
/// testes substituem por um arquivo fixo.
final escolherNfeProvider = Provider<Future<List<int>?> Function()>(
  (ref) => () async {
    final arquivo = await FilePicker.pickFile(
      dialogTitle: 'Escolha o arquivo XML da nota fiscal (NF-e)',
      type: FileType.custom,
      allowedExtensions: ['xml'],
    );
    final caminho = arquivo?.path;
    if (caminho == null) return null;
    return File(caminho).readAsBytes();
  },
);

double? _lerQtd(String texto) => lerDecimal(texto);

/// Produtos › Estoque da AquaPlin e compras: o depósito da empresa, as
/// compras de fornecedor (com ou sem o XML da nota), as entregas aos
/// clientes, o que foi aplicado direto nas OS e as compras antigas dos
/// clientes.
class TelaEstoqueEmpresa extends ConsumerStatefulWidget {
  const TelaEstoqueEmpresa({super.key});

  @override
  ConsumerState<TelaEstoqueEmpresa> createState() => _TelaEstoqueEmpresaState();
}

class _TelaEstoqueEmpresaState extends ConsumerState<TelaEstoqueEmpresa> {
  List<LinhaEstoqueEmpresa> _linhas = const [];
  List<MovimentacaoEmpresaDetalhe> _movs = const [];
  List<CompraEmpresaDetalhe> _compras = const [];
  int _comprasClientes = 0;
  bool _soComSaldo = true;
  final _texto = TextEditingController();
  Object? _erro;
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final linhas = await _fin.estoqueEmpresa(
        _u,
        texto: _texto.text,
        soComSaldo: _soComSaldo,
      );
      final movs = await _fin.movimentacoesEmpresa(_u, limite: 200);
      final compras = await _fin.comprasEmpresa(_u);
      var antigas = 0;
      try {
        antigas = (await _fin.comprasDeClientesSemDecisao(_u)).length;
      } on AcessoNegado {
        antigas = 0;
      }
      if (!mounted) return;
      setState(() {
        _linhas = linhas;
        _movs = movs;
        _compras = compras;
        _comprasClientes = antigas;
        _erro = null;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _alterou() => ref.read(versaoFinanceiroProvider.notifier).alterou();

  Future<void> _novaCompra({PreviaNfe? previa}) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoCompraEmpresa(previa: previa),
    );
    if (ok == true) _alterou();
  }

  Future<void> _importarXml() async {
    final bytes = await ref.read(escolherNfeProvider)();
    if (bytes == null || !mounted) return;
    try {
      final previa = await _fin.previaNfe(_u, bytes);
      if (!mounted) return;
      if (previa.compraExistente case final c?) {
        mostrarAviso(
          context,
          'Esta nota fiscal já foi lançada em ${formatarData(c.data)}. '
          'Nada foi repetido.',
        );
        return;
      }
      await _novaCompra(previa: previa);
    } on Object catch (e) {
      if (mounted) {
        mostrarErro(context, e is ErroLeituraNfe ? ErroRegra(e.mensagem) : e);
      }
    }
  }

  Future<void> _movimentar(LinhaEstoqueEmpresa l, AcaoDeposito acao) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoMovimentoEmpresa(linha: l, acao: acao),
    );
    if (ok == true) _alterou();
  }

  Future<void> _comprasDosClientes() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const DialogoComprasClientes(),
    );
    if (ok == true) _alterou();
  }

  Future<void> _cancelarCompra(CompraEmpresaDetalhe c) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Cancelar compra',
      rotulo: 'Motivo',
      explicacao:
          'A despesa desta compra é cancelada e os produtos saem do '
          'depósito (precisam ainda estar lá). Se ela já foi paga, '
          'estorne o pagamento antes, no Financeiro.',
      confirmar: 'Cancelar compra',
    );
    if (motivo == null) return;
    try {
      await _fin.cancelarCompraEmpresa(_u, c.compra.id, motivo);
      _alterou();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final total = _linhas.fold<int>(0, (s, l) => s + l.valorEmEstoque);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Estoque da AquaPlin (depósito) e compras',
        icone: Icons.warehouse_outlined,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('empresa.xml'),
            onPressed: _importarXml,
            icon: const Icon(Icons.upload_file, color: Colors.white),
            label: const Text(
              'Importar nota (XML)',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('empresa.novaCompra'),
            onPressed: _novaCompra,
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            label: const Text(
              'Nova compra',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: _erro != null
            ? Text('Não foi possível carregar: $_erro')
            : DefaultTabController(
                length: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_comprasClientes > 0)
                      Container(
                        key: const ValueKey('empresa.avisoAntigas'),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: CoresAquaplin.alerta.withValues(alpha: 0.08),
                          border: Border.all(color: CoresAquaplin.alerta),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: CoresAquaplin.alerta,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$_comprasClientes compra(s) do estoque dos '
                                'clientes ainda sem dizer quem pagou. As que a '
                                'AquaPlin pagou viram despesa no Financeiro.',
                              ),
                            ),
                            OutlinedButton(
                              key: const ValueKey('empresa.antigas'),
                              onPressed: _comprasDosClientes,
                              child: const Text('Ver compras dos clientes'),
                            ),
                          ],
                        ),
                      ),
                    const TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelColor: CoresAquaplin.marinho,
                      tabs: [
                        Tab(text: 'Produtos no depósito'),
                        Tab(text: 'Movimentações'),
                        Tab(text: 'Compras de fornecedor'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _produtos(total),
                          _movimentacoes(),
                          _listaCompras(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _produtos(int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: TextField(
                controller: _texto,
                decoration: const InputDecoration(
                  labelText: 'Procurar produto',
                  suffixIcon: Icon(Icons.search, size: 18),
                ),
                onSubmitted: (_) => _carregar(),
              ),
            ),
            FilterChip(
              label: const Text('Só com saldo'),
              selected: _soComSaldo,
              onSelected: (v) {
                setState(() => _soComSaldo = v);
                _carregar();
              },
            ),
            Text(
              'Valor em estoque (custo): ${formatarDinheiro(total)}',
              key: const ValueKey('empresa.valorTotal'),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: CoresAquaplin.marinho,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _linhas.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum produto no depósito. Lance uma compra de '
                    'fornecedor em "Nova compra" ou "Importar nota (XML)".',
                  ),
                )
              : SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 34,
                      dataRowMinHeight: 34,
                      dataRowMaxHeight: 44,
                      columns: const [
                        DataColumn(label: Text('Produto')),
                        DataColumn(label: Text('Saldo'), numeric: true),
                        DataColumn(label: Text('Custo médio'), numeric: true),
                        DataColumn(label: Text('Valor'), numeric: true),
                        DataColumn(label: Text('Última compra')),
                        DataColumn(label: Text('Validade')),
                        DataColumn(label: Text('')),
                      ],
                      rows: [
                        for (final l in _linhas)
                          DataRow(
                            key: ValueKey('empresa.linha.${l.produto.id}'),
                            cells: [
                              DataCell(Text(l.produto.descricao)),
                              DataCell(
                                Text(
                                  formatarQuantidade(l.saldo, l.unidade),
                                  key: ValueKey(
                                    'empresa.saldo.${l.produto.id}',
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${formatarDinheiro(l.custoMedio)}/${l.unidade}',
                                ),
                              ),
                              DataCell(
                                Text(formatarDinheiro(l.valorEmEstoque)),
                              ),
                              DataCell(
                                Text(
                                  l.ultimaCompra == null
                                      ? '–'
                                      : formatarData(l.ultimaCompra!),
                                ),
                              ),
                              DataCell(
                                Text(
                                  l.proximaValidade == null
                                      ? '–'
                                      : formatarData(l.proximaValidade!),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final a in AcaoDeposito.values)
                                      IconButton(
                                        key: ValueKey(
                                          'empresa.${a.name}.${l.produto.id}',
                                        ),
                                        tooltip: a.dica,
                                        icon: Icon(a.icone, size: 18),
                                        onPressed:
                                            a != AcaoDeposito.ajustar &&
                                                l.saldo <= 0
                                            ? null
                                            : () => _movimentar(l, a),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _movimentacoes() {
    if (_movs.isEmpty) {
      return const Center(child: Text('Nenhuma movimentação ainda.'));
    }
    return ListView.separated(
      itemCount: _movs.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = _movs[i];
        final entrada = m.mov.quantidade > 0;
        final destino = [
          if (m.cliente != null) m.cliente!,
          if (m.numeroOs != null) m.numeroOs!,
          if (m.fornecedor != null && entrada) m.fornecedor!,
          if (m.mov.observacoes != null) m.mov.observacoes!,
        ].join(' · ');
        return ListTile(
          dense: true,
          leading: Icon(
            entrada ? Icons.south_west : Icons.north_east,
            color: entrada ? CoresAquaplin.sucesso : CoresAquaplin.erro,
          ),
          title: Text('${m.motivo.nome}: ${m.produto}'),
          subtitle: Text(
            [
              formatarData(m.mov.data),
              if (destino.isNotEmpty) destino,
              if (m.usuario != null) 'por ${m.usuario}',
            ].join(' · '),
          ),
          trailing: Text(
            '${entrada ? '+' : ''}${formatarQuantidade(m.mov.quantidade)}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: entrada ? CoresAquaplin.sucesso : CoresAquaplin.erro,
            ),
          ),
        );
      },
    );
  }

  Widget _listaCompras() {
    if (_compras.isEmpty) {
      return const Center(child: Text('Nenhuma compra de fornecedor ainda.'));
    }
    return ListView.separated(
      itemCount: _compras.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final c = _compras[i];
        final l = c.lancamento;
        return ListTile(
          key: ValueKey('empresa.compra.${c.compra.id}'),
          dense: true,
          title: Text(
            [
              formatarData(c.compra.data),
              c.fornecedor ?? 'Sem fornecedor',
              if (c.compra.numeroNota != null) 'NF ${c.compra.numeroNota}',
            ].join(' · '),
            style: c.cancelada
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          subtitle: Text(
            [
              for (final (item, nome) in c.itens)
                '$nome ${formatarQuantidade(item.quantidade)}',
              if (l != null) formatarNumeroLancamento(l.numero),
              if (c.cancelada) 'CANCELADA',
            ].join(' · '),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatarDinheiro(c.compra.valorTotal),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (!c.cancelada)
                IconButton(
                  key: ValueKey('empresa.cancelar.${c.compra.id}'),
                  tooltip: 'Cancelar compra lançada por engano',
                  icon: const Icon(Icons.block, size: 18),
                  onPressed: () => _cancelarCompra(c),
                ),
            ],
          ),
        );
      },
    );
  }
}

enum AcaoDeposito {
  transferir(
    'Entregar ao cliente (vai para o estoque dele)',
    Icons.local_shipping_outlined,
  ),
  aplicar('Aplicar direto numa OS', Icons.water_drop_outlined),
  ajustar('Ajuste de contagem ou perda', Icons.tune);

  const AcaoDeposito(this.dica, this.icone);
  final String dica;
  final IconData icone;
}

/// Entregar ao cliente, aplicar numa OS ou ajustar o saldo.
class DialogoMovimentoEmpresa extends ConsumerStatefulWidget {
  const DialogoMovimentoEmpresa({
    super.key,
    required this.linha,
    required this.acao,
  });

  final LinhaEstoqueEmpresa linha;
  final AcaoDeposito acao;

  @override
  ConsumerState<DialogoMovimentoEmpresa> createState() =>
      _DialogoMovimentoEmpresaState();
}

class _DialogoMovimentoEmpresaState
    extends ConsumerState<DialogoMovimentoEmpresa> {
  final _form = GlobalKey<FormState>();
  final _qtd = TextEditingController();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _obs = TextEditingController();
  Escolha? _cliente;
  Escolha? _os;
  bool _entrada = false;
  bool _perda = false;
  bool _salvando = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void dispose() {
    _qtd.dispose();
    _data.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<List<Escolha>> _buscarOs(String texto) async => [
    for (final o in await _fin.buscarOs(_u, texto, limite: 15))
      Escolha(o.servico.id, o.rotulo),
  ];

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final q = _lerQtd(_qtd.text)!;
    final data = lerData(_data.text);
    final l = widget.linha;
    setState(() => _salvando = true);
    try {
      switch (widget.acao) {
        case AcaoDeposito.transferir:
          if (_cliente == null) throw ErroRegra('Escolha o cliente.');
          await _fin.transferirParaCliente(
            _u,
            produtoId: l.produto.id,
            clienteId: _cliente!.id,
            quantidade: q,
            data: data,
            observacoes: _obs.text,
          );
        case AcaoDeposito.aplicar:
          if (_os == null) throw ErroRegra('Escolha a Ordem de Serviço.');
          await _fin.aplicarNaOs(
            _u,
            produtoId: l.produto.id,
            servicoId: _os!.id,
            quantidade: q,
            observacoes: _obs.text,
          );
        case AcaoDeposito.ajustar:
          await _fin.ajustarEstoqueEmpresa(
            _u,
            produtoId: l.produto.id,
            quantidade: _entrada ? q : -q,
            perda: !_entrada && _perda,
            justificativa: _obs.text,
            data: data,
          );
      }
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.linha;
    final titulo = switch (widget.acao) {
      AcaoDeposito.transferir => 'Entregar ao cliente',
      AcaoDeposito.aplicar => 'Aplicar direto numa OS',
      AcaoDeposito.ajustar => 'Ajustar o estoque da AquaPlin',
    };
    return AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l.produto.descricao} · no depósito: '
                '${formatarQuantidade(l.saldo, l.unidade)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (widget.acao == AcaoDeposito.transferir) ...[
                CampoBusca(
                  key: const ValueKey('mov.cliente'),
                  rotulo: 'Cliente *',
                  buscar: (t) => buscarClientes(ref, t),
                  valor: _cliente,
                  aoEscolher: (e) => setState(() => _cliente = e),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'O produto entra no estoque do cliente. Não é despesa '
                    'nova: o custo foi lançado na compra.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ),
              ],
              if (widget.acao == AcaoDeposito.aplicar) ...[
                CampoBusca(
                  key: const ValueKey('mov.os'),
                  rotulo: 'Ordem de Serviço *',
                  dica: 'Número da OS ou nome do cliente',
                  buscar: _buscarOs,
                  valor: _os,
                  aoEscolher: (e) => setState(() => _os = e),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Sai do depósito sem passar pelo estoque do cliente.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ),
              ],
              if (widget.acao == AcaoDeposito.ajustar)
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('mov.saida'),
                      label: const Text('Tirar do estoque'),
                      selected: !_entrada,
                      onSelected: (_) => setState(() => _entrada = false),
                    ),
                    ChoiceChip(
                      key: const ValueKey('mov.entrada'),
                      label: const Text('Acrescentar'),
                      selected: _entrada,
                      onSelected: (_) => setState(() => _entrada = true),
                    ),
                    if (!_entrada)
                      FilterChip(
                        label: const Text('É perda'),
                        selected: _perda,
                        onSelected: (v) => setState(() => _perda = v),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('mov.qtd'),
                      controller: _qtd,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Quantidade *',
                        suffixText: l.unidade,
                      ),
                      validator: (v) {
                        final q = _lerQtd(v ?? '');
                        return q == null || q <= 0
                            ? 'Informe a quantidade'
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (widget.acao != AcaoDeposito.aplicar)
                    Expanded(
                      child: CampoData(controller: _data, rotulo: 'Data'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('mov.obs'),
                controller: _obs,
                decoration: InputDecoration(
                  labelText: widget.acao == AcaoDeposito.ajustar
                      ? 'Motivo do ajuste *'
                      : 'Observação',
                ),
                validator: (v) =>
                    widget.acao == AcaoDeposito.ajustar &&
                        (v ?? '').trim().isEmpty
                    ? 'Explique o motivo'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('mov.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}

enum _ModoPagamento { pagaAgora, aPagar, cartao }

class _ItemTela {
  _ItemTela({
    this.produto,
    String quantidade = '',
    String valor = '',
    this.descricaoNota,
  }) : qtd = TextEditingController(text: quantidade),
       valor = TextEditingController(text: valor);

  ProdutoComCategoria? produto;
  final TextEditingController qtd;
  final TextEditingController valor;
  final TextEditingController validade = TextEditingController();
  String? unidade;
  final String? descricaoNota;

  void dispose() {
    qtd.dispose();
    valor.dispose();
    validade.dispose();
  }

  int get subtotal {
    final q = _lerQtd(qtd.text) ?? 0;
    final v = lerReais(valor.text) ?? 0;
    return (q * v).round();
  }
}

/// Compra de fornecedor: preenchida à mão ou pelo XML da nota. Gera uma
/// despesa no Financeiro e a entrada no depósito.
class DialogoCompraEmpresa extends ConsumerStatefulWidget {
  const DialogoCompraEmpresa({super.key, this.previa});

  final PreviaNfe? previa;

  @override
  ConsumerState<DialogoCompraEmpresa> createState() =>
      _DialogoCompraEmpresaState();
}

class _DialogoCompraEmpresaState extends ConsumerState<DialogoCompraEmpresa> {
  final _form = GlobalKey<FormState>();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _nota = TextEditingController();
  final _total = TextEditingController();
  final _vencimento = TextEditingController();
  final _parcelas = TextEditingController(text: '1');
  final _itens = <_ItemTela>[];
  Escolha? _fornecedor;
  Escolha? _os;
  bool _aplicarNaOs = false;
  _ModoPagamento _modo = _ModoPagamento.pagaAgora;
  List<ContaFinanceiraRow> _contas = const [];
  List<FormaPagamentoRow> _formas = const [];
  List<CartaoCreditoRow> _cartoes = const [];
  String? _conta;
  String? _forma;
  String? _cartao;
  bool _salvando = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;
  NotaFiscalLida? get _nf => widget.previa?.nota;

  @override
  void initState() {
    super.initState();
    _preparar();
  }

  Future<void> _preparar() async {
    final contas = await _fin.contas(_u);
    final formas = await _fin.formasPagamento(_u);
    final cartoes = await _fin.cartoes(_u);
    final previa = widget.previa;
    final itens = <_ItemTela>[];
    if (previa != null) {
      final nf = previa.nota;
      _data.text = formatarData(nf.emissao ?? DateTime.now());
      _nota.text = nf.numero ?? '';
      _total.text = formatarCentavos(nf.valorTotal);
      if (previa.fornecedor case final f?) {
        _fornecedor = Escolha(f.id, f.nome);
      }
      if (nf.duplicatas.isNotEmpty) _modo = _ModoPagamento.aPagar;
      for (final (i, item) in nf.itens.indexed) {
        ProdutoComCategoria? produto;
        final s = previa.produtosSugeridos[i];
        if (s != null) {
          produto = await ref
              .read(servicoProdutosProvider)
              .produto(_u, s.produtoId);
        }
        itens.add(
          _ItemTela(
            produto: produto,
            quantidade: formatarQuantidade(item.quantidade),
            valor: formatarCentavos(item.valorUnitario),
            descricaoNota: item.descricao,
          ),
        );
      }
    } else {
      itens.add(_ItemTela());
    }
    if (!mounted) return;
    setState(() {
      _contas = contas;
      _formas = formas;
      _cartoes = cartoes;
      _conta = contas.firstOrNull?.id;
      _itens.addAll(itens);
    });
  }

  @override
  void dispose() {
    for (final c in [_data, _nota, _total, _vencimento, _parcelas]) {
      c.dispose();
    }
    for (final i in _itens) {
      i.dispose();
    }
    super.dispose();
  }

  int get _somaItens => _itens.fold(0, (s, i) => s + i.subtotal);

  Future<List<Escolha>> _buscarOs(String texto) async => [
    for (final o in await _fin.buscarOs(_u, texto, limite: 15))
      Escolha(o.servico.id, o.rotulo),
  ];

  Future<void> _escolherProduto(_ItemTela item) async {
    final p = await escolherProduto(context, titulo: 'Produto da compra');
    if (p != null) setState(() => item.produto = p);
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_itens.any((i) => i.produto == null)) {
      mostrarErro(context, ErroRegra('Escolha o produto de cada item.'));
      return;
    }
    final faltaUnidade = _itens.where(
      (i) => i.produto!.produto.unidadeMedida == null && i.unidade == null,
    );
    if (faltaUnidade.isNotEmpty) {
      mostrarErro(
        context,
        ErroRegra(
          'Escolha a unidade de "${faltaUnidade.first.produto!.descricao}".',
        ),
      );
      return;
    }
    final data = lerData(_data.text)!;
    final nf = _nf;
    setState(() => _salvando = true);
    try {
      var fornecedorId = _fornecedor?.id;
      if (fornecedorId == null && nf != null) {
        fornecedorId = await _fin.fornecedorDaNota(_u, nf);
      }
      final usarBoletos =
          _modo == _ModoPagamento.aPagar &&
          nf != null &&
          nf.duplicatas.isNotEmpty;
      await _fin.registrarCompraEmpresa(
        _u,
        DadosCompraEmpresa(
          data: data,
          fornecedorId: fornecedorId,
          numeroNota: _nota.text,
          chaveNfe: nf?.chave,
          valorTotal: lerReais(_total.text),
          servicoId: _os?.id,
          aplicarNaOs: _os != null && _aplicarNaOs,
          pagoEm: _modo == _ModoPagamento.pagaAgora ? data : null,
          contaId: _modo == _ModoPagamento.cartao ? null : _conta,
          formaPagamentoId: _modo == _ModoPagamento.cartao ? null : _forma,
          cartaoId: _modo == _ModoPagamento.cartao ? _cartao : null,
          parcelas: usarBoletos
              ? nf.duplicatas.length
              : (_modo == _ModoPagamento.cartao
                    ? (int.tryParse(_parcelas.text) ?? 1)
                    : 1),
          vencimentos: usarBoletos
              ? [for (final d in nf.duplicatas) d.vencimento]
              : null,
          primeiroVencimento: _modo == _ModoPagamento.aPagar && !usarBoletos
              ? lerData(_vencimento.text)
              : null,
          itens: [
            for (final i in _itens)
              ItemCompraEmpresa(
                produtoId: i.produto!.id,
                quantidade: _lerQtd(i.qtd.text)!,
                valorUnitario: lerReais(i.valor.text) ?? 0,
                unidade: i.unidade,
                validade: lerData(i.validade.text),
                descricaoNota: i.descricaoNota,
              ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nf = _nf;
    return AlertDialog(
      title: Text(
        nf == null
            ? 'Nova compra de fornecedor'
            : 'Compra pela nota fiscal ${nf.numero ?? ''}',
      ),
      content: SizedBox(
        width: 960,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (nf != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Nota de ${nf.emitenteNome}'
                      '${widget.previa?.fornecedor == null ? ' (fornecedor novo: será cadastrado)' : ''}'
                      '. Confira o produto e a quantidade de cada item na '
                      'unidade do produto (ex.: 2 baldes de 10 kg = 20 kg).',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: nf != null && _fornecedor == null
                          ? InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Fornecedor',
                              ),
                              child: Text(nf.emitenteNome),
                            )
                          : CampoBusca(
                              key: const ValueKey('compra.fornecedor'),
                              rotulo: 'Fornecedor',
                              buscar: (t) => buscarFornecedores(ref, t),
                              valor: _fornecedor,
                              aoEscolher: (e) =>
                                  setState(() => _fornecedor = e),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(controller: _data, rotulo: 'Data'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('compra.nota'),
                        controller: _nota,
                        decoration: const InputDecoration(
                          labelText: 'Nº da nota',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Produtos',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                for (final (n, item) in _itens.indexed) _linhaItem(n, item),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('compra.maisItem'),
                    onPressed: () => setState(() => _itens.add(_ItemTela())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Mais um produto'),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Soma dos produtos: ${formatarDinheiro(_somaItens)}',
                        key: const ValueKey('compra.soma'),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: TextFormField(
                        key: const ValueKey('compra.total'),
                        controller: _total,
                        decoration: const InputDecoration(
                          labelText: 'Total da nota (com frete)',
                          prefixText: 'R\$ ',
                          hintText: 'vazio = soma dos produtos',
                        ),
                        validator: (v) => validarReais(v, obrigatorio: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: CampoBusca(
                        key: const ValueKey('compra.os'),
                        rotulo: 'Comprado para uma OS (opcional)',
                        dica: 'Número da OS ou nome do cliente',
                        buscar: _buscarOs,
                        valor: _os,
                        aoEscolher: (e) => setState(() => _os = e),
                      ),
                    ),
                    if (_os != null)
                      Expanded(
                        child: CheckboxListTile(
                          key: const ValueKey('compra.aplicarNaOs'),
                          dense: true,
                          value: _aplicarNaOs,
                          onChanged: (v) =>
                              setState(() => _aplicarNaOs = v ?? false),
                          title: const Text(
                            'Já foi aplicado nesta OS (não fica no estoque)',
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _pagamento(nf),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('compra.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Lançar compra'),
        ),
      ],
    );
  }

  Widget _linhaItem(int n, _ItemTela item) {
    final p = item.produto;
    final semUnidade = p != null && p.produto.unidadeMedida == null;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton(
                  key: ValueKey('compra.produto.$n'),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => _escolherProduto(item),
                  child: Text(
                    p == null ? 'Escolher produto…' : p.descricao,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.descricaoNota != null)
                  Text(
                    'Na nota: ${item.descricaoNota}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: CoresAquaplin.textoSecundario,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (semUnidade)
            SizedBox(
              width: 80,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                key: ValueKey('compra.unidade.$n'),
                initialValue: item.unidade,
                decoration: const InputDecoration(labelText: 'Unid.'),
                items: [
                  for (final u in unidadesProduto)
                    DropdownMenuItem(value: u, child: Text(u)),
                ],
                onChanged: (v) => setState(() => item.unidade = v),
              ),
            ),
          if (semUnidade) const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              key: ValueKey('compra.qtd.$n'),
              controller: item.qtd,
              decoration: InputDecoration(
                labelText: 'Quantidade *',
                suffixText: p?.produto.unidadeMedida ?? item.unidade,
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final q = _lerQtd(v ?? '');
                return q == null || q <= 0 ? 'Informe' : null;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              key: ValueKey('compra.valor.$n'),
              controller: item.valor,
              decoration: InputDecoration(
                labelText: 'Valor por ${p?.produto.unidadeMedida ?? 'unid.'}',
                prefixText: 'R\$ ',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) => validarReais(v),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CampoData(
              controller: item.validade,
              rotulo: 'Validade',
              obrigatorio: false,
            ),
          ),
          SizedBox(
            width: 90,
            child: Padding(
              padding: const EdgeInsets.only(top: 14, left: 6),
              child: Text(
                formatarDinheiro(item.subtotal),
                textAlign: TextAlign.right,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tirar este produto',
            icon: const Icon(Icons.close, size: 18),
            onPressed: _itens.length == 1
                ? null
                : () => setState(() {
                    _itens.remove(item);
                    item.dispose();
                  }),
          ),
        ],
      ),
    );
  }

  Widget _pagamento(NotaFiscalLida? nf) {
    final boletos = nf?.duplicatas ?? const <DuplicataNfe>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Pagamento',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: CoresAquaplin.marinho,
          ),
        ),
        const SizedBox(height: 4),
        SegmentedButton<_ModoPagamento>(
          key: const ValueKey('compra.modo'),
          segments: [
            const ButtonSegment(
              value: _ModoPagamento.pagaAgora,
              label: Text('Já paga'),
            ),
            const ButtonSegment(
              value: _ModoPagamento.aPagar,
              label: Text('A pagar (boleto)'),
            ),
            if (_cartoes.isNotEmpty)
              const ButtonSegment(
                value: _ModoPagamento.cartao,
                label: Text('Cartão de crédito'),
              ),
          ],
          selected: {_modo},
          onSelectionChanged: (s) => setState(() => _modo = s.first),
        ),
        const SizedBox(height: 8),
        if (_modo == _ModoPagamento.cartao)
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _cartao,
                  decoration: const InputDecoration(labelText: 'Cartão *'),
                  items: [
                    for (final c in _cartoes)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.nome} final ${c.finalDigitos ?? ''}'),
                      ),
                  ],
                  onChanged: (v) => setState(() => _cartao = v),
                  validator: (v) => v == null ? 'Escolha o cartão' : null,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 120,
                child: TextFormField(
                  controller: _parcelas,
                  decoration: const InputDecoration(labelText: 'Parcelas'),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _conta,
                  decoration: InputDecoration(
                    labelText: _modo == _ModoPagamento.pagaAgora
                        ? 'Pago pela conta'
                        : 'Conta que vai pagar',
                  ),
                  items: [
                    for (final c in _contas)
                      DropdownMenuItem(value: c.id, child: Text(c.nome)),
                  ],
                  onChanged: (v) => setState(() => _conta = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _forma,
                  decoration: const InputDecoration(labelText: 'Forma'),
                  items: [
                    for (final f in _formas)
                      DropdownMenuItem(value: f.id, child: Text(f.nome)),
                  ],
                  onChanged: (v) => setState(() => _forma = v),
                ),
              ),
              const SizedBox(width: 10),
              if (_modo == _ModoPagamento.aPagar && boletos.isEmpty)
                Expanded(
                  child: CampoData(
                    controller: _vencimento,
                    rotulo: 'Vencimento',
                  ),
                ),
            ],
          ),
        if (_modo == _ModoPagamento.aPagar && boletos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Boletos da nota: ${[for (final b in boletos) '${formatarData(b.vencimento)} ${formatarDinheiro(b.valor)}'].join(' · ')}',
              key: const ValueKey('compra.boletos'),
              style: const TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }
}

/// Compras antigas do estoque dos clientes: dizer, uma a uma ou em lote,
/// quem pagou. As da AquaPlin viram despesa.
class DialogoComprasClientes extends ConsumerStatefulWidget {
  const DialogoComprasClientes({super.key});

  @override
  ConsumerState<DialogoComprasClientes> createState() =>
      _DialogoComprasClientesState();
}

class _DialogoComprasClientesState
    extends ConsumerState<DialogoComprasClientes> {
  List<CompraDeCliente> _lista = const [];
  final _marcadas = <String>{};
  final _valores = <String, TextEditingController>{};
  List<ContaFinanceiraRow> _contas = const [];
  String? _conta;
  bool _jaPagas = true;
  bool _mudou = false;
  bool _ocupado = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    for (final c in _valores.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregar() async {
    final lista = await _fin.comprasDeClientesSemDecisao(_u);
    final contas = await _fin.contas(_u);
    if (!mounted) return;
    setState(() {
      _lista = lista;
      _contas = contas;
      _conta ??= contas.firstOrNull?.id;
      _marcadas.removeWhere((id) => !lista.any((c) => c.compra.id == id));
      for (final c in lista.where((c) => c.valor == null)) {
        _valores.putIfAbsent(c.compra.id, TextEditingController.new);
      }
    });
  }

  Future<void> _aquaplinPagou() async {
    setState(() => _ocupado = true);
    try {
      final n = await _fin.vincularComprasDeClientes(
        _u,
        _marcadas.toList(),
        DadosVinculoCompras(
          contaId: _conta,
          jaPagas: _jaPagas,
          valores: {
            for (final MapEntry(:key, :value) in _valores.entries)
              if (_marcadas.contains(key) && lerReais(value.text) != null)
                key: lerReais(value.text)!,
          },
        ),
      );
      _mudou = true;
      if (mounted) mostrarAviso(context, '$n despesa(s) lançada(s).');
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _clientePagou() async {
    setState(() => _ocupado = true);
    try {
      await _fin.marcarPagasPeloCliente(_u, _marcadas.toList());
      _mudou = true;
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final todas = _lista.isNotEmpty && _marcadas.length == _lista.length;
    return AlertDialog(
      title: const Text('Compras do estoque dos clientes: quem pagou?'),
      content: SizedBox(
        width: 820,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Marque as compras e diga quem pagou. As que a AquaPlin pagou '
              'viram despesa no Financeiro (Produtos químicos, ligada ao '
              'cliente, na data da compra). Nada é lançado sozinho.',
              style: TextStyle(fontSize: 12),
            ),
            CheckboxListTile(
              key: const ValueKey('antigas.todas'),
              dense: true,
              value: todas,
              onChanged: (v) => setState(() {
                _marcadas.clear();
                if (v == true) _marcadas.addAll(_lista.map((c) => c.compra.id));
              }),
              title: const Text('Marcar todas'),
            ),
            const Divider(height: 1),
            Expanded(
              child: _lista.isEmpty
                  ? const Center(
                      child: Text('Todas as compras já foram resolvidas.'),
                    )
                  : ListView(
                      children: [
                        for (final c in _lista)
                          CheckboxListTile(
                            key: ValueKey('antigas.${c.compra.id}'),
                            dense: true,
                            value: _marcadas.contains(c.compra.id),
                            onChanged: (v) => setState(() {
                              if (v == true) {
                                _marcadas.add(c.compra.id);
                              } else {
                                _marcadas.remove(c.compra.id);
                              }
                            }),
                            title: Text(
                              '${formatarData(c.compra.data)} · ${c.cliente}'
                              '${c.compra.fornecedor == null ? '' : ' · ${c.compra.fornecedor}'}',
                            ),
                            subtitle: Text(c.produtos),
                            secondary: c.valor != null
                                ? Text(
                                    formatarDinheiro(c.valor!),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : SizedBox(
                                    width: 120,
                                    child: TextField(
                                      key: ValueKey(
                                        'antigas.valor.${c.compra.id}',
                                      ),
                                      controller: _valores[c.compra.id],
                                      decoration: const InputDecoration(
                                        labelText: 'Valor',
                                        prefixText: 'R\$ ',
                                      ),
                                    ),
                                  ),
                          ),
                      ],
                    ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 240,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _conta,
                    decoration: const InputDecoration(
                      labelText: 'Pago pela conta',
                    ),
                    items: [
                      for (final c in _contas)
                        DropdownMenuItem(value: c.id, child: Text(c.nome)),
                    ],
                    onChanged: (v) => setState(() => _conta = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CheckboxListTile(
                    dense: true,
                    value: _jaPagas,
                    onChanged: (v) => setState(() => _jaPagas = v ?? true),
                    title: const Text('Já pagas (na data da compra)'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, _mudou),
          child: const Text('Fechar'),
        ),
        OutlinedButton(
          key: const ValueKey('antigas.cliente'),
          onPressed: _marcadas.isEmpty || _ocupado ? null : _clientePagou,
          child: const Text('O cliente pagou'),
        ),
        FilledButton(
          key: const ValueKey('antigas.aquaplin'),
          onPressed: _marcadas.isEmpty || _ocupado ? null : _aquaplinPagou,
          child: Text('A AquaPlin pagou (${_marcadas.length})'),
        ),
      ],
    );
  }
}
