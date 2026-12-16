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

/// Visitas de dias anteriores que ficaram sem concluir (aviso).
final pendentesConcluirProvider = FutureProvider.autoDispose<List<ItemAgenda>>((
  ref,
) {
  ref.watch(versaoClientesProvider);
  ref.watch(versaoCelularProvider);
  ref.watch(versaoAgendaProvider);
  final sessao = ref.watch(sessaoProvider);
  if (sessao == null) return const [];
  return ref
      .watch(servicoAgendaProvider)
      .pendentesDeConcluir(sessao.usuarioId, DateTime.now());
});

/// Depois de quantas horas do "Cheguei" o celular lembra de concluir.
const horasParaLembrarConcluir = 3;

String _diaMes(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

String _hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Celular: "Agenda de hoje" com Cheguei (check-in) e Concluir.
class AgendaDeHoje extends ConsumerWidget {
  const AgendaDeHoje({super.key, required this.aoConcluir});

  /// Abre o registro do serviço que conclui a visita.
  final void Function(ItemAgenda visita) aoConcluir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itens = ref.watch(agendaHojeProvider).value ?? const [];
    final pendentes = ref.watch(pendentesConcluirProvider).value ?? const [];
    final agora = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pendentes.isNotEmpty) _avisoPendentes(pendentes),
        if (itens.isNotEmpty) _hoje(context, ref, itens, agora),
      ],
    );
  }

  /// Aviso: visitas de dias anteriores sem "Concluir".
  Widget _avisoPendentes(List<ItemAgenda> pendentes) {
    return Card(
      key: const ValueKey('cel.pendentes'),
      color: const Color(0xFFFDECEA),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: CoresAquaplin.erro,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    pendentes.length == 1
                        ? 'Esqueceu de concluir 1 visita'
                        : 'Esqueceu de concluir ${pendentes.length} visitas',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CoresAquaplin.erro,
                    ),
                  ),
                ),
              ],
            ),
            const Text(
              'Toque em Concluir e registre o que foi feito. Se a visita não '
              'aconteceu, avise o escritório.',
              style: TextStyle(fontSize: 12),
            ),
            for (final i in pendentes)
              ListTile(
                key: ValueKey('cel.pendente.${i.cliente.nome}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${_diaMes(i.servico.data)}'
                  '${i.temHora ? ' ${_hora(i.servico.data)}' : ''} · '
                  '${i.cliente.nome}',
                ),
                subtitle: Text(
                  [
                    i.tipo,
                    if (i.servico.checkinEm case final c?)
                      'chegou às ${_hora(c)}',
                  ].join(' · '),
                ),
                trailing: FilledButton(
                  key: ValueKey('cel.pendente.concluir.${i.cliente.nome}'),
                  style: FilledButton.styleFrom(
                    backgroundColor: CoresAquaplin.erro,
                  ),
                  onPressed: () => aoConcluir(i),
                  child: const Text('Concluir'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hoje(
    BuildContext context,
    WidgetRef ref,
    List<ItemAgenda> itens,
    DateTime agora,
  ) {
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
                    if (i.servico.checkinEm case final c?
                        when agora.difference(c).inHours >=
                            horasParaLembrarConcluir)
                      'não esqueça de concluir',
                  ].join(' · '),
                  style: TextStyle(
                    color: switch (i.servico.checkinEm) {
                      final c?
                          when agora.difference(c).inHours >=
                              horasParaLembrarConcluir =>
                        CoresAquaplin.erro,
                      _ => null,
                    },
                  ),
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
                        onPressed: () => aoConcluir(i),
                        child: const Text('Concluir'),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
