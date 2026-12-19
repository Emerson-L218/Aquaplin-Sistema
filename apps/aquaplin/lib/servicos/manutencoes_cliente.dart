import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'anexos.dart';
import 'servicos_cliente.dart' show comHoraAtual;

/// Aba "Manutenções": manutenções de todos os equipamentos do cliente,
/// inclusive dos que já foram retirados ou substituídos.
class SecaoManutencoes extends ConsumerStatefulWidget {
  const SecaoManutencoes({
    super.key,
    required this.clienteId,
    required this.clienteArquivado,
    this.aoAlterar,
  });

  final String clienteId;
  final bool clienteArquivado;
  final VoidCallback? aoAlterar;

  @override
  ConsumerState<SecaoManutencoes> createState() => _SecaoManutencoesState();
}

class _SecaoManutencoesState extends ConsumerState<SecaoManutencoes> {
  List<ManutencaoDetalhe>? _lista;
  List<FichaEquipamento> _equipamentos = const [];

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await ref
        .read(servicoAtendimentosProvider)
        .manutencoesDoCliente(_executor, widget.clienteId);
    final equipamentos = await ref
        .read(servicoEquipamentosProvider)
        .listar(_executor, widget.clienteId);
    if (!mounted) return;
    setState(() {
      _lista = lista;
      _equipamentos = equipamentos;
    });
  }

  Future<void> _registrar() async {
    final ok = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoManutencao(equipamentos: _equipamentos),
    );
    if (ok != null) {
      await _carregar();
      widget.aoAlterar?.call();
    }
  }

  Future<void> _historico(EquipamentoRow e) async {
    final alterou = await abrirHistoricoEquipamento(
      context,
      clienteId: widget.clienteId,
      equipamento: e,
      clienteArquivado: widget.clienteArquivado,
    );
    if (alterou) {
      await _carregar();
      widget.aoAlterar?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final pode =
        sessao.pode(P.servicosRegistrar) &&
        !widget.clienteArquivado &&
        _equipamentos.isNotEmpty;
    final lista = _lista;
    return Secao(
      titulo: 'Manutenções de equipamentos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Manutenções, trocas de peça, reparos e substituições. Cada '
            'equipamento guarda o próprio histórico, mesmo depois de retirado '
            'ou substituído.',
            style: TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 8),
          if (lista == null)
            const Center(child: CircularProgressIndicator())
          else if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Nenhuma manutenção registrada.',
                style: TextStyle(color: CoresAquaplin.textoSecundario),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: CoresAquaplin.borda),
                borderRadius: BorderRadius.circular(4),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  for (final (i, m) in lista.indexed)
                    ListTile(
                      key: ValueKey(
                        'manutencao.${m.equipamento.identificacao}.$i',
                      ),
                      dense: true,
                      shape: i == 0
                          ? null
                          : const Border(
                              top: BorderSide(color: CoresAquaplin.borda),
                            ),
                      leading: const Icon(
                        Icons.build_circle_outlined,
                        color: CoresAquaplin.medio,
                      ),
                      title: Text(
                        '${formatarData(m.manutencao.data)} · ${m.tipo.nome} · '
                        '${m.equipamento.identificacao}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        [
                          m.manutencao.descricao,
                          ?m.manutencao.observacoes,
                          if (m.manutencao.servicoId != null)
                            'registrada junto com um serviço',
                        ].join(' · '),
                      ),
                      trailing: TextButton(
                        onPressed: () => _historico(m.equipamento),
                        child: const Text('Histórico do equipamento'),
                      ),
                    ),
                ],
              ),
            ),
          if (pode)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FilledButton.icon(
                  key: const ValueKey('manutencoes.registrar'),
                  onPressed: _registrar,
                  icon: const Icon(Icons.build_outlined, size: 18),
                  label: const Text('Registrar manutenção'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Registra uma manutenção avulsa. Com um só equipamento na lista, ele já
/// vem escolhido.
class DialogoManutencao extends ConsumerStatefulWidget {
  const DialogoManutencao({
    super.key,
    required this.equipamentos,
    this.equipamentoInicial,
    this.existente,
  });

  final List<FichaEquipamento> equipamentos;

  /// Manutenção já registrada que está sendo corrigida.
  final ManutencaoRow? existente;

  /// Equipamento já escolhido (ex.: o do serviço de hoje).
  final String? equipamentoInicial;

  @override
  ConsumerState<DialogoManutencao> createState() => _DialogoManutencaoState();
}

class _DialogoManutencaoState extends ConsumerState<DialogoManutencao> {
  late final _data = TextEditingController(
    text: formatarData(widget.existente?.data ?? DateTime.now()),
  );
  late final _descricao = TextEditingController(
    text: widget.existente?.descricao,
  );
  late final _observacoes = TextEditingController(
    text: widget.existente?.observacoes,
  );
  late String? _equipamentoId =
      widget.existente?.equipamentoId ??
      (widget.equipamentos.any((e) => e.id == widget.equipamentoInicial)
          ? widget.equipamentoInicial
          : widget.equipamentos.length == 1
          ? widget.equipamentos.single.id
          : null);
  late TipoManutencao _tipo = widget.existente == null
      ? TipoManutencao.manutencao
      : TipoManutencao.doCodigo(widget.existente!.tipo);
  String? _erro;
  bool _salvando = false;
  List<String> _sugestoes = const [];

  @override
  void initState() {
    super.initState();
    if (widget.existente == null) _carregarSugestoes();
  }

  /// Celular com o equipamento já definido: só mostra o nome.
  bool _celularEquipFixo(BuildContext context) =>
      telaEstreita(context) &&
      _equipamentoId != null &&
      (widget.existente != null ||
          widget.equipamentos.length == 1 ||
          widget.equipamentoInicial != null);

  String get _nomeEquipamento =>
      widget.equipamentos
          .where((e) => e.id == _equipamentoId)
          .firstOrNull
          ?.equipamento
          .identificacao ??
      '';

  /// O que mais se faz: um toque preenche "O que foi feito".
  Future<void> _carregarSugestoes() async {
    final l = await ref
        .read(servicoAtendimentosProvider)
        .descricoesManutencaoFrequentes(ref.read(sessaoProvider)!.usuarioId);
    if (mounted) setState(() => _sugestoes = l);
  }

  @override
  void dispose() {
    _data.dispose();
    _descricao.dispose();
    _observacoes.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final data = lerData(_data.text);
    final erro = _equipamentoId == null
        ? 'Escolha o equipamento.'
        : data == null
        ? 'Informe a data (dd/mm/aaaa).'
        : _descricao.text.trim().isEmpty
        ? 'Descreva o que foi feito.'
        : null;
    setState(() => _erro = erro);
    if (erro != null) return;
    setState(() => _salvando = true);
    try {
      final servico = ref.read(servicoAtendimentosProvider);
      final usuario = ref.read(sessaoProvider)!.usuarioId;
      final existente = widget.existente;
      final mesmoDia =
          existente != null &&
          formatarData(existente.data) == formatarData(data!);
      final dados = DadosManutencao(
        data: mesmoDia ? existente.data : comHoraAtual(data!),
        tipo: _tipo,
        descricao: _descricao.text,
        observacoes: _observacoes.text,
      );
      final String id;
      if (existente != null) {
        await servico.alterarManutencao(usuario, existente.id, dados);
        id = existente.id;
      } else {
        id = await servico.registrarManutencao(usuario, _equipamentoId!, dados);
      }
      if (mounted) Navigator.of(context).pop(id);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado catch (e) {
      setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existente == null
            ? 'Registrar manutenção'
            : 'Corrigir manutenção',
      ),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_celularEquipFixo(context))
              Text(
                _nomeEquipamento,
                key: const ValueKey('manutencao.equipamentoFixo'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              )
            else
              DropdownButtonFormField<String>(
                key: const ValueKey('manutencao.equipamento'),
                initialValue: _equipamentoId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Equipamento *'),
                items: [
                  for (final e in widget.equipamentos)
                    DropdownMenuItem(
                      value: e.id,
                      child: Text(
                        e.emUso
                            ? e.equipamento.identificacao
                            : '${e.equipamento.identificacao} '
                                  '(${e.situacao.nome.toLowerCase()})',
                      ),
                    ),
                ],
                onChanged: widget.existente != null
                    ? null
                    : (v) => setState(() => _equipamentoId = v),
              ),
            const SizedBox(height: 8),
            if (telaEstreita(context)) ...[
              // Celular: tipo com um toque (sem abrir lista).
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in TipoManutencao.values)
                    ChoiceChip(
                      key: ValueKey('manutencao.tipo.${t.codigo}'),
                      label: Text(t.nome),
                      selected: _tipo == t,
                      onSelected: (_) => setState(() => _tipo = t),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('manutencao.data'),
                controller: _data,
                decoration: const InputDecoration(
                  labelText: 'Data *',
                  hintText: 'dd/mm/aaaa',
                ),
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<TipoManutencao>(
                      key: const ValueKey('manutencao.tipo'),
                      initialValue: _tipo,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Tipo'),
                      items: [
                        for (final t in TipoManutencao.values)
                          DropdownMenuItem(value: t, child: Text(t.nome)),
                      ],
                      onChanged: (v) => setState(() => _tipo = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('manutencao.data'),
                      controller: _data,
                      decoration: const InputDecoration(
                        labelText: 'Data *',
                        hintText: 'dd/mm/aaaa',
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('manutencao.descricao'),
              controller: _descricao,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'O que foi feito *',
                hintText: 'Ex.: troca do selo mecânico',
              ),
            ),
            if (_sugestoes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in _sugestoes)
                    ActionChip(
                      key: ValueKey('manutencao.sugestao.$t'),
                      label: Text(t),
                      onPressed: () => setState(() => _descricao.text = t),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('manutencao.observacoes'),
              controller: _observacoes,
              decoration: const InputDecoration(labelText: 'Observações'),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('manutencao.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

/// Abre o histórico próprio do equipamento. Devolve se algo foi registrado.
Future<bool> abrirHistoricoEquipamento(
  BuildContext context, {
  required String clienteId,
  required EquipamentoRow equipamento,
  required bool clienteArquivado,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => DialogoHistoricoEquipamento(
      clienteId: clienteId,
      equipamento: equipamento,
      clienteArquivado: clienteArquivado,
    ),
  );
  return r ?? false;
}

class DialogoHistoricoEquipamento extends ConsumerStatefulWidget {
  const DialogoHistoricoEquipamento({
    super.key,
    required this.clienteId,
    required this.equipamento,
    required this.clienteArquivado,
  });

  final String clienteId;
  final EquipamentoRow equipamento;
  final bool clienteArquivado;

  @override
  ConsumerState<DialogoHistoricoEquipamento> createState() =>
      _DialogoHistoricoEquipamentoState();
}

class _DialogoHistoricoEquipamentoState
    extends ConsumerState<DialogoHistoricoEquipamento> {
  List<EventoEquipamento>? _eventos;
  FichaEquipamento? _ficha;
  bool _alterou = false;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final eventos = await ref
        .read(servicoAtendimentosProvider)
        .historicoEquipamento(_executor, widget.equipamento.id);
    final lista = await ref
        .read(servicoEquipamentosProvider)
        .listar(_executor, widget.clienteId);
    if (!mounted) return;
    setState(() {
      _eventos = eventos;
      _ficha = lista.where((f) => f.id == widget.equipamento.id).firstOrNull;
    });
  }

  Future<void> _registrar() async {
    final ficha = _ficha;
    if (ficha == null) return;
    final ok = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoManutencao(equipamentos: [ficha]),
    );
    if (ok != null) {
      _alterou = true;
      await _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final pode = sessao.pode(P.servicosRegistrar) && !widget.clienteArquivado;
    final eventos = _eventos;
    return AlertDialog(
      title: Text('Histórico: ${widget.equipamento.identificacao}'),
      content: SizedBox(
        width: 680,
        child: eventos == null
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (eventos.isEmpty)
                      const Text(
                        'Nada registrado ainda para este equipamento.',
                        style: TextStyle(color: CoresAquaplin.textoSecundario),
                      ),
                    for (final e in eventos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 90,
                              child: Text(
                                formatarData(e.data),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CoresAquaplin.textoSecundario,
                                ),
                              ),
                            ),
                            Icon(
                              e.manutencao != null
                                  ? Icons.build_circle_outlined
                                  : e.servicoId != null
                                  ? Icons.cleaning_services_outlined
                                  : Icons.circle_outlined,
                              size: 18,
                              color: CoresAquaplin.medio,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.titulo,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (e.descricao case final d?) Text(d),
                                  if (e.observacoes case final o?)
                                    Text(
                                      o,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: CoresAquaplin.textoSecundario,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(),
                    const Text(
                      'Fotos e documentos do equipamento',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: CoresAquaplin.marinho,
                      ),
                    ),
                    ListaAnexos(
                      clienteId: widget.clienteId,
                      entidade: EntidadeAnexo.equipamento,
                      entidadeId: widget.equipamento.id,
                      podeAnexar: !widget.clienteArquivado,
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        if (pode && _ficha != null)
          OutlinedButton.icon(
            key: const ValueKey('historicoEquipamento.manutencao'),
            onPressed: _registrar,
            icon: const Icon(Icons.build_outlined, size: 18),
            label: const Text('Registrar manutenção'),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_alterou),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}
