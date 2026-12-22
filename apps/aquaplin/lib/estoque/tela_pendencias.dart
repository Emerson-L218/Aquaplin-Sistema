import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import '../ui/rolagem.dart';
import 'dialogos_estoque.dart';

final _pendenciasProvider = FutureProvider.autoDispose
    .family<List<PendenciaDetalhe>, bool>((ref, somenteAbertas) {
      ref.watch(versaoEstoqueProvider);
      final sessao = ref.watch(sessaoProvider)!;
      return ref
          .watch(servicoEstoqueProvider)
          .pendencias(sessao.usuarioId, somenteAbertas: somenteAbertas);
    });

/// Produtos → Pendências de estoque: saídas maiores que o saldo de todos os
/// clientes, para o administrador decidir.
class TelaPendenciasEstoque extends ConsumerStatefulWidget {
  const TelaPendenciasEstoque({super.key});

  @override
  ConsumerState<TelaPendenciasEstoque> createState() =>
      _TelaPendenciasEstoqueState();
}

class _TelaPendenciasEstoqueState extends ConsumerState<TelaPendenciasEstoque> {
  bool _somenteAbertas = true;

  Future<void> _resolver(PendenciaDetalhe p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoPendencia(pendencia: p),
    );
    if (ok == true) {
      ref.read(versaoEstoqueProvider.notifier).alterou();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pendência resolvida.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final lista = ref.watch(_pendenciasProvider(_somenteAbertas));
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Pendências de estoque',
        icone: Icons.report_problem_outlined,
        preencher: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Quando uma saída passa do saldo, ela fica registrada '
                    'inteira, o estoque vai a zero (nunca negativo) e a '
                    'diferença aparece aqui para você decidir o que '
                    'aconteceu.',
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('Abertas')),
                    ButtonSegment(value: false, label: Text('Todas')),
                  ],
                  selected: {_somenteAbertas},
                  onSelectionChanged: (s) =>
                      setState(() => _somenteAbertas = s.single),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (lista) {
                AsyncData(:final value) when value.isEmpty => const Center(
                  child: Text(
                    'Nenhuma pendência. O estoque de todos os clientes está '
                    'conferido.',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  ),
                ),
                AsyncData(:final value) => TabelaRolavel(
                  tabela: DataTable(
                    key: const ValueKey('pendencias.tabela'),
                    headingRowHeight: 34,
                    headingRowColor: const WidgetStatePropertyAll(
                      Color(0xFFE6EEF9),
                    ),
                    columns: const [
                      DataColumn(label: Text('Data')),
                      DataColumn(label: Text('Cliente')),
                      DataColumn(label: Text('Produto')),
                      DataColumn(label: Text('Saída'), numeric: true),
                      DataColumn(label: Text('Faltou'), numeric: true),
                      DataColumn(label: Text('Situação')),
                      DataColumn(label: Text('')),
                    ],
                    rows: [
                      for (final p in value)
                        DataRow(
                          cells: [
                            DataCell(Text(formatarData(p.movimentacao.data))),
                            DataCell(
                              InkWell(
                                onTap: () => ref
                                    .read(paginaAtivaProvider.notifier)
                                    .abrirCliente(p.pendencia.clienteId),
                                child: Text(
                                  p.clienteNome,
                                  style: const TextStyle(
                                    color: CoresAquaplin.medio,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(p.produto.descricao)),
                            DataCell(
                              Text(
                                formatarQuantidade(
                                  p.movimentacao.quantidade,
                                  p.produto.produto.unidadeMedida,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                formatarQuantidade(
                                  p.pendencia.quantidadeExcedente,
                                  p.produto.produto.unidadeMedida,
                                ),
                                style: const TextStyle(
                                  color: CoresAquaplin.erro,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                p.aberta
                                    ? 'Aberta'
                                    : p.resolucao?.nome ?? 'Resolvida',
                              ),
                            ),
                            DataCell(
                              p.aberta && sessao.pode(P.estoqueAjustar)
                                  ? TextButton(
                                      key: ValueKey(
                                        'pendencias.resolver.${p.pendencia.id}',
                                      ),
                                      onPressed: () => _resolver(p),
                                      child: const Text('Resolver'),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                AsyncError(:final error) => Center(child: Text('$error')),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
    );
  }
}
