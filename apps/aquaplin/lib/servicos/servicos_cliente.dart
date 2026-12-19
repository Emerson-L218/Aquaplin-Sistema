import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../estoque/seletor_produto.dart';
import '../financeiro/financeiro_os.dart';
import '../tema.dart';
import '../ui/dialogo_quantidade.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'anexos.dart';

/// Dia escolhido com a hora atual (mantém a ordem dos lançamentos do dia).
DateTime comHoraAtual(DateTime dia) {
  final agora = DateTime.now();
  return DateTime(
    dia.year,
    dia.month,
    dia.day,
    agora.hour,
    agora.minute,
    agora.second,
    agora.millisecond,
  );
}

/// Aba "Serviços realizados" ou "Serviços extras" da ficha.
class SecaoServicos extends ConsumerStatefulWidget {
  const SecaoServicos({
    super.key,
    required this.clienteId,
    required this.natureza,
    required this.clienteArquivado,
    this.aoAlterar,
  });

  final String clienteId;
  final NaturezaServico natureza;
  final bool clienteArquivado;
  final VoidCallback? aoAlterar;

  @override
  ConsumerState<SecaoServicos> createState() => _SecaoServicosState();
}

class _SecaoServicosState extends ConsumerState<SecaoServicos> {
  List<ServicoDetalhe>? _lista;
  Object? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  bool get _extra => widget.natureza == NaturezaServico.extra;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final lista = await ref
          .read(servicoAtendimentosProvider)
          .listar(_executor, widget.clienteId, natureza: widget.natureza);
      if (mounted) setState(() => _lista = lista);
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _novo() async {
    final r = await showDialog<ResultadoServico>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoServico(
        clienteId: widget.clienteId,
        natureza: widget.natureza,
      ),
    );
    if (r == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          r.pendencias == 0
              ? 'Serviço registrado.'
              : 'Serviço registrado. ${r.pendencias} produto(s) passaram do '
                    'estoque e viraram pendência para o administrador.',
        ),
        backgroundColor: r.pendencias == 0 ? null : CoresAquaplin.alerta,
      ),
    );
    if (r.pendencias > 0) ref.read(versaoEstoqueProvider.notifier).alterou();
    await _carregar();
    widget.aoAlterar?.call();
  }

  Future<void> _abrir(ServicoDetalhe s) async {
    final alterou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoServicoDetalhe(
        servicoId: s.id,
        clienteId: widget.clienteId,
        clienteArquivado: widget.clienteArquivado,
      ),
    );
    if (alterou == true) {
      await _carregar();
      widget.aoAlterar?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final pode = sessao.pode(P.servicosRegistrar) && !widget.clienteArquivado;
    final lista = _lista;
    return Secao(
      titulo: _extra ? 'Serviços extras' : 'Serviços realizados',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _extra
                ? 'Serviços fora da rotina: trocas, instalações, consertos e '
                      'outros pedidos avulsos.'
                : 'Serviços da rotina de atendimento (limpeza, tratamento, '
                      'manutenção…).',
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 8),
          if (_erro != null)
            Text('$_erro', style: const TextStyle(color: CoresAquaplin.erro))
          else if (lista == null)
            const Center(child: CircularProgressIndicator())
          else if (lista.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                _extra
                    ? 'Nenhum serviço extra registrado.'
                    : 'Nenhum serviço registrado.',
                style: const TextStyle(color: CoresAquaplin.textoSecundario),
              ),
            )
          else
            _TabelaServicos(itens: lista, aoAbrir: _abrir),
          if (pode)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FilledButton.icon(
                  key: ValueKey('servicos.novo.${widget.natureza.codigo}'),
                  onPressed: _novo,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    _extra ? 'Registrar serviço extra' : 'Registrar serviço',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabelaServicos extends StatelessWidget {
  const _TabelaServicos({required this.itens, required this.aoAbrir});

  final List<ServicoDetalhe> itens;
  final ValueChanged<ServicoDetalhe> aoAbrir;

  static const _cab = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: CoresAquaplin.marinho,
  );

  @override
  Widget build(BuildContext context) {
    Widget celula(Widget filho, int flex) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: filho,
      ),
    );
    Text t(String s, {TextStyle? estilo}) =>
        Text(s, style: estilo ?? const TextStyle(fontSize: 13));
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Container(
            color: const Color(0xFFE8EEF8),
            child: Row(
              children: [
                celula(t('Data / OS', estilo: _cab), 2),
                celula(t('Tipo de serviço', estilo: _cab), 3),
                celula(t('Descrição', estilo: _cab), 5),
                celula(t('Responsável', estilo: _cab), 2),
                celula(t('Situação', estilo: _cab), 2),
                const SizedBox(width: 60),
              ],
            ),
          ),
          for (final s in itens)
            InkWell(
              key: ValueKey(
                'servico.${s.tipo.nome}.${formatarData(s.servico.data)}',
              ),
              onTap: () => aoAbrir(s),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: CoresAquaplin.borda)),
                ),
                child: Row(
                  children: [
                    celula(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          t(formatarData(s.servico.data)),
                          Text(
                            formatarNumeroOs(s.servico.numeroOs),
                            style: const TextStyle(
                              fontSize: 11,
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                      2,
                    ),
                    celula(
                      t(
                        s.tipo.nome,
                        estilo: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      3,
                    ),
                    celula(
                      Text(
                        _resumo(s),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      5,
                    ),
                    celula(t(s.tecnicoNome ?? '—'), 2),
                    celula(EtiquetaSituacaoServico(s.situacao), 2),
                    SizedBox(
                      width: 60,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (s.anexos > 0)
                            Tooltip(
                              message: '${s.anexos} foto(s)/documento(s)',
                              child: const Icon(
                                Icons.photo_library_outlined,
                                size: 16,
                                color: CoresAquaplin.medio,
                              ),
                            ),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _resumo(ServicoDetalhe s) {
    final partes = [
      ?s.servico.descricao,
      if (s.equipamentos.isNotEmpty)
        'Equip.: ${s.equipamentos.map((e) => e.identificacao).join(', ')}',
      if (s.aplicacoes.isNotEmpty)
        'Produtos: ${s.aplicacoes.map((a) => a.produto.produto.nome).join(', ')}',
    ];
    return partes.isEmpty ? '—' : partes.join(' · ');
  }
}

class EtiquetaSituacaoServico extends StatelessWidget {
  const EtiquetaSituacaoServico(this.situacao, {super.key});

  final SituacaoServico situacao;

  @override
  Widget build(BuildContext context) {
    final (fundo, cor) = switch (situacao) {
      SituacaoServico.concluido => (
        const Color(0xFFE8F5E9),
        CoresAquaplin.sucesso,
      ),
      SituacaoServico.cancelado => (
        const Color(0xFFECEFF1),
        CoresAquaplin.textoSecundario,
      ),
      _ => (const Color(0xFFFFF4E5), CoresAquaplin.alerta),
    };
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          situacao.nome,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cor,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detalhe do serviço
// ---------------------------------------------------------------------------

class DialogoServicoDetalhe extends ConsumerStatefulWidget {
  const DialogoServicoDetalhe({
    super.key,
    required this.servicoId,
    required this.clienteId,
    required this.clienteArquivado,
  });

  final String servicoId;
  final String clienteId;
  final bool clienteArquivado;

  @override
  ConsumerState<DialogoServicoDetalhe> createState() =>
      _DialogoServicoDetalheState();
}

class _DialogoServicoDetalheState extends ConsumerState<DialogoServicoDetalhe> {
  ServicoDetalhe? _s;
  bool _alterou = false;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final s = await ref
        .read(servicoAtendimentosProvider)
        .servico(_executor, widget.servicoId);
    if (mounted) setState(() => _s = s);
  }

  Future<void> _editar() async {
    final r = await showDialog<ResultadoServico>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoServico(
        clienteId: widget.clienteId,
        natureza: _s!.natureza,
        existente: _s,
      ),
    );
    if (r != null) {
      _alterou = true;
      await _carregar();
    }
  }

  /// Corrige a quantidade de um produto aplicado (estorna e lança de novo).
  Future<void> _corrigirProduto(AplicacaoDetalhe a) async {
    final q = await pedirQuantidade(
      context,
      titulo: 'Corrigir ${a.produto.produto.nome}',
      mensagem:
          'Lançado: ${formatarQuantidade(a.aplicacao.quantidade, a.produto.produto.unidadeMedida)}. '
          'O estoque do cliente é acertado sozinho.',
      inicial: a.aplicacao.quantidade,
      unidade: a.produto.produto.unidadeMedida,
      chave: 'corrigirProduto',
    );
    if (q == null || q == a.aplicacao.quantidade) return;
    try {
      await ref
          .read(servicoAtendimentosProvider)
          .corrigirAplicacao(_executor, a.aplicacao.id, q);
      ref.read(versaoEstoqueProvider.notifier).alterou();
      _alterou = true;
      await _carregar();
    } on ErroRegra catch (e) {
      _avisar(e.mensagem);
    } on AcessoNegado catch (e) {
      _avisar('$e');
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _situacao(SituacaoServico nova) async {
    try {
      await ref
          .read(servicoAtendimentosProvider)
          .alterarSituacao(_executor, widget.servicoId, nova);
      _alterou = true;
      await _carregar();
    } on ErroRegra catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.mensagem)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final sessao = ref.watch(sessaoProvider)!;
    final pode = sessao.pode(P.servicosRegistrar) && !widget.clienteArquivado;
    final celular = ref.watch(modoCelularProvider);
    // No celular o técnico corrige o que ele mesmo registrou; no PC, quem
    // pode ajustar o estoque corrige qualquer produto aplicado.
    final proprio = s?.servico.criadoPor == sessao.usuarioId;
    final podeCorrigir = pode && (!celular || proprio);
    bool podeCorrigirProduto(AplicacaoDetalhe a) =>
        pode &&
        !a.estornada &&
        (celular
            ? a.aplicacao.criadoPor == sessao.usuarioId
            : sessao.pode(P.estoqueAjustar));
    return AlertDialog(
      title: Text(
        s == null
            ? 'Serviço'
            : '${formatarNumeroOs(s.servico.numeroOs)} · '
                  '${s.natureza.nome}: ${s.tipo.nome}',
      ),
      content: SizedBox(
        width: 720,
        child: s == null
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 24,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Info('Data', formatarData(s.servico.data)),
                        _Info('Responsável', s.tecnicoNome ?? '—'),
                        if (s.piscinaNome != null)
                          _Info('Piscina', s.piscinaNome!),
                        EtiquetaSituacaoServico(s.situacao),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (s.servico.descricao case final d?) ...[
                      const _Rotulo('Descrição'),
                      Text(d),
                      const SizedBox(height: 8),
                    ],
                    if (listaTarefas(s.servico.tarefas) case final t
                        when t.isNotEmpty) ...[
                      const _Rotulo('Tarefas feitas'),
                      Text(
                        t.join(' · '),
                        key: const ValueKey('servico.tarefasFeitas'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const _Rotulo('Equipamentos envolvidos'),
                    Text(
                      s.equipamentos.isEmpty
                          ? '—'
                          : s.equipamentos
                                .map((e) => e.identificacao)
                                .join(', '),
                    ),
                    const SizedBox(height: 8),
                    const _Rotulo('Produtos aplicados'),
                    if (s.aplicacoes.isEmpty)
                      const Text('—')
                    else
                      for (final a in s.aplicacoes)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${a.produto.descricao}: '
                                '${formatarQuantidade(a.aplicacao.quantidade, a.produto.produto.unidadeMedida)}'
                                '${a.estornada ? ' (estornado no estoque)' : ''}',
                                style: TextStyle(
                                  decoration: a.estornada
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            if (podeCorrigirProduto(a))
                              TextButton(
                                key: ValueKey(
                                  'servico.corrigirProduto.${a.produto.produto.nome}',
                                ),
                                onPressed: () => _corrigirProduto(a),
                                child: const Text('Corrigir'),
                              ),
                          ],
                        ),
                    const SizedBox(height: 8),
                    const _Rotulo('Materiais utilizados'),
                    if (s.materiais.isEmpty)
                      const Text('—')
                    else
                      for (final m in s.materiais)
                        Text(
                          m.quantidade == null
                              ? m.descricao
                              : '${m.descricao}: ${m.quantidade}',
                        ),
                    if (s.servico.observacoes case final o?) ...[
                      const SizedBox(height: 8),
                      const _Rotulo('Observações'),
                      Text(o),
                    ],
                    const SizedBox(height: 12),
                    const _Rotulo('Fotos e documentos do serviço'),
                    ListaAnexos(
                      key: ValueKey('anexos.servico.${s.id}'),
                      clienteId: widget.clienteId,
                      entidade: EntidadeAnexo.servico,
                      entidadeId: s.id,
                      podeAnexar: !widget.clienteArquivado,
                    ),
                    if (!ref.watch(modoCelularProvider) &&
                        sessao.pode(P.financeiroVer)) ...[
                      const SizedBox(height: 12),
                      const _Rotulo('Financeiro desta OS'),
                      SecaoFinanceiroOs(
                        key: ValueKey('os.financeiro.${s.id}'),
                        servicoId: s.id,
                      ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        if (s != null && pode) ...[
          PopupMenuButton<SituacaoServico>(
            key: const ValueKey('servico.mudarSituacao'),
            tooltip: 'Mudar a situação',
            onSelected: _situacao,
            itemBuilder: (_) => [
              for (final v in SituacaoServico.values)
                if (v != s.situacao)
                  PopupMenuItem(
                    key: ValueKey('servico.situacao.${v.codigo}'),
                    value: v,
                    child: Text(v.nome),
                  ),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                'Mudar situação',
                style: TextStyle(color: CoresAquaplin.medio),
              ),
            ),
          ),
          // No celular, o técnico corrige o que ele registrou: a correção
          // vai ao escritório na sincronização.
          if (podeCorrigir)
            OutlinedButton.icon(
              key: const ValueKey('servico.editar'),
              onPressed: _editar,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(celular ? 'Corrigir' : 'Editar'),
            ),
        ],
        FilledButton(
          key: const ValueKey('servico.fechar'),
          onPressed: () => Navigator.of(context).pop(_alterou),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Text(
      texto,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 12,
        color: CoresAquaplin.marinho,
      ),
    ),
  );
}

class _Info extends StatelessWidget {
  const _Info(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$rotulo: ',
          style: const TextStyle(color: CoresAquaplin.textoSecundario),
        ),
        TextSpan(
          text: valor,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Registrar / editar serviço
// ---------------------------------------------------------------------------

class _LinhaMaterial {
  _LinhaMaterial([String descricao = '', String quantidade = ''])
    : descricao = TextEditingController(text: descricao),
      quantidade = TextEditingController(text: quantidade);

  final TextEditingController descricao;
  final TextEditingController quantidade;

  void dispose() {
    descricao.dispose();
    quantidade.dispose();
  }
}

class _LinhaProduto {
  _LinhaProduto(this.produto);

  final ProdutoComCategoria produto;
  final quantidade = TextEditingController();

  /// Volume (m³) usado na sugestão atual; `null` se foi digitada.
  double? sugeridaPara;
}

/// Registra um serviço novo ou edita um existente ([existente]).
class DialogoServico extends ConsumerStatefulWidget {
  const DialogoServico({
    super.key,
    required this.clienteId,
    required this.natureza,
    this.existente,
    this.repetirUltimo = false,
    this.visita,
    this.aoMedirAgua,
  });

  final String clienteId;
  final NaturezaServico natureza;
  final ServicoDetalhe? existente;

  /// Celular: mostra "Salvar e medir água", que guarda o serviço e já abre
  /// a medição ligada a ele (um toque a menos para o técnico).
  final void Function(String servicoId)? aoMedirAgua;

  /// Visita agendada que este registro conclui (ex.: uma visita de dia
  /// anterior que o técnico esqueceu de concluir). Sem ela, procura a
  /// visita agendada de hoje do cliente.
  final ItemAgenda? visita;

  /// Já abre preenchido com o último serviço do cliente (botão "Atendido"
  /// da rota do dia no celular).
  final bool repetirUltimo;

  @override
  ConsumerState<DialogoServico> createState() => _DialogoServicoState();
}

class _DialogoServicoState extends ConsumerState<DialogoServico> {
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _descricao = TextEditingController();
  final _observacoes = TextEditingController();
  final _materiais = <_LinhaMaterial>[];
  final _produtos = <_LinhaProduto>[];

  List<TipoServicoRow> _tipos = const [];
  List<UsuarioRow> _responsaveis = const [];
  List<FichaPiscina> _piscinas = const [];
  List<FichaEquipamento> _equipamentos = const [];
  bool _carregando = true;
  bool _salvando = false;
  List<String> _problemas = const [];

  String? _tipoId;
  String? _piscinaId;
  String? _tecnicoId;
  SituacaoServico _situacao = SituacaoServico.concluido;
  TipoManutencao? _tipoManutencao;
  final _equipamentoIds = <String>{};

  /// Tarefas do tipo marcadas como feitas (T2, ideia D).
  final _tarefas = <String>{};

  /// Último serviço do cliente (para "Repetir último serviço").
  ServicoDetalhe? _ultimo;

  /// Visita agendada para hoje deste cliente: salvar conclui essa visita
  /// (mesma OS) em vez de criar outro serviço.
  ItemAgenda? _agendado;

  /// Muda ao repetir o último serviço: recria as listas de escolha.
  int _versaoForm = 0;

  /// Celular: data, situação, técnico e piscina ficam numa linha resumida
  /// (quase sempre são hoje / concluído / o próprio técnico); "Alterar"
  /// mostra os campos.
  bool _mostrarDetalhes = false;

  bool get _compacto {
    if (_mostrarDetalhes || !_novo || !ref.read(modoCelularProvider)) {
      return false;
    }
    final d = lerData(_data.text);
    final hoje = DateTime.now();
    final ehHoje =
        d != null &&
        d.year == hoje.year &&
        d.month == hoje.month &&
        d.day == hoje.day;
    return ehHoje && _piscinas.length <= 1;
  }

  Widget _resumoCompacto() {
    final tecnico = _responsaveis
        .where((u) => u.id == _tecnicoId)
        .firstOrNull
        ?.nome;
    final piscina = _piscinas
        .where((p) => p.id == _piscinaId)
        .firstOrNull
        ?.piscina
        .identificacao;
    return Row(
      key: const ValueKey('servico.resumo'),
      children: [
        const Icon(Icons.event_available, size: 18, color: CoresAquaplin.medio),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            ['Hoje', _situacao.nome, ?tecnico, ?piscina].join(' · '),
            style: const TextStyle(color: CoresAquaplin.textoSecundario),
          ),
        ),
        TextButton(
          key: const ValueKey('servico.maisDetalhes'),
          onPressed: () => setState(() => _mostrarDetalhes = true),
          child: const Text('Alterar'),
        ),
      ],
    );
  }

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoAtendimentos get _servico => ref.read(servicoAtendimentosProvider);
  bool get _novo => widget.existente == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    if (e != null) {
      final s = e.servico;
      _data.text = formatarData(s.data);
      _descricao.text = s.descricao ?? '';
      _observacoes.text = s.observacoes ?? '';
      _tipoId = s.tipoId;
      _piscinaId = s.piscinaId;
      _tecnicoId = s.tecnicoId;
      _situacao = e.situacao;
      _equipamentoIds.addAll(e.equipamentos.map((q) => q.id));
      _tarefas.addAll(listaTarefas(s.tarefas));
      for (final m in e.materiais) {
        _materiais.add(_LinhaMaterial(m.descricao, m.quantidade ?? ''));
      }
    } else {
      _tecnicoId = _executor;
    }
    _carregar();
  }

  @override
  void dispose() {
    _data.dispose();
    _descricao.dispose();
    _observacoes.dispose();
    for (final m in _materiais) {
      m.dispose();
    }
    for (final p in _produtos) {
      p.quantidade.dispose();
    }
    super.dispose();
  }

  Future<void> _carregar() async {
    final tipos = await _servico.tipos(_executor);
    final responsaveis = await _servico.responsaveis(_executor);
    final piscinas = await ref
        .read(servicoPiscinasProvider)
        .listar(_executor, widget.clienteId);
    final equipamentos = await ref
        .read(servicoEquipamentosProvider)
        .listar(_executor, widget.clienteId);
    final ultimo = _novo
        ? await _servico.ultimoServico(
            _executor,
            widget.clienteId,
            natureza: widget.natureza,
          )
        : null;
    final agendado = !_novo
        ? null
        : widget.visita ??
              await ref
                  .read(servicoAgendaProvider)
                  .agendadaDoCliente(
                    _executor,
                    widget.clienteId,
                    DateTime.now(),
                  );
    if (!mounted) return;
    setState(() {
      _ultimo = ultimo;
      _agendado = agendado;
      if (widget.visita case final v?) {
        _data.text = formatarData(v.servico.data);
      }
      if (agendado != null) {
        _tipoId ??= agendado.servico.tipoId;
        _piscinaId ??= agendado.servico.piscinaId;
        if ((agendado.servico.descricao ?? '').isNotEmpty &&
            _descricao.text.isEmpty) {
          _descricao.text = agendado.servico.descricao!;
        }
      }
      _tipos = tipos;
      _responsaveis = responsaveis;
      _piscinas = [
        for (final p in piscinas)
          if (!p.desativada || p.id == _piscinaId) p,
      ];
      _equipamentos = [
        for (final e in equipamentos)
          if (e.emUso || _equipamentoIds.contains(e.id)) e,
      ];
      if (!_responsaveis.any((u) => u.id == _tecnicoId)) _tecnicoId = null;
      _carregando = false;
    });
    if (widget.repetirUltimo) {
      if (ultimo != null) {
        _repetir(ultimo);
      } else if (_tipoId == null) {
        // Sem serviço anterior: começa pela limpeza de rotina.
        final limpeza = _tipos.where((t) => t.nome == 'Limpeza');
        if (limpeza.isNotEmpty) setState(() => _tipoId = limpeza.first.id);
      }
    } else if (_novo && ref.read(modoCelularProvider)) {
      _preencherRapido(ultimo);
    }
  }

  /// Celular: o técnico não pode demorar. O registro já abre com o tipo
  /// do último serviço do cliente (ou Limpeza), a piscina (se só tem uma)
  /// e todas as tarefas marcadas — ele só desmarca o que não fez.
  void _preencherRapido(ServicoDetalhe? ultimo) {
    setState(() {
      if (_tipoId == null) {
        final doUltimo = ultimo?.servico.tipoId;
        final limpeza = _tipos.where((t) => t.nome == 'Limpeza').firstOrNull;
        _tipoId = _tipos.any((t) => t.id == doUltimo)
            ? doUltimo
            : widget.natureza == NaturezaServico.rotina
            ? limpeza?.id
            : null;
      }
      final ativas = _piscinas.where((p) => !p.desativada).toList();
      if (_piscinaId == null && ativas.length == 1) {
        _piscinaId = ativas.single.id;
      }
      _tarefas.addAll(_tarefasDoTipo);
      _versaoForm++;
    });
  }

  /// Preenche com o último serviço: tipo, piscina, descrição, equipamentos,
  /// materiais e produtos com as mesmas quantidades. Data, situação e
  /// observações ficam como estão (são de hoje).
  void _repetir(ServicoDetalhe m) {
    final s = m.servico;
    final podeAplicar = ref.read(sessaoProvider)!.pode(P.estoqueAplicar);
    setState(() {
      if (_tipos.any((t) => t.id == s.tipoId)) _tipoId = s.tipoId;
      if (_piscinas.any((p) => p.id == s.piscinaId)) _piscinaId = s.piscinaId;
      _descricao.text = s.descricao ?? '';
      _tarefas
        ..clear()
        ..addAll(listaTarefas(s.tarefas));
      _equipamentoIds
        ..clear()
        ..addAll([
          for (final e in m.equipamentos)
            if (_equipamentos.any((x) => x.id == e.id)) e.id,
        ]);
      for (final l in _materiais) {
        l.dispose();
      }
      _materiais
        ..clear()
        ..addAll([
          for (final x in m.materiais)
            _LinhaMaterial(x.descricao, x.quantidade ?? ''),
        ]);
      for (final p in _produtos) {
        p.quantidade.dispose();
      }
      _produtos.clear();
      if (podeAplicar) {
        for (final a in m.aplicacoes) {
          if (a.estornada) continue;
          _produtos.add(
            _LinhaProduto(a.produto)
              ..quantidade.text = formatarQuantidade(a.aplicacao.quantidade),
          );
        }
      }
      _versaoForm++;
    });
  }

  List<String> get _tarefasDoTipo =>
      listaTarefas(_tipos.where((t) => t.id == _tipoId).firstOrNull?.tarefas);

  /// Edita a lista de tarefas do tipo escolhido (no escritório).
  Future<void> _editarTarefas() async {
    final tipo = _tipos.where((t) => t.id == _tipoId).firstOrNull;
    if (tipo == null) return;
    final texto = await showDialog<String>(
      context: context,
      builder: (_) =>
          _DialogoTarefas(tipo: tipo.nome, texto: _tarefasDoTipo.join('\n')),
    );
    if (texto == null) return;
    try {
      await _servico.definirTarefas(_executor, tipo.id, texto.split('\n'));
      final tipos = await _servico.tipos(_executor);
      setState(() => _tipos = tipos);
    } on ErroRegra catch (e) {
      setState(() => _problemas = [e.mensagem]);
    }
  }

  Widget _secaoTarefas() {
    final lista = _tarefasDoTipo;
    final noPc = !ref.watch(modoCelularProvider);
    if (_tipoId == null || (lista.isEmpty && !noPc)) {
      return const SizedBox.shrink();
    }
    if (lista.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: const ValueKey('servico.criarTarefas'),
          onPressed: _editarTarefas,
          icon: const Icon(Icons.checklist, size: 18),
          label: const Text('Criar lista de tarefas para este tipo'),
        ),
      );
    }
    final todas = lista.every(_tarefas.contains);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Rotulo(
                'Tarefas feitas (${lista.where(_tarefas.contains).length} '
                'de ${lista.length})',
              ),
            ),
            TextButton(
              key: const ValueKey('servico.todasTarefas'),
              onPressed: () => setState(() {
                if (todas) {
                  _tarefas.removeAll(lista);
                } else {
                  _tarefas.addAll(lista);
                }
              }),
              child: Text(todas ? 'Desmarcar todas' : 'Marcar todas'),
            ),
            if (noPc)
              IconButton(
                key: const ValueKey('servico.editarTarefas'),
                tooltip: 'Mudar a lista de tarefas deste tipo',
                onPressed: _editarTarefas,
                icon: const Icon(Icons.edit_note, size: 20),
              ),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in lista)
              FilterChip(
                key: ValueKey('servico.tarefa.$t'),
                label: Text(t),
                selected: _tarefas.contains(t),
                onSelected: (v) => setState(() {
                  if (v) {
                    _tarefas.add(t);
                  } else {
                    _tarefas.remove(t);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _novoTipo() async {
    final nome = await pedirTexto(
      context,
      titulo: 'Novo tipo de serviço',
      rotulo: 'Nome',
      dica: 'Ex.: Aspiração, Troca de refletor…',
      chaveCampo: 'tipoServico.nome',
      chaveOk: 'tipoServico.ok',
      acao: 'Criar',
    );
    if (nome == null) return;
    try {
      final id = await _servico.criarTipo(_executor, nome);
      final tipos = await _servico.tipos(_executor);
      setState(() {
        _tipos = tipos;
        _tipoId = id;
      });
    } on ErroRegra catch (e) {
      setState(() => _problemas = [e.mensagem]);
    }
  }

  Future<void> _adicionarProduto() async {
    final p = await escolherProduto(
      context,
      titulo: 'Produto aplicado neste serviço',
    );
    if (p == null) return;
    final linha = _LinhaProduto(p);
    _sugerir(linha);
    setState(() => _produtos.add(linha));
  }

  /// Volume da piscina escolhida (ou da única piscina do cliente).
  double? get _volume {
    final escolhida = _piscinas.where((x) => x.id == _piscinaId);
    if (escolhida.isNotEmpty) return escolhida.first.piscina.volumeM3;
    if (_piscinaId == null && _piscinas.length == 1) {
      return _piscinas.single.piscina.volumeM3;
    }
    return null;
  }

  /// Preenche a quantidade pela dose do produto × volume da piscina, se o
  /// campo estiver vazio ou com uma sugestão anterior.
  void _sugerir(_LinhaProduto l) {
    if (l.quantidade.text.trim().isNotEmpty && l.sugeridaPara == null) return;
    final volume = _volume;
    final q = quantidadeSugerida(
      dosePorM3: l.produto.produto.dosePorM3,
      volumeM3: volume,
    );
    if (q == null || q <= 0) return;
    l.quantidade.text = formatarQuantidade(q);
    l.sugeridaPara = volume;
  }

  void _mudarPiscina(String? id) {
    setState(() {
      _piscinaId = id;
      for (final l in _produtos) {
        if (l.sugeridaPara != null) _sugerir(l);
      }
    });
  }

  Future<void> _salvar({bool medir = false}) async {
    final data = lerData(_data.text);
    final problemas = <String>[
      if (_tipoId == null) 'Escolha o tipo de serviço.',
      if (data == null) 'Informe a data (dd/mm/aaaa).',
    ];
    final aplicacoes = <AplicacaoDados>[];
    for (final p in _produtos) {
      double? q;
      try {
        q = lerDecimal(p.quantidade.text);
      } on FormatException {
        q = null;
      }
      if (q == null || q <= 0) {
        problemas.add(
          'Informe a quantidade aplicada de ${p.produto.produto.nome}.',
        );
      } else {
        aplicacoes.add(AplicacaoDados(produtoId: p.produto.id, quantidade: q));
      }
    }
    final dados = DadosServico(
      tipoId: _tipoId ?? '',
      natureza: widget.natureza,
      data: data == null
          ? DateTime.now()
          : (_novo ? comHoraAtual(data) : _manterHora(data)),
      situacao: _situacao,
      descricao: _descricao.text,
      piscinaId: _piscinaId,
      tecnicoId: _tecnicoId,
      observacoes: _observacoes.text,
      equipamentoIds: [
        for (final e in _equipamentos)
          if (_equipamentoIds.contains(e.id)) e.id,
      ],
      materiais: [
        for (final m in _materiais)
          if (m.descricao.text.trim().isNotEmpty ||
              m.quantidade.text.trim().isNotEmpty)
            MaterialServico(m.descricao.text, m.quantidade.text),
      ],
      tipoManutencao: _equipamentoIds.isEmpty ? null : _tipoManutencao,
      tarefas: [
        for (final t in _tarefasDoTipo)
          if (_tarefas.contains(t)) t,
        // Marcadas antes e que saíram da lista do tipo continuam.
        for (final t in _tarefas)
          if (!_tarefasDoTipo.contains(t)) t,
      ],
    );
    problemas.addAll(dados.problemas().toSet());
    setState(() => _problemas = problemas);
    if (problemas.isNotEmpty) return;
    setState(() => _salvando = true);
    try {
      final ResultadoServico r;
      final agendado = _agendado;
      if (_novo && agendado != null && _situacao == SituacaoServico.concluido) {
        final pend = await ref
            .read(servicoAgendaProvider)
            .concluir(
              _executor,
              agendado.servico.id,
              dados,
              aplicacoes: aplicacoes,
            );
        r = ResultadoServico(agendado.servico.id, pend);
      } else if (_novo) {
        r = await _servico.registrar(
          _executor,
          widget.clienteId,
          dados,
          aplicacoes: aplicacoes,
        );
      } else {
        await _servico.alterar(_executor, widget.existente!.id, dados);
        r = ResultadoServico(widget.existente!.id, 0);
      }
      if (mounted) {
        Navigator.of(context).pop(r);
        if (medir) widget.aoMedirAgua?.call(r.servicoId);
      }
    } on ErroRegra catch (e) {
      setState(() => _problemas = [e.mensagem]);
    } on AcessoNegado catch (e) {
      setState(() => _problemas = ['$e']);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  /// Na edição, mantém a hora original se o dia não mudou.
  DateTime _manterHora(DateTime dia) {
    final antes = widget.existente!.servico.data;
    if (antes.year == dia.year &&
        antes.month == dia.month &&
        antes.day == dia.day) {
      return antes;
    }
    return DateTime(dia.year, dia.month, dia.day, 12);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final podeAplicar = _novo && sessao.pode(P.estoqueAplicar);
    final titulo = _novo
        ? (widget.natureza == NaturezaServico.extra
              ? 'Registrar serviço extra'
              : 'Registrar serviço realizado')
        : (ref.watch(modoCelularProvider)
              ? 'Corrigir serviço'
              : 'Editar serviço');
    return AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        width: 760,
        child: _carregando
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  key: ValueKey('servico.form.$_versaoForm'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_agendado case final a?)
                      Container(
                        key: const ValueKey('servico.agendado'),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        color: const Color(0xFFE8EEF8),
                        child: Text(
                          'Visita agendada para hoje '
                          '(${formatarNumeroOs(a.servico.numeroOs)}, ${a.tipo}). '
                          'Ao salvar como concluído, esta visita é concluída — '
                          'não é criado outro serviço.',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    if (_ultimo case final u?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const ValueKey('servico.repetirUltimo'),
                            onPressed: () => _repetir(u),
                            icon: const Icon(Icons.replay, size: 18),
                            label: Text(
                              'Repetir último serviço '
                              '(${u.tipo.nome}, ${formatarData(u.servico.data)})',
                            ),
                          ),
                        ),
                      ),
                    LinhaAdaptavel(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            key: const ValueKey('servico.tipo'),
                            initialValue: _tipoId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Tipo de serviço *',
                            ),
                            items: [
                              for (final t in _tipos)
                                DropdownMenuItem(
                                  value: t.id,
                                  child: Text(t.nome),
                                ),
                            ],
                            onChanged: (v) => setState(() {
                              _tipoId = v;
                              _tarefas.clear();
                              // Celular: já vem tudo marcado.
                              if (_novo && ref.read(modoCelularProvider)) {
                                _tarefas.addAll(_tarefasDoTipo);
                              }
                            }),
                          ),
                        ),
                        // No celular não se criam tipos (só no escritório).
                        if (!ref.watch(modoCelularProvider))
                          IconButton(
                            key: const ValueKey('servico.novoTipo'),
                            tooltip: 'Criar outro tipo de serviço',
                            onPressed: _novoTipo,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        if (!_compacto) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              key: const ValueKey('servico.data'),
                              controller: _data,
                              decoration: const InputDecoration(
                                labelText: 'Data *',
                                hintText: 'dd/mm/aaaa',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<SituacaoServico>(
                              key: const ValueKey('servico.situacao'),
                              initialValue: _situacao,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Situação',
                              ),
                              items: [
                                for (final s in SituacaoServico.values)
                                  DropdownMenuItem(
                                    value: s,
                                    child: Text(s.nome),
                                  ),
                              ],
                              onChanged: (v) => setState(() => _situacao = v!),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_compacto)
                      _resumoCompacto()
                    else
                      LinhaAdaptavel(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String?>(
                              key: const ValueKey('servico.tecnico'),
                              initialValue: _tecnicoId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Técnico responsável',
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('—'),
                                ),
                                for (final u in _responsaveis)
                                  DropdownMenuItem(
                                    value: u.id,
                                    child: Text(u.nome),
                                  ),
                              ],
                              onChanged: (v) => setState(() => _tecnicoId = v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String?>(
                              key: const ValueKey('servico.piscina'),
                              initialValue: _piscinaId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Piscina',
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('— (geral)'),
                                ),
                                for (final p in _piscinas)
                                  DropdownMenuItem(
                                    value: p.id,
                                    child: Text(p.piscina.identificacao),
                                  ),
                              ],
                              onChanged: _mudarPiscina,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('servico.descricao'),
                      controller: _descricao,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descrição do que foi feito',
                      ),
                    ),
                    _secaoTarefas(),
                    const SizedBox(height: 12),
                    const _Rotulo('Equipamentos envolvidos'),
                    if (_equipamentos.isEmpty)
                      const Text(
                        'Nenhum equipamento cadastrado neste cliente.',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final e in _equipamentos)
                            FilterChip(
                              key: ValueKey(
                                'servico.equip.${e.equipamento.identificacao}',
                              ),
                              label: Text(e.equipamento.identificacao),
                              selected: _equipamentoIds.contains(e.id),
                              onSelected: (v) => setState(
                                () => v
                                    ? _equipamentoIds.add(e.id)
                                    : _equipamentoIds.remove(e.id),
                              ),
                            ),
                        ],
                      ),
                    if (_novo && _equipamentoIds.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<TipoManutencao?>(
                        key: const ValueKey('servico.tipoManutencao'),
                        initialValue: _tipoManutencao,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText:
                              'Guardar no histórico dos equipamentos como…',
                          helperText:
                              'Escolha se este serviço foi uma manutenção, '
                              'troca de peça, reparo ou substituição.',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Só registrar o serviço'),
                          ),
                          for (final t in TipoManutencao.values)
                            DropdownMenuItem(value: t, child: Text(t.nome)),
                        ],
                        onChanged: (v) => setState(() => _tipoManutencao = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const _Rotulo('Materiais utilizados'),
                    for (final (i, m) in _materiais.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: TextField(
                                key: ValueKey('servico.material.$i.descricao'),
                                controller: m.descricao,
                                decoration: const InputDecoration(
                                  labelText: 'Material',
                                  hintText: 'Ex.: anel de vedação',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                key: ValueKey('servico.material.$i.quantidade'),
                                controller: m.quantidade,
                                decoration: const InputDecoration(
                                  labelText: 'Quantidade',
                                  hintText: 'Ex.: 2 un.',
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Tirar',
                              onPressed: () => setState(
                                () => _materiais.removeAt(i).dispose(),
                              ),
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const ValueKey('servico.material.adicionar'),
                        onPressed: () =>
                            setState(() => _materiais.add(_LinhaMaterial())),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Adicionar material'),
                      ),
                    ),
                    if (podeAplicar) ...[
                      const SizedBox(height: 8),
                      const _Rotulo('Produtos aplicados (saem do estoque)'),
                      for (final (i, p) in _produtos.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Text(
                                  p.produto.descricao,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  key: ValueKey(
                                    'servico.produto.$i.quantidade',
                                  ),
                                  controller: p.quantidade,
                                  onChanged: (_) {
                                    if (p.sugeridaPara != null) {
                                      setState(() => p.sugeridaPara = null);
                                    }
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Quantidade',
                                    suffixText: p.produto.produto.unidadeMedida,
                                    helperText: p.sugeridaPara == null
                                        ? null
                                        : 'Sugerido para '
                                              '${formatarQuantidade(p.sugeridaPara!)} m³',
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Tirar',
                                onPressed: () => setState(
                                  () => _produtos
                                      .removeAt(i)
                                      .quantidade
                                      .dispose(),
                                ),
                                icon: const Icon(Icons.close, size: 18),
                              ),
                            ],
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('servico.produto.adicionar'),
                          onPressed: _adicionarProduto,
                          icon: const Icon(Icons.science_outlined, size: 18),
                          label: const Text('Adicionar produto aplicado'),
                        ),
                      ),
                    ] else if (!_novo &&
                        widget.existente!.aplicacoes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Os produtos aplicados não mudam por aqui: para '
                        'corrigir a quantidade, toque em Corrigir ao lado do '
                        'produto, no detalhe do serviço.',
                        style: TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('servico.observacoes'),
                      controller: _observacoes,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Observações',
                      ),
                    ),
                    if (_novo)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'As fotos do serviço são anexadas depois de salvar, '
                          'ao abrir o serviço na lista.',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoresAquaplin.textoSecundario,
                          ),
                        ),
                      ),
                    if (_problemas.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _problemas.join('\n'),
                          key: const ValueKey('servico.problemas'),
                          style: const TextStyle(color: CoresAquaplin.erro),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        if (_novo && widget.aoMedirAgua != null) ...[
          OutlinedButton(
            key: const ValueKey('servico.salvar'),
            onPressed: _salvando || _carregando ? null : _salvar,
            child: const Text('Salvar'),
          ),
          FilledButton.icon(
            key: const ValueKey('servico.salvarMedir'),
            onPressed: _salvando || _carregando
                ? null
                : () => _salvar(medir: true),
            icon: const Icon(Icons.water_drop_outlined, size: 18),
            label: const Text('Salvar e medir água'),
          ),
        ] else
          FilledButton(
            key: const ValueKey('servico.salvar'),
            onPressed: _salvando || _carregando ? null : _salvar,
            child: const Text('Salvar'),
          ),
      ],
    );
  }
}

/// Lista de tarefas de um tipo de serviço, uma por linha.
class _DialogoTarefas extends StatefulWidget {
  const _DialogoTarefas({required this.tipo, required this.texto});

  final String tipo;
  final String texto;

  @override
  State<_DialogoTarefas> createState() => _DialogoTarefasState();
}

class _DialogoTarefasState extends State<_DialogoTarefas> {
  late final _texto = TextEditingController(text: widget.texto);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Tarefas de "${widget.tipo}"'),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Uma tarefa por linha. Ao registrar este tipo de serviço, o '
            'técnico marca as que fez com um toque (no PC e no celular, '
            'depois de sincronizar).',
            style: TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('tarefas.texto'),
            controller: _texto,
            autofocus: true,
            minLines: 6,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: 'Aspirar o fundo\nEscovar paredes e bordas',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const ValueKey('tarefas.salvar'),
        onPressed: () => Navigator.of(context).pop(_texto.text),
        child: const Text('Salvar'),
      ),
    ],
  );
}
