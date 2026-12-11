import 'dart:async';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'banco_local.dart';
import 'servicos.dart';
import 'sincronizacao.dart';

/// Pasta onde o PC guarda as atualizações baixadas (definida em `main`):
/// o instalador do Windows e o app do técnico para os celulares.
final pastaAtualizacoesProvider = Provider<String>((ref) => '');

final servicoAtualizacaoProvider = Provider<ServicoAtualizacao>(
  (ref) =>
      ServicoAtualizacao(pastaDownloads: ref.watch(pastaAtualizacoesProvider)),
);

final pacotesAtualizacaoProvider = Provider<PacotesAtualizacao>(
  (ref) => PacotesAtualizacao(ref.watch(pastaAtualizacoesProvider)),
);

// ---------------------------------------------------------------------------
// No PC
// ---------------------------------------------------------------------------

enum EtapaAtualizacao { parado, verificando, baixando, instalando }

class EstadoAtualizacaoPc {
  const EstadoAtualizacaoPc({
    this.etapa = EtapaAtualizacao.parado,
    this.versao,
    this.verificadoEm,
    this.erro,
    this.progresso,
    this.mensagem,
  });

  final EtapaAtualizacao etapa;

  /// Última versão aprovada encontrada no GitHub.
  final VersaoPublicada? versao;
  final DateTime? verificadoEm;
  final String? erro;

  /// 0 a 1 durante o download.
  final double? progresso;

  /// O que está sendo feito agora (ex.: "Baixando o app do celular…").
  final String? mensagem;

  bool get ocupado => etapa != EtapaAtualizacao.parado;

  /// Há versão nova para este computador?
  bool get temNova => versao?.maisNovaQue(versaoSistema) ?? false;

  EstadoAtualizacaoPc copiar({
    EtapaAtualizacao? etapa,
    VersaoPublicada? versao,
    DateTime? verificadoEm,
    String? erro,
    double? progresso,
    String? mensagem,
  }) => EstadoAtualizacaoPc(
    etapa: etapa ?? this.etapa,
    versao: versao ?? this.versao,
    verificadoEm: verificadoEm ?? this.verificadoEm,
    erro: erro,
    progresso: progresso,
    mensagem: mensagem,
  );
}

/// Verifica, baixa e instala as atualizações do programa do PC. Também
/// deixa guardado no PC o app do técnico, que os celulares baixam pelo
/// Wi-Fi do escritório.
class AtualizacaoPc extends Notifier<EstadoAtualizacaoPc> {
  @override
  EstadoAtualizacaoPc build() => const EstadoAtualizacaoPc();

  ServicoAtualizacao get _servico => ref.read(servicoAtualizacaoProvider);

  /// Verificação silenciosa ao abrir o programa (só se já houver chave).
  Future<void> verificarAoAbrir() async {
    final token = await ref.read(bancoProvider).tokenAtualizacao();
    if (token == null) return;
    await verificar(silencioso: true);
  }

  /// Consulta o GitHub. Se houver app do técnico novo, já baixa para o PC.
  Future<void> verificar({bool silencioso = false}) async {
    if (state.ocupado) return;
    state = state.copiar(
      etapa: EtapaAtualizacao.verificando,
      mensagem: 'Procurando atualização…',
    );
    try {
      final token = await ref.read(bancoProvider).tokenAtualizacao();
      final versao = await _servico.ultimaVersao(token: token);
      state = EstadoAtualizacaoPc(
        etapa: EtapaAtualizacao.parado,
        versao: versao,
        verificadoEm: DateTime.now(),
      );
      if (versao?.appAndroid case final apk?) {
        if (!await _servico.jaBaixado(apk)) {
          state = state.copiar(
            etapa: EtapaAtualizacao.baixando,
            progresso: 0,
            mensagem: 'Baixando o app do técnico para os celulares…',
          );
          await _servico.baixar(
            apk,
            token: token,
            progresso: (r, t) => state = state.copiar(
              etapa: EtapaAtualizacao.baixando,
              progresso: t == 0 ? null : r / t,
              mensagem: 'Baixando o app do técnico para os celulares…',
            ),
          );
          ref.invalidate(apkNoPcProvider);
        }
      }
      state = state.copiar(etapa: EtapaAtualizacao.parado);
    } on FalhaAtualizacao catch (e) {
      state = EstadoAtualizacaoPc(
        versao: state.versao,
        verificadoEm: state.verificadoEm,
        erro: silencioso ? null : e.mensagem,
      );
    } on Object catch (e) {
      state = EstadoAtualizacaoPc(
        versao: state.versao,
        verificadoEm: state.verificadoEm,
        erro: silencioso ? null : 'Falha ao verificar a atualização: $e',
      );
    }
  }

  /// Faz um backup, baixa o instalador e o abre. O instalador fecha o
  /// programa, instala por cima (os dados ficam) e abre de novo.
  Future<void> baixarEInstalar(String usuarioId) async {
    final versao = state.versao;
    final instalador = versao?.instaladorWindows;
    if (state.ocupado || versao == null || instalador == null) return;
    try {
      state = state.copiar(
        etapa: EtapaAtualizacao.baixando,
        mensagem: 'Fazendo um backup de segurança…',
      );
      await ref.read(servicoBackupProvider).fazerBackup(executorId: usuarioId);

      final token = await ref.read(bancoProvider).tokenAtualizacao();
      final caminho = await _servico.baixar(
        instalador,
        token: token,
        progresso: (r, t) => state = state.copiar(
          etapa: EtapaAtualizacao.baixando,
          progresso: t == 0 ? null : r / t,
          mensagem: 'Baixando a versão ${versao.versao}…',
        ),
      );
      await _servico.limparAntigos([
        caminho,
        if (versao.appAndroid case final apk?) _servico.caminhoLocal(apk),
      ]);
      state = state.copiar(
        etapa: EtapaAtualizacao.instalando,
        mensagem:
            'Abrindo o instalador. Se o Windows perguntar, clique em "Sim". '
            'O programa vai fechar e abrir sozinho na versão nova.',
      );
      await abrirInstaladorWindows(caminho);
    } on FalhaAtualizacao catch (e) {
      state = state.copiar(etapa: EtapaAtualizacao.parado, erro: e.mensagem);
    } on ErroRegra catch (e) {
      state = state.copiar(etapa: EtapaAtualizacao.parado, erro: e.mensagem);
    } on Object catch (e) {
      state = state.copiar(
        etapa: EtapaAtualizacao.parado,
        erro: 'Não foi possível instalar a atualização: $e',
      );
    }
  }

  /// Volta ao estado parado (ex.: o usuário recusou o aviso do Windows).
  void cancelarInstalacao() {
    if (state.etapa == EtapaAtualizacao.instalando) {
      state = state.copiar(etapa: EtapaAtualizacao.parado);
    }
  }
}

final atualizacaoPcProvider =
    NotifierProvider<AtualizacaoPc, EstadoAtualizacaoPc>(AtualizacaoPc.new);

/// App do técnico que o PC tem guardado para os celulares.
final apkNoPcProvider = FutureProvider<ApkNoPc?>(
  (ref) => ref.watch(pacotesAtualizacaoProvider).apkMaisRecente(),
);

/// Abre o instalador pelo Windows (que pede a confirmação de
/// administrador). Modo silencioso: só a barra de progresso aparece.
Future<void> abrirInstaladorWindows(String caminho) async {
  if (!Platform.isWindows) {
    throw const FalhaAtualizacao(
      'A instalação automática só funciona no Windows.',
    );
  }
  final arquivo = caminho.replaceAll("'", "''");
  final r = await Process.run('powershell.exe', [
    '-NoProfile',
    '-NonInteractive',
    '-WindowStyle',
    'Hidden',
    '-Command',
    "Start-Process -FilePath '$arquivo' "
        "-ArgumentList '/SILENT','/SUPPRESSMSGBOXES','/NORESTART'",
  ]);
  if (r.exitCode != 0) {
    throw const FalhaAtualizacao(
      'A instalação foi cancelada (o Windows pediu confirmação e ela não '
      'foi dada). Tente de novo e clique em "Sim".',
    );
  }
}

// ---------------------------------------------------------------------------
// No celular
// ---------------------------------------------------------------------------

/// Ponte com o Android para instalar o app baixado.
const canalAtualizacao = MethodChannel('br.com.aquaplin/atualizacao');

class EstadoAtualizacaoCelular {
  const EstadoAtualizacaoCelular({
    this.disponivel,
    this.baixando = false,
    this.progresso,
    this.erro,
    this.aviso,
  });

  /// Versão nova que o PC tem para este celular.
  final AtualizacaoNoPc? disponivel;
  final bool baixando;
  final double? progresso;
  final String? erro;
  final String? aviso;
}

class AtualizacaoCelular extends Notifier<EstadoAtualizacaoCelular> {
  @override
  EstadoAtualizacaoCelular build() => const EstadoAtualizacaoCelular();

  /// Pergunta ao PC se há versão nova (chamado depois de sincronizar).
  /// Falhas aqui não atrapalham a sincronização.
  Future<void> verificar() async {
    try {
      final a = await ref
          .read(clienteSincronizacaoProvider)
          .verificarAtualizacao();
      state = EstadoAtualizacaoCelular(
        disponivel: a != null && a.maisNovaQue(versaoSistema) ? a : null,
      );
    } on Object {
      // PC em versão antiga ou sem rede: tenta na próxima sincronização.
    }
  }

  /// Baixa do PC e abre a instalação do Android.
  Future<void> baixarEInstalar() async {
    final a = state.disponivel;
    if (a == null || state.baixando) return;
    state = EstadoAtualizacaoCelular(disponivel: a, baixando: true);
    try {
      final pasta = await canalAtualizacao.invokeMethod<String>('pasta');
      final caminho = await ref
          .read(clienteSincronizacaoProvider)
          .baixarAtualizacao(
            a,
            pasta!,
            progresso: (r, t) => state = EstadoAtualizacaoCelular(
              disponivel: a,
              baixando: true,
              progresso: t == 0 ? null : r / t,
            ),
          );
      final r = await canalAtualizacao.invokeMethod<String>('instalar', {
        'caminho': caminho,
      });
      state = EstadoAtualizacaoCelular(
        disponivel: a,
        aviso: r == 'permissao'
            ? 'Permita que o AquaPlin instale atualizações (ligue a opção '
                  'na tela que abriu), volte aqui e toque em "Atualizar app" '
                  'de novo.'
            : 'Toque em "Atualizar" na tela do Android. Seus dados '
                  'continuam no celular.',
      );
    } on FalhaSincronizacao catch (e) {
      state = EstadoAtualizacaoCelular(disponivel: a, erro: e.mensagem);
    } on PlatformException catch (e) {
      state = EstadoAtualizacaoCelular(
        disponivel: a,
        erro: 'O Android não abriu a instalação: ${e.message ?? e.code}',
      );
    } on Object catch (e) {
      state = EstadoAtualizacaoCelular(
        disponivel: a,
        erro: 'Não foi possível atualizar: $e',
      );
    }
  }
}

final atualizacaoCelularProvider =
    NotifierProvider<AtualizacaoCelular, EstadoAtualizacaoCelular>(
      AtualizacaoCelular.new,
    );
