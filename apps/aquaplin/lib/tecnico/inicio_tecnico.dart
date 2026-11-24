import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';
import '../tema.dart';

/// Tela inicial do aplicativo do técnico (Android).
///
/// Nesta entrega o app apenas valida a base técnica no celular: instala,
/// abre o mesmo banco do núcleo e mostra seu estado. As telas de trabalho
/// do técnico chegam na Entrega 10.
class InicioTecnico extends ConsumerWidget {
  const InicioTecnico({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(infoBancoProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        title: Image.asset('assets/marca/logo_branco.png', height: 28),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Aplicativo do Técnico',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.marinho,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Consulta de clientes, registro de serviços, aplicação de '
            'produtos e sincronização com o escritório chegam na Entrega 10.',
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(
                info.hasError ? Icons.error : Icons.check_circle,
                color: info.hasError
                    ? CoresAquaplin.erro
                    : CoresAquaplin.sucesso,
              ),
              title: Text(
                info.hasError
                    ? 'Banco local com erro'
                    : 'Banco local funcionando',
              ),
              subtitle: Text(
                info.when(
                  data: (i) =>
                      'Estrutura v${i.versaoEsquema} · '
                      '${i.permissoes} permissões no catálogo',
                  loading: () => 'Abrindo…',
                  error: (e, _) => '$e',
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Versão v$versaoSistema',
            textAlign: TextAlign.center,
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          ),
        ],
      ),
    );
  }
}
