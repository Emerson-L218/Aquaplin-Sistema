import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../servicos/anexos.dart';
import '../servicos/manutencoes_cliente.dart';
import '../tema.dart';
import '../ui/formatos.dart';

/// Registra uma manutenção pelo celular e já oferece as fotos. Devolve se
/// algo foi gravado.
Future<bool> registrarManutencaoCelular(
  BuildContext context, {
  required String clienteId,
  required List<FichaEquipamento> equipamentos,
  String? equipamentoInicial,
}) async {
  final id = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DialogoManutencao(
      equipamentos: equipamentos,
      equipamentoInicial: equipamentoInicial,
    ),
  );
  if (id == null || !context.mounted) return id != null;
  await showDialog<void>(
    context: context,
    builder: (_) => DialogoFotosManutencao(
      clienteId: clienteId,
      manutencaoId: id,
      titulo: 'Manutenção guardada',
    ),
  );
  return true;
}

/// Fotos de uma manutenção (tirar agora ou ver as que já existem).
class DialogoFotosManutencao extends StatelessWidget {
  const DialogoFotosManutencao({
    super.key,
    required this.clienteId,
    required this.manutencaoId,
    required this.titulo,
    this.podeAnexar = true,
    this.onCorrigir,
  });

  final String clienteId;
  final String manutencaoId;
  final String titulo;
  final bool podeAnexar;

  /// Mostra "Corrigir" (o técnico corrige a manutenção que registrou).
  final VoidCallback? onCorrigir;

  @override
  Widget build(BuildContext context) => AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
    title: Text(titulo),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (podeAnexar)
              const Text(
                'Fotografe a peça trocada ou o conserto (opcional).',
                style: TextStyle(color: CoresAquaplin.textoSecundario),
              ),
            const SizedBox(height: 8),
            ListaAnexos(
              key: ValueKey('fotosManutencao.$manutencaoId'),
              clienteId: clienteId,
              entidade: EntidadeAnexo.manutencao,
              entidadeId: manutencaoId,
              podeAnexar: podeAnexar,
            ),
          ],
        ),
      ),
    ),
    actions: [
      if (onCorrigir case final corrigir?)
        TextButton.icon(
          key: const ValueKey('fotosManutencao.corrigir'),
          onPressed: () {
            Navigator.of(context).pop();
            corrigir();
          },
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Corrigir'),
        ),
      FilledButton(
        key: const ValueKey('fotosManutencao.concluir'),
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Concluir'),
      ),
    ],
  );
}

/// Equipamento no celular: dados, fotos, histórico e manutenção.
class TelaEquipamentoTecnico extends ConsumerStatefulWidget {
  const TelaEquipamentoTecnico({
    super.key,
    required this.clienteId,
    required this.equipamento,
    required this.podeRegistrar,
  });

  final String clienteId;
  final FichaEquipamento equipamento;
  final bool podeRegistrar;

  @override
  ConsumerState<TelaEquipamentoTecnico> createState() =>
      _TelaEquipamentoTecnicoState();
}

class _TelaEquipamentoTecnicoState
    extends ConsumerState<TelaEquipamentoTecnico> {
  List<EventoEquipamento>? _eventos;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  FichaEquipamento get _f => widget.equipamento;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final eventos = await ref
        .read(servicoAtendimentosProvider)
        .historicoEquipamento(_u, _f.id);
    if (mounted) setState(() => _eventos = eventos);
  }

  Future<void> _corrigir(ManutencaoRow m) async {
    final ok = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoManutencao(equipamentos: [_f], existente: m),
    );
    if (ok == null) return;
    ref.read(versaoCelularProvider.notifier).alterou();
    await _carregar();
  }

  Future<void> _registrar() async {
    if (await registrarManutencaoCelular(
      context,
      clienteId: widget.clienteId,
      equipamentos: [_f],
      equipamentoInicial: _f.id,
    )) {
      ref.read(versaoCelularProvider.notifier).alterou();
      await _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _f.equipamento;
    final eventos = _eventos;
    final linhas = <(String, String)>[
      ('Tipo', _f.categoria.nome),
      if (_f.piscinaNome case final p?) ('Piscina', p),
      if ([e.marca, e.modelo].whereType<String>().join(' ') case final m
          when m.isNotEmpty)
        ('Marca e modelo', m),
      if (e.numeroSerie case final n?) ('Nº de série', n),
      if (_f.potenciaTexto case final p?) ('Potência', p),
      if (e.tensao case final t?) ('Tensão', t),
      if (e.dataInstalacao case final d?) ('Instalado em', formatarData(d)),
      if (_f.estado case final s?) ('Conservação', s.nome),
      if (!_f.emUso) ('Situação', _f.situacao.nome),
      if (e.observacoes case final o?) ('Observações', o),
    ];
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        foregroundColor: Colors.white,
        title: Text(e.identificacao),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (r, v) in linhas)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                          Text(v),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (widget.podeRegistrar) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('equip.registrarManutencao'),
              onPressed: _registrar,
              icon: const Icon(Icons.build_outlined),
              label: const Text('Registrar manutenção'),
            ),
          ],
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Titulo('Fotos do equipamento', Icons.photo_camera),
                  ListaAnexos(
                    key: ValueKey('fotosEquip.${_f.id}'),
                    clienteId: widget.clienteId,
                    entidade: EntidadeAnexo.equipamento,
                    entidadeId: _f.id,
                    podeAnexar: widget.podeRegistrar,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Titulo('Histórico', Icons.history),
                  if (eventos == null)
                    const Center(child: CircularProgressIndicator())
                  else if (eventos.isEmpty)
                    const Text('Nada registrado ainda.')
                  else
                    for (final ev in eventos)
                      ListTile(
                        key: ValueKey('equip.evento.${ev.titulo}'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(
                          ev.manutencao != null
                              ? Icons.build_outlined
                              : ev.servicoId != null
                              ? Icons.cleaning_services_outlined
                              : Icons.info_outline,
                          color: CoresAquaplin.medio,
                        ),
                        title: Text(ev.titulo),
                        subtitle: Text(
                          [
                            formatarData(ev.data),
                            ?ev.descricao,
                            ?ev.observacoes,
                          ].join(' · '),
                        ),
                        trailing: ev.manutencao == null
                            ? null
                            : const Icon(Icons.photo_library_outlined),
                        onTap: switch (ev.manutencao) {
                          final m? => () => showDialog<void>(
                            context: context,
                            builder: (_) => DialogoFotosManutencao(
                              clienteId: widget.clienteId,
                              manutencaoId: m.id,
                              titulo: 'Fotos: ${ev.titulo}',
                              podeAnexar: widget.podeRegistrar,
                              onCorrigir:
                                  widget.podeRegistrar && m.criadoPor == _u
                                  ? () => _corrigir(m)
                                  : null,
                            ),
                          ),
                          null => null,
                        },
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.icone);
  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icone, size: 18, color: CoresAquaplin.medio),
        const SizedBox(width: 6),
        Text(
          texto,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: CoresAquaplin.marinho,
          ),
        ),
      ],
    ),
  );
}
