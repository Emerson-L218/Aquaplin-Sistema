import '../clientes/validacoes.dart';

/// Tipos de serviço que vêm com o sistema (documento, item 10.1).
const tiposServicoPadrao = [
  'Limpeza',
  'Tratamento químico',
  'Troca de areia do filtro',
  'Manutenção do motor',
  'Troca de bomba',
  'Instalação de equipamento',
  'Manutenção hidráulica',
  'Manutenção elétrica',
  'Limpeza da casa de máquinas',
];

/// Tarefas padrão de alguns tipos (o usuário pode mudar).
const tarefasPadrao = {
  'Limpeza': [
    'Aspirar o fundo',
    'Escovar paredes e bordas',
    'Peneirar a superfície',
    'Limpar o cesto do skimmer',
    'Limpar o pré-filtro da bomba',
    'Retrolavar o filtro',
    'Medir a água',
  ],
};

/// Nome normalizado do tipo (evita "Limpeza" e "limpeza" duplicados).
String chaveTipoServico(String nome) =>
    normalizarTexto(nome).replaceAll(RegExp(r'\s+'), ' ').trim();

/// Natureza do serviço: realizado na rotina ou extra.
enum NaturezaServico {
  rotina('ROTINA', 'Serviço realizado'),
  extra('EXTRA', 'Serviço extra');

  const NaturezaServico(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static NaturezaServico doCodigo(String c) =>
      values.firstWhere((n) => n.codigo == c);
}

enum SituacaoServico {
  agendado('AGENDADO', 'Agendado'),
  emAndamento('EM_ANDAMENTO', 'Em andamento'),
  concluido('CONCLUIDO', 'Concluído'),
  cancelado('CANCELADO', 'Cancelado');

  const SituacaoServico(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static SituacaoServico doCodigo(String c) =>
      values.firstWhere((n) => n.codigo == c);
}

enum TipoManutencao {
  manutencao('MANUTENCAO', 'Manutenção'),
  trocaPeca('TROCA_PECA', 'Troca de peça'),
  reparo('REPARO', 'Reparo'),
  substituicao('SUBSTITUICAO', 'Substituição');

  const TipoManutencao(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoManutencao doCodigo(String c) =>
      values.firstWhere((n) => n.codigo == c);
}
