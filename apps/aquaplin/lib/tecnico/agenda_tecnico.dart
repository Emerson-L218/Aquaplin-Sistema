import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../tema.dart';

/// Visitas de hoje do técnico (dele e as sem técnico), ainda não feitas.
final agendaHojeProvider = FutureProvider.autoDispose<List<ItemAgenda>>((ref) {
  ref.watch(versaoClientesProvider);
  ref.watch(versaoCelularProvider);
  ref.watch(versaoAgendaProvider);
  final sessao = ref.watch(sessaoProvider);
  if (sessao == null) return const [];
  return ref
      .watch(servicoAgendaProvider)
      .doDia(sessao.usuarioId, DateTime.now());
});

String _hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Celular: "Agenda de hoje" com Cheguei (check-in) e Concluir.
class AgendaDeHoje extends ConsumerWidget {
  const AgendaDeHoje({super.key, required this.aoConcluir});

  /// Abre o registro do serviço do cliente (que conclui a visita).
  final void Function(String clienteId) aoConcluir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itens = ref.watch(agendaHojeProvider).value ?? const [];
    if (itens.isEmpty) return const SizedBox.shrink();
    return Card(
      key: const ValueKey('cel.agenda'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Agenda de hoje (${itens.length})',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: CoresAquaplin.marinho,
              ),
            ),
            for (final i in itens)
              ListTile(
                key: ValueKey('cel.agenda.${i.cliente.nome}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${i.temHora ? '${_hora(i.servico.data)} · ' : ''}'
                  '${i.cliente.nome}',
                ),
                subtitle: Text(
                  [
                    i.tipo,
                    ?i.servico.descricao,
                    if (i.servico.checkinEm case final c?)
                      'chegou às ${_hora(c)}',
                  ].join(' · '),
                ),
                trailing: i.servico.checkinEm == null
                    ? OutlinedButton(
                        key: ValueKey('cel.cheguei.${i.cliente.nome}'),
                        onPressed: () async {
                          final s = ref.read(sessaoProvider)!;
                          await ref
                              .read(servicoAgendaProvider)
                              .checkin(s.usuarioId, i.servico.id);
                          ref.read(versaoAgendaProvider.notifier).alterou();
                          ref.read(versaoCelularProvider.notifier).alterou();
                        },
                        child: const Text('Cheguei'),
                      )
                    : FilledButton(
                        key: ValueKey('cel.concluir.${i.cliente.nome}'),
                        onPressed: () => aoConcluir(i.cliente.id),
                        child: const Text('Concluir'),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
