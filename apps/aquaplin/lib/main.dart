import 'dart:async';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import 'acesso/portao_acesso.dart';
import 'dados/atualizacao.dart';
import 'dados/banco_local.dart';
import 'dados/servicos.dart';
import 'dados/sincronizacao.dart';
import 'plataforma.dart';
import 'tecnico/inicio_tecnico.dart';
import 'tema.dart';
import 'ui/rolagem.dart';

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

  final pasta = await pastaDados();
  final pastaBackups = p.join(pasta, 'backups');
  final pastaAnexos = p.join(pasta, 'anexos');
  final caminhoBanco = p.join(pasta, nomeArquivoBanco);
  final avisos = <String>[];

  // Celular: banco cifrado com a chave do cofre do Android. Um banco
  // antigo sem cifra é cifrado agora, sem perder nada.
  final celular = defaultTargetPlatform == TargetPlatform.android;
  String? chave;
  if (celular) {
    chave = await chaveBancoCelular();
    try {
      switch (CifraBanco.preparar(caminhoBanco, chave)) {
        case ResultadoCifra.semSuporte:
          chave = null;
          avisos.add('Este celular não tem a proteção do banco de dados.');
        case ResultadoCifra.recriado:
          avisos.add(
            'Os dados deste celular não puderam ser abertos e foram postos '
            'de lado. Conecte de novo ao computador do escritório para '
            'receber tudo outra vez.',
          );
        case ResultadoCifra.novo ||
            ResultadoCifra.jaCifrado ||
            ResultadoCifra.cifradoAgora:
          break;
      }
    } catch (e) {
      // Falhou a troca: o banco continua como estava (sem cifra).
      chave = CifraBanco.cifrado(caminhoBanco) ? chave : null;
      avisos.add('Não foi possível proteger o banco do celular: $e');
    }
  }

  // Atualização do programa com estrutura de banco nova: guarda uma cópia
  // do banco antes de migrar.
  try {
    await ServicoBackup.backupPreMigracaoSeNecessario(
      caminhoBanco: caminhoBanco,
      pastaBackups: pastaBackups,
      chave: chave,
    );
  } catch (e) {
    avisos.add('Não foi possível copiar o banco antes da atualização: $e');
  }

  final banco = await abrirBancoLocal(chave: chave);
  final idInstalacao = await banco.db.lerConfiguracao(
    ChavesConfig.idInstalacao,
  );

  // Backup automático diário (no PC central).
  if (ehDesktop) {
    try {
      final servico = ServicoBackup(
        banco.db,
        pastaBackups: pastaBackups,
        dispositivoId: idInstalacao,
      );
      await servico.backupAutomaticoSeNecessario();
      if (servico.erroPastaExtra != null) avisos.add(servico.erroPastaExtra!);
    } catch (e) {
      avisos.add('O backup automático falhou: $e');
    }
  }

  final container = ProviderContainer(
    overrides: [
      bancoProvider.overrideWithValue(banco.db),
      caminhoBancoProvider.overrideWithValue(banco.caminho),
      bancoCifradoProvider.overrideWithValue(chave != null),
      pastaBackupsProvider.overrideWithValue(pastaBackups),
      pastaAnexosProvider.overrideWithValue(pastaAnexos),
      pastaAtualizacoesProvider.overrideWithValue(
        p.join(pasta, 'atualizacoes'),
      ),
      dispositivoIdProvider.overrideWithValue(idInstalacao),
      avisosIniciaisProvider.overrideWithValue(avisos),
      if (celular) ...overridesCelular(),
    ],
  );

  // No PC: liga o servidor que recebe os celulares pelo Wi-Fi do escritório.
  if (ehDesktop) {
    unawaited(container.read(servidorSyncProvider.notifier).ligar());
    // Procura atualização ao abrir (sem incomodar se não houver internet).
    unawaited(
      Future<void>.delayed(
        const Duration(seconds: 5),
        () => container.read(atualizacaoPcProvider.notifier).verificarAoAbrir(),
      ),
    );
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const AquaplinApp()),
  );
}

class AquaplinApp extends StatelessWidget {
  const AquaplinApp({super.key, this.modoTecnico});

  /// Força o layout do técnico (celular) ou da central (desktop).
  /// `null` = decide pela plataforma.
  final bool? modoTecnico;

  @override
  Widget build(BuildContext context) {
    final tecnico =
        modoTecnico ?? defaultTargetPlatform == TargetPlatform.android;
    return MaterialApp(
      title: 'AquaPlin Sistemas',
      debugShowCheckedModeBanner: false,
      theme: temaAquaplin(),
      locale: const Locale('pt', 'BR'),
      scrollBehavior: const ComportamentoRolagem(),
      builder: (context, filho) =>
          RolagemPeloTeclado(child: filho ?? const SizedBox.shrink()),
      // Cada área com rolagem tem o próprio controle (a barra sempre visível
      // não pode ser dividida entre duas áreas da mesma tela).
      home: PrimaryScrollController.none(
        child: tecnico ? const InicioTecnico() : const PortaoAcesso(),
      ),
    );
  }
}
