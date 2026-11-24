import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';
import '../ui/painel.dart';

class PaginaSobre extends ConsumerWidget {
  const PaginaSobre({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caminho = ref.watch(caminhoBancoProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Painel(
            titulo: 'Sobre o AquaPlin Sistemas',
            icone: Icons.info_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/marca/logo_azul.png', height: 60),
                const SizedBox(height: 16),
                const LinhaInfo('Sistema', 'AquaPlin Sistemas'),
                const LinhaInfo('Empresa', 'AquaPlin Serviços em Piscinas'),
                const LinhaInfo(
                  'Versão',
                  'v$versaoSistema (Entrega $entregaAtual)',
                ),
                LinhaInfo('Pasta de dados', caminho),
                const LinhaInfo(
                  'Tecnologia',
                  'Flutter + Dart, banco SQLite (programa Windows e app Android)',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
