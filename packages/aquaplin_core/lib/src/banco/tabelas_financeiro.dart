/// Tabelas do Financeiro (etapa Financeiro, Entrega F1).
///
/// Regras:
/// - valores em **centavos** (número inteiro), para nunca haver erro de
///   arredondamento;
/// - todo lançamento tem uma ou mais parcelas; pagamentos e recebimentos
///   ficam em `baixas` (aceita pagamento parcial);
/// - nada é apagado: cancelamento e estorno são marcados, com quem, quando
///   e por quê;
/// - estas tabelas não vão para o celular do técnico.
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';
import 'tabelas_servicos.dart';

/// Caixa (dinheiro), conta bancária ou carteira digital.
@DataClassName('ContaFinanceiraRow')
class ContasFinanceiras extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 80)();

  /// `CAIXA`, `BANCO` ou `CARTEIRA`.
  TextColumn get tipo => text()();
  TextColumn get banco => text().nullable()();
  TextColumn get agencia => text().nullable()();
  TextColumn get numero => text().nullable()();

  /// Saldo na data [saldoInicialEm] (centavos), informado pelo administrador.
  IntColumn get saldoInicial => integer().withDefault(const Constant(0))();
  DateTimeColumn get saldoInicialEm => dateTime().nullable()();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();
}

/// Categoria ou subcategoria (com [paiId]) de receita ou despesa.
@DataClassName('CategoriaFinanceiraRow')
class CategoriasFinanceiras extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 80)();

  /// `RECEITA` ou `DESPESA`.
  TextColumn get tipo => text()();

  /// Categoria-mãe (nulo = categoria principal).
  TextColumn get paiId =>
      text().nullable().references(CategoriasFinanceiras, #id)();

  /// Classificação sugerida ao escolher a categoria (despesas):
  /// `DIRETO`, `INDIRETO` ou `INVESTIMENTO`.
  TextColumn get classificacaoPadrao => text().nullable()();
  BoolColumn get padrao => boolean().withDefault(const Constant(false))();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();
}

/// Forma de pagamento ou recebimento.
@DataClassName('FormaPagamentoRow')
class FormasPagamento extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 60)();

  /// `DINHEIRO`, `PIX`, `DEBITO`, `CREDITO`, `BOLETO`, `TRANSFERENCIA` ou
  /// `OUTRO`.
  TextColumn get tipo => text()();
  BoolColumn get padrao => boolean().withDefault(const Constant(false))();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();
}

/// Fornecedor (loja, distribuidora, prestador de serviço…).
@DataClassName('FornecedorRow')
@TableIndex(name: 'idx_fornecedores_busca', columns: {#indiceBusca})
class Fornecedores extends Table with ColunasPadrao {
  /// Código legível (FOR-000001). Gerado no PC.
  IntColumn get codigo => integer().unique()();
  TextColumn get nome => text().withLength(min: 1, max: 160)();

  /// CPF ou CNPJ só com dígitos. Único quando informado.
  TextColumn get documento => text().nullable().unique()();
  TextColumn get telefone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get contato => text().nullable()();
  TextColumn get observacoes => text().nullable()();
  TextColumn get indiceBusca => text()();
}

/// Receita ou despesa. É a peça central do Financeiro: guarda a origem,
/// a classificação e as ligações (cliente, fornecedor, OS).
@DataClassName('LancamentoRow')
@TableIndex(name: 'idx_lancamentos_cliente', columns: {#clienteId})
@TableIndex(name: 'idx_lancamentos_fornecedor', columns: {#fornecedorId})
@TableIndex(name: 'idx_lancamentos_competencia', columns: {#competencia})
class Lancamentos extends Table with ColunasPadrao {
  /// Número legível (LAN-000001). Gerado no PC.
  IntColumn get numero => integer().nullable().unique()();

  /// `RECEITA` ou `DESPESA`.
  TextColumn get tipo => text()();
  TextColumn get descricao => text().withLength(min: 1, max: 200)();
  TextColumn get categoriaId => text().references(CategoriasFinanceiras, #id)();
  TextColumn get subcategoriaId =>
      text().nullable().references(CategoriasFinanceiras, #id)();

  /// Despesas: `DIRETO`, `INDIRETO` ou `INVESTIMENTO` (obrigatório).
  TextColumn get classificacao => text().nullable()();

  /// `MANUAL`, `TECNICO`, `OS`, `COMPRA`, `FORNECEDOR`, `MENSALIDADE`,
  /// `ORCAMENTO`, `EXTRATO` ou `OUTROS`.
  TextColumn get origem => text()();

  /// Registro que originou o lançamento (ex.: a mensalidade do cliente).
  TextColumn get origemId => text().nullable()();

  /// Chave que impede gerar duas vezes o mesmo lançamento automático
  /// (ex.: `MENSALIDADE/<cliente>/2026-12`).
  TextColumn get chaveOrigem => text().nullable().unique()();

  /// Quem realizou o gasto ou é responsável pela receita.
  TextColumn get responsavelId => text().nullable().references(Usuarios, #id)();

  /// Data da compra, da emissão ou do fato.
  DateTimeColumn get dataOperacao => dateTime()();

  /// Mês de competência do lançamento (dia 1). Cada parcela tem o seu.
  DateTimeColumn get competencia => dateTime()();

  /// Valor total em centavos (soma das parcelas).
  IntColumn get valorTotal => integer()();
  TextColumn get formaPagamentoId =>
      text().nullable().references(FormasPagamento, #id)();
  TextColumn get contaId =>
      text().nullable().references(ContasFinanceiras, #id)();
  TextColumn get clienteId => text().nullable().references(Clientes, #id)();
  TextColumn get fornecedorId =>
      text().nullable().references(Fornecedores, #id)();

  /// Ordem de Serviço relacionada (serviço do cliente).
  TextColumn get servicoId => text().nullable().references(Servicos, #id)();
  TextColumn get finalidade => text().nullable()();
  TextColumn get observacoes => text().nullable()();

  /// Grupo de lançamentos recorrentes (ex.: aluguel de 12 meses).
  TextColumn get recorrenciaId => text().nullable()();

  /// `APROVADO`, `AGUARDANDO` (despesa do técnico) ou `RECUSADO`.
  TextColumn get aprovacao => text().withDefault(const Constant('APROVADO'))();
  TextColumn get aprovadoPor => text().nullable()();
  DateTimeColumn get aprovadoEm => dateTime().nullable()();

  /// Cancelamento (o lançamento continua guardado, fora dos totais).
  DateTimeColumn get canceladoEm => dateTime().nullable()();
  TextColumn get canceladoPor => text().nullable()();
  TextColumn get motivoCancelamento => text().nullable()();
}

/// Parcela de um lançamento (à vista = 1 parcela).
@DataClassName('ParcelaRow')
@TableIndex(name: 'idx_parcelas_lancamento', columns: {#lancamentoId})
@TableIndex(name: 'idx_parcelas_vencimento', columns: {#vencimento})
class LancamentoParcelas extends Table with ColunasPadrao {
  TextColumn get lancamentoId => text().references(Lancamentos, #id)();
  IntColumn get numero => integer()();
  IntColumn get totalParcelas => integer()();

  /// Valor da parcela em centavos.
  IntColumn get valor => integer()();

  /// Mês de competência da parcela (dia 1).
  DateTimeColumn get competencia => dateTime()();
  DateTimeColumn get vencimento => dateTime()();

  /// Soma das baixas válidas (centavos), atualizada a cada baixa/estorno.
  IntColumn get valorPago => integer().withDefault(const Constant(0))();

  /// `PENDENTE`, `PARCIAL` ou `PAGO` (recebido, nas receitas).
  TextColumn get situacao => text().withDefault(const Constant('PENDENTE'))();

  /// Data do último pagamento/recebimento (quando quitada).
  DateTimeColumn get quitadaEm => dateTime().nullable()();
}

/// Pagamento ou recebimento (total ou parcial) de uma parcela.
@DataClassName('BaixaRow')
@TableIndex(name: 'idx_baixas_parcela', columns: {#parcelaId})
class Baixas extends Table with ColunasPadrao {
  TextColumn get parcelaId => text().references(LancamentoParcelas, #id)();
  DateTimeColumn get data => dateTime()();
  IntColumn get valor => integer()();
  TextColumn get contaId =>
      text().nullable().references(ContasFinanceiras, #id)();
  TextColumn get formaPagamentoId =>
      text().nullable().references(FormasPagamento, #id)();
  TextColumn get observacoes => text().nullable()();

  /// Estorno (a baixa continua guardada, mas deixa de valer).
  DateTimeColumn get estornadaEm => dateTime().nullable()();
  TextColumn get estornadaPor => text().nullable()();
  TextColumn get motivoEstorno => text().nullable()();
}

/// Comprovante (nota fiscal, cupom, recibo, comprovante PIX…) de um
/// lançamento. O arquivo fica na pasta de anexos, pelo SHA-256.
@DataClassName('ComprovanteRow')
@TableIndex(name: 'idx_comprovantes_lancamento', columns: {#lancamentoId})
class ComprovantesFinanceiros extends Table with ColunasPadrao {
  TextColumn get lancamentoId => text().references(Lancamentos, #id)();

  /// `NOTA_FISCAL`, `CUPOM`, `PIX`, `CARTAO`, `RECIBO` ou `OUTRO`.
  TextColumn get tipo => text()();
  TextColumn get nomeOriginal => text()();
  TextColumn get hash => text()();
  TextColumn get extensao => text()();
  IntColumn get tamanho => integer()();
  TextColumn get legenda => text().nullable()();
}
