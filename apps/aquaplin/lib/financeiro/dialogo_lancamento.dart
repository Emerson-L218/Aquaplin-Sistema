import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';

/// Como o lançamento será pago/recebido.
enum CondicaoLancamento {
  quitado('Pago agora'),
  pendente('Pendente'),
  parcelado('Parcelado'),
  recorrente('Recorrente'),
  cartao('Cartão de crédito');

  const CondicaoLancamento(this.nome);
  final String nome;
}

/// Cartão escolhido por último nesta sessão (agilidade: já vem marcado).
String? _ultimoCartaoUsado;

/// Lançar receita/despesa, ou corrigir um lançamento ([existente]).
/// Com [modelo], abre um lançamento novo já preenchido como ele
/// ("Lançar parecido"). Devolve `true` quando grava.
class DialogoLancamento extends ConsumerStatefulWidget {
  const DialogoLancamento({
    super.key,
    required this.tipo,
    this.existente,
    this.modelo,
    this.noCartao = false,
    this.os,
  });

  final TipoLancamento tipo;
  final DetalheLancamento? existente;
  final DetalheLancamento? modelo;

  /// Abre já em "Cartão de crédito" (compra no cartão).
  final bool noCartao;

  /// Abre já ligado a esta Ordem de Serviço (e ao cliente dela).
  final OpcaoOs? os;

  @override
  ConsumerState<DialogoLancamento> createState() => _DialogoLancamentoState();
}

class _DialogoLancamentoState extends ConsumerState<DialogoLancamento> {
  final _form = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _vencimento = TextEditingController(text: formatarData(DateTime.now()));
  final _pagoEm = TextEditingController(text: formatarData(DateTime.now()));
  final _valorPago = TextEditingController();
  final _parcelas = TextEditingController(text: '2');
  final _meses = TextEditingController(text: '12');
  final _finalidade = TextEditingController();
  final _observacoes = TextEditingController();
  final _focoDescricao = FocusNode();

  List<CategoriaFinanceiraRow> _categorias = const [];
  List<FormaPagamentoRow> _formas = const [];
  List<ContaFinanceiraRow> _contas = const [];
  List<UsuarioRow> _usuarios = const [];
  List<String> _descricoesUsadas = const [];
  List<CartaoCreditoRow> _cartoes = const [];
  String? _cartaoId;

  /// Meses a mais ou a menos na fatura da 1ª parcela (o banco às vezes
  /// lança a compra na fatura seguinte).
  int _deslocamentoFatura = 0;

  String? _categoriaId;
  String? _subcategoriaId;
  ClassificacaoDespesa? _classificacao;
  String? _formaId;
  String? _contaId;
  String? _responsavelId;
  Escolha? _cliente;
  Escolha? _fornecedor;
  Escolha? _os;
  final Map<String, OpcaoOs> _osConhecidas = {};
  bool _dividir = false;
  final List<_LinhaRateio> _rateio = [];
  DateTime _competencia = inicioDoMes(DateTime.now());
  bool _competenciaManual = false;
  CondicaoLancamento _condicao = CondicaoLancamento.quitado;
  bool _carregando = true;
  bool _salvando = false;
  String? _erro;
  String? _sugestao;

  bool get _despesa => widget.tipo == TipoLancamento.despesa;
  bool get _editando => widget.existente != null;
  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    for (final c in [
      _descricao,
      _valor,
      _data,
      _vencimento,
      _pagoEm,
      _valorPago,
      _parcelas,
      _meses,
      _finalidade,
      _observacoes,
    ]) {
      c.dispose();
    }
    for (final r in _rateio) {
      r.valor.dispose();
    }
    _focoDescricao.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final cats = await _fin.categorias(_executor, widget.tipo);
    final formas = await _fin.formasPagamento(_executor);
    final contas = await _fin.contas(_executor);
    final usuarios = await _fin.responsaveis(_executor);
    final usadas = _editando
        ? const <String>[]
        : await _fin.descricoesUsadas(_executor, widget.tipo);
    final cartoes = _despesa && !_editando
        ? await _fin.cartoes(_executor)
        : const <CartaoCreditoRow>[];
    if (!mounted) return;
    setState(() {
      _categorias = cats;
      _formas = formas;
      _contas = contas;
      _usuarios = usuarios;
      _descricoesUsadas = usadas;
      _cartoes = cartoes;
      _cartaoId = cartoes.any((c) => c.id == _ultimoCartaoUsado)
          ? _ultimoCartaoUsado
          : cartoes.firstOrNull?.id;
      _responsavelId = _executor;
      if (widget.noCartao && cartoes.isNotEmpty) {
        _condicao = CondicaoLancamento.cartao;
        _parcelas.text = '1';
      }
      final e = widget.existente ?? widget.modelo;
      if (e != null) {
        final l = e.lancamento;
        if (widget.modelo != null) {
          // Lançar parecido: mesmos dados, data de hoje, valor do modelo.
          _valor.text = formatarCentavos(l.valorTotal);
          final n = e.parcelas.length;
          if (l.cartaoId != null && cartoes.any((c) => c.id == l.cartaoId)) {
            _condicao = CondicaoLancamento.cartao;
            _cartaoId = l.cartaoId;
            _parcelas.text = '$n';
          } else if (n > 1) {
            _condicao = CondicaoLancamento.parcelado;
            _parcelas.text = '$n';
          }
          _sugestao =
              'Copiado de ${formatarNumeroLancamento(l.numero)}. '
              'Confira a data e o valor antes de lançar.';
        }
        _descricao.text = l.descricao;
        _categoriaId = l.categoriaId;
        _subcategoriaId = l.subcategoriaId;
        _classificacao = ClassificacaoDespesa.doCodigo(l.classificacao);
        _formaId = l.formaPagamentoId;
        _contaId = l.contaId;
        _responsavelId = l.responsavelId ?? _executor;
        if (widget.existente != null) {
          _competencia = l.competencia;
          _competenciaManual = true;
        }
        _finalidade.text = l.finalidade ?? '';
        _observacoes.text = l.observacoes ?? '';
        if (l.clienteId != null) {
          _cliente = Escolha(l.clienteId!, e.nomes['cliente'] ?? 'Cliente');
        }
        if (l.servicoId != null) {
          _os = Escolha(l.servicoId!, e.nomes['os'] ?? 'Ordem de Serviço');
        }
        if (l.fornecedorId != null) {
          _fornecedor = Escolha(
            l.fornecedorId!,
            e.nomes['fornecedor'] ?? 'Fornecedor',
          );
        }
      }
      final os = widget.os;
      if (os != null) {
        _osConhecidas[os.servico.id] = os;
        _os = Escolha(os.servico.id, os.rotulo);
        _cliente = Escolha(os.servico.clienteId, os.cliente);
      }
      _carregando = false;
    });
  }

  Future<List<Escolha>> _buscarOs(String texto) async {
    final lista = await _fin.buscarOs(_executor, texto, limite: 15);
    for (final o in lista) {
      _osConhecidas[o.servico.id] = o;
    }
    return [for (final o in lista) Escolha(o.servico.id, o.rotulo)];
  }

  void _escolherOs(Escolha? e) {
    setState(() {
      _os = e;
      final o = e == null ? null : _osConhecidas[e.id];
      // Agilidade: a OS já diz quem é o cliente.
      if (o != null) _cliente = Escolha(o.servico.clienteId, o.cliente);
    });
  }

  void _ligarDivisao(bool ligar) {
    setState(() {
      _dividir = ligar;
      if (ligar && _rateio.isEmpty) {
        _rateio
          ..add(_LinhaRateio(_os))
          ..add(_LinhaRateio(null));
      }
    });
  }

  /// Divide o valor total em partes iguais entre as OS escolhidas.
  void _dividirIgual() {
    final total = lerReais(_valor.text);
    final linhas = _rateio.where((r) => r.os != null).toList();
    if (total == null || linhas.isEmpty) {
      setState(() => _erro = 'Informe o valor e escolha as OS antes.');
      return;
    }
    final partes = dividirEntreOs(total, [for (final r in linhas) r.os!.id]);
    setState(() {
      _erro = null;
      for (var i = 0; i < linhas.length; i++) {
        linhas[i].valor.text = formatarCentavos(partes[i].valor);
      }
    });
  }

  List<CategoriaFinanceiraRow> get _principais =>
      _categorias.where((c) => c.paiId == null).toList();

  List<CategoriaFinanceiraRow> get _subs => _categorias
      .where((c) => _categoriaId != null && c.paiId == _categoriaId)
      .toList();

  void _escolherCategoria(String? id) {
    setState(() {
      _categoriaId = id;
      _subcategoriaId = null;
      final c = _categorias.where((c) => c.id == id).firstOrNull;
      // Agilidade: a categoria já sugere a classificação.
      final sugerida = ClassificacaoDespesa.doCodigo(c?.classificacaoPadrao);
      if (sugerida != null) _classificacao = sugerida;
    });
  }

  void _escolherForma(String? id) {
    setState(() {
      _formaId = id;
      final f = _formas.where((f) => f.id == id).firstOrNull;
      // Agilidade: dinheiro sai/entra no Caixa.
      if (f != null &&
          TipoFormaPagamento.doCodigo(f.tipo) == TipoFormaPagamento.dinheiro &&
          _contas.any((c) => c.id == idContaCaixa)) {
        _contaId = idContaCaixa;
      }
      // Agilidade: cartão de crédito já abre os campos do cartão.
      if (f != null &&
          !_editando &&
          _cartoes.isNotEmpty &&
          TipoFormaPagamento.doCodigo(f.tipo) == TipoFormaPagamento.credito) {
        _condicao = CondicaoLancamento.cartao;
      }
    });
  }

  /// Agilidade: ao escolher uma descrição já usada, repete categoria,
  /// classificação, forma, conta e fornecedor do último lançamento igual.
  Future<void> _aplicarUltimo(String descricao) async {
    final u = await _fin.ultimoParecido(_executor, widget.tipo, descricao);
    if (u == null || !mounted) return;
    setState(() {
      if (_categorias.any((c) => c.id == u.categoriaId)) {
        _categoriaId = u.categoriaId;
        _subcategoriaId = _categorias.any((c) => c.id == u.subcategoriaId)
            ? u.subcategoriaId
            : null;
      }
      _classificacao =
          ClassificacaoDespesa.doCodigo(u.classificacao) ?? _classificacao;
      if (_formas.any((f) => f.id == u.formaPagamentoId)) {
        _formaId = u.formaPagamentoId;
      }
      if (_contas.any((c) => c.id == u.contaId)) _contaId = u.contaId;
      if (_valor.text.trim().isEmpty) {
        _valor.text = formatarCentavos(u.valorTotal);
      }
      _sugestao =
          'Preenchido como o último "${u.descricao}" '
          '(${formatarNumeroLancamento(u.numero)}). Confira e ajuste.';
    });
  }

  void _dataMudou() {
    final d = lerData(_data.text);
    if (d == null || _competenciaManual) return;
    setState(() => _competencia = inicioDoMes(d));
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_categoriaId == null) {
      setState(() => _erro = 'Escolha a categoria.');
      return;
    }
    if (_despesa && _classificacao == null) {
      setState(
        () => _erro =
            'Classifique a despesa: custo direto, indireto ou investimento.',
      );
      return;
    }
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      if (_editando) {
        await _fin.alterar(
          _executor,
          widget.existente!.lancamento.id,
          AlteracaoLancamento(
            descricao: _descricao.text,
            categoriaId: _categoriaId!,
            subcategoriaId: _subcategoriaId,
            classificacao: _classificacao,
            competencia: _competencia,
            formaPagamentoId: _formaId,
            contaId: _contaId,
            clienteId: _cliente?.id,
            fornecedorId: _fornecedor?.id,
            finalidade: _finalidade.text,
            observacoes: _observacoes.text,
            responsavelId: _responsavelId,
          ),
        );
      } else {
        final data = lerData(_data.text)!;
        final quitado = _condicao == CondicaoLancamento.quitado;
        final cartao = _condicao == CondicaoLancamento.cartao
            ? _cartoes.where((c) => c.id == _cartaoId).firstOrNull
            : null;
        if (_condicao == CondicaoLancamento.cartao && cartao == null) {
          setState(() {
            _erro = 'Escolha o cartão.';
            _salvando = false;
          });
          return;
        }
        final rateio = <RateioOs>[];
        if (_dividir) {
          for (final r in _rateio) {
            final v = lerReais(r.valor.text);
            if (r.os == null || v == null) {
              setState(() {
                _erro = 'Em cada linha da divisão, escolha a OS e o valor.';
                _salvando = false;
              });
              return;
            }
            rateio.add(RateioOs(r.os!.id, v));
          }
        }
        await _fin.registrar(
          _executor,
          DadosLancamento(
            tipo: widget.tipo,
            descricao: _descricao.text,
            categoriaId: _categoriaId!,
            subcategoriaId: _subcategoriaId,
            classificacao: _classificacao,
            valorTotal: lerReais(_valor.text)!,
            dataOperacao: data,
            competencia: _competencia,
            formaPagamentoId: cartao != null
                ? idFormaPadrao(TipoFormaPagamento.credito)
                : _formaId,
            contaId: cartao != null ? null : _contaId,
            clienteId: _cliente?.id,
            fornecedorId: _fornecedor?.id,
            servicoId: _dividir ? null : _os?.id,
            rateio: rateio,
            finalidade: _finalidade.text,
            observacoes: _observacoes.text,
            responsavelId: _responsavelId,
            cartaoId: cartao?.id,
            faturaReferencia: cartao == null
                ? null
                : _previaCartao(cartao, 1).first.referencia,
            parcelas:
                _condicao == CondicaoLancamento.parcelado ||
                    _condicao == CondicaoLancamento.cartao
                ? int.parse(_parcelas.text)
                : 1,
            recorrenciaMeses: _condicao == CondicaoLancamento.recorrente
                ? int.parse(_meses.text)
                : 1,
            primeiroVencimento: cartao != null
                ? null
                : quitado
                ? lerData(_pagoEm.text) ?? data
                : lerData(_vencimento.text),
            pagoEm: quitado ? lerData(_pagoEm.text) : null,
            valorPago: quitado && _valorPago.text.trim().isNotEmpty
                ? lerReais(_valorPago.text)
                : null,
          ),
        );
      }
      if (_condicao == CondicaoLancamento.cartao) {
        _ultimoCartaoUsado = _cartaoId;
      }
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

  String get _titulo => _editando
      ? 'Corrigir ${widget.tipo.nome.toLowerCase()} '
            '${formatarNumeroLancamento(widget.existente!.lancamento.numero)}'
      : _despesa
      ? 'Lançar despesa'
      : 'Lançar receita';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _despesa ? Icons.arrow_upward : Icons.arrow_downward,
            color: _despesa ? CoresAquaplin.erro : CoresAquaplin.sucesso,
          ),
          const SizedBox(width: 8),
          Text(_titulo),
        ],
      ),
      content: SizedBox(
        width: 760,
        child: _carregando
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : Form(
                key: _form,
                child: SingleChildScrollView(child: _campos()),
              ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('lancamento.salvar'),
          onPressed: _salvando || _carregando ? null : _salvar,
          child: Text(_editando ? 'Salvar correção' : 'Lançar'),
        ),
      ],
    );
  }

  Widget _campos() {
    const espaco = SizedBox(height: 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_sugestao != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(8),
            color: const Color(0xFFE6EEF9),
            child: Text(_sugestao!, style: const TextStyle(fontSize: 12)),
          ),
        LinhaAdaptavel(
          children: [
            Expanded(flex: 3, child: _campoDescricao()),
            const SizedBox(width: 10),
            if (!_editando)
              Expanded(
                child: TextFormField(
                  key: const ValueKey('lancamento.valor'),
                  controller: _valor,
                  decoration: const InputDecoration(
                    labelText: 'Valor total (R\$) *',
                    hintText: 'Ex.: 250,00',
                  ),
                  validator: validarReais,
                  onChanged: (_) => setState(() {}),
                ),
              ),
          ],
        ),
        espaco,
        LinhaAdaptavel(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const ValueKey('lancamento.categoria'),
                initialValue: _categoriaId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoria *'),
                items: [
                  for (final c in _principais)
                    DropdownMenuItem(value: c.id, child: Text(c.nome)),
                ],
                onChanged: _escolherCategoria,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String?>(
                key: ValueKey('lancamento.subcategoria.$_categoriaId'),
                initialValue: _subcategoriaId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Subcategoria'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('—'),
                  ),
                  for (final c in _subs)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.nome)),
                ],
                onChanged: _subs.isEmpty
                    ? null
                    : (v) => setState(() => _subcategoriaId = v),
              ),
            ),
          ],
        ),
        if (_despesa) ...[espaco, _classificacaoDespesa()],
        espaco,
        LinhaAdaptavel(
          children: [
            if (!_editando) ...[
              Expanded(
                child: CampoData(
                  key: const ValueKey('lancamento.data'),
                  controller: _data,
                  rotulo: _despesa ? 'Data da despesa' : 'Data da emissão',
                  aoMudar: _dataMudou,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(child: _campoCompetencia()),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _responsavelId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: _despesa ? 'Quem gastou' : 'Responsável',
                ),
                items: [
                  for (final u in _usuarios)
                    DropdownMenuItem(value: u.id, child: Text(u.nome)),
                ],
                onChanged: (v) => setState(() => _responsavelId = v),
              ),
            ),
          ],
        ),
        if (_condicao != CondicaoLancamento.cartao) ...[
          espaco,
          LinhaAdaptavel(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: const ValueKey('lancamento.forma'),
                  initialValue: _formaId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: _despesa
                        ? 'Forma de pagamento'
                        : 'Forma de recebimento',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('—'),
                    ),
                    for (final f in _formas)
                      DropdownMenuItem<String?>(
                        value: f.id,
                        child: Text(f.nome),
                      ),
                  ],
                  onChanged: _escolherForma,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('lancamento.conta.$_contaId'),
                  initialValue: _contaId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Conta'),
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
              ),
            ],
          ),
        ],
        espaco,
        LinhaAdaptavel(
          children: [
            Expanded(
              child: CampoBusca(
                key: const ValueKey('lancamento.cliente'),
                rotulo: 'Cliente (quando houver)',
                valor: _cliente,
                buscar: (t) => buscarClientes(ref, t),
                aoEscolher: (e) => setState(() => _cliente = e),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CampoBusca(
                key: const ValueKey('lancamento.fornecedor'),
                rotulo: 'Fornecedor (quando houver)',
                valor: _fornecedor,
                buscar: (t) => buscarFornecedores(ref, t),
                aoEscolher: (e) => setState(() => _fornecedor = e),
              ),
            ),
          ],
        ),
        if (!_editando) ...[espaco, _campoOs()],
        espaco,
        TextFormField(
          controller: _finalidade,
          decoration: InputDecoration(
            labelText: 'Finalidade',
            hintText: _despesa
                ? 'Por que este gasto aconteceu? Ex.: troca da bomba do cliente'
                : 'Ex.: instalação do filtro novo',
          ),
        ),
        espaco,
        TextFormField(
          controller: _observacoes,
          decoration: const InputDecoration(labelText: 'Observações'),
          maxLines: 2,
        ),
        if (!_editando) ...[espaco, _condicaoPagamento()],
        if (_editando)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              'Valor e parcelas não mudam numa correção. Se o valor estiver '
              'errado, cancele este lançamento e lance de novo. Toda '
              'correção fica no histórico.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ),
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _erro!,
              key: const ValueKey('lancamento.erro'),
              style: const TextStyle(color: CoresAquaplin.erro),
            ),
          ),
      ],
    );
  }

  /// Ordem de Serviço do lançamento ou a divisão entre várias OS.
  Widget _campoOs() {
    final podeDividir = _condicao != CondicaoLancamento.recorrente;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _dividir
                  ? const Text(
                      'Dividido entre várias OS (a soma deve dar o valor total):',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    )
                  : CampoBusca(
                      key: const ValueKey('lancamento.os'),
                      rotulo: 'Ordem de Serviço (quando houver)',
                      dica: 'Número da OS ou nome do cliente',
                      valor: _os,
                      buscar: _buscarOs,
                      aoEscolher: _escolherOs,
                    ),
            ),
            if (podeDividir) ...[
              const SizedBox(width: 10),
              FilterChip(
                key: const ValueKey('lancamento.dividir'),
                avatar: const Icon(Icons.call_split, size: 18),
                label: const Text('Dividir entre OS'),
                selected: _dividir,
                onSelected: _ligarDivisao,
              ),
            ],
          ],
        ),
        if (_dividir) ...[
          for (final (i, r) in _rateio.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CampoBusca(
                      key: ValueKey('lancamento.rateio.os.$i'),
                      rotulo: 'OS ${i + 1}',
                      valor: r.os,
                      buscar: _buscarOs,
                      aoEscolher: (e) => setState(() => r.os = e),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('lancamento.rateio.valor.$i'),
                      controller: r.valor,
                      decoration: const InputDecoration(
                        labelText: 'Valor (R\$)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tirar esta OS',
                    onPressed: _rateio.length <= 2
                        ? null
                        : () => setState(() {
                            _rateio.removeAt(i).valor.dispose();
                          }),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: const ValueKey('lancamento.rateio.mais'),
                onPressed: () =>
                    setState(() => _rateio.add(_LinhaRateio(null))),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Mais uma OS'),
              ),
              TextButton.icon(
                key: const ValueKey('lancamento.rateio.igual'),
                onPressed: _dividirIgual,
                icon: const Icon(Icons.balance, size: 18),
                label: const Text('Dividir em partes iguais'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _campoDescricao() {
    if (_editando || _descricoesUsadas.isEmpty) {
      return TextFormField(
        key: const ValueKey('lancamento.descricao'),
        controller: _descricao,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Descrição *'),
        validator: (v) =>
            (v ?? '').trim().isEmpty ? 'Informe a descrição' : null,
      );
    }
    return RawAutocomplete<String>(
      textEditingController: _descricao,
      focusNode: _focoDescricao,
      optionsBuilder: (t) {
        final termo = normalizarTexto(t.text);
        if (termo.length < 2) return const [];
        return _descricoesUsadas
            .where((d) => normalizarTexto(d).contains(termo))
            .take(8);
      },
      onSelected: _aplicarUltimo,
      fieldViewBuilder: (context, controller, foco, enviar) => TextFormField(
        key: const ValueKey('lancamento.descricao'),
        controller: controller,
        focusNode: foco,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Descrição *',
          helperText: 'Comece a digitar: descrições já usadas aparecem',
        ),
        validator: (v) =>
            (v ?? '').trim().isEmpty ? 'Informe a descrição' : null,
      ),
      optionsViewBuilder: (context, escolher, opcoes) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220, maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final o in opcoes)
                  ListTile(
                    dense: true,
                    title: Text(o),
                    onTap: () => escolher(o),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _classificacaoDespesa() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Classificação *',
        filled: false,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final c in ClassificacaoDespesa.values)
            Tooltip(
              message: c.explicacao,
              child: ChoiceChip(
                key: ValueKey('lancamento.classificacao.${c.codigo}'),
                label: Text(c.nome),
                selected: _classificacao == c,
                onSelected: (_) => setState(() => _classificacao = c),
              ),
            ),
        ],
      ),
    );
  }

  Widget _campoCompetencia() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Mês de competência',
        helperText: 'A que mês o valor pertence',
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => setState(() {
              _competencia = somarMeses(_competencia, -1, dia: 1);
              _competenciaManual = true;
            }),
            child: const Icon(Icons.chevron_left, size: 18),
          ),
          Expanded(
            child: Text(
              mesAno(_competencia),
              key: const ValueKey('lancamento.competencia'),
              textAlign: TextAlign.center,
            ),
          ),
          InkWell(
            onTap: () => setState(() {
              _competencia = somarMeses(_competencia, 1, dia: 1);
              _competenciaManual = true;
            }),
            child: const Icon(Icons.chevron_right, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _condicaoPagamento() {
    final total = lerReais(_valor.text);
    final n = int.tryParse(_parcelas.text) ?? 0;
    String? resumoParcelas;
    if (total != null && total > 0 && n >= 1 && n <= 120) {
      final v = dividirEmParcelas(total, n);
      resumoParcelas = n == 1
          ? 'À vista (1×)'
          : v.first == v.last
          ? '$n× de ${formatarDinheiro(v.first)}'
          : '${n - 1}× de ${formatarDinheiro(v.first)} + 1× de '
                '${formatarDinheiro(v.last)} (centavos na última)';
    }
    final verbo = _despesa ? 'Pago' : 'Recebido';
    return Secao(
      titulo: _despesa ? 'Pagamento' : 'Recebimento',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<CondicaoLancamento>(
            key: const ValueKey('lancamento.condicao'),
            showSelectedIcon: false,
            segments: [
              for (final c in CondicaoLancamento.values)
                if (c != CondicaoLancamento.cartao || _cartoes.isNotEmpty)
                  ButtonSegment(
                    value: c,
                    label: Text(
                      c == CondicaoLancamento.quitado ? '$verbo agora' : c.nome,
                    ),
                  ),
            ],
            selected: {_condicao},
            onSelectionChanged: (s) => setState(() => _condicao = s.first),
          ),
          const SizedBox(height: 10),
          switch (_condicao) {
            CondicaoLancamento.quitado => LinhaAdaptavel(
              children: [
                Expanded(
                  child: CampoData(
                    controller: _pagoEm,
                    rotulo: _despesa
                        ? 'Data do pagamento'
                        : 'Data do recebimento',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const ValueKey('lancamento.valorPago'),
                    controller: _valorPago,
                    decoration: InputDecoration(
                      labelText: 'Valor ${verbo.toLowerCase()} (se foi parte)',
                      hintText: 'Vazio = valor total',
                    ),
                    validator: (v) => validarReais(v, obrigatorio: false),
                  ),
                ),
              ],
            ),
            CondicaoLancamento.pendente => CampoData(
              controller: _vencimento,
              rotulo: 'Vencimento',
            ),
            CondicaoLancamento.parcelado => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinhaAdaptavel(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('lancamento.parcelas'),
                        controller: _parcelas,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade de parcelas *',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return n == null || n < 2 || n > 120
                              ? 'De 2 a 120'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _vencimento,
                        rotulo: '1º vencimento',
                      ),
                    ),
                  ],
                ),
                if (resumoParcelas != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '$resumoParcelas · uma parcela por mês. Os vencimentos '
                      'podem ser ajustados depois, um a um.',
                      key: const ValueKey('lancamento.resumoParcelas'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.marinho,
                      ),
                    ),
                  ),
              ],
            ),
            CondicaoLancamento.cartao => _camposCartao(resumoParcelas),
            CondicaoLancamento.recorrente => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinhaAdaptavel(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _meses,
                        decoration: const InputDecoration(
                          labelText: 'Repetir por quantos meses *',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return n == null || n < 2 || n > 60
                              ? 'De 2 a 60'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _vencimento,
                        rotulo: '1º vencimento',
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Ex.: aluguel, internet. Cria um lançamento por mês, '
                    'com o mesmo valor, todos ligados entre si.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ),
              ],
            ),
          },
        ],
      ),
    );
  }

  List<({DateTime referencia, DateTime vencimento})> _previaCartao(
    CartaoCreditoRow c,
    int parcelas,
  ) {
    final data = lerData(_data.text) ?? DateTime.now();
    final base = referenciaDaFatura(c.diaFechamento, c.diaVencimento, data);
    return _fin.previaFaturas(
      c,
      data,
      parcelas,
      primeiraFatura: somarMeses(base, _deslocamentoFatura, dia: 1),
    );
  }

  Widget _camposCartao(String? resumoParcelas) {
    final cartao = _cartoes.where((c) => c.id == _cartaoId).firstOrNull;
    final n = int.tryParse(_parcelas.text) ?? 0;
    final previa = cartao == null || n < 1 || n > 120
        ? null
        : _previaCartao(cartao, n);
    const pequeno = TextStyle(fontSize: 12, color: CoresAquaplin.marinho);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinhaAdaptavel(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                key: const ValueKey('lancamento.cartao'),
                initialValue: _cartaoId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Cartão *'),
                items: [
                  for (final c in _cartoes)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(
                        c.finalDigitos == null
                            ? c.nome
                            : '${c.nome} (final ${c.finalDigitos})',
                      ),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _cartaoId = v;
                  _deslocamentoFatura = 0;
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                key: const ValueKey('lancamento.parcelasCartao'),
                controller: _parcelas,
                decoration: const InputDecoration(
                  labelText: 'Parcelas *',
                  hintText: '1 = à vista',
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 1 || n > 120 ? 'De 1 a 120' : null;
                },
              ),
            ),
          ],
        ),
        if (previa != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${resumoParcelas ?? ''}'
                  '${resumoParcelas == null ? '' : ' · '}'
                  '1ª parcela na fatura de ${mesAno(previa.first.referencia)} '
                  '(vence ${formatarData(previa.first.vencimento)})'
                  '${n > 1 ? ', última em ${mesAno(previa.last.referencia)}' : ''}.',
                  key: const ValueKey('lancamento.previaCartao'),
                  style: pequeno,
                ),
              ),
              Tooltip(
                message: 'Fatura anterior',
                child: IconButton(
                  icon: const Icon(Icons.chevron_left, size: 18),
                  onPressed: () => setState(() => _deslocamentoFatura--),
                ),
              ),
              Tooltip(
                message: 'Próxima fatura',
                child: IconButton(
                  icon: const Icon(Icons.chevron_right, size: 18),
                  onPressed: () => setState(() => _deslocamentoFatura++),
                ),
              ),
            ],
          ),
          const Text(
            'Cada parcela fica no seu mês e é paga junto com a fatura: o '
            'pagamento da fatura não lança a despesa de novo.',
            style: TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ],
      ],
    );
  }
}

/// Uma linha da divisão entre OS.
class _LinhaRateio {
  _LinhaRateio(this.os);
  Escolha? os;
  final valor = TextEditingController();
}
