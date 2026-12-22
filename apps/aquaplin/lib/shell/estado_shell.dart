import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Páginas da área de trabalho conhecidas nesta entrega.
abstract final class Paginas {
  static const inicio = 'inicio';
  static const sobre = 'ajuda.sobre';
  static const ajudaApp = 'ajuda.app';
  static const clientes = 'cadastro.clientes';
  static const historico = 'cadastro.historico';
  static const usuarios = 'config.usuarios';
  static const backup = 'config.backup';
  static const sincronizacao = 'config.sincronizacao';
  static const atualizacao = 'config.atualizacao';
  static const produtos = 'produtos.base';
  static const importarProdutos = 'produtos.importar';
  static const pendenciasEstoque = 'produtos.pendencias';
  static const estoqueEmpresa = 'produtos.empresa';
  static const relatoriosConsumo = 'relatorios.consumo';
  static const relatoriosFinanceiro = 'relatorios.financeiro';
  static const financeiroPainel = 'financeiro.painel';
  static const financeiroLancamentos = 'financeiro.lancamentos';
  static const financeiroMensalidades = 'financeiro.mensalidades';
  static const financeiroCartoes = 'financeiro.cartoes';
  static const financeiroExtratos = 'financeiro.extratos';
  static const financeiroConciliacao = 'financeiro.conciliacao';
  static const fornecedores = 'financeiro.fornecedores';
  static const financeiroCadastros = 'financeiro.cadastros';
  static const agenda = 'agenda.calendario';
  static const orcamentos = 'agenda.orcamentos';
}

/// Página aberta na área central de trabalho.
class PaginaAtiva extends Notifier<String> {
  @override
  String build() => Paginas.inicio;

  /// Abre uma página. Abrir Clientes pelo menu mostra a lista.
  void abrir(String codigo) {
    ref.read(clienteAbertoProvider.notifier).fechar();
    state = codigo;
  }

  /// Abre a ficha de um cliente (ou um cadastro novo, com [novoCliente]).
  void abrirCliente(String id) {
    // Pelo menu Histórico, a ficha abre direto nas abas de histórico.
    if (state != Paginas.historico) state = Paginas.clientes;
    ref.read(clienteAbertoProvider.notifier).abrir(id);
  }
}

final paginaAtivaProvider = NotifierProvider<PaginaAtiva, String>(
  PaginaAtiva.new,
);

/// Valor de [clienteAbertoProvider] para um cadastro novo.
const novoCliente = 'novo';

/// Ficha de cliente aberta (`null` mostra a lista de clientes).
class ClienteAberto extends Notifier<String?> {
  @override
  String? build() => null;

  void abrir(String id) => state = id;
  void fechar() => state = null;
}

final clienteAbertoProvider = NotifierProvider<ClienteAberto, String?>(
  ClienteAberto.new,
);

/// Filtro da lista de clientes (a pesquisa da barra lateral também o usa).
class FiltroListaClientes extends Notifier<FiltroClientes> {
  @override
  FiltroClientes build() => const FiltroClientes();

  void definir(FiltroClientes filtro) => state = filtro;
}

final filtroClientesProvider =
    NotifierProvider<FiltroListaClientes, FiltroClientes>(
      FiltroListaClientes.new,
    );

/// Tela de onde a ajuda (F1) foi aberta, para o botão Voltar.
typedef TelaAnterior = ({String pagina, String? cliente});

/// Assunto aberto na ajuda do App Sistema e a tela de onde ela foi aberta.
class EstadoAjuda extends Notifier<({String topico, TelaAnterior? anterior})> {
  @override
  ({String topico, TelaAnterior? anterior}) build() =>
      (topico: 'comecar', anterior: null);

  void escolher(String topico) =>
      state = (topico: topico, anterior: state.anterior);

  void abrirDe(String topico, TelaAnterior? anterior) =>
      state = (topico: topico, anterior: anterior);
}

final estadoAjudaProvider =
    NotifierProvider<EstadoAjuda, ({String topico, TelaAnterior? anterior})>(
      EstadoAjuda.new,
    );
