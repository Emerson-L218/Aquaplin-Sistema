import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Salva o PDF (janela "Salvar como") e o abre. Devolve onde ficou, ou
/// `null` se cancelou. Os testes substituem.
final salvarPdfProvider =
    Provider<Future<String?> Function(String nome, Uint8List bytes)>(
      (ref) => (nome, bytes) async {
        final uri = await FilePicker.saveFile(
          dialogTitle: 'Salvar o PDF do orçamento',
          fileName: nome,
          bytes: bytes,
          mimeType: 'application/pdf',
        );
        if (uri == null) return null;
        await launchUrl(uri);
        return uri.toFilePath();
      },
    );

/// Gera o PDF do orçamento com a marca e a fonte do aplicativo.
Future<Uint8List> pdfDoOrcamento(WidgetRef ref, OrcamentoDetalhe d) async {
  final orc = ref.read(servicoOrcamentosProvider);
  Uint8List? logo;
  ByteData? fonte;
  ByteData? negrito;
  try {
    logo = (await rootBundle.load('assets/marca/logo_azul.png')).buffer
        .asUint8List();
    fonte = await rootBundle.load('assets/fontes/Roboto-Regular.ttf');
    negrito = await rootBundle.load('assets/fontes/Roboto-Bold.ttf');
  } on Object {
    // Sem os arquivos (não deve acontecer): PDF sem logo, fonte padrão.
  }
  return gerarPdfOrcamento(
    d,
    await orc.dadosEmpresa(),
    logo: logo,
    fonte: fonte,
    fonteNegrito: negrito,
  );
}

(String, Color) corSituacaoOrcamento(OrcamentoDetalhe d, DateTime hoje) {
  if (d.vencido(hoje)) return ('Vencido', CoresAquaplin.alerta);
  return switch (d.situacao) {
    SituacaoOrcamento.rascunho => ('Rascunho', CoresAquaplin.textoSecundario),
    SituacaoOrcamento.enviado => ('Enviado', CoresAquaplin.medio),
    SituacaoOrcamento.aprovado => ('Aprovado', CoresAquaplin.sucesso),
    SituacaoOrcamento.recusado => ('Recusado', CoresAquaplin.erro),
    SituacaoOrcamento.cancelado => ('Cancelado', CoresAquaplin.textoSecundario),
  };
}

/// Orçamentos: lista, novo, detalhe (PDF, aprovar, recusar, duplicar).
class TelaOrcamentos extends ConsumerStatefulWidget {
  const TelaOrcamentos({super.key});

  @override
  ConsumerState<TelaOrcamentos> createState() => _TelaOrcamentosState();
}

class _TelaOrcamentosState extends ConsumerState<TelaOrcamentos> {
  List<OrcamentoDetalhe> _lista = const [];
  SituacaoOrcamento? _situacao;
  final _texto = TextEditingController();
  Object? _erro;
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final lista = await ref
          .read(servicoOrcamentosProvider)
          .pesquisar(_u, situacao: _situacao, texto: _texto.text);
      if (mounted) {
        setState(() {
          _lista = lista;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _alterou() => ref.read(versaoFinanceiroProvider.notifier).alterou();

  Future<void> _novo() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DialogoEditarOrcamento(),
    );
    if (id == null) return;
    _alterou();
    if (mounted) await _abrir(id);
  }

  Future<void> _abrir(String id) async {
    await showDialog<void>(
      context: context,
      builder: (_) => DialogoDetalheOrcamento(id: id),
    );
    _alterou();
  }

  Future<void> _empresa() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const DialogoDadosEmpresa(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final hoje = DateTime.now();
    final abertos = _lista.where((d) => d.situacao.editavel);
    final totalAbertos = abertos.fold<int>(0, (s, d) => s + d.total);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Orçamentos',
        icone: Icons.request_quote_outlined,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('orcamentos.empresa'),
            onPressed: _empresa,
            icon: const Icon(Icons.business_outlined, color: Colors.white),
            label: const Text(
              'Dados da empresa no PDF',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('orcamentos.novo'),
            onPressed: _novo,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Novo orçamento',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: _erro != null
            ? Text('Não foi possível carregar: $_erro')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 260,
                        child: TextField(
                          controller: _texto,
                          decoration: const InputDecoration(
                            labelText: 'Procurar (número, cliente, título)',
                            suffixIcon: Icon(Icons.search, size: 18),
                          ),
                          onSubmitted: (_) => _carregar(),
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Todos'),
                        selected: _situacao == null,
                        onSelected: (_) {
                          setState(() => _situacao = null);
                          _carregar();
                        },
                      ),
                      for (final s in SituacaoOrcamento.values)
                        ChoiceChip(
                          key: ValueKey('orcamentos.filtro.${s.codigo}'),
                          label: Text(s.nome),
                          selected: _situacao == s,
                          onSelected: (_) {
                            setState(() => _situacao = s);
                            _carregar();
                          },
                        ),
                      Text(
                        'Em aberto: ${abertos.length} · '
                        '${formatarDinheiro(totalAbertos)}',
                        key: const ValueKey('orcamentos.abertos'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: CoresAquaplin.marinho,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _lista.isEmpty
                        ? const Center(
                            child: Text(
                              'Nenhum orçamento. Clique em "Novo orçamento".',
                            ),
                          )
                        : Material(
                            type: MaterialType.transparency,
                            child: ListView.separated(
                              itemCount: _lista.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final d = _lista[i];
                                final (rotulo, cor) = corSituacaoOrcamento(
                                  d,
                                  hoje,
                                );
                                return ListTile(
                                  key: ValueKey('orcamento.${d.numero}'),
                                  dense: true,
                                  onTap: () => _abrir(d.orcamento.id),
                                  leading: Text(
                                    d.numero,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: CoresAquaplin.marinho,
                                    ),
                                  ),
                                  title: Text(
                                    '${d.cliente.nome} · ${d.orcamento.titulo}',
                                  ),
                                  subtitle: Text(
                                    [
                                      formatarData(d.orcamento.data),
                                      d.tipo.nome,
                                      if (d.orcamento.validoAte != null)
                                        'válido até ${formatarData(d.orcamento.validoAte!)}',
                                      if (d.numeroOs != null) d.numeroOs!,
                                    ].join(' · '),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      EtiquetaSituacao(rotulo, cor),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 110,
                                        child: Text(
                                          formatarDinheiro(d.total),
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Detalhe: itens, totais (com custo e resultado previstos, que não vão
/// no PDF) e as ações.
class DialogoDetalheOrcamento extends ConsumerStatefulWidget {
  const DialogoDetalheOrcamento({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DialogoDetalheOrcamento> createState() =>
      _DialogoDetalheOrcamentoState();
}

class _DialogoDetalheOrcamentoState
    extends ConsumerState<DialogoDetalheOrcamento> {
  OrcamentoDetalhe? _d;
  bool _ocupado = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoOrcamentos get _orc => ref.read(servicoOrcamentosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final d = await _orc.detalhe(_u, widget.id);
    if (mounted) setState(() => _d = d);
  }

  Future<void> _acao(Future<void> Function() f) async {
    setState(() => _ocupado = true);
    try {
      await f();
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _pdf() => _acao(() async {
    final d = _d!;
    final bytes = await pdfDoOrcamento(ref, d);
    final caminho = await ref.read(salvarPdfProvider)(
      '${d.numero} ${d.cliente.nome}.pdf'.replaceAll(
        RegExp(r'[\\/:*?"<>|]'),
        '',
      ),
      bytes,
    );
    if (caminho == null) return;
    await _orc.marcarEnviado(_u, d.orcamento.id);
    if (mounted) mostrarAviso(context, 'PDF salvo em $caminho');
  });

  Future<void> _editar() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoEditarOrcamento(atual: _d),
    );
    if (id != null) await _carregar();
  }

  Future<void> _aprovar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoAprovarOrcamento(detalhe: _d!),
    );
    if (ok == true) await _carregar();
  }

  Future<void> _recusar({bool cancelar = false}) async {
    final motivo = await pedirMotivo(
      context,
      titulo: cancelar ? 'Cancelar orçamento' : 'Cliente recusou',
      rotulo: 'Motivo',
      explicacao: cancelar
          ? 'Use para orçamento feito por engano. Fica no histórico.'
          : 'O motivo ajuda a melhorar os próximos orçamentos.',
      confirmar: cancelar ? 'Cancelar orçamento' : 'Registrar recusa',
    );
    if (motivo == null) return;
    await _acao(
      () => cancelar
          ? _orc.cancelar(_u, widget.id, motivo)
          : _orc.recusar(_u, widget.id, motivo),
    );
  }

  Future<void> _duplicar() async {
    final id = await _orc.duplicar(_u, widget.id);
    if (!mounted) return;
    Navigator.pop(context);
    await showDialog<void>(
      context: context,
      builder: (_) => DialogoDetalheOrcamento(id: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    if (d == null) {
      return const AlertDialog(content: LinearProgressIndicator());
    }
    final o = d.orcamento;
    final (rotulo, cor) = corSituacaoOrcamento(d, DateTime.now());
    final editavel = d.situacao.editavel;
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text('${d.numero} · ${o.titulo}')),
          EtiquetaSituacao(rotulo, cor),
        ],
      ),
      content: SizedBox(
        width: 820,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  d.cliente.nome,
                  d.tipo.nome,
                  formatarData(o.data),
                  if (o.validoAte != null)
                    'válido até ${formatarData(o.validoAte!)}',
                ].join(' · '),
              ),
              const SizedBox(height: 8),
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(4),
                  1: FlexColumnWidth(1.2),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.4),
                  4: FlexColumnWidth(1.4),
                },
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Color(0xFFE6EEF9)),
                    children: [
                      _Celula('Item', negrito: true),
                      _Celula('Qtd.', negrito: true, direita: true),
                      _Celula('Valor unit.', negrito: true, direita: true),
                      _Celula('Total', negrito: true, direita: true),
                      _Celula('Custo previsto', negrito: true, direita: true),
                    ],
                  ),
                  for (final i in d.itens)
                    TableRow(
                      children: [
                        _Celula(
                          '${i.descricao} (${TipoItemOrcamento.doCodigo(i.tipo).nome.toLowerCase()})',
                        ),
                        _Celula(
                          formatarQuantidade(i.quantidade, i.unidade),
                          direita: true,
                        ),
                        _Celula(
                          formatarDinheiro(i.valorUnitario),
                          direita: true,
                        ),
                        _Celula(
                          formatarDinheiro(
                            (i.quantidade * i.valorUnitario).round(),
                          ),
                          direita: true,
                        ),
                        _Celula(
                          i.custoUnitario == null
                              ? '–'
                              : formatarDinheiro(
                                  (i.quantidade * i.custoUnitario!).round(),
                                ),
                          direita: true,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  if (o.desconto > 0)
                    Text('Desconto: ${formatarDinheiro(o.desconto)}'),
                  Text(
                    'Total ao cliente: ${formatarDinheiro(d.total)}',
                    key: const ValueKey('orcamento.total'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text('Custo previsto: ${formatarDinheiro(d.custoPrevisto)}'),
                  Text(
                    'Resultado previsto: ${formatarDinheiro(d.resultadoPrevisto)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: d.resultadoPrevisto < 0
                          ? CoresAquaplin.erro
                          : CoresAquaplin.sucesso,
                    ),
                  ),
                ],
              ),
              const Text(
                'Custo e resultado previstos são só para a AquaPlin: não '
                'aparecem no PDF.',
                style: TextStyle(
                  fontSize: 11,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              if (o.condicoesPagamento != null)
                LinhaInfo('Pagamento', o.condicoesPagamento!),
              if (o.prazoExecucao != null) LinhaInfo('Prazo', o.prazoExecucao!),
              if (o.observacoes != null)
                LinhaInfo('Observações', o.observacoes!),
              if (o.motivoRecusa != null) LinhaInfo('Motivo', o.motivoRecusa!),
              if (d.numeroOs != null)
                LinhaInfo(
                  'Virou',
                  [
                    d.numeroOs!,
                    for (final l in d.receitas)
                      'receita ${formatarNumeroLancamento(l.numero)}',
                  ].join(' · '),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        TextButton(
          key: const ValueKey('orcamento.duplicar'),
          onPressed: _ocupado ? null : _duplicar,
          child: const Text('Duplicar'),
        ),
        if (editavel) ...[
          TextButton(
            key: const ValueKey('orcamento.cancelar'),
            onPressed: _ocupado ? null : () => _recusar(cancelar: true),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const ValueKey('orcamento.recusar'),
            onPressed: _ocupado ? null : _recusar,
            child: const Text('Cliente recusou'),
          ),
          OutlinedButton(
            key: const ValueKey('orcamento.editar'),
            onPressed: _ocupado ? null : _editar,
            child: const Text('Editar'),
          ),
        ],
        OutlinedButton.icon(
          key: const ValueKey('orcamento.pdf'),
          onPressed: _ocupado ? null : _pdf,
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Gerar PDF'),
        ),
        if (editavel)
          FilledButton(
            key: const ValueKey('orcamento.aprovar'),
            onPressed: _ocupado ? null : _aprovar,
            child: const Text('Cliente aprovou'),
          ),
      ],
    );
  }
}

class _Celula extends StatelessWidget {
  const _Celula(this.texto, {this.negrito = false, this.direita = false});
  final String texto;
  final bool negrito;
  final bool direita;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    child: Text(
      texto,
      textAlign: direita ? TextAlign.right : TextAlign.left,
      style: TextStyle(
        fontSize: 13,
        fontWeight: negrito ? FontWeight.w700 : null,
      ),
    ),
  );
}

const _unidadesItem = ['un', 'h', 'm', 'm²', 'm³', 'kg', 'g', 'L', 'mL'];

class _ItemTela {
  _ItemTela({
    this.tipo = TipoItemOrcamento.servico,
    String descricao = '',
    String quantidade = '1',
    this.unidade,
    String valor = '',
    String custo = '',
  }) : descricao = TextEditingController(text: descricao),
       qtd = TextEditingController(text: quantidade),
       valor = TextEditingController(text: valor),
       custo = TextEditingController(text: custo);

  TipoItemOrcamento tipo;
  final TextEditingController descricao;
  final TextEditingController qtd;
  final TextEditingController valor;
  final TextEditingController custo;
  String? unidade;

  int get total =>
      ((lerDecimal(qtd.text) ?? 0) * (lerReais(valor.text) ?? 0)).round();

  void dispose() {
    descricao.dispose();
    qtd.dispose();
    valor.dispose();
    custo.dispose();
  }
}

/// Novo orçamento ou edição (antes da decisão).
class DialogoEditarOrcamento extends ConsumerStatefulWidget {
  const DialogoEditarOrcamento({super.key, this.atual});

  final OrcamentoDetalhe? atual;

  @override
  ConsumerState<DialogoEditarOrcamento> createState() =>
      _DialogoEditarOrcamentoState();
}

class _DialogoEditarOrcamentoState
    extends ConsumerState<DialogoEditarOrcamento> {
  final _form = GlobalKey<FormState>();
  Escolha? _cliente;
  TipoOrcamento _tipo = TipoOrcamento.manutencao;
  final _titulo = TextEditingController();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _validade = TextEditingController(
    text: formatarData(DateTime.now().add(const Duration(days: 15))),
  );
  final _desconto = TextEditingController();
  final _condicoes = TextEditingController(text: 'À vista, na conclusão.');
  final _prazo = TextEditingController();
  final _obs = TextEditingController();
  final _itens = <_ItemTela>[];
  bool _salvando = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoOrcamentos get _orc => ref.read(servicoOrcamentosProvider);

  @override
  void initState() {
    super.initState();
    final a = widget.atual;
    if (a == null) {
      _itens.add(_ItemTela());
      return;
    }
    final o = a.orcamento;
    _cliente = Escolha(a.cliente.id, a.cliente.nome);
    _tipo = a.tipo;
    _titulo.text = o.titulo;
    _data.text = formatarData(o.data);
    _validade.text = o.validoAte == null ? '' : formatarData(o.validoAte!);
    _desconto.text = o.desconto == 0 ? '' : formatarCentavos(o.desconto);
    _condicoes.text = o.condicoesPagamento ?? '';
    _prazo.text = o.prazoExecucao ?? '';
    _obs.text = o.observacoes ?? '';
    for (final i in a.itens) {
      _itens.add(
        _ItemTela(
          tipo: TipoItemOrcamento.doCodigo(i.tipo),
          descricao: i.descricao,
          quantidade: formatarQuantidade(i.quantidade),
          unidade: i.unidade,
          valor: formatarCentavos(i.valorUnitario),
          custo: i.custoUnitario == null
              ? ''
              : formatarCentavos(i.custoUnitario!),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _data,
      _validade,
      _desconto,
      _condicoes,
      _prazo,
      _obs,
    ]) {
      c.dispose();
    }
    for (final i in _itens) {
      i.dispose();
    }
    super.dispose();
  }

  int get _subtotal => _itens.fold(0, (s, i) => s + i.total);

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_cliente == null) {
      mostrarErro(context, ErroRegra('Escolha o cliente.'));
      return;
    }
    final dados = DadosOrcamento(
      clienteId: _cliente!.id,
      tipo: _tipo,
      titulo: _titulo.text,
      data: lerData(_data.text)!,
      validoAte: lerData(_validade.text),
      desconto: lerReais(_desconto.text) ?? 0,
      condicoesPagamento: _condicoes.text,
      prazoExecucao: _prazo.text,
      observacoes: _obs.text,
      itens: [
        for (final i in _itens)
          ItemOrcamentoDados(
            tipo: i.tipo,
            descricao: i.descricao.text,
            quantidade: lerDecimal(i.qtd.text) ?? 0,
            unidade: i.unidade,
            valorUnitario: lerReais(i.valor.text) ?? 0,
            custoUnitario: lerReais(i.custo.text),
          ),
      ],
    );
    setState(() => _salvando = true);
    try {
      final a = widget.atual;
      final String id;
      if (a == null) {
        id = await _orc.criar(_u, dados);
      } else {
        await _orc.alterar(_u, a.orcamento.id, dados);
        id = a.orcamento.id;
      }
      if (mounted) Navigator.pop(context, id);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desconto = lerReais(_desconto.text) ?? 0;
    return AlertDialog(
      title: Text(
        widget.atual == null
            ? 'Novo orçamento'
            : 'Editar ${widget.atual!.numero}',
      ),
      content: SizedBox(
        width: 980,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CampoBusca(
                        key: const ValueKey('orc.cliente'),
                        rotulo: 'Cliente *',
                        buscar: (t) => buscarClientes(ref, t),
                        valor: _cliente,
                        aoEscolher: (e) => setState(() => _cliente = e),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<TipoOrcamento>(
                        key: const ValueKey('orc.tipo'),
                        isExpanded: true,
                        initialValue: _tipo,
                        decoration: const InputDecoration(labelText: 'Tipo'),
                        items: [
                          for (final t in TipoOrcamento.values)
                            DropdownMenuItem(value: t, child: Text(t.nome)),
                        ],
                        onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(controller: _data, rotulo: 'Data'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _validade,
                        rotulo: 'Válido até',
                        obrigatorio: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('orc.titulo'),
                  controller: _titulo,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    hintText: 'Ex.: Troca da bomba e do filtro',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Informe o título' : null,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Itens (o custo previsto não aparece no PDF)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                for (final (n, item) in _itens.indexed) _linha(n, item),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('orc.maisItem'),
                    onPressed: () => setState(() => _itens.add(_ItemTela())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Mais um item'),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Subtotal ${formatarDinheiro(_subtotal)} · Total '
                        '${formatarDinheiro(_subtotal - desconto)}',
                        key: const ValueKey('orc.totalTela'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        key: const ValueKey('orc.desconto'),
                        controller: _desconto,
                        decoration: const InputDecoration(
                          labelText: 'Desconto',
                          prefixText: 'R\$ ',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => validarReais(v, obrigatorio: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _condicoes,
                        decoration: const InputDecoration(
                          labelText: 'Condições de pagamento',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prazo,
                        decoration: const InputDecoration(
                          labelText: 'Prazo de execução',
                          hintText: 'Ex.: 3 dias úteis',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _obs,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Observações'),
                ),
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
          key: const ValueKey('orc.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar orçamento'),
        ),
      ],
    );
  }

  Widget _linha(int n, _ItemTela item) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: DropdownButtonFormField<TipoItemOrcamento>(
              isExpanded: true,
              initialValue: item.tipo,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final t in TipoItemOrcamento.values)
                  DropdownMenuItem(value: t, child: Text(t.nome)),
              ],
              onChanged: (v) => setState(() => item.tipo = v ?? item.tipo),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Autocomplete<OrcamentoItemRow>(
              displayStringForOption: (i) => i.descricao,
              optionsBuilder: (t) async {
                if (t.text.trim().length < 2) return const [];
                return _orc.itensUsados(_u, texto: t.text);
              },
              onSelected: (i) => setState(() {
                // Agilidade: o último preço e custo deste item.
                item.descricao.text = i.descricao;
                item.tipo = TipoItemOrcamento.doCodigo(i.tipo);
                item.unidade = i.unidade;
                item.valor.text = formatarCentavos(i.valorUnitario);
                item.custo.text = i.custoUnitario == null
                    ? ''
                    : formatarCentavos(i.custoUnitario!);
              }),
              fieldViewBuilder: (context, controller, foco, enviar) {
                if (controller.text.isEmpty && item.descricao.text.isNotEmpty) {
                  controller.text = item.descricao.text;
                }
                return TextFormField(
                  key: ValueKey('orc.descricao.$n'),
                  controller: controller,
                  focusNode: foco,
                  decoration: const InputDecoration(labelText: 'Descrição *'),
                  onChanged: (v) => item.descricao.text = v,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Descreva o item' : null,
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: TextFormField(
              key: ValueKey('orc.qtd.$n'),
              controller: item.qtd,
              decoration: const InputDecoration(labelText: 'Qtd. *'),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final q = lerDecimal(v);
                return q == null || q <= 0 ? 'Informe' : null;
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: item.unidade,
              decoration: const InputDecoration(labelText: 'Unid.'),
              items: [
                const DropdownMenuItem(value: null, child: Text('–')),
                for (final u in _unidadesItem)
                  DropdownMenuItem(value: u, child: Text(u)),
              ],
              onChanged: (v) => setState(() => item.unidade = v),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: TextFormField(
              key: ValueKey('orc.valor.$n'),
              controller: item.valor,
              decoration: const InputDecoration(
                labelText: 'Valor unit. *',
                prefixText: 'R\$ ',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if ((v ?? '').trim() == '0' || (v ?? '').trim() == '0,00') {
                  return null;
                }
                return validarReais(v);
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: TextFormField(
              key: ValueKey('orc.custo.$n'),
              controller: item.custo,
              decoration: const InputDecoration(
                labelText: 'Custo unit.',
                prefixText: 'R\$ ',
              ),
              validator: (v) => validarReais(v, obrigatorio: false),
            ),
          ),
          SizedBox(
            width: 100,
            child: Padding(
              padding: const EdgeInsets.only(top: 14, left: 6),
              child: Text(
                formatarDinheiro(item.total),
                textAlign: TextAlign.right,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tirar este item',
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
}

/// O cliente aprovou: data do serviço (entra na Agenda), tipo e técnico,
/// e a receita a receber.
class DialogoAprovarOrcamento extends ConsumerStatefulWidget {
  const DialogoAprovarOrcamento({super.key, required this.detalhe});

  final OrcamentoDetalhe detalhe;

  @override
  ConsumerState<DialogoAprovarOrcamento> createState() =>
      _DialogoAprovarOrcamentoState();
}

class _DialogoAprovarOrcamentoState
    extends ConsumerState<DialogoAprovarOrcamento> {
  final _form = GlobalKey<FormState>();
  final _data = TextEditingController(
    text: formatarData(DateTime.now().add(const Duration(days: 1))),
  );
  final _hora = TextEditingController(text: '08:00');
  final _parcelas = TextEditingController(text: '1');
  final _vencimento = TextEditingController();
  List<TipoServicoRow> _tipos = const [];
  List<UsuarioRow> _usuarios = const [];
  String? _tipoId;
  String? _tecnicoId;
  bool _receita = true;
  bool _salvando = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _preparar();
  }

  Future<void> _preparar() async {
    final tipos = await ref.read(servicoAtendimentosProvider).tipos(_u);
    var usuarios = <UsuarioRow>[];
    try {
      usuarios = await ref.read(servicoFinanceiroProvider).responsaveis(_u);
    } on AcessoNegado {
      usuarios = [];
    }
    if (!mounted) return;
    final sugerido = chaveTipoServico(widget.detalhe.tipo.tipoServicoSugerido);
    setState(() {
      _tipos = tipos;
      _usuarios = usuarios;
      _tipoId = tipos
          .where((t) => chaveTipoServico(t.nome) == sugerido)
          .firstOrNull
          ?.id;
    });
  }

  @override
  void dispose() {
    for (final c in [_data, _hora, _parcelas, _vencimento]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final dia = lerData(_data.text)!;
    final hm = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(_hora.text.trim());
    final quando = DateTime(
      dia.year,
      dia.month,
      dia.day,
      int.tryParse(hm?.group(1) ?? '') ?? 8,
      int.tryParse(hm?.group(2) ?? '') ?? 0,
    );
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoOrcamentosProvider)
          .aprovar(
            _u,
            widget.detalhe.orcamento.id,
            DadosAprovacao(
              dataServico: quando,
              tipoServicoId: _tipoId,
              tecnicoId: _tecnicoId,
              gerarReceita: _receita,
              parcelas: int.tryParse(_parcelas.text) ?? 1,
              primeiroVencimento: lerData(_vencimento.text),
            ),
          );
      if (mounted) {
        mostrarAviso(
          context,
          'Aprovado: a OS foi agendada${_receita ? ' e a receita lançada' : ''}.',
        );
        Navigator.pop(context, true);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detalhe;
    return AlertDialog(
      title: Text('Cliente aprovou ${d.numero}'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${d.cliente.nome} · ${formatarDinheiro(d.total)}. Vira uma '
                'Ordem de Serviço agendada (aparece na Agenda).',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CampoData(
                      controller: _data,
                      rotulo: 'Dia do serviço',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('aprovar.hora'),
                      controller: _hora,
                      decoration: const InputDecoration(labelText: 'Hora'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: const ValueKey('aprovar.tipo'),
                      isExpanded: true,
                      initialValue: _tipoId,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de serviço',
                      ),
                      items: [
                        for (final t in _tipos)
                          DropdownMenuItem(value: t.id, child: Text(t.nome)),
                      ],
                      onChanged: (v) => setState(() => _tipoId = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: _tecnicoId,
                      decoration: const InputDecoration(labelText: 'Técnico'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('A definir'),
                        ),
                        for (final u in _usuarios)
                          DropdownMenuItem(value: u.id, child: Text(u.nome)),
                      ],
                      onChanged: (v) => setState(() => _tecnicoId = v),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                key: const ValueKey('aprovar.receita'),
                contentPadding: EdgeInsets.zero,
                value: _receita,
                onChanged: (v) => setState(() => _receita = v ?? true),
                title: const Text('Lançar a receita a receber no Financeiro'),
              ),
              if (_receita)
                Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: TextFormField(
                        controller: _parcelas,
                        decoration: const InputDecoration(
                          labelText: 'Parcelas',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _vencimento,
                        rotulo: '1º vencimento (vazio = dia do serviço)',
                        obrigatorio: false,
                      ),
                    ),
                  ],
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
          key: const ValueKey('aprovar.confirmar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Aprovar e criar a OS'),
        ),
      ],
    );
  }
}

/// Nome, CNPJ, telefone, e-mail e endereço que saem no PDF.
class DialogoDadosEmpresa extends ConsumerStatefulWidget {
  const DialogoDadosEmpresa({super.key});

  @override
  ConsumerState<DialogoDadosEmpresa> createState() =>
      _DialogoDadosEmpresaState();
}

class _DialogoDadosEmpresaState extends ConsumerState<DialogoDadosEmpresa> {
  final _nome = TextEditingController();
  final _doc = TextEditingController();
  final _tel = TextEditingController();
  final _email = TextEditingController();
  final _end = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(servicoOrcamentosProvider).dadosEmpresa().then((d) {
      if (!mounted) return;
      _nome.text = d.nome;
      _doc.text = d.documento ?? '';
      _tel.text = d.telefone ?? '';
      _email.text = d.email ?? '';
      _end.text = d.endereco ?? '';
    });
  }

  @override
  void dispose() {
    for (final c in [_nome, _doc, _tel, _email, _end]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    try {
      await ref
          .read(servicoOrcamentosProvider)
          .salvarDadosEmpresa(
            ref.read(sessaoProvider)!.usuarioId,
            DadosEmpresa(
              nome: _nome.text,
              documento: _doc.text,
              telefone: _tel.text,
              email: _email.text,
              endereco: _end.text,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(TextEditingController c, String rotulo, String chave) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            key: ValueKey('empresa.$chave'),
            controller: c,
            decoration: InputDecoration(labelText: rotulo),
          ),
        );
    return AlertDialog(
      title: const Text('Dados da empresa no PDF'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            campo(_nome, 'Nome *', 'nome'),
            campo(_doc, 'CNPJ', 'documento'),
            campo(_tel, 'Telefone / WhatsApp', 'telefone'),
            campo(_email, 'E-mail', 'email'),
            campo(_end, 'Endereço', 'endereco'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('empresa.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
