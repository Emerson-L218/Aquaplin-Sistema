import 'dart:async';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'atualizacao.dart';
import 'banco_local.dart';
import 'servicos.dart';

// ---------------------------------------------------------------------------
// No PC: servidor que recebe os celulares (Entrega 10)
// ---------------------------------------------------------------------------

final sincronizacaoCentralProvider = Provider<SincronizacaoCentral>(
  (ref) => SincronizacaoCentral(
    ref.watch(bancoProvider),
    pastaAnexos: ref.watch(pastaAnexosProvider),
    pacotes: ref.watch(pacotesAtualizacaoProvider),
  ),
);

/// Porta do servidor (os testes usam 0 = qualquer porta livre).
final portaSyncProvider = Provider<int>((ref) => portaSincronizacao);

class EstadoServidorSync {
  const EstadoServidorSync({
    this.ligado = false,
    this.porta = portaSincronizacao,
    this.enderecos = const [],
    this.erro,
  });

  final bool ligado;
  final int porta;
  final List<String> enderecos;
  final String? erro;
}

/// Liga e desliga o servidor de sincronização do PC.
class ServidorSync extends Notifier<EstadoServidorSync> {
  ServidorSincronizacao? _servidor;
  StreamSubscription<void>? _aviso;

  @override
  EstadoServidorSync build() {
    ref.onDispose(() {
      _aviso?.cancel();
      _servidor?.parar();
    });
    return const EstadoServidorSync();
  }

  Future<void> ligar() async {
    if (_servidor != null) return;
    try {
      final central = ref.read(sincronizacaoCentralProvider);
      _aviso = central.alteracoes.listen(
        (_) => ref.read(versaoSyncPcProvider.notifier).alterou(),
      );
      _servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: ref.read(portaSyncProvider),
      );
      state = EstadoServidorSync(
        ligado: true,
        porta: _servidor!.porta,
        enderecos: await enderecosLocais(),
      );
    } on Object catch (e) {
      state = EstadoServidorSync(
        erro:
            'Não foi possível ligar a sincronização na porta '
            '$portaSincronizacao: $e',
      );
    }
  }

  Future<void> atualizarEnderecos() async {
    if (!state.ligado) return;
    state = EstadoServidorSync(
      ligado: true,
      porta: state.porta,
      enderecos: await enderecosLocais(),
    );
  }
}

final servidorSyncProvider = NotifierProvider<ServidorSync, EstadoServidorSync>(
  ServidorSync.new,
);

// ---------------------------------------------------------------------------
// No celular: fila de envio e sincronização com o PC
// ---------------------------------------------------------------------------

/// Verdadeiro no aplicativo do técnico (celular).
final modoCelularProvider = Provider<bool>((ref) => false);

final clienteSincronizacaoProvider = Provider<ClienteSincronizacao>(
  (ref) => ClienteSincronizacao(
    ref.watch(bancoProvider),
    pastaAnexos: ref.watch(pastaAnexosProvider),
  ),
);

/// Muda a cada sincronização ou registro no celular (recarrega telas).
class VersaoCelular extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoCelularProvider = NotifierProvider<VersaoCelular, int>(
  VersaoCelular.new,
);

final estadoCelularProvider = FutureProvider<EstadoSincronizacao>((ref) {
  ref.watch(versaoCelularProvider);
  return ref.watch(clienteSincronizacaoProvider).estado();
});

/// Serviços do celular: gravam no banco local e põem na fila de envio.
List<Override> overridesCelular() => [
  modoCelularProvider.overrideWithValue(true),
  servicoAtendimentosProvider.overrideWith(
    (ref) => ServicoAtendimentosComFila(
      ref.watch(bancoProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  servicoEstoqueProvider.overrideWith(
    (ref) => ServicoEstoqueComFila(
      ref.watch(bancoProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  servicoAnexosProvider.overrideWith(
    (ref) => ServicoAnexosComFila(
      ref.watch(bancoProvider),
      pasta: ref.watch(pastaAnexosProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  servicoFinanceiroProvider.overrideWith(
    (ref) => ServicoFinanceiro(
      ref.watch(bancoProvider),
      pastaAnexos: ref.watch(pastaAnexosProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
      numerar: false,
    ),
  ),
  servicoAvisosReposicaoProvider.overrideWith(
    (ref) => ServicoAvisosReposicaoComFila(
      ref.watch(bancoProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  servicoAguaProvider.overrideWith(
    (ref) => ServicoAguaComFila(
      ref.watch(bancoProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  servicoAgendaProvider.overrideWith(
    (ref) => ServicoAgendaComFila(
      ref.watch(bancoProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    ),
  ),
  registrarDespesaTecnicoProvider.overrideWith((ref) {
    final fila = DespesasTecnicoComFila(
      ref.watch(bancoProvider),
      pastaAnexos: ref.watch(pastaAnexosProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    );
    return fila.registrar;
  }),
  corrigirDespesaTecnicoProvider.overrideWith((ref) {
    final fila = DespesasTecnicoComFila(
      ref.watch(bancoProvider),
      pastaAnexos: ref.watch(pastaAnexosProvider),
      dispositivoId: ref.watch(dispositivoIdProvider),
    );
    return fila.corrigir;
  }),
];

/// Resumo para a janela do PC: celulares conectados e última sincronização.
class ResumoSyncPc {
  const ResumoSyncPc(this.conectados, this.ultima);
  final int conectados;
  final DateTime? ultima;
}

/// Muda quando um celular conecta, sincroniza ou é desconectado.
class VersaoSyncPc extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoSyncPcProvider = NotifierProvider<VersaoSyncPc, int>(
  VersaoSyncPc.new,
);

final resumoSyncPcProvider = FutureProvider<ResumoSyncPc>((ref) async {
  ref.watch(versaoSyncPcProvider);
  final db = ref.watch(bancoProvider);
  final ds =
      await (db.select(db.dispositivos)..where(
            (d) =>
                d.tipo.equals('TECNICO') &
                d.chave.isNotNull() &
                d.revogadoEm.isNull(),
          ))
          .get();
  DateTime? ultima;
  for (final d in ds) {
    final u = d.ultimaSincronizacao;
    if (u != null && (ultima == null || u.isAfter(ultima))) ultima = u;
  }
  return ResumoSyncPc(ds.length, ultima);
});
