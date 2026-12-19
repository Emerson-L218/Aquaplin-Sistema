/// Tabelas de serviços, manutenções e anexos (Entrega 8).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';
import 'tabelas_equipamentos.dart';
import 'tabelas_estoque.dart';
import 'tabelas_piscinas.dart';
import 'tabelas_produtos.dart';

/// Tipo de serviço (ex.: Limpeza, Tratamento químico). Os padrões têm ID
/// fixo; o usuário pode criar outros.
@DataClassName('TipoServicoRow')
class TiposServico extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 80)();

  /// Nome normalizado (sem acentos, minúsculas): evita duplicados.
  TextColumn get chave => text().unique()();
  BoolColumn get padrao => boolean().withDefault(const Constant(false))();

  /// Lista de tarefas do tipo (T2), uma por linha (ex.: Aspirar, Escovar).
  /// O técnico marca as feitas com um toque.
  TextColumn get tarefas => text().nullable()();
}

/// Serviço realizado (ou previsto) em um cliente. Base futura das Ordens de
/// Serviço e da Agenda.
@DataClassName('ServicoRow')
@TableIndex(name: 'idx_servicos_cliente', columns: {#clienteId})
@TableIndex(name: 'idx_servicos_data', columns: {#data})
class Servicos extends Table with ColunasPadrao {
  /// Número da Ordem de Serviço (OS 00125). Dado pelo PC; serviço feito no
  /// celular recebe o número ao sincronizar (F3).
  IntColumn get numeroOs => integer().nullable().unique()();
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get piscinaId => text().nullable().references(Piscinas, #id)();
  TextColumn get tipoId => text().references(TiposServico, #id)();

  /// `ROTINA` (serviço realizado regular) ou `EXTRA`.
  TextColumn get natureza => text()();
  DateTimeColumn get data => dateTime()();
  TextColumn get descricao => text().nullable()();
  TextColumn get tecnicoId => text().nullable()();

  /// `AGENDADO`, `EM_ANDAMENTO`, `CONCLUIDO` ou `CANCELADO`.
  TextColumn get situacao => text().withDefault(const Constant('CONCLUIDO'))();
  TextColumn get observacoes => text().nullable()();

  /// Agenda (F4): duração prevista da visita, em minutos.
  IntColumn get duracaoMin => integer().nullable()();

  /// Agenda (F4): chegada e saída do técnico (check-in e check-out).
  DateTimeColumn get checkinEm => dateTime().nullable()();
  DateTimeColumn get checkoutEm => dateTime().nullable()();

  /// Agenda (F4): visita de rotina gerada pelos dias de atendimento
  /// (`ROTINA:<cliente>:<aaaa-mm-dd>`). Única: gerar de novo não duplica.
  TextColumn get chaveAgenda => text().nullable().unique()();

  /// Tarefas marcadas como feitas (T2), uma por linha.
  TextColumn get tarefas => text().nullable()();
}

/// Aviso do técnico ao escritório: produto acabando na casa do cliente (T2).
@DataClassName('AvisoReposicaoRow')
@TableIndex(name: 'idx_avisos_reposicao_cliente', columns: {#clienteId})
class AvisosReposicao extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();

  /// Saldo no celular quando o técnico avisou.
  RealColumn get saldo => real()();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get resolvidoEm => dateTime().nullable()();
  TextColumn get resolvidoPor => text().nullable()();
}

/// Equipamentos envolvidos em um serviço.
@DataClassName('ServicoEquipamentoRow')
@TableIndex(name: 'idx_servico_equipamentos', columns: {#servicoId})
class EquipamentosServico extends Table with ColunasPadrao {
  TextColumn get servicoId => text().references(Servicos, #id)();
  TextColumn get equipamentoId => text().references(Equipamentos, #id)();

  @override
  String get tableName => 'servico_equipamentos';
}

/// Materiais usados no serviço (peças, areia, conexões…): texto livre.
@DataClassName('ServicoMaterialRow')
@TableIndex(name: 'idx_servico_materiais', columns: {#servicoId})
class ServicoMateriais extends Table with ColunasPadrao {
  TextColumn get servicoId => text().references(Servicos, #id)();
  TextColumn get descricao => text()();
  TextColumn get quantidade => text().nullable()();
}

/// Produto aplicado no serviço. Gera uma saída no estoque do cliente (a
/// movimentação tem o mesmo ID da aplicação: nunca desconta duas vezes).
@DataClassName('AplicacaoProdutoRow')
@TableIndex(name: 'idx_aplicacoes_servico', columns: {#servicoId})
class AplicacoesProduto extends Table with ColunasPadrao {
  TextColumn get servicoId => text().references(Servicos, #id)();
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();
  RealColumn get quantidade => real()();
  DateTimeColumn get data => dateTime()();
  TextColumn get tecnicoId => text().nullable()();
  TextColumn get movimentacaoId =>
      text().references(MovimentacoesEstoque, #id)();
}

/// Manutenção de um equipamento. Continua ligada a ele mesmo depois de
/// retirado ou substituído.
@DataClassName('ManutencaoRow')
@TableIndex(name: 'idx_manutencoes_equipamento', columns: {#equipamentoId})
class Manutencoes extends Table with ColunasPadrao {
  TextColumn get equipamentoId => text().references(Equipamentos, #id)();
  TextColumn get servicoId => text().nullable().references(Servicos, #id)();
  DateTimeColumn get data => dateTime()();

  /// `MANUTENCAO`, `TROCA_PECA`, `REPARO` ou `SUBSTITUICAO`.
  TextColumn get tipo => text()();
  TextColumn get descricao => text()();
  TextColumn get observacoes => text().nullable()();
}

/// Foto ou documento. O arquivo fica na pasta de anexos, com o nome pelo
/// SHA-256 do conteúdo (o mesmo arquivo não é guardado duas vezes).
@DataClassName('AnexoRow')
@TableIndex(name: 'idx_anexos_cliente', columns: {#clienteId})
@TableIndex(name: 'idx_anexos_entidade', columns: {#entidade, #entidadeId})
class Anexos extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();

  /// `CLIENTE`, `PISCINA`, `EQUIPAMENTO`, `SERVICO` ou `MANUTENCAO`.
  TextColumn get entidade => text()();
  TextColumn get entidadeId => text()();

  /// `FOTO` ou `DOCUMENTO`.
  TextColumn get tipo => text()();
  TextColumn get nomeOriginal => text()();
  TextColumn get hash => text()();
  TextColumn get extensao => text()();
  IntColumn get tamanho => integer()();
  TextColumn get legenda => text().nullable()();
}
