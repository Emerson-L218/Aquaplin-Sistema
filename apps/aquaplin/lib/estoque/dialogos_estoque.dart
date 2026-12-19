import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/sugestoes.dart';
import 'seletor_produto.dart';

/// Lê um campo de quantidade/valor; devolve a mensagem de erro (ou null).
String? _erroNumero(String texto, {bool obrigatorio = true}) {
  try {
    final v = lerDecimal(texto);
    if (v == null) return obrigatorio ? 'Obrigatório' : null;
    if (v <= 0) return 'Maior que zero';
    return null;
  } on FormatException {
    return 'Só números, ex.: 2,5';
  }
}

String? _erroData(String texto, {bool obrigatorio = true}) {
  if (texto.trim().isEmpty) return obrigatorio ? 'Obrigatório' : null;
  return lerData(texto) == null ? 'Use dd/mm/aaaa' : null;
}

/// Mostra o produto escolhido e o botão para escolher outro.
class CampoProduto extends StatelessWidget {
  const CampoProduto({
    super.key,
    required this.produto,
    required this.aoEscolher,
    this.erro,
  });

  final ProdutoComCategoria? produto;
  final VoidCallback? aoEscolher;
  final String? erro;

  @override
  Widget build(BuildContext context) {
    final p = produto;
    return InputDecorator(
      decoration: InputDecoration(labelText: 'Produto *', errorText: erro),
      child: Row(
        children: [
          Expanded(
            child: p == null
                ? const Text(
                    'Nenhum produto escolhido',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.descricao,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        [
                          p.categoria.nome,
                          if (p.produto.funcao != null) p.produto.funcao!,
                        ].join(' · '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ],
                  ),
          ),
          if (aoEscolher != null)
            TextButton.icon(
              key: const ValueKey('estoque.escolherProduto'),
              onPressed: aoEscolher,
              icon: const Icon(Icons.search, size: 18),
              label: Text(p == null ? 'Escolher…' : 'Trocar…'),
            ),
        ],
      ),
    );
  }
}

/// Unidade para um produto que ainda não tem (primeira entrada).
class _CampoUnidade extends StatelessWidget {
  const _CampoUnidade({required this.valor, required this.aoMudar});

  final String? valor;
  final ValueChanged<String?> aoMudar;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      key: const ValueKey('estoque.unidade'),
      width: 150,
      label: const Text('Unidade *'),
      initialSelection: valor,
      onSelected: aoMudar,
      dropdownMenuEntries: [
        for (final u in unidadesProduto) DropdownMenuEntry(value: u, label: u),
      ],
    );
  }
}

class _Mensagens extends StatelessWidget {
  const _Mensagens(this.mensagens);

  final List<String> mensagens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final m in mensagens)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(m, style: const TextStyle(color: CoresAquaplin.erro)),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Compra
// ---------------------------------------------------------------------------

class _LinhaCompra {
  ProdutoComCategoria? produto;
  final quantidade = TextEditingController();
  final valor = TextEditingController();
  final validade = TextEditingController();
  String? unidade;

  void dispose() {
    quantidade.dispose();
    valor.dispose();
    validade.dispose();
  }
}

/// Registrar compra: vários produtos, cada um vira um lote novo somado ao
/// estoque que já existe.
class DialogoCompra extends ConsumerStatefulWidget {
  const DialogoCompra({super.key, required this.clienteId});

  final String clienteId;

  @override
  ConsumerState<DialogoCompra> createState() => _DialogoCompraState();
}

class _DialogoCompraState extends ConsumerState<DialogoCompra> {
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _fornecedor = TextEditingController();
  final _observacoes = TextEditingController();
  final _linhas = <_LinhaCompra>[_LinhaCompra()];
  List<String> _erros = const [];
  bool _gravando = false;

  @override
  void dispose() {
    _data.dispose();
    _fornecedor.dispose();
    _observacoes.dispose();
    for (final l in _linhas) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _escolher(_LinhaCompra l) async {
    final p = await escolherProduto(context, titulo: 'Produto comprado');
    if (p != null) setState(() => l.produto = p);
  }

  Future<void> _gravar() async {
    final erros = <String>[
      if (_erroData(_data.text) case final e?) 'Data da compra: $e',
    ];
    final itens = <ItemCompraDados>[];
    for (final (i, l) in _linhas.indexed) {
      final n = i + 1;
      if (l.produto == null) {
        erros.add('Escolha o produto $n.');
        continue;
      }
      if (_erroNumero(l.quantidade.text) case final e?) {
        erros.add('Quantidade do produto $n: $e');
      }
      if (_erroNumero(l.valor.text, obrigatorio: false) case final e?) {
        erros.add('Valor do produto $n: $e');
      }
      if (_erroData(l.validade.text, obrigatorio: false) case final e?) {
        erros.add('Validade do produto $n: $e');
      }
      if (l.produto!.produto.unidadeMedida == null && l.unidade == null) {
        erros.add('Escolha a unidade do produto $n.');
      }
      if (erros.isEmpty) {
        itens.add(
          ItemCompraDados(
            produtoId: l.produto!.id,
            quantidade: lerDecimal(l.quantidade.text)!,
            unidade: l.unidade,
            valorUnitario: lerDecimal(l.valor.text),
            validade: lerData(l.validade.text),
          ),
        );
      }
    }
    if (erros.isNotEmpty) {
      setState(() => _erros = erros);
      return;
    }
    final dados = DadosCompra(
      data: lerData(_data.text)!,
      itens: itens,
      fornecedor: _fornecedor.text,
      observacoes: _observacoes.text,
    );
    final problemas = dados.problemas();
    if (problemas.isNotEmpty) {
      setState(() => _erros = problemas);
      return;
    }
    setState(() {
      _gravando = true;
      _erros = const [];
    });
    try {
      final sessao = ref.read(sessaoProvider)!;
      await ref
          .read(servicoEstoqueProvider)
          .registrarCompra(sessao.usuarioId, widget.clienteId, dados);
      if (mounted) Navigator.of(context).pop(true);
    } on ErroRegra catch (e) {
      setState(() {
        _erros = [e.mensagem];
        _gravando = false;
      });
    } on AcessoNegado catch (e) {
      setState(() {
        _erros = ['$e'];
        _gravando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final verValores = sessao.pode(P.estoqueValores);
    return AlertDialog(
      title: const Text('Registrar compra'),
      content: SizedBox(
        width: 760,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Cada produto comprado entra como um lote novo e é somado ao '
                'que o cliente já tem (ex.: 2 kg + 10 kg = 12 kg). Nada do '
                'estoque anterior é apagado.',
                style: TextStyle(color: CoresAquaplin.textoSecundario),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: TextField(
                      key: const ValueKey('compra.data'),
                      controller: _data,
                      decoration: const InputDecoration(
                        labelText: 'Data da compra *',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ComSugestoes(
                      campo: CampoSugestao.fornecedor,
                      controller: _fornecedor,
                      construir: (foco) => TextField(
                        key: const ValueKey('compra.fornecedor'),
                        controller: _fornecedor,
                        focusNode: foco,
                        decoration: const InputDecoration(
                          labelText: 'Fornecedor / loja',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final (i, l) in _linhas.indexed) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: CoresAquaplin.borda),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CampoProduto(
                              key: ValueKey('compra.produto.$i'),
                              produto: l.produto,
                              aoEscolher: () => _escolher(l),
                            ),
                          ),
                          if (_linhas.length > 1)
                            IconButton(
                              tooltip: 'Tirar este produto da compra',
                              onPressed: () => setState(() {
                                _linhas.removeAt(i).dispose();
                              }),
                              icon: const Icon(Icons.close, size: 18),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SizedBox(
                            width: 140,
                            child: TextField(
                              key: ValueKey('compra.quantidade.$i'),
                              controller: l.quantidade,
                              decoration: InputDecoration(
                                labelText: 'Quantidade *',
                                suffixText:
                                    l.produto?.produto.unidadeMedida ?? '',
                              ),
                            ),
                          ),
                          if (l.produto != null &&
                              l.produto!.produto.unidadeMedida == null) ...[
                            const SizedBox(width: 10),
                            _CampoUnidade(
                              valor: l.unidade,
                              aoMudar: (u) => setState(() => l.unidade = u),
                            ),
                          ],
                          if (verValores) ...[
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 150,
                              child: TextField(
                                key: ValueKey('compra.valor.$i'),
                                controller: l.valor,
                                decoration: const InputDecoration(
                                  labelText: 'Valor unitário',
                                  prefixText: 'R\$ ',
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 140,
                            child: TextField(
                              key: ValueKey('compra.validade.$i'),
                              controller: l.validade,
                              decoration: const InputDecoration(
                                labelText: 'Validade',
                                hintText: 'dd/mm/aaaa',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('compra.maisProduto'),
                  onPressed: () => setState(() => _linhas.add(_LinhaCompra())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Mais um produto'),
                ),
              ),
              TextField(
                controller: _observacoes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Observações'),
              ),
              _Mensagens(_erros),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gravando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('compra.gravar'),
          onPressed: _gravando ? null : _gravar,
          child: const Text('Registrar compra'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Estoque inicial, entradas e saídas
// ---------------------------------------------------------------------------

/// Tipo de lançamento aberto pelo diálogo.
enum TipoLancamentoEstoque { estoqueInicial, entrada, saida }

/// Estoque inicial, entrada avulsa (reposição/ajuste) ou saída (aplicação,
/// perda, vencido, ajuste). Retorna o resultado da saída (com pendência,
/// se houver) ou `true` para entradas.
class DialogoLancamento extends ConsumerStatefulWidget {
  const DialogoLancamento({
    super.key,
    required this.clienteId,
    required this.tipo,
    this.produto,
    this.quantidade,
    this.observacoes,
  });

  final String clienteId;
  final TipoLancamentoEstoque tipo;
  final ProdutoComCategoria? produto;

  /// Quantidade já preenchida (ex.: sugestão pela medição da água).
  final double? quantidade;
  final String? observacoes;

  @override
  ConsumerState<DialogoLancamento> createState() => _DialogoLancamentoState();
}

class _DialogoLancamentoState extends ConsumerState<DialogoLancamento> {
  late ProdutoComCategoria? _produto = widget.produto;
  late final _quantidade = TextEditingController(
    text: widget.quantidade == null
        ? ''
        : formatarQuantidade(widget.quantidade!),
  );
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _validade = TextEditingController();
  late final _observacoes = TextEditingController(text: widget.observacoes);
  String? _unidade;
  MotivoMovimentacao? _motivo;
  double? _saldo;
  List<String> _erros = const [];
  bool _gravando = false;

  @override
  void initState() {
    super.initState();
    final motivos = _motivos(ref.read(sessaoProvider)!);
    _motivo = motivos.firstOrNull;
    _carregarSaldo();
    if (widget.produto case final p?) _sugerirDose(p);
  }

  @override
  void dispose() {
    for (final c in [_quantidade, _data, _validade, _observacoes]) {
      c.dispose();
    }
    super.dispose();
  }

  List<MotivoMovimentacao> _motivos(SessaoAtiva s) => switch (widget.tipo) {
    TipoLancamentoEstoque.estoqueInicial => [MotivoMovimentacao.estoqueInicial],
    TipoLancamentoEstoque.entrada => [
      if (s.pode(P.estoqueComprar)) MotivoMovimentacao.reposicao,
      if (s.pode(P.estoqueAjustar)) MotivoMovimentacao.ajustePositivo,
    ],
    TipoLancamentoEstoque.saida => [
      if (s.pode(P.estoqueAplicar)) MotivoMovimentacao.aplicacao,
      if (s.pode(P.estoqueAjustar)) ...[
        MotivoMovimentacao.perda,
        MotivoMovimentacao.vencido,
        MotivoMovimentacao.ajusteNegativo,
      ],
    ],
  };

  Future<void> _carregarSaldo() async {
    final p = _produto;
    if (p == null) return;
    final s = await ref
        .read(servicoEstoqueProvider)
        .saldo(ref.read(sessaoProvider)!.usuarioId, widget.clienteId, p.id);
    if (mounted) setState(() => _saldo = s);
  }

  Future<void> _escolher() async {
    final p = await escolherProduto(context);
    if (p == null) return;
    setState(() {
      _produto = p;
      _saldo = null;
    });
    await _sugerirDose(p);
    await _carregarSaldo();
  }

  /// Aplicação: já preenche a quantidade pela dose do produto × volume da
  /// piscina (se o cliente tem uma só piscina com volume). O técnico confere.
  Future<void> _sugerirDose(ProdutoComCategoria p) async {
    if (widget.tipo != TipoLancamentoEstoque.saida ||
        _quantidade.text.trim().isNotEmpty ||
        p.produto.dosePorM3 == null) {
      return;
    }
    final piscinas = await ref
        .read(servicoPiscinasProvider)
        .listar(
          ref.read(sessaoProvider)!.usuarioId,
          widget.clienteId,
          incluirDesativadas: false,
        );
    if (piscinas.length != 1) return;
    final q = quantidadeSugerida(
      dosePorM3: p.produto.dosePorM3,
      volumeM3: piscinas.single.piscina.volumeM3,
    );
    if (q == null || q <= 0 || !mounted) return;
    setState(() => _quantidade.text = formatarQuantidade(q));
  }

  String get _titulo => switch (widget.tipo) {
    TipoLancamentoEstoque.estoqueInicial => 'Estoque inicial',
    TipoLancamentoEstoque.entrada => 'Entrada avulsa',
    TipoLancamentoEstoque.saida => 'Lançar saída',
  };

  bool get _entrada => widget.tipo != TipoLancamentoEstoque.saida;

  Future<void> _gravar() async {
    final p = _produto;
    final erros = <String>[
      if (p == null) 'Escolha o produto.',
      if (_motivo == null) 'Escolha o tipo de lançamento.',
      if (_erroNumero(_quantidade.text) case final e?) 'Quantidade: $e',
      if (_erroData(_data.text) case final e?) 'Data: $e',
      if (_entrada)
        if (_erroData(_validade.text, obrigatorio: false) case final e?)
          'Validade: $e',
      if (_entrada &&
          p != null &&
          p.produto.unidadeMedida == null &&
          _unidade == null)
        'Escolha a unidade de medida.',
    ];
    if (erros.isNotEmpty) {
      setState(() => _erros = erros);
      return;
    }
    setState(() {
      _gravando = true;
      _erros = const [];
    });
    final executor = ref.read(sessaoProvider)!.usuarioId;
    final servico = ref.read(servicoEstoqueProvider);
    final quantidade = lerDecimal(_quantidade.text)!;
    final data = _comHora(lerData(_data.text)!);
    try {
      if (_entrada) {
        await servico.registrarEntrada(
          executor,
          widget.clienteId,
          p!.id,
          _motivo!,
          quantidade,
          data: data,
          validade: lerData(_validade.text),
          unidade: _unidade,
          observacoes: _observacoes.text,
        );
        if (mounted) Navigator.of(context).pop(true);
      } else {
        final r = await servico.registrarSaida(
          executor,
          widget.clienteId,
          p!.id,
          _motivo!,
          quantidade,
          data: data,
          observacoes: _observacoes.text,
        );
        if (mounted) Navigator.of(context).pop(r);
      }
    } on ErroRegra catch (e) {
      setState(() {
        _erros = [e.mensagem];
        _gravando = false;
      });
    } on AcessoNegado catch (e) {
      setState(() {
        _erros = ['$e'];
        _gravando = false;
      });
    }
  }

  /// Lançamento de hoje leva a hora atual (ordem das movimentações).
  DateTime _comHora(DateTime dia) {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    return dia == hoje ? agora : DateTime(dia.year, dia.month, dia.day, 12);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final motivos = _motivos(sessao);
    final p = _produto;
    final unidade = p?.produto.unidadeMedida ?? _unidade ?? '';
    final saldo = _saldo;
    final quantidade = () {
      try {
        return lerDecimal(_quantidade.text);
      } on FormatException {
        return null;
      }
    }();
    final passaDoSaldo =
        !_entrada && saldo != null && quantidade != null && quantidade > saldo;
    return AlertDialog(
      title: Text(_titulo),
      content: SizedBox(
        width: 660,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.tipo == TipoLancamentoEstoque.estoqueInicial)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Quanto o cliente já tinha deste produto ao começar o '
                    'controle de estoque.',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  ),
                ),
              CampoProduto(
                produto: p,
                aoEscolher: widget.produto == null ? _escolher : null,
              ),
              if (p != null && saldo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Saldo atual: ${formatarQuantidade(saldo, unidade)}',
                    key: const ValueKey('lancamento.saldo'),
                    style: const TextStyle(color: CoresAquaplin.medio),
                  ),
                ),
              if (motivos.length > 1) ...[
                const SizedBox(height: 12),
                DropdownMenu<MotivoMovimentacao>(
                  key: const ValueKey('lancamento.motivo'),
                  width: 260,
                  label: const Text('Tipo'),
                  initialSelection: _motivo,
                  onSelected: (m) => setState(() => _motivo = m),
                  dropdownMenuEntries: [
                    for (final m in motivos)
                      DropdownMenuEntry(value: m, label: m.nome),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 150,
                    child: TextField(
                      key: const ValueKey('lancamento.quantidade'),
                      controller: _quantidade,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Quantidade *',
                        suffixText: unidade,
                      ),
                    ),
                  ),
                  if (_entrada &&
                      p != null &&
                      p.produto.unidadeMedida == null) ...[
                    _CampoUnidade(
                      valor: _unidade,
                      aoMudar: (u) => setState(() => _unidade = u),
                    ),
                  ],
                  SizedBox(
                    width: 140,
                    child: TextField(
                      key: const ValueKey('lancamento.data'),
                      controller: _data,
                      decoration: const InputDecoration(labelText: 'Data *'),
                    ),
                  ),
                  if (_entrada) ...[
                    SizedBox(
                      width: 140,
                      child: TextField(
                        key: const ValueKey('lancamento.validade'),
                        controller: _validade,
                        decoration: const InputDecoration(
                          labelText: 'Validade',
                          hintText: 'dd/mm/aaaa',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (passaDoSaldo)
                Container(
                  key: const ValueKey('lancamento.alertaSaldo'),
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E0),
                    border: Border.all(color: CoresAquaplin.alerta),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'A quantidade passa do saldo '
                    '(${formatarQuantidade(saldo, unidade)}). A saída será '
                    'registrada inteira, o saldo fica em zero e a diferença '
                    'vira uma pendência para o administrador resolver.',
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _observacoes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Observações'),
              ),
              _Mensagens(_erros),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gravando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('lancamento.gravar'),
          onPressed: _gravando || motivos.isEmpty ? null : _gravar,
          child: const Text('Lançar'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pendência
// ---------------------------------------------------------------------------

/// Resolver uma pendência (saída maior que o saldo). Só o administrador.
class DialogoPendencia extends ConsumerStatefulWidget {
  const DialogoPendencia({super.key, required this.pendencia});

  final PendenciaDetalhe pendencia;

  @override
  ConsumerState<DialogoPendencia> createState() => _DialogoPendenciaState();
}

class _DialogoPendenciaState extends ConsumerState<DialogoPendencia> {
  ResolucaoPendencia _resolucao = ResolucaoPendencia.entradaNaoLancada;
  final _quantidade = TextEditingController();
  final _observacao = TextEditingController();
  List<String> _erros = const [];
  bool _gravando = false;

  @override
  void dispose() {
    _quantidade.dispose();
    _observacao.dispose();
    super.dispose();
  }

  Future<void> _gravar() async {
    if (_resolucao == ResolucaoPendencia.quantidadeCorrigida) {
      if (_erroNumero(_quantidade.text) case final e?) {
        setState(() => _erros = ['Quantidade correta: $e']);
        return;
      }
    }
    setState(() {
      _gravando = true;
      _erros = const [];
    });
    try {
      await ref
          .read(servicoEstoqueProvider)
          .resolverPendencia(
            ref.read(sessaoProvider)!.usuarioId,
            widget.pendencia.pendencia.id,
            _resolucao,
            novaQuantidade: _resolucao == ResolucaoPendencia.quantidadeCorrigida
                ? lerDecimal(_quantidade.text)
                : null,
            observacao: _observacao.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ErroRegra catch (e) {
      setState(() {
        _erros = [e.mensagem];
        _gravando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pendencia;
    final un = p.produto.produto.unidadeMedida;
    final mov = p.movimentacao;
    final opcoes = {
      ResolucaoPendencia.entradaNaoLancada:
          'Havia produto que não foi lançado: registrar a entrada de '
          '${formatarQuantidade(p.pendencia.quantidadeExcedente, un)} '
          '(ajuste positivo). O saldo continua zerado.',
      ResolucaoPendencia.quantidadeCorrigida:
          'A quantidade lançada estava errada: estornar e lançar a '
          'quantidade correta.',
      ResolucaoPendencia.estornada:
          'A saída não aconteceu: estornar a saída inteira.',
      ResolucaoPendencia.aceita:
          'Manter como está (a diferença fica registrada sem origem).',
    };
    return AlertDialog(
      title: const Text('Resolver pendência de estoque'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${p.clienteNome} · ${p.produto.descricao}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '${MotivoMovimentacao.doCodigo(mov.motivo).nome} de '
                '${formatarQuantidade(mov.quantidade, un)} em '
                '${formatarData(mov.data)}; faltaram '
                '${formatarQuantidade(p.pendencia.quantidadeExcedente, un)} '
                'no estoque.',
              ),
              const SizedBox(height: 10),
              RadioGroup<ResolucaoPendencia>(
                groupValue: _resolucao,
                onChanged: (v) => setState(() => _resolucao = v!),
                child: Column(
                  children: [
                    for (final MapEntry(:key, :value) in opcoes.entries)
                      InkWell(
                        key: ValueKey('pendencia.opcao.${key.codigo}'),
                        onTap: () => setState(() => _resolucao = key),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Radio<ResolucaoPendencia>(value: key),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(value),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (_resolucao == ResolucaoPendencia.quantidadeCorrigida)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 40),
                  child: SizedBox(
                    width: 180,
                    child: TextField(
                      key: const ValueKey('pendencia.quantidade'),
                      controller: _quantidade,
                      decoration: InputDecoration(
                        labelText: 'Quantidade correta',
                        suffixText: un,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              TextField(
                controller: _observacao,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Observação'),
              ),
              _Mensagens(_erros),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gravando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('pendencia.gravar'),
          onPressed: _gravando ? null : _gravar,
          child: const Text('Resolver'),
        ),
      ],
    );
  }
}
