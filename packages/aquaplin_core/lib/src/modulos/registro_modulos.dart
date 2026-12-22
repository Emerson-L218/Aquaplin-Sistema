/// Registro de módulos do AquaPlin Sistemas.
///
/// Cada módulo se descreve aqui (código, nome, grupo de menu, permissão de
/// acesso e situação). A central monta o menu a partir deste registro, então
/// um módulo novo entra no sistema acrescentando um descritor — os módulos
/// existentes não são alterados.
library;

import 'package:meta/meta.dart';

import '../seguranca/permissoes.dart';

/// Situação de um módulo dentro do plano de entregas.
enum SituacaoModulo {
  /// Funcionalidade implementada e testada; aparece no menu.
  disponivel,

  /// Faz parte da 1ª etapa, mas ainda não foi entregue; aparece no menu
  /// desabilitado, indicando a entrega prevista.
  emDesenvolvimento,

  /// Módulo de etapas futuras. Não aparece no menu (sem telas fictícias),
  /// mas já está registrado para que dados e permissões sejam planejados.
  futuro,
}

/// Item de menu oferecido por um módulo.
@immutable
class ItemMenu {
  const ItemMenu({
    required this.codigo,
    required this.rotulo,
    required this.permissao,
    required this.situacao,
    this.entregaPrevista,
  });

  final String codigo;
  final String rotulo;

  /// Permissão exigida para abrir o item (verificada também no núcleo).
  final String permissao;

  final SituacaoModulo situacao;

  /// Número da entrega do plano em que o item fica disponível.
  final int? entregaPrevista;
}

/// Descritor de um módulo.
@immutable
class DescritorModulo {
  const DescritorModulo({
    required this.codigo,
    required this.nome,
    required this.situacao,
    this.itens = const [],
    this.etapa = 1,
  });

  final String codigo;
  final String nome;
  final SituacaoModulo situacao;
  final List<ItemMenu> itens;

  /// Etapa do projeto em que o módulo é desenvolvido.
  final int etapa;

  bool get visivelNoMenu => situacao != SituacaoModulo.futuro;
}

/// Módulos conhecidos pelo sistema, na ordem do menu principal.
const List<DescritorModulo> modulosRegistrados = [
  DescritorModulo(
    codigo: 'cadastro',
    nome: 'Cadastro',
    situacao: SituacaoModulo.emDesenvolvimento,
    itens: [
      ItemMenu(
        codigo: 'cadastro.clientes',
        rotulo: 'Clientes',
        permissao: P.clientesVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'cadastro.historico',
        rotulo: 'Histórico',
        permissao: P.historicoVer,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  DescritorModulo(
    codigo: 'agenda',
    nome: 'Agenda',
    situacao: SituacaoModulo.disponivel,
    etapa: 2,
    itens: [
      ItemMenu(
        codigo: 'agenda.calendario',
        rotulo: 'Agenda de serviços',
        permissao: P.clientesVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'agenda.orcamentos',
        rotulo: 'Orçamentos',
        permissao: P.orcamentos,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  DescritorModulo(
    codigo: 'produtos',
    nome: 'Produtos',
    situacao: SituacaoModulo.disponivel,
    itens: [
      ItemMenu(
        codigo: 'produtos.base',
        rotulo: 'Base oficial de produtos',
        permissao: P.produtosVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'produtos.importar',
        rotulo: 'Importar planilha',
        permissao: P.produtosImportar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'produtos.pendencias',
        rotulo: 'Pendências de estoque',
        permissao: P.estoqueAjustar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'produtos.empresa',
        rotulo: 'Estoque da AquaPlin e compras',
        permissao: P.estoqueEmpresa,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  DescritorModulo(
    codigo: 'financeiro',
    nome: 'Financeiro',
    situacao: SituacaoModulo.disponivel,
    etapa: 2,
    itens: [
      ItemMenu(
        codigo: 'financeiro.painel',
        rotulo: 'Painel financeiro',
        permissao: P.financeiroVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.lancamentos',
        rotulo: 'Lançamentos (contas a pagar e receber)',
        permissao: P.financeiroVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.cartoes',
        rotulo: 'Cartões de crédito e faturas',
        permissao: P.financeiroVer,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.mensalidades',
        rotulo: 'Faturas de clientes',
        permissao: P.mensalidadesGerenciar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.conciliacao',
        rotulo: 'Conciliação de faturas',
        permissao: P.financeiroConciliar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.extratos',
        rotulo: 'Extratos e conciliação',
        permissao: P.financeiroConciliar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.fornecedores',
        rotulo: 'Fornecedores',
        permissao: P.fornecedoresEditar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'financeiro.cadastros',
        rotulo: 'Contas, categorias e formas de pagamento',
        permissao: P.financeiroVer,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  DescritorModulo(
    codigo: 'relatorios',
    nome: 'Relatórios',
    situacao: SituacaoModulo.disponivel,
    itens: [
      ItemMenu(
        codigo: 'relatorios.consumo',
        rotulo: 'Consumo de produtos',
        permissao: P.relatoriosConsumo,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'relatorios.financeiro',
        rotulo: 'Financeiro (entradas, saídas, OS e caixa)',
        permissao: P.financeiroVer,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  DescritorModulo(
    codigo: 'configuracoes',
    nome: 'Configurações',
    situacao: SituacaoModulo.disponivel,
    itens: [
      ItemMenu(
        codigo: 'config.usuarios',
        rotulo: 'Usuários e permissões',
        permissao: P.usuariosGerenciar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'config.backup',
        rotulo: 'Backup e restauração',
        permissao: P.backupExecutar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'config.sincronizacao',
        rotulo: 'Dispositivos e sincronização',
        permissao: P.dispositivosGerenciar,
        situacao: SituacaoModulo.disponivel,
      ),
      ItemMenu(
        codigo: 'config.atualizacao',
        rotulo: 'Atualização do sistema',
        permissao: P.configuracoesGerais,
        situacao: SituacaoModulo.disponivel,
      ),
    ],
  ),
  // Módulos de etapas futuras: registrados, mas fora do menu.
  DescritorModulo(
    codigo: 'ordens_servico',
    nome: 'Ordens de Serviço',
    situacao: SituacaoModulo.futuro,
    etapa: 2,
  ),
  DescritorModulo(
    codigo: 'orcamentos',
    nome: 'Orçamentos',
    situacao: SituacaoModulo.futuro,
    etapa: 2,
  ),
  DescritorModulo(
    codigo: 'equipe',
    nome: 'Equipe',
    situacao: SituacaoModulo.futuro,
    etapa: 2,
  ),
];

/// Módulos que aparecem no menu principal.
List<DescritorModulo> get modulosDoMenu =>
    modulosRegistrados.where((m) => m.visivelNoMenu).toList();
