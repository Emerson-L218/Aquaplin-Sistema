import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'dados/banco_local.dart';
import 'plataforma.dart';
import 'shell/janela_principal.dart';
import 'tecnico/inicio_tecnico.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (ehDesktop) {
    await windowManager.ensureInitialized();
    const opcoes = WindowOptions(
      title: 'AquaPlin Sistemas',
      size: Size(1366, 768),
      minimumSize: Size(1100, 680),
      center: true,
      titleBarStyle: TitleBarStyle.hidden,
      backgroundColor: CoresAquaplin.fundo,
    );
    await windowManager.waitUntilReadyToShow(opcoes, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  final banco = await abrirBancoLocal();

  runApp(ProviderScope(
    overrides: [
      bancoProvider.overrideWithValue(banco.db),
      caminhoBancoProvider.overrideWithValue(banco.caminho),
    ],
    child: const AquaplinApp(),
  ));
}

class AquaplinApp extends StatelessWidget {
  const AquaplinApp({super.key, this.modoTecnico});

  /// Força o layout do técnico (celular) ou da central (desktop).
  /// `null` = decide pela plataforma.
  final bool? modoTecnico;

  @override
  Widget build(BuildContext context) {
    final tecnico = modoTecnico ?? defaultTargetPlatform == TargetPlatform.android;
    return MaterialApp(
      title: 'AquaPlin Sistemas',
      debugShowCheckedModeBanner: false,
      theme: temaAquaplin(),
      locale: const Locale('pt', 'BR'),
      home: tecnico ? const InicioTecnico() : const JanelaPrincipal(),
    );
  }
}
