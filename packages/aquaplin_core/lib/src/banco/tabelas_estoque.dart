/// Tabelas do estoque de produtos dos clientes (Entrega 7).
///
/// O estoque funciona por movimentações: o saldo nunca é gravado como um
/// número solto, ele é sempre calculado a partir das entradas (lotes) e das
/// saídas (alocadas aos lotes pelo método FIFO).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';
import 'tabelas_produtos.dart';

/// Produto que faz parte do estoque de um cliente, com observações e
/// estoque mínimo (indicador de reposição).
@DataClassName('ItemEstoqueRow')
@TableIndex(
  name: 'idx_itens_estoque_cliente_produto',
  columns: {#clienteId, #produtoId},
  unique: true,
)
class ItensEstoque extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();
  RealColumn get estoqueMinimo => real().nullable()();
  TextColumn get observacoes => text().nullable()();
}

/// Compra de produtos para um cliente (cabeçalho).
@DataClassName('CompraRow')
@TableIndex(name: 'idx_compras_cliente', columns: {#clienteId})
class Compras extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  DateTimeColumn get data => dateTime()();
  TextColumn get fornecedor => text().nullable()();
  RealColumn get valorTotal => real().nullable()();
  TextColumn get observacoes => text().nullable()();

  /// Despesa do Financeiro desta compra, quando a AquaPlin pagou
  /// (vinculada depois, na Entrega F6). Sem chave estrangeira para não
  /// ligar o estoque ao Financeiro.
  TextColumn get lancamentoId => text().nullable()();

  /// Quem pagou a compra, quando já informado na tela "Compras dos
  /// clientes": `AQUAPLIN` (vira despesa) ou `CLIENTE` (não é despesa).
  TextColumn get pagoPor => text().nullable()();
}

/// Item de uma compra. Cada item gera um lote de estoque.
@DataClassName('CompraItemRow')
@TableIndex(name: 'idx_compra_itens_compra', columns: {#compraId})
class CompraItens extends Table with ColunasPadrao {
  TextColumn get compraId => text().references(Compras, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();
  RealColumn get quantidade => real()();

  /// Unidade no momento da compra (cópia, para o histórico).
  TextColumn get unidade => text()();
  RealColumn get valorUnitario => real().nullable()();
  DateTimeColumn get validade => dateTime().nullable()();

  /// Saldo do produto antes e depois desta compra (no momento do registro).
  RealColumn get saldoAnterior => real()();
  RealColumn get saldoApos => real()();
}

/// Lote (entrada) de um produto no estoque de um cliente. A quantidade
/// inicial nunca muda; o que resta é calculado pelas alocações.
@DataClassName('LoteEstoqueRow')
@TableIndex(
  name: 'idx_lotes_cliente_produto',
  columns: {#clienteId, #produtoId},
)
class LotesEstoque extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();

  /// `ESTOQUE_INICIAL`, `COMPRA`, `REPOSICAO` ou `AJUSTE`.
  TextColumn get origem => text()();
  TextColumn get compraItemId =>
      text().nullable().references(CompraItens, #id)();

  /// Movimentação de entrada que criou o lote.
  TextColumn get movimentacaoId => text()();
  RealColumn get quantidadeInicial => real()();
  DateTimeColumn get dataEntrada => dateTime()();
  DateTimeColumn get validade => dateTime().nullable()();
}

/// Movimentação de estoque. Somente inclusão: nunca é editada nem apagada.
/// Uma correção é feita por estorno (a original fica marcada como
/// `ESTORNADA`) e um novo lançamento.
@DataClassName('MovimentacaoEstoqueRow')
@TableIndex(
  name: 'idx_movimentacoes_cliente_produto',
  columns: {#clienteId, #produtoId},
)
class MovimentacoesEstoque extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();

  /// `ENTRADA` ou `SAIDA`.
  TextColumn get tipo => text()();

  /// `ESTOQUE_INICIAL`, `COMPRA`, `REPOSICAO`, `AJUSTE_POSITIVO`,
  /// `APLICACAO`, `PERDA`, `VENCIDO` ou `AJUSTE_NEGATIVO`.
  TextColumn get motivo => text()();
  RealColumn get quantidade => real()();
  DateTimeColumn get data => dateTime()();

  /// De onde veio (ex.: `COMPRA` + id da compra, `SERVICO` + id).
  TextColumn get origemTipo => text().nullable()();
  TextColumn get origemId => text().nullable()();
  TextColumn get usuarioId => text().nullable()();

  /// `CONFIRMADA` ou `ESTORNADA`.
  TextColumn get situacao => text().withDefault(const Constant('CONFIRMADA'))();

  /// Movimentação que esta corrige (lançamento novo após um estorno).
  TextColumn get corrigeId => text().nullable()();
  TextColumn get motivoEstorno => text().nullable()();
  TextColumn get observacoes => text().nullable()();
}

/// Quanto de cada lote uma saída consumiu (alocação FIFO).
@DataClassName('MovimentacaoLoteRow')
@TableIndex(name: 'idx_movimentacao_lotes_lote', columns: {#loteId})
@TableIndex(name: 'idx_movimentacao_lotes_mov', columns: {#movimentacaoId})
class MovimentacaoLotes extends Table with ColunasPadrao {
  TextColumn get movimentacaoId =>
      text().references(MovimentacoesEstoque, #id)();
  TextColumn get loteId => text().references(LotesEstoque, #id)();
  RealColumn get quantidade => real()();
}

/// Saída maior que o saldo disponível: a saída fica registrada inteira e a
/// diferença aguarda decisão do administrador (o saldo não fica negativo).
@DataClassName('PendenciaEstoqueRow')
@TableIndex(name: 'idx_pendencias_cliente', columns: {#clienteId})
class PendenciasEstoque extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();
  TextColumn get movimentacaoId =>
      text().references(MovimentacoesEstoque, #id)();
  RealColumn get quantidadeExcedente => real()();

  /// `ABERTA` ou `RESOLVIDA`.
  TextColumn get situacao => text().withDefault(const Constant('ABERTA'))();

  /// `ENTRADA_NAO_LANCADA`, `QUANTIDADE_CORRIGIDA` ou `ACEITA`.
  TextColumn get resolucao => text().nullable()();
  TextColumn get observacaoResolucao => text().nullable()();
  TextColumn get resolvidaPor => text().nullable()();
  DateTimeColumn get resolvidaEm => dateTime().nullable()();
}
