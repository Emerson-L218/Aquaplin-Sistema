import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../servicos/anexos.dart'
    show ArquivoAnexo, escolherFotosCelularProvider;
import '../tema.dart';
import '../ui/formatos.dart';
import 'leitor_cupom.dart';

/// Celular: as despesas que o técnico lançou e a situação de cada uma.
class TelaMinhasDespesas extends ConsumerStatefulWidget {
  const TelaMinhasDespesas({super.key});

  @override
  ConsumerState<TelaMinhasDespesas> createState() => _TelaMinhasDespesasState();
}

class _TelaMinhasDespesasState extends ConsumerState<TelaMinhasDespesas> {
  Future<List<LinhaFinanceira>>? _lista;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    final sessao = ref.read(sessaoProvider)!;
    setState(() {
      _lista = ref
          .read(servicoFinanceiroProvider)
          .minhasDespesas(sessao.usuarioId);
    });
  }

  Future<void> _corrigir(LinhaFinanceira l) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaNovaDespesa(
          existente: l.lancamento,
          parcelasExistentes: l.parcela.totalParcelas,
        ),
      ),
    );
    if (ok == true) {
      ref.read(versaoCelularProvider.notifier).alterou();
      _carregar();
    }
  }

  Future<void> _nova() async {
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const TelaNovaDespesa()));
    if (ok == true) {
      ref.read(versaoCelularProvider.notifier).alterou();
      _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        foregroundColor: Colors.white,
        title: const Text('Minhas despesas'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('despesas.nova'),
        onPressed: _nova,
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa'),
      ),
      body: FutureBuilder<List<LinhaFinanceira>>(
        future: _lista,
        builder: (context, snap) {
          final itens = snap.data;
          if (itens == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (itens.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhuma despesa lançada. Toque em "Nova despesa" quando '
                  'gastar algo no trabalho (material, combustível, lanche…).',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // Uma linha por despesa (as parcelas aparecem juntas).
          final vistos = <String>{};
          final lancamentos = [
            for (final l in itens)
              if (vistos.add(l.lancamento.id)) l,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            children: [
              for (final l in lancamentos)
                Card(
                  child: ListTile(
                    key: ValueKey('despesas.item.${l.lancamento.descricao}'),
                    // Enquanto aguarda aprovação, o técnico corrige.
                    onTap:
                        l.lancamento.aprovacao ==
                            AprovacaoLancamento.aguardando.codigo
                        ? () => _corrigir(l)
                        : null,
                    title: Text(l.lancamento.descricao),
                    subtitle: Text(
                      [
                        formatarData(l.lancamento.dataOperacao),
                        ?l.categoria,
                        ?l.cliente,
                      ].join(' · '),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatarDinheiro(l.lancamento.valorTotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        _Situacao(l.lancamento),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Situacao extends StatelessWidget {
  const _Situacao(this.l);
  final LancamentoRow l;

  @override
  Widget build(BuildContext context) {
    final (texto, cor) = l.numero == null
        ? ('Aguardando envio', CoresAquaplin.textoSecundario)
        : switch (AprovacaoLancamento.doCodigo(l.aprovacao)) {
            AprovacaoLancamento.aprovado => ('Aprovada', CoresAquaplin.sucesso),
            AprovacaoLancamento.recusado => ('Recusada', CoresAquaplin.erro),
            AprovacaoLancamento.aguardando => (
              'Aguardando aprovação',
              CoresAquaplin.alerta,
            ),
          };
    return Text(texto, style: TextStyle(fontSize: 12, color: cor));
  }
}

/// Celular: lançar uma despesa do trabalho. Sugere a OS do dia e lê o
/// valor da foto do cupom.
class TelaNovaDespesa extends ConsumerStatefulWidget {
  const TelaNovaDespesa({
    super.key,
    this.existente,
    this.parcelasExistentes = 1,
  });

  /// Despesa que está sendo corrigida (abre preenchida).
  final LancamentoRow? existente;
  final int parcelasExistentes;

  @override
  ConsumerState<TelaNovaDespesa> createState() => _TelaNovaDespesaState();
}

class _TelaNovaDespesaState extends ConsumerState<TelaNovaDespesa> {
  final _form = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _finalidade = TextEditingController();
  DateTime _data = soData(DateTime.now());
  List<CategoriaFinanceiraRow> _categorias = const [];
  List<OpcaoOs> _osDoDia = const [];
  String? _categoriaId;
  String? _subcategoriaId;
  String? _servicoId;
  TipoFormaPagamento _forma = TipoFormaPagamento.dinheiro;
  int _parcelas = 1;
  ArquivoAnexo? _foto;
  String? _avisoFoto;
  bool _lendo = false;
  bool _salvando = false;
  bool _carregando = true;
  String? _erro;

  /// Despesas que o técnico mais lança: um toque preenche tudo.
  List<LancamentoRow> _frequentes = const [];

  /// Muda quando um toque preenche os campos (refaz as listas de escolha).
  int _preenchido = 0;

  bool get _corrigindo => widget.existente != null;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _finalidade.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final fin = ref.read(servicoFinanceiroProvider);
    final cats = await fin.categorias(_executor, TipoLancamento.despesa);
    final os = await fin.osDoDia(_executor, DateTime.now());
    final minhas = await fin.minhasDespesas(_executor);
    final e = widget.existente;
    // Corrigindo: a OS da despesa precisa estar na lista.
    final osDaData = e == null
        ? const <OpcaoOs>[]
        : await fin.osDoDia(_executor, e.dataOperacao);
    if (!mounted) return;
    if (e != null) {
      setState(() {
        _categorias = cats;
        _osDoDia = [
          ...os,
          for (final o in osDaData)
            if (!os.any((x) => x.servico.id == o.servico.id)) o,
        ];
        _descricao.text = e.descricao;
        _valor.text = formatarCentavos(e.valorTotal);
        _finalidade.text = e.finalidade ?? '';
        final cat = cats.where((c) => c.id == e.categoriaId).firstOrNull;
        _categoriaId = cat?.paiId ?? e.categoriaId;
        _subcategoriaId = e.subcategoriaId;
        _data = soData(e.dataOperacao);
        _servicoId = _osDoDia.any((o) => o.servico.id == e.servicoId)
            ? e.servicoId
            : null;
        _forma = _formaDe(e.formaPagamentoId) ?? _forma;
        _parcelas = widget.parcelasExistentes;
        _carregando = false;
      });
      return;
    }
    final contagem = <String, int>{};
    final exemplo = <String, LancamentoRow>{};
    for (final l in minhas) {
      if (l.parcela.numero != 1) continue;
      final chave = l.lancamento.descricao.trim().toLowerCase();
      contagem[chave] = (contagem[chave] ?? 0) + 1;
      exemplo.putIfAbsent(chave, () => l.lancamento);
    }
    final ordem = contagem.keys.toList()
      ..sort((a, b) => contagem[b]!.compareTo(contagem[a]!));
    setState(() {
      _frequentes = [for (final k in ordem.take(5)) exemplo[k]!];
      _categorias = cats;
      _osDoDia = os;
      // Agilidade: a OS mais recente do dia (do próprio técnico) já vem
      // escolhida.
      _servicoId = os.firstOrNull?.servico.id;
      // Agilidade: repete a forma de pagamento da última despesa.
      final ultima = minhas.firstOrNull?.lancamento;
      _forma = _formaDe(ultima?.formaPagamentoId) ?? _forma;
      _carregando = false;
    });
  }

  TipoFormaPagamento? _formaDe(String? formaId) => formaId == null
      ? null
      : TipoFormaPagamento.values
            .where((t) => idFormaPadrao(t) == formaId)
            .firstOrNull;

  /// Toque numa despesa frequente: descrição, categoria e forma iguais às
  /// da última vez (falta só o valor).
  void _usarFrequente(LancamentoRow l) {
    final cat = _categorias.where((c) => c.id == l.categoriaId).firstOrNull;
    setState(() {
      _preenchido++;
      _descricao.text = l.descricao;
      _categoriaId = cat?.paiId ?? l.categoriaId;
      _subcategoriaId = l.subcategoriaId;
      _forma = _formaDe(l.formaPagamentoId) ?? _forma;
      if (l.finalidade case final f?) _finalidade.text = f;
    });
  }

  List<CategoriaFinanceiraRow> get _principais =>
      _categorias.where((c) => c.paiId == null).toList();
  List<CategoriaFinanceiraRow> get _subs => _categorias
      .where((c) => _categoriaId != null && c.paiId == _categoriaId)
      .toList();

  Future<void> _tirarFoto(bool camera) async {
    final fotos = await ref.read(escolherFotosCelularProvider)(camera);
    if (fotos.isEmpty || !mounted) return;
    final foto = fotos.first;
    setState(() {
      _foto = foto;
      _lendo = true;
      _avisoFoto = null;
    });
    final texto = await ref.read(lerTextoDaFotoProvider)(foto.bytes, foto.nome);
    final valor = texto == null ? null : extrairValorDoCupom(texto);
    if (!mounted) return;
    setState(() {
      _lendo = false;
      if (valor != null) {
        _valor.text = formatarCentavos(valor);
        _avisoFoto =
            'Valor lido do cupom: ${formatarDinheiro(valor)}. Confira!';
      } else {
        _avisoFoto = 'Não consegui ler o valor. Digite-o abaixo.';
      }
    });
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_categoriaId == null) {
      setState(() => _erro = 'Escolha a categoria.');
      return;
    }
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final foto = _foto;
      final dados = DadosDespesaTecnico(
        descricao: _descricao.text.trim(),
        valor: lerReais(_valor.text)!,
        categoriaId: _categoriaId!,
        subcategoriaId: _subcategoriaId,
        data: _data,
        forma: _forma,
        parcelas: _forma == TipoFormaPagamento.credito ? _parcelas : 1,
        servicoId: _servicoId,
        finalidade: _finalidade.text.trim().isEmpty
            ? null
            : _finalidade.text.trim(),
        comprovante: foto == null
            ? null
            : DadosComprovante(nomeArquivo: foto.nome, bytes: foto.bytes),
      );
      if (widget.existente case final e?) {
        await ref.read(corrigirDespesaTecnicoProvider)(_executor, e.id, dados);
      } else {
        await ref.read(registrarDespesaTecnicoProvider)(_executor, dados);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _corrigindo
                  ? 'Despesa corrigida. A correção vai para o escritório na '
                        'próxima sincronização.'
                  : 'Despesa guardada. Ela vai para o escritório na próxima '
                        'sincronização.',
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para lançar despesas.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 12);
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        foregroundColor: Colors.white,
        title: Text(_corrigindo ? 'Corrigir despesa' : 'Nova despesa'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_frequentes.isNotEmpty) ...[
                    const Text(
                      'Mais lançadas (um toque preenche):',
                      style: TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final l in _frequentes)
                          ActionChip(
                            key: ValueKey('despesa.rapida.${l.descricao}'),
                            label: Text(l.descricao),
                            onPressed: () => _usarFrequente(l),
                          ),
                      ],
                    ),
                    espaco,
                  ],
                  if (!_corrigindo)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('despesa.foto'),
                            onPressed: _lendo ? null : () => _tirarFoto(true),
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: Text(
                              _foto == null
                                  ? 'Fotografar o cupom'
                                  : 'Tirar outra foto',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Escolher da galeria',
                          onPressed: _lendo ? null : () => _tirarFoto(false),
                          icon: const Icon(Icons.photo_library_outlined),
                        ),
                      ],
                    ),
                  if (_lendo)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(),
                    ),
                  if (_foto != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Foto: ${_foto!.nome}'
                        '${_avisoFoto == null ? '' : '\n$_avisoFoto'}',
                        key: const ValueKey('despesa.avisoFoto'),
                        style: const TextStyle(
                          fontSize: 13,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                  espaco,
                  TextFormField(
                    key: const ValueKey('despesa.valor'),
                    controller: _valor,
                    decoration: const InputDecoration(
                      labelText: 'Valor (R\$) *',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) =>
                        (lerReais(v) ?? 0) <= 0 ? 'Informe o valor.' : null,
                  ),
                  espaco,
                  TextFormField(
                    key: const ValueKey('despesa.descricao'),
                    controller: _descricao,
                    decoration: const InputDecoration(
                      labelText: 'O que foi comprado/pago *',
                      hintText: 'Ex.: luva de 50 mm, gasolina, almoço',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Descreva a despesa.' : null,
                  ),
                  espaco,
                  KeyedSubtree(
                    key: ValueKey('despesa.preenchida.$_preenchido'),
                    child: DropdownButtonFormField<String>(
                      key: const ValueKey('despesa.categoria'),
                      initialValue: _categoriaId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Categoria *',
                      ),
                      items: [
                        for (final c in _principais)
                          DropdownMenuItem(value: c.id, child: Text(c.nome)),
                      ],
                      onChanged: (v) => setState(() {
                        _categoriaId = v;
                        _subcategoriaId = null;
                      }),
                    ),
                  ),
                  if (_subs.isNotEmpty) ...[
                    espaco,
                    DropdownButtonFormField<String?>(
                      key: ValueKey('despesa.sub.$_categoriaId.$_preenchido'),
                      initialValue: _subcategoriaId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Subcategoria',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(child: Text('—')),
                        for (final c in _subs)
                          DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.nome),
                          ),
                      ],
                      onChanged: (v) => setState(() => _subcategoriaId = v),
                    ),
                  ],
                  espaco,
                  DropdownButtonFormField<String?>(
                    key: const ValueKey('despesa.os'),
                    initialValue: _servicoId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Ordem de Serviço',
                      helperText: _osDoDia.isEmpty
                          ? 'Nenhum serviço registrado hoje.'
                          : 'Sugerimos o serviço mais recente de hoje.',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        child: Text('Sem OS (gasto geral)'),
                      ),
                      for (final o in _osDoDia)
                        DropdownMenuItem<String?>(
                          value: o.servico.id,
                          child: Text(
                            o.rotulo.replaceFirst(
                              'OS (a definir)',
                              'OS de hoje',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _servicoId = v),
                  ),
                  espaco,
                  const Text('Como pagou'),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final f in [
                        TipoFormaPagamento.dinheiro,
                        TipoFormaPagamento.pix,
                        TipoFormaPagamento.debito,
                        TipoFormaPagamento.credito,
                      ])
                        ChoiceChip(
                          key: ValueKey('despesa.forma.${f.codigo}'),
                          label: Text(f.nome),
                          selected: _forma == f,
                          onSelected: (_) => setState(() => _forma = f),
                        ),
                    ],
                  ),
                  if (_forma == TipoFormaPagamento.credito) ...[
                    espaco,
                    DropdownButtonFormField<int>(
                      key: const ValueKey('despesa.parcelas'),
                      initialValue: _parcelas,
                      decoration: const InputDecoration(
                        labelText: 'Parcelas no cartão',
                      ),
                      items: [
                        for (var n = 1; n <= 12; n++)
                          DropdownMenuItem(
                            value: n,
                            child: Text(n == 1 ? 'À vista' : '${n}x'),
                          ),
                      ],
                      onChanged: (v) => setState(() => _parcelas = v ?? 1),
                    ),
                  ],
                  espaco,
                  InkWell(
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _data,
                        firstDate: DateTime(DateTime.now().year - 1),
                        lastDate: DateTime.now(),
                      );
                      if (d != null) setState(() => _data = d);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Data'),
                      child: Text(formatarData(_data)),
                    ),
                  ),
                  espaco,
                  TextFormField(
                    controller: _finalidade,
                    decoration: const InputDecoration(
                      labelText: 'Para quê? (opcional)',
                    ),
                  ),
                  if (_erro != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _erro!,
                        style: const TextStyle(color: CoresAquaplin.erro),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const ValueKey('despesa.salvar'),
                    onPressed: _salvando || _lendo ? null : _salvar,
                    icon: const Icon(Icons.check),
                    label: Text(
                      _corrigindo ? 'Guardar correção' : 'Guardar despesa',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A despesa vai para o escritório e fica aguardando a '
                    'aprovação do administrador.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
