/// Catálogo de permissões do AquaPlin Sistemas.
///
/// Cada permissão tem um código estável (gravado no banco) e pertence a um
/// módulo. Novos módulos acrescentam seus próprios códigos sem alterar os
/// existentes.
library;

import 'package:meta/meta.dart';

/// Perfis iniciais de acesso.
enum Perfil {
  administrador('ADMINISTRADOR', 'Administrador'),
  gestor('GESTOR', 'Gestor'),
  tecnico('TECNICO', 'Técnico');

  const Perfil(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static Perfil porCodigo(String codigo) => values.firstWhere(
    (p) => p.codigo == codigo,
    orElse: () => throw ArgumentError('Perfil desconhecido: $codigo'),
  );
}

/// Descrição de uma permissão do catálogo.
@immutable
class DefinicaoPermissao {
  const DefinicaoPermissao({
    required this.codigo,
    required this.modulo,
    required this.descricao,
    required this.perfisPadrao,
    this.restrita = false,
  });

  /// Código estável, ex.: `relatorios.consumo.ver`.
  final String codigo;

  /// Código do módulo dono da permissão.
  final String modulo;

  final String descricao;

  /// Perfis que recebem a permissão por padrão.
  final Set<Perfil> perfisPadrao;

  /// Dados restritos nunca são enviados ao celular do técnico, mesmo que a
  /// permissão seja concedida individualmente.
  final bool restrita;
}

/// Códigos de permissão usados pelo código. Use sempre estas constantes.
abstract final class P {
  // Cadastro
  static const clientesVer = 'cadastro.clientes.ver';
  static const clientesEditar = 'cadastro.clientes.editar';
  static const mensalidadesGerenciar = 'cadastro.mensalidades.gerenciar';
  static const clientesArquivar = 'cadastro.clientes.arquivar';
  static const clientesExcluir = 'cadastro.clientes.excluir';
  static const historicoVer = 'cadastro.historico.ver';
  static const piscinasEditar = 'cadastro.piscinas.editar';
  static const equipamentosEditar = 'cadastro.equipamentos.editar';
  static const servicosRegistrar = 'cadastro.servicos.registrar';

  // Agenda (F4)
  static const agendaGerenciar = 'agenda.gerenciar';

  // Produtos e estoque
  static const produtosVer = 'produtos.ver';
  static const produtosImportar = 'produtos.importar';
  static const produtosCadastrar = 'produtos.cadastrar';
  static const estoqueVer = 'estoque.ver';
  static const estoqueComprar = 'estoque.compras.registrar';
  static const estoqueAplicar = 'estoque.aplicacoes.registrar';
  static const estoqueAjustar = 'estoque.ajustes.autorizar';
  static const estoqueValores = 'estoque.valores.ver';

  // Financeiro
  static const financeiroVer = 'financeiro.ver';
  static const financeiroLancar = 'financeiro.lancamentos.registrar';
  static const financeiroAprovar = 'financeiro.lancamentos.aprovar';
  static const financeiroContas = 'financeiro.contas.gerenciar';
  static const financeiroCategorias = 'financeiro.categorias.gerenciar';
  static const financeiroConciliar = 'financeiro.extratos.conciliar';
  static const estoqueEmpresa = 'estoque.empresa.gerenciar';
  static const orcamentos = 'orcamentos.gerenciar';
  static const fornecedoresEditar = 'fornecedores.editar';
  static const despesasProprias = 'financeiro.despesas.proprias';

  // Relatórios
  static const relatoriosConsumo = 'relatorios.consumo.ver';

  // Configurações e administração
  static const usuariosGerenciar = 'config.usuarios.gerenciar';
  static const permissoesGerenciar = 'config.permissoes.gerenciar';
  static const configuracoesGerais = 'config.gerais.editar';
  static const backupExecutar = 'config.backup.executar';
  static const backupRestaurar = 'config.backup.restaurar';
  static const dispositivosGerenciar = 'config.dispositivos.gerenciar';
  static const auditoriaVer = 'config.auditoria.ver';
}

const _adm = {Perfil.administrador};
const _admGes = {Perfil.administrador, Perfil.gestor};
const _todos = {Perfil.administrador, Perfil.gestor, Perfil.tecnico};

/// Catálogo completo de permissões da 1ª etapa.
const List<DefinicaoPermissao> catalogoPermissoes = [
  DefinicaoPermissao(
    codigo: P.clientesVer,
    modulo: 'cadastro',
    descricao: 'Consultar clientes',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.clientesEditar,
    modulo: 'cadastro',
    descricao: 'Cadastrar e alterar clientes',
    perfisPadrao: _admGes,
  ),
  DefinicaoPermissao(
    codigo: P.mensalidadesGerenciar,
    modulo: 'cadastro',
    descricao: 'Ver e reajustar mensalidades dos clientes',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.clientesArquivar,
    modulo: 'cadastro',
    descricao: 'Arquivar e reativar clientes',
    perfisPadrao: _admGes,
  ),
  DefinicaoPermissao(
    codigo: P.clientesExcluir,
    modulo: 'cadastro',
    descricao: 'Excluir clientes sem histórico',
    perfisPadrao: _adm,
  ),
  DefinicaoPermissao(
    codigo: P.historicoVer,
    modulo: 'cadastro',
    descricao: 'Consultar o histórico dos clientes',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.piscinasEditar,
    modulo: 'cadastro',
    descricao: 'Cadastrar e alterar piscinas',
    perfisPadrao: _admGes,
  ),
  DefinicaoPermissao(
    codigo: P.equipamentosEditar,
    modulo: 'cadastro',
    descricao: 'Cadastrar e alterar equipamentos',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.servicosRegistrar,
    modulo: 'cadastro',
    descricao: 'Registrar serviços e manutenções',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.produtosVer,
    modulo: 'produtos',
    descricao: 'Consultar a base oficial de produtos',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.produtosImportar,
    modulo: 'produtos',
    descricao: 'Importar e atualizar a base oficial de produtos',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.produtosCadastrar,
    modulo: 'produtos',
    descricao: 'Cadastrar novos produtos (procedimento autorizado)',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueVer,
    modulo: 'estoque',
    descricao: 'Consultar o estoque dos clientes',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueComprar,
    modulo: 'estoque',
    descricao: 'Registrar compras de produtos',
    perfisPadrao: _admGes,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueAplicar,
    modulo: 'estoque',
    descricao: 'Registrar aplicações de produtos',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueAjustar,
    modulo: 'estoque',
    descricao: 'Autorizar ajustes e pendências de estoque',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueValores,
    modulo: 'estoque',
    descricao: 'Ver valores de compras',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.relatoriosConsumo,
    modulo: 'relatorios',
    descricao: 'Relatórios, comparativos e detalhes de consumo',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.usuariosGerenciar,
    modulo: 'configuracoes',
    descricao: 'Cadastrar e gerenciar usuários',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.permissoesGerenciar,
    modulo: 'configuracoes',
    descricao: 'Gerenciar permissões',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.configuracoesGerais,
    modulo: 'configuracoes',
    descricao: 'Alterar configurações gerais',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.backupExecutar,
    modulo: 'configuracoes',
    descricao: 'Executar backup',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.backupRestaurar,
    modulo: 'configuracoes',
    descricao: 'Restaurar backup',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.dispositivosGerenciar,
    modulo: 'configuracoes',
    descricao: 'Parear e revogar dispositivos de sincronização',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.auditoriaVer,
    modulo: 'configuracoes',
    descricao: 'Consultar registros de auditoria',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroVer,
    modulo: 'financeiro',
    descricao:
        'Ver o Financeiro (painel, lançamentos e contas a pagar e receber)',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroLancar,
    modulo: 'financeiro',
    descricao: 'Lançar receitas e despesas, pagamentos e recebimentos',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroAprovar,
    modulo: 'financeiro',
    descricao:
        'Aprovar despesas, cancelar lançamentos e reclassificar lançamentos',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroContas,
    modulo: 'financeiro',
    descricao: 'Cadastrar contas bancárias, caixa e formas de pagamento',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroCategorias,
    modulo: 'financeiro',
    descricao: 'Cadastrar categorias e subcategorias financeiras',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.financeiroConciliar,
    modulo: 'financeiro',
    descricao: 'Importar extratos bancários e conciliar com os lançamentos',
    perfisPadrao: _adm,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.estoqueEmpresa,
    modulo: 'produtos',
    descricao:
        'Estoque da empresa: compras de fornecedor, transferências para '
        'clientes e aplicações em OS',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.orcamentos,
    modulo: 'orcamentos',
    descricao:
        'Fazer, enviar, aprovar e recusar orçamentos (aprovado vira OS e '
        'receita prevista)',
    perfisPadrao: _admGes,
    restrita: true,
  ),
  DefinicaoPermissao(
    codigo: P.agendaGerenciar,
    modulo: 'agenda',
    descricao: 'Agendar, reagendar e cancelar visitas e gerar a agenda do mês',
    perfisPadrao: _admGes,
  ),
  DefinicaoPermissao(
    codigo: P.despesasProprias,
    modulo: 'financeiro',
    descricao:
        'Registrar as próprias despesas (ex.: no celular), que aguardam a '
        'aprovação do administrador',
    perfisPadrao: _todos,
  ),
  DefinicaoPermissao(
    codigo: P.fornecedoresEditar,
    modulo: 'fornecedores',
    descricao: 'Cadastrar e alterar fornecedores',
    perfisPadrao: _admGes,
  ),
];

/// Erro lançado pelo núcleo quando o usuário não tem a permissão exigida.
class AcessoNegado implements Exception {
  AcessoNegado(this.codigoPermissao);

  final String codigoPermissao;

  @override
  String toString() =>
      'Acesso negado: permissão "$codigoPermissao" não concedida.';
}
