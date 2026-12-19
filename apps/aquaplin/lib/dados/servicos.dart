import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'banco_local.dart';
import 'sincronizacao.dart' show versaoSyncPcProvider;

/// Pasta dos backups locais (definida em `main`).
final pastaBackupsProvider = Provider<String>((ref) => '');

/// Identificador desta instalação, usado como ID do dispositivo.
final dispositivoIdProvider = Provider<String?>((ref) => null);

/// Hasher de senhas. Os testes substituem por parâmetros leves.
final hasherProvider = Provider<HasherSenha>((ref) => HasherSenha());

final servicoAutenticacaoProvider = Provider<ServicoAutenticacao>(
  (ref) => ServicoAutenticacao(
    ref.watch(bancoProvider),
    hasher: ref.watch(hasherProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

final servicoUsuariosProvider = Provider<ServicoUsuarios>(
  (ref) => ServicoUsuarios(
    ref.watch(bancoProvider),
    hasher: ref.watch(hasherProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

final servicoBackupProvider = Provider<ServicoBackup>(
  (ref) => ServicoBackup(
    ref.watch(bancoProvider),
    pastaBackups: ref.watch(pastaBackupsProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Banco sem nenhum usuário: o programa pede a criação do administrador.
final precisaConfiguracaoInicialProvider = FutureProvider<bool>(
  (ref) => ref.watch(servicoAutenticacaoProvider).precisaConfiguracaoInicial(),
);

/// Usuário conectado (ou `null` na tela de login).
class SessaoAtual extends Notifier<SessaoAtiva?> {
  @override
  SessaoAtiva? build() => null;

  ServicoAutenticacao get _auth => ref.read(servicoAutenticacaoProvider);

  Future<void> entrar(String login, String senha) async {
    state = await _auth.entrar(login, senha);
  }

  /// Recarrega a sessão (ex.: depois de trocar a senha ou mudar permissões).
  Future<void> recarregar() async {
    final s = state;
    if (s == null) return;
    state = await _auth.sessaoValida(s.sessaoId);
  }

  Future<void> sair() async {
    final s = state;
    if (s != null) await _auth.encerrar(s.sessaoId);
    state = null;
  }
}

final sessaoProvider = NotifierProvider<SessaoAtual, SessaoAtiva?>(
  SessaoAtual.new,
);

/// Aviso a mostrar nas notificações (ex.: falha no backup automático).
final avisosIniciaisProvider = Provider<List<String>>((ref) => const []);

class AvisosSistema extends Notifier<List<String>> {
  @override
  List<String> build() => ref.read(avisosIniciaisProvider);

  void adicionar(String aviso) => state = [...state, aviso];
  void limpar() => state = const [];
}

final avisosProvider = NotifierProvider<AvisosSistema, List<String>>(
  AvisosSistema.new,
);

// ---------------------------------------------------------------------------
// Clientes (Entrega 3)
// ---------------------------------------------------------------------------

final servicoClientesProvider = Provider<ServicoClientes>(
  (ref) => ServicoClientes(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Consulta de CEP (ViaCEP). Os testes substituem por uma resposta fixa.
final servicoCepProvider = Provider<ServicoCep>((ref) => ServicoCep());
final servicoCnpjProvider = Provider<ServicoCnpj>((ref) => ServicoCnpj());

/// Muda a cada gravação de cliente, para recarregar listas e indicadores.
class VersaoClientes extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoClientesProvider = NotifierProvider<VersaoClientes, int>(
  VersaoClientes.new,
);

/// Indicadores de clientes (nulo sem sessão ou sem permissão de consulta).
final contagemClientesProvider = FutureProvider<ContagemClientes?>((ref) {
  ref.watch(versaoClientesProvider);
  final sessao = ref.watch(sessaoProvider);
  if (sessao == null || !sessao.pode(P.clientesVer)) return null;
  return ref.watch(servicoClientesProvider).contagem(sessao.usuarioId);
});

// ---------------------------------------------------------------------------
// Piscinas (Entrega 4)
// ---------------------------------------------------------------------------

final servicoPiscinasProvider = Provider<ServicoPiscinas>(
  (ref) => ServicoPiscinas(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

// ---------------------------------------------------------------------------
// Equipamentos (Entrega 5)
// ---------------------------------------------------------------------------

final servicoEquipamentosProvider = Provider<ServicoEquipamentos>(
  (ref) => ServicoEquipamentos(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

// ---------------------------------------------------------------------------
// Produtos (Entrega 6)
// ---------------------------------------------------------------------------

final servicoProdutosProvider = Provider<ServicoProdutos>(
  (ref) => ServicoProdutos(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Muda a cada importação ou alteração de produto, para recarregar listas.
class VersaoProdutos extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoProdutosProvider = NotifierProvider<VersaoProdutos, int>(
  VersaoProdutos.new,
);

// ---------------------------------------------------------------------------
// Estoque (Entrega 7)
// ---------------------------------------------------------------------------

final servicoEstoqueProvider = Provider<ServicoEstoque>(
  (ref) => ServicoEstoque(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Muda a cada lançamento de estoque (recarrega listas e avisos).
class VersaoEstoque extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoEstoqueProvider = NotifierProvider<VersaoEstoque, int>(
  VersaoEstoque.new,
);

/// Pendências de estoque abertas (saídas maiores que o saldo).
final pendenciasEstoqueAbertasProvider = FutureProvider<int>((ref) {
  ref.watch(versaoEstoqueProvider);
  final sessao = ref.watch(sessaoProvider);
  if (sessao == null) return 0;
  return ref
      .watch(servicoEstoqueProvider)
      .contarPendenciasAbertas(sessao.usuarioId);
});

// ---------------------------------------------------------------------------
// Serviços, manutenções e anexos (Entrega 8)
// ---------------------------------------------------------------------------

/// Avisos de produto acabando na casa do cliente (T2).
final servicoAvisosReposicaoProvider = Provider<ServicoAvisosReposicao>(
  (ref) => ServicoAvisosReposicao(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Avisos de reposição em aberto (sino do PC).
final avisosReposicaoAbertosProvider =
    FutureProvider<List<AvisoReposicaoDetalhe>>((ref) {
      ref.watch(versaoEstoqueProvider);
      // Chegam com a sincronização do celular.
      ref.watch(versaoSyncPcProvider);
      final sessao = ref.watch(sessaoProvider);
      if (sessao == null || !sessao.pode(P.estoqueComprar)) {
        return const <AvisoReposicaoDetalhe>[];
      }
      return ref
          .watch(servicoAvisosReposicaoProvider)
          .abertos(sessao.usuarioId);
    });

/// Parâmetros da água (T1).
final servicoAguaProvider = Provider<ServicoAgua>(
  (ref) => ServicoAgua(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Muda quando uma medição da água é gravada ou excluída.
class VersaoAgua extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoAguaProvider = NotifierProvider<VersaoAgua, int>(VersaoAgua.new);

/// Faixas ideais atuais dos parâmetros da água.
final faixasAguaProvider = FutureProvider<Map<ParametroAgua, FaixaAgua>>((ref) {
  ref.watch(versaoAguaProvider);
  return ref.watch(servicoAguaProvider).faixas();
});

final servicoAtendimentosProvider = Provider<ServicoAtendimentos>(
  (ref) => ServicoAtendimentos(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Pasta onde ficam as fotos e documentos (definida em `main`).
final pastaAnexosProvider = Provider<String>((ref) => '');

final servicoAnexosProvider = Provider<ServicoAnexos>(
  (ref) => ServicoAnexos(
    ref.watch(bancoProvider),
    pasta: ref.watch(pastaAnexosProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

final servicoRelatoriosProvider = Provider<ServicoRelatorios>(
  (ref) => ServicoRelatorios(ref.watch(bancoProvider)),
);

// ---------------------------------------------------------------------------
// Financeiro (Entrega F1)
// ---------------------------------------------------------------------------

final servicoFinanceiroProvider = Provider<ServicoFinanceiro>(
  (ref) => ServicoFinanceiro(
    ref.watch(bancoProvider),
    pastaAnexos: ref.watch(pastaAnexosProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Composições de preço (planilha CPU dentro do Orçamento).
final servicoPrecosProvider = Provider<ServicoPrecos>(
  (ref) => ServicoPrecos(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

final servicoOrcamentosProvider = Provider<ServicoOrcamentos>(
  (ref) => ServicoOrcamentos(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

final servicoFornecedoresProvider = Provider<ServicoFornecedores>(
  (ref) => ServicoFornecedores(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Muda a cada gravação no Financeiro (recarrega listas e painel).
class VersaoFinanceiro extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoFinanceiroProvider = NotifierProvider<VersaoFinanceiro, int>(
  VersaoFinanceiro.new,
);

// ---------------------------------------------------------------------------
// Despesas do técnico (Entrega F3)
// ---------------------------------------------------------------------------

/// Registra uma despesa do próprio técnico. No celular grava no aparelho e
/// põe na fila de envio ao PC (ver `overridesCelular`).
final registrarDespesaTecnicoProvider =
    Provider<Future<String> Function(String executorId, DadosDespesaTecnico d)>(
      (ref) =>
          (executorId, d) => ref
              .read(servicoFinanceiroProvider)
              .registrarDespesaTecnico(executorId, d),
    );

/// Corrige uma despesa do técnico que aguarda aprovação (no celular, vai
/// para a fila de envio ao PC).
final corrigirDespesaTecnicoProvider =
    Provider<
      Future<void> Function(String executorId, String id, DadosDespesaTecnico d)
    >(
      (ref) =>
          (executorId, id, d) => ref
              .read(servicoFinanceiroProvider)
              .corrigirDespesaTecnico(executorId, id, d),
    );

// ---------------------------------------------------------------------------
// Agenda (Entrega F4)
// ---------------------------------------------------------------------------

final servicoAgendaProvider = Provider<ServicoAgenda>(
  (ref) => ServicoAgenda(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Muda a cada alteração na agenda (recarrega as telas).
class VersaoAgenda extends Notifier<int> {
  @override
  int build() => 0;

  void alterou() => state++;
}

final versaoAgendaProvider = NotifierProvider<VersaoAgenda, int>(
  VersaoAgenda.new,
);
