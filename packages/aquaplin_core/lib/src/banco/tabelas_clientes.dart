/// Tabelas do cadastro de clientes (Entrega 3).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';

/// Cliente da AquaPlin. Nunca é apagado: arquivar marca `arquivado_em`;
/// a exclusão (só para cadastro feito por engano) marca `excluido_em`.
@DataClassName('ClienteRow')
@TableIndex(name: 'idx_clientes_busca', columns: {#indiceBusca})
class Clientes extends Table with ColunasPadrao {
  /// Código legível e sequencial (exibido como CLI-000123). Gerado no PC.
  IntColumn get codigo => integer().unique()();

  /// Nome completo ou razão social.
  TextColumn get nome => text().withLength(min: 1, max: 160)();

  /// CPF ou CNPJ só com dígitos. Único quando informado.
  TextColumn get documento => text().nullable().unique()();

  /// `FIXO`, `TEMPORARIO` ou `AVULSO`.
  TextColumn get tipo => text()();

  TextColumn get telefone1 => text().nullable()();
  TextColumn get telefone2 => text().nullable()();
  TextColumn get whatsapp => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get observacoes => text().nullable()();

  /// Dias da semana em que o cliente é atendido, separados por vírgula
  /// (ex.: `SEG,QUI`). Nulo quando não informado.
  TextColumn get diasAtendimento => text().nullable()();

  /// Frequência da visita (F4): `SEMANAL` (nulo), `QUINZENAL` ou `MENSAL`.
  TextColumn get frequenciaVisita => text().nullable()();

  /// Data de uma visita (a próxima ou a última) que marca a semana certa
  /// das visitas quinzenais e mensais.
  DateTimeColumn get referenciaVisita => dateTime().nullable()();

  /// Frequência da visita nos meses do inverno: `SEMANAL`, `QUINZENAL` ou
  /// `MENSAL`. Nulo = a mesma do resto do ano.
  TextColumn get frequenciaInverno => text().nullable()();

  /// Dia do mês de vencimento da mensalidade (1 a 31; nulo = dia 10).
  IntColumn get diaVencimento => integer().nullable()();

  /// Motivo informado ao arquivar.
  TextColumn get motivoArquivamento => text().nullable()();

  /// Texto normalizado (sem acentos, minúsculo, dígitos dos documentos e
  /// telefones) usado na pesquisa rápida.
  TextColumn get indiceBusca => text()();
}

/// Endereços do cliente. O principal é o da ficha; outros (ex.: casa de
/// praia) poderão ser ligados às piscinas.
@DataClassName('EnderecoRow')
@TableIndex(name: 'idx_enderecos_cliente', columns: {#clienteId})
class Enderecos extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get cep => text().nullable()();
  TextColumn get logradouro => text().nullable()();
  TextColumn get numero => text().nullable()();
  TextColumn get complemento => text().nullable()();
  TextColumn get bairro => text().nullable()();
  TextColumn get cidade => text().nullable()();
  TextColumn get uf => text().nullable()();
  TextColumn get referencia => text().nullable()();
  BoolColumn get principal => boolean().withDefault(const Constant(true))();
}

/// Temporada de verão (ex.: 2026/2027, de 01/11/2026 a 30/04/2027).
@DataClassName('TemporadaRow')
class Temporadas extends Table with ColunasPadrao {
  TextColumn get nome => text().unique()();
  DateTimeColumn get inicio => dateTime()();
  DateTimeColumn get fim => dateTime()();
}

/// Participação de um cliente temporário em cada temporada. Reativar na
/// temporada seguinte cria uma nova linha para o mesmo cliente e código.
@DataClassName('ClienteTemporadaRow')
@TableIndex(
  name: 'idx_cliente_temporada',
  columns: {#clienteId, #temporadaId},
  unique: true,
)
class ClienteTemporadas extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get temporadaId => text().references(Temporadas, #id)();
  DateTimeColumn get ativadoEm => dateTime()();
  DateTimeColumn get encerradoEm => dateTime().nullable()();
  TextColumn get encerradoPor => text().nullable()();
}

/// Histórico de mensalidades do cliente. Cada reajuste é uma nova linha;
/// a mensalidade atual é a de `vigente_desde` mais recente até hoje.
/// Só administrador e gestor veem: esta tabela não vai para o celular.
@DataClassName('MensalidadeRow')
@TableIndex(name: 'idx_mensalidades_cliente', columns: {#clienteId})
class Mensalidades extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();

  /// Valor mensal em reais.
  RealColumn get valor => real()();

  /// Data a partir da qual o valor vale.
  DateTimeColumn get vigenteDesde => dateTime()();

  /// Motivo do reajuste (opcional).
  TextColumn get motivo => text().nullable()();

  /// Valor só dos meses do inverno (mensalidade de inverno). Valor 0 numa
  /// linha de inverno = a partir dali o inverno volta ao valor normal.
  BoolColumn get inverno => boolean().withDefault(const Constant(false))();
}
