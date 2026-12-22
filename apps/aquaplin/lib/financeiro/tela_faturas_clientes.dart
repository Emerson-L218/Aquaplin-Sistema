import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import '../ui/rolagem.dart';
import 'comum_financeiro.dart';
import 'detalhe_fatura_cliente.dart';
import 'detalhe_lancamento.dart';
import 'dialogo_nova_fatura.dart';
import 'lembrar_pagamento.dart';

/// Cor da etiqueta de cada situação.
Color corSituacaoFatura(FaturaCompleta f) => f.atrasada
    ? CoresAquaplin.erro
    : switch (f.situacao) {
        SituacaoFaturaCliente.paga => CoresAquaplin.sucesso,
        SituacaoFaturaCliente.parcial => CoresAquaplin.alerta,
        SituacaoFaturaCliente.emitida => CoresAquaplin.marinho,
        _ => CoresAquaplin.textoSecundario,
      };

/// Financeiro › Faturas de clientes: gera, confere, ajusta e emite a fatura
/// de cada cliente no mês (nunca duas do mesmo cliente e mês).
class TelaFaturasClientes extends ConsumerStatefulWidget {
  const TelaFaturasClientes({super.key});

  @override
  ConsumerState<TelaFaturasClientes> createState() =>
      _TelaFaturasClientesState();
}

class _TelaFaturasClientesState extends ConsumerState<TelaFaturasClientes> {
  DateTime _mes = inicioDoMes(DateTime.now());
  bool _todosOsMeses = false;
  SituacaoFaturaCliente? _situacao;
  final _texto = TextEditingController();

  /// Do período, sem o filtro de situação (o resumo é do período).
  List<FaturaCompleta>? _faturas;
  int _faltam = 0;
  Object? _erro;
  bool _ocupado = false;
  int _versaoCarregada = -1;
  int _pedido = 0;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final pedido = ++_pedido;
    try {
      final r = await _fin.faturasClientes(
        _u,
        mes: _todosOsMeses ? null : _mes,
        texto: _texto.text,
      );
      final faltam =
          _todosOsMeses ||
              !ref.read(sessaoProvider)!.pode(P.mensalidadesGerenciar)
          ? 0
          : (await _fin.previaMensalidades(
              _u,
              _mes,
            )).where((p) => !p.jaGerada && !p.canceladaAntes).length;
      if (mounted && pedido == _pedido) {
        setState(() {
          _faturas = r;
          _faltam = faltam;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted && pedido == _pedido) setState(() => _erro = e);
    }
  }

  void _mudou(VoidCallback f) {
    setState(f);
    _carregar();
  }

  Future<void> _gerar() async {
    final aviso = await showDialog<String>(
      context: context,
      builder: (_) => DialogoGerarFaturas(mes: _mes),
    );
    if (aviso == null) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    if (mounted) mostrarAviso(context, aviso);
  }

  /// Fatura avulsa: ao criar, mostra o mês dela e abre a fatura.
  Future<void> _nova() async {
    final id = await showDialog<String>(
      context: context,
      builder: (_) => const DialogoNovaFatura(),
    );
    if (id == null) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    final f = (await _fin.detalheFaturaCliente(_u, id)).fatura;
    if (!mounted) return;
    if (!_todosOsMeses && !f.competencia.isAtSameMomentAs(_mes)) {
      _mudou(() => _mes = f.competencia);
    }
    await abrirFaturaCliente(context, id);
  }

  Future<void> _emitir(List<FaturaCompleta> rascunhos) async {
    final total = rascunhos.fold(0, (s, f) => s + f.fatura.valorFinal);
    final n = rascunhos.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emitir as faturas em rascunho'),
        content: Text(
          '${n == 1 ? '1 fatura' : '$n faturas'} · total '
          '${formatarDinheiro(total)}. Depois de emitidas, elas entram nas '
          'contas a receber.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            key: const ValueKey('faturas.emitir.confirmar'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(n == 1 ? 'Emitir' : 'Emitir as $n'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _ocupado = true);
    try {
      final feitas = await _fin.emitirFaturas(_u, [
        for (final f in rascunhos) f.fatura.id,
      ]);
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      if (mounted) {
        mostrarAviso(
          context,
          feitas == 1 ? '1 fatura emitida.' : '$feitas faturas emitidas.',
        );
      }
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  bool _enviando = false;

  Future<void> _enviar(FaturaCompleta f) async {
    if (_enviando) return;
    _enviando = true;
    try {
      final aviso = await enviarFaturaWhatsApp(ref, f.fatura.id);
      if (aviso != null && mounted) mostrarAviso(context, aviso);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      _enviando = false;
    }
  }

  Future<void> _receber(FaturaCompleta f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          DialogoBaixa(parcela: f.parcela!, tipo: TipoLancamento.receita),
    );
    if (ok != true) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    if (mounted) mostrarAviso(context, 'Recebimento registrado.');
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final sessao = ref.watch(sessaoProvider)!;
    final gera =
        sessao.pode(P.financeiroLancar) && sessao.pode(P.mensalidadesGerenciar);
    final todas = _faturas ?? const <FaturaCompleta>[];
    final rascunhos = [
      for (final f in todas)
        if (f.situacao == SituacaoFaturaCliente.rascunho) f,
    ];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Faturas de clientes',
        icone: Icons.request_quote_outlined,
        preencher: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!_todosOsMeses)
                  SeletorMes(
                    mes: _mes,
                    aoMudar: (m) => _mudou(() {
                      _mes = m;
                      _faturas = null;
                    }),
                  ),
                FilterChip(
                  key: const ValueKey('faturas.todosOsMeses'),
                  label: const Text('Todos os meses'),
                  selected: _todosOsMeses,
                  onSelected: (v) => _mudou(() => _todosOsMeses = v),
                ),
                SizedBox(
                  width: 190,
                  child: DropdownButtonFormField<SituacaoFaturaCliente?>(
                    key: const ValueKey('faturas.situacao'),
                    initialValue: _situacao,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Situação'),
                    items: [
                      const DropdownMenuItem<SituacaoFaturaCliente?>(
                        value: null,
                        child: Text('Todas'),
                      ),
                      for (final s in SituacaoFaturaCliente.values)
                        DropdownMenuItem(value: s, child: Text(s.nome)),
                    ],
                    onChanged: (v) => setState(() => _situacao = v),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    key: const ValueKey('faturas.texto'),
                    controller: _texto,
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      suffixIcon: Icon(Icons.search, size: 18),
                    ),
                    onChanged: (_) => _carregar(),
                  ),
                ),
                if (gera) ...[
                  FilledButton.icon(
                    key: const ValueKey('faturas.gerar'),
                    onPressed: _todosOsMeses || _ocupado ? null : _gerar,
                    icon: const Icon(Icons.playlist_add_check, size: 18),
                    label: Text(
                      _faltam == 0
                          ? 'Gerar faturas do mês'
                          : 'Gerar faturas do mês ($_faltam)',
                    ),
                  ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('faturas.nova'),
                    onPressed: _ocupado ? null : _nova,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nova fatura'),
                  ),
                  if (rascunhos.isNotEmpty)
                    FilledButton.tonalIcon(
                      key: const ValueKey('faturas.emitir'),
                      onPressed: _ocupado ? null : () => _emitir(rascunhos),
                      icon: const Icon(Icons.done_all, size: 18),
                      label: Text(
                        rascunhos.length == 1
                            ? 'Emitir 1 rascunho'
                            : 'Emitir ${rascunhos.length} rascunhos',
                      ),
                    ),
                  OutlinedButton.icon(
                    key: const ValueKey('mensalidades.lembrar'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => DialogoLembrarPagamentos(mes: _mes),
                    ),
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('Lembrar pagamentos'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            _QuadroResumo(ResumoFaturas(todas)),
            const SizedBox(height: 8),
            Expanded(child: _tabela(todas, sessao.pode(P.financeiroLancar))),
          ],
        ),
      ),
    );
  }

  Widget _tabela(List<FaturaCompleta> todas, bool recebe) {
    if (_erro != null) return Text('Não foi possível carregar: $_erro');
    if (_faturas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final linhas = [
      for (final f in todas)
        if (_situacao == null ||
            f.situacao == _situacao ||
            (_situacao == SituacaoFaturaCliente.vencida && f.atrasada))
          f,
    ];
    if (linhas.isEmpty) {
      return Center(
        child: Text(
          todas.isNotEmpty || _texto.text.isNotEmpty || _todosOsMeses
              ? 'Nenhuma fatura neste filtro.'
              : _faltam > 0
              ? 'Nenhuma fatura em ${nomeMes(_mes)} ainda. Clique em '
                    '"Gerar faturas do mês" para ver a prévia.'
              : 'Nenhuma fatura em ${nomeMes(_mes)}. Para gerar, informe a '
                    'mensalidade na ficha do cliente (aba Dados).',
          textAlign: TextAlign.center,
          style: const TextStyle(color: CoresAquaplin.textoSecundario),
        ),
      );
    }
    const cab = TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5);
    const forte = TextStyle(fontWeight: FontWeight.w700);
    DataColumn numero(String t) =>
        DataColumn(label: Text(t, style: cab), numeric: true);
    return TabelaRolavel(
      tabela: DataTable(
        key: const ValueKey('faturas.tabela'),
        showCheckboxColumn: false,
        headingRowHeight: 34,
        dataRowMinHeight: 32,
        dataRowMaxHeight: 44,
        columnSpacing: 16,
        headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
        columns: [
          const DataColumn(label: Text('Cliente', style: cab)),
          const DataColumn(label: Text('Mês', style: cab)),
          numero('Original (R\$)'),
          numero('Ajustes (R\$)'),
          numero('Valor final (R\$)'),
          numero('Recebido (R\$)'),
          const DataColumn(label: Text('Vencimento', style: cab)),
          const DataColumn(label: Text('Situação', style: cab)),
          const DataColumn(label: Text('Ação', style: cab)),
        ],
        rows: [
          for (final f in linhas)
            DataRow(
              key: ValueKey('fatura.${f.fatura.id}'),
              onSelectChanged: (_) => abrirFaturaCliente(context, f.fatura.id),
              cells: [
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: Text(
                      f.cliente.nome,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${mesAno(f.fatura.competencia)}'
                    '${f.mensal ? '' : ' · avulsa'}',
                  ),
                ),
                DataCell(Text(formatarCentavos(f.fatura.valorOriginal))),
                DataCell(
                  Text(
                    textoAjustes(f.ajustes),
                    style: TextStyle(
                      color: f.ajustes == 0
                          ? CoresAquaplin.textoSecundario
                          : f.ajustes < 0
                          ? CoresAquaplin.erro
                          : CoresAquaplin.sucesso,
                    ),
                  ),
                ),
                DataCell(
                  Text(formatarCentavos(f.fatura.valorFinal), style: forte),
                ),
                DataCell(
                  Text(f.recebido == 0 ? '—' : formatarCentavos(f.recebido)),
                ),
                DataCell(Text(formatarData(f.fatura.vencimento))),
                DataCell(
                  EtiquetaSituacao(f.textoSituacao, corSituacaoFatura(f)),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (recebe && f.emitida)
                        IconButton(
                          key: ValueKey('faturas.whatsapp.${f.fatura.id}'),
                          tooltip: 'Enviar a fatura pelo WhatsApp',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _enviar(f),
                          icon: const Icon(Icons.chat_outlined, size: 18),
                        ),
                      if (recebe && f.saldo > 0 && f.parcela != null)
                        TextButton(
                          key: ValueKey('faturas.receber.${f.fatura.id}'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () => _receber(f),
                          child: const Text('Receber'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// "−30,00", "+20,00" ou "—".
String textoAjustes(int valor) => valor == 0
    ? '—'
    : '${valor < 0 ? '−' : '+'}${formatarCentavos(valor.abs())}';

class _QuadroResumo extends StatelessWidget {
  const _QuadroResumo(this.r);
  final ResumoFaturas r;

  @override
  Widget build(BuildContext context) {
    Widget item(String chave, String rotulo, String valor, [Color? cor]) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FD),
            border: Border.all(color: CoresAquaplin.borda),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              Text(
                valor,
                key: ValueKey('faturas.resumo.$chave'),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cor ?? CoresAquaplin.marinho,
                ),
              ),
            ],
          ),
        );
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        item(
          'rascunhos',
          'Rascunhos (${r.rascunhos})',
          formatarDinheiro(r.valorRascunhos),
          CoresAquaplin.textoSecundario,
        ),
        item(
          'faturado',
          'Faturas emitidas (${r.emitidas})',
          formatarDinheiro(r.faturado),
        ),
        item(
          'recebido',
          'Recebido',
          formatarDinheiro(r.recebido),
          CoresAquaplin.sucesso,
        ),
        item('pendente', 'Falta receber', formatarDinheiro(r.pendente)),
        item(
          'vencido',
          'Vencido',
          formatarDinheiro(r.vencido),
          r.vencido > 0 ? CoresAquaplin.erro : null,
        ),
      ],
    );
  }
}

/// Prévia das faturas do mês: quem já tem fatura não entra de novo.
/// Devolve o texto do aviso, ou `null` se nada foi gerado.
class DialogoGerarFaturas extends ConsumerStatefulWidget {
  const DialogoGerarFaturas({super.key, required this.mes});
  final DateTime mes;

  @override
  ConsumerState<DialogoGerarFaturas> createState() =>
      _DialogoGerarFaturasState();
}

class _DialogoGerarFaturasState extends ConsumerState<DialogoGerarFaturas> {
  List<PreviaMensalidade>? _previa;
  final Set<String> _marcados = {};
  Object? _erro;
  bool _gerando = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final p = await _fin.previaMensalidades(_u, widget.mes);
      if (!mounted) return;
      setState(() {
        _previa = p;
        _marcados.addAll([
          for (final i in p)
            if (!i.jaGerada && !i.canceladaAntes) i.cliente.id,
        ]);
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _gerar({required bool emitir}) async {
    setState(() => _gerando = true);
    try {
      final n = emitir
          ? await _fin.gerarMensalidades(_u, widget.mes, _marcados)
          : (await _fin.gerarFaturas(_u, widget.mes, _marcados)).length;
      if (!mounted) return;
      final quantas = n == 1 ? '1 fatura gerada' : '$n faturas geradas';
      Navigator.pop(
        context,
        emitir
            ? '$quantas e ${n == 1 ? 'emitida' : 'emitidas'}.'
            : '$quantas em rascunho. Confira, ajuste se precisar e emita.',
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _gerando = false);
      mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previa = _previa;
    final pendentes = [
      for (final p in previa ?? const <PreviaMensalidade>[])
        if (!p.jaGerada) p,
    ];
    final total = [
      for (final p in pendentes)
        if (_marcados.contains(p.cliente.id)) p.valor,
    ].fold(0, (a, b) => a + b);
    final podeGerar = !_gerando && _marcados.isNotEmpty;
    return AlertDialog(
      title: Text('Gerar faturas · ${nomeMes(widget.mes)}'),
      content: SizedBox(
        width: 720,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Clientes ativos com mensalidade informada. Desmarque quem não '
              'deve pagar neste mês. Quem já tem fatura não é gerado de novo.',
              style: TextStyle(fontSize: 12.5),
            ),
            if (pendentes.length > 1)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('faturas.previa.todos'),
                  onPressed: () => setState(() {
                    if (_marcados.isEmpty) {
                      _marcados.addAll([
                        for (final p in pendentes) p.cliente.id,
                      ]);
                    } else {
                      _marcados.clear();
                    }
                  }),
                  child: Text(
                    _marcados.isEmpty ? 'Marcar todos' : 'Desmarcar todos',
                  ),
                ),
              ),
            Expanded(
              child: _erro != null
                  ? Text('Não foi possível carregar: $_erro')
                  : previa == null
                  ? const Center(child: CircularProgressIndicator())
                  : previa.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum cliente com mensalidade informada. Informe a '
                        'mensalidade na ficha do cliente (aba Dados).',
                      ),
                    )
                  : Material(
                      type: MaterialType.transparency,
                      child: ListView(
                        children: [for (final p in previa) _linha(p)],
                      ),
                    ),
            ),
            const Divider(),
            Text(
              '${_marcados.length} de ${pendentes.length} a gerar · '
              'total ${formatarDinheiro(total)}',
              key: const ValueKey('mensalidades.total'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gerando ? null : () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        OutlinedButton(
          key: const ValueKey('faturas.gerarEmitir'),
          onPressed: podeGerar ? () => _gerar(emitir: true) : null,
          child: const Text('Gerar e já emitir'),
        ),
        FilledButton(
          key: const ValueKey('faturas.gerarRascunhos'),
          onPressed: podeGerar ? () => _gerar(emitir: false) : null,
          child: const Text('Gerar rascunhos'),
        ),
      ],
    );
  }

  Widget _linha(PreviaMensalidade p) => CheckboxListTile(
    key: ValueKey('mensalidade.${p.cliente.codigo}'),
    dense: true,
    value: p.jaGerada || _marcados.contains(p.cliente.id),
    onChanged: p.jaGerada
        ? null
        : (v) => setState(() {
            if (v == true) {
              _marcados.add(p.cliente.id);
            } else {
              _marcados.remove(p.cliente.id);
            }
          }),
    title: Text(
      '${p.cliente.nome} (${formatarCodigoCliente(p.cliente.codigo)})',
    ),
    subtitle: Text(
      [
        'Vence ${formatarData(p.vencimento)}',
        if (p.inverno) 'mensalidade de inverno',
        if (p.jaGerada) 'já gerada',
        if (p.canceladaAntes) 'fatura deste mês foi cancelada',
      ].join(' · '),
    ),
    secondary: Text(
      formatarDinheiro(p.valor),
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: p.jaGerada
            ? CoresAquaplin.textoSecundario
            : CoresAquaplin.sucesso,
      ),
    ),
  );
}
