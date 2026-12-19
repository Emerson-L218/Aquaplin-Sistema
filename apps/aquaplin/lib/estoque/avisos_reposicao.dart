import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';

/// Avisos dos técnicos: produto acabando na casa do cliente (T2, ideia E).
class DialogoAvisosReposicao extends ConsumerWidget {
  const DialogoAvisosReposicao({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avisos = ref.watch(avisosReposicaoAbertosProvider).value;
    return AlertDialog(
      title: const Text('Produtos acabando na casa dos clientes'),
      content: SizedBox(
        width: 640,
        child: avisos == null
            ? const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
            : avisos.isEmpty
            ? const Text('Nenhum aviso em aberto.')
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'O técnico avisou pelo celular. Depois de repor (ou '
                      'combinar com o cliente), marque como resolvido.',
                      style: TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final a in avisos)
                      Card(
                        key: ValueKey(
                          'aviso.${a.clienteNome}.${a.produtoNome}',
                        ),
                        margin: const EdgeInsets.only(bottom: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                color: CoresAquaplin.alerta,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${a.clienteNome}: ${a.produtoNome}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      [
                                        'restavam ${formatarQuantidade(a.aviso.saldo, a.unidade)}',
                                        formatarData(a.aviso.criadoEm),
                                        ?a.tecnicoNome,
                                      ].join(' · '),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    if (a.aviso.observacoes case final o?)
                                      Text(
                                        '"$o"',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  ref
                                      .read(paginaAtivaProvider.notifier)
                                      .abrirCliente(a.aviso.clienteId);
                                },
                                child: const Text('Abrir ficha'),
                              ),
                              FilledButton.tonal(
                                key: ValueKey(
                                  'aviso.resolver.${a.clienteNome}',
                                ),
                                onPressed: () async {
                                  await ref
                                      .read(servicoAvisosReposicaoProvider)
                                      .resolver(
                                        ref.read(sessaoProvider)!.usuarioId,
                                        a.aviso.id,
                                      );
                                  ref
                                      .read(versaoEstoqueProvider.notifier)
                                      .alterou();
                                },
                                child: const Text('Resolvido'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}
