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
  });

  final List<FichaEquipamento> equipamentos;

  /// Equipamento já escolhido (ex.: o do serviço de hoje).
  final String? equipamentoInicial;

  @override
  ConsumerState<DialogoManutencao> createState() => _DialogoManutencaoState();
}

class _DialogoManutencaoState extends ConsumerState<DialogoManutencao> {
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _descricao = TextEditingController();
  final _observacoes = TextEditingController();
  late String? _equipamentoId =
      widget.equipamentos.any((e) => e.id == widget.equipamentoInicial)
      ? widget.equipamentoInicial
      : widget.equipamentos.length == 1
      ? widget.equipamentos.single.id
      : null;
  TipoManutencao _tipo = TipoManutencao.manutencao;
  String? _erro;
  bool _salvando = false;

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
      final id = await ref
          .read(servicoAtendimentosProvider)
          .registrarManutencao(
            ref.read(sessaoProvider)!.usuarioId,
            _equipamentoId!,
            DadosManutencao(
              data: comHoraAtual(data!),
              tipo: _tipo,
              descricao: _descricao.text,
              observacoes: _observacoes.text,
            ),
          );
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
      title: const Text('Registrar manutenção'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              onChanged: (v) => setState(() => _equipamentoId = v),
            ),
            const SizedBox(height: 8),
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
