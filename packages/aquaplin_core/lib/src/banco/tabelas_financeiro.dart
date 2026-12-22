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
import 'tabelas_produtos.dart';
import 'tabelas_piscinas.dart';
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

  /// Compra no cartão de crédito (F2): as parcelas vão para as faturas.
  TextColumn get cartaoId =>
      text().nullable().references(CartoesCredito, #id)();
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
@TableIndex(name: 'idx_parcelas_fatura', columns: {#faturaId})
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

  /// Fatura do cartão em que a parcela cai (compras no cartão, F2).
  TextColumn get faturaId => text().nullable().references(FaturasCartao, #id)();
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

  /// Pagamento de fatura que gerou esta baixa (F2). A fatura paga só
  /// liquida as parcelas: não é uma despesa nova.
  TextColumn get pagamentoFaturaId =>
      text().nullable().references(PagamentosFatura, #id)();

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

/// Cartão de crédito da empresa (F2). Só os 4 últimos dígitos, nunca o
/// número completo.
@DataClassName('CartaoCreditoRow')
class CartoesCredito extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 80)();

  /// Banco ou instituição que emite o cartão.
  TextColumn get instituicao => text().nullable()();
  TextColumn get finalDigitos => text().nullable()();

  /// Limite em centavos (opcional).
  IntColumn get limite => integer().nullable()();

  /// Dia em que a fatura fecha (compras desse dia em diante vão para a
  /// fatura seguinte) e dia em que vence.
  IntColumn get diaFechamento => integer()();
  IntColumn get diaVencimento => integer()();

  /// Conta de onde sai o pagamento da fatura.
  TextColumn get contaPagamentoId =>
      text().nullable().references(ContasFinanceiras, #id)();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
}

/// Fatura mensal de um cartão. Criada quando a primeira parcela cai nela.
@DataClassName('FaturaCartaoRow')
@TableIndex(name: 'idx_faturas_cartao', columns: {#cartaoId})
class FaturasCartao extends Table with ColunasPadrao {
  TextColumn get cartaoId => text().references(CartoesCredito, #id)();

  /// Mês da fatura (dia 1 do mês do vencimento).
  DateTimeColumn get referencia => dateTime()();
  DateTimeColumn get fechamento => dateTime()();
  DateTimeColumn get vencimento => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {cartaoId, referencia},
  ];
}

/// Pagamento (total ou parcial) de uma fatura: sai da conta e liquida as
/// parcelas da fatura, sem criar despesa nova.
@DataClassName('PagamentoFaturaRow')
@TableIndex(name: 'idx_pagamentos_fatura', columns: {#faturaId})
class PagamentosFatura extends Table with ColunasPadrao {
  TextColumn get faturaId => text().references(FaturasCartao, #id)();
  DateTimeColumn get data => dateTime()();
  IntColumn get valor => integer()();
  TextColumn get contaId =>
      text().nullable().references(ContasFinanceiras, #id)();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get estornadoEm => dateTime().nullable()();
  TextColumn get estornadoPor => text().nullable()();
  TextColumn get motivoEstorno => text().nullable()();
}

/// Despesa (ou receita) dividida entre várias Ordens de Serviço (F3): a
/// parte de cada OS. A soma das partes é o valor total do lançamento.
@DataClassName('RateioOsRow')
@TableIndex(name: 'idx_rateios_lancamento', columns: {#lancamentoId})
@TableIndex(name: 'idx_rateios_servico', columns: {#servicoId})
class LancamentoRateios extends Table with ColunasPadrao {
  TextColumn get lancamentoId => text().references(Lancamentos, #id)();
  TextColumn get servicoId => text().references(Servicos, #id)();

  /// Parte desta OS (centavos).
  IntColumn get valor => integer()();
}

// ---------------------------------------------------------------------------
// Faturas de clientes (esquema 22)
// ---------------------------------------------------------------------------

/// Fatura de um cliente (mensal ou avulsa): quanto ele deve pagar. O rascunho não conta
/// em nenhum total; emitida, vira um lançamento a receber. O dinheiro
/// recebido fica em `baixas`, nunca aqui.
@DataClassName('FaturaRow')
@TableIndex(name: 'idx_faturas_competencia', columns: {#competencia})
@TableIndex(name: 'idx_faturas_cliente', columns: {#clienteId})
class Faturas extends Table with ColunasPadrao {
  /// Número legível (FAT-000001). Gerado no PC.
  IntColumn get numero => integer().nullable().unique()();

  /// Nulo só na avulsa para quem não está no cadastro: ver [pessoaNome].
  TextColumn get clienteId => text().nullable().references(Clientes, #id)();

  /// Pessoa sem cadastro: os dados ficam só na fatura.
  TextColumn get pessoaNome => text().nullable()();

  /// CPF ou CNPJ só com dígitos.
  TextColumn get pessoaDocumento => text().nullable()();
  TextColumn get pessoaWhatsapp => text().nullable()();

  /// Mês de referência (dia 1). Nunca muda com a data do pagamento.
  DateTimeColumn get competencia => dateTime()();

  /// `<cliente>/2026-12`: impede duas faturas mensais do mesmo cliente e
  /// mês. Nulo quando cancelada ou avulsa.
  TextColumn get chave => text().nullable().unique()();

  /// Serviços prestados.
  TextColumn get descricao => text()();

  /// Mensalidade no momento em que a fatura foi gerada (centavos).
  IntColumn get valorOriginal => integer()();

  /// Valor original mais os ajustes (centavos): o que o cliente paga.
  IntColumn get valorFinal => integer()();
  DateTimeColumn get vencimento => dateTime()();
  DateTimeColumn get emitidaEm => dateTime().nullable()();

  /// Gravadas: `RASCUNHO`, `EMITIDA` ou `CANCELADA`. Paga, parcialmente
  /// paga e vencida são calculadas pelos recebimentos e pela data.
  TextColumn get situacao => text()();

  /// Conta a receber criada na emissão.
  TextColumn get lancamentoId =>
      text().nullable().unique().references(Lancamentos, #id)();
  TextColumn get mensalidadeId =>
      text().nullable().references(Mensalidades, #id)();
  BoolColumn get inverno => boolean().withDefault(const Constant(false))();

  /// `MENSAL`, `AVULSA` ou `COBRANCA` (de uma conta a receber que já
  /// existia, como a de uma OS): ver `TipoFatura`.
  TextColumn get tipo => text().withDefault(const Constant('MENSAL'))();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get canceladaEm => dateTime().nullable()();
  TextColumn get motivoCancelamento => text().nullable()();
}

/// Ajuste pontual do valor da fatura (desconto, acréscimo...). Desfeito,
/// fica guardado com `excluido_em` e o motivo.
@DataClassName('FaturaAjusteRow')
@TableIndex(name: 'idx_fatura_ajustes_fatura', columns: {#faturaId})
class FaturaAjustes extends Table with ColunasPadrao {
  TextColumn get faturaId => text().references(Faturas, #id)();

  /// `DESCONTO`, `ACRESCIMO`, `ABATIMENTO`, `COMPLEMENTAR`, `CORRECAO`,
  /// `OUTRO_MENOS` ou `OUTRO_MAIS`.
  TextColumn get tipo => text()();

  /// Quanto o valor mudou (centavos; negativo diminui).
  IntColumn get valor => integer()();
  TextColumn get justificativa => text()();
  IntColumn get valorAnterior => integer()();
  IntColumn get valorNovo => integer()();
  TextColumn get motivoDesfazer => text().nullable()();
}

// ---------------------------------------------------------------------------
// Extratos e conciliação (Entrega F5)
// ---------------------------------------------------------------------------

/// Cada arquivo de extrato importado (OFX ou CSV). O resumo do arquivo
/// (hash) impede importar o mesmo arquivo duas vezes.
@DataClassName('ExtratoImportadoRow')
@TableIndex(name: 'idx_extratos_conta', columns: {#contaId})
class ExtratosImportados extends Table with ColunasPadrao {
  TextColumn get contaId => text().references(ContasFinanceiras, #id)();
  TextColumn get nomeArquivo => text()();

  /// `OFX` ou `CSV`.
  TextColumn get formato => text()();

  /// SHA-256 do arquivo.
  TextColumn get hashArquivo => text().unique()();
  DateTimeColumn get inicio => dateTime().nullable()();
  DateTimeColumn get fim => dateTime().nullable()();

  /// Saldo informado pelo banco no fim do arquivo (centavos), se houver.
  IntColumn get saldoFinal => integer().nullable()();
  DateTimeColumn get saldoFinalEm => dateTime().nullable()();
  IntColumn get quantidade => integer().withDefault(const Constant(0))();

  /// Linhas que já existiam (outro arquivo com o mesmo período).
  IntColumn get repetidas => integer().withDefault(const Constant(0))();
}

/// Cada movimentação do extrato bancário. Nunca é apagada.
@DataClassName('ExtratoTransacaoRow')
@TableIndex(
  name: 'idx_extrato_transacoes_conta_data',
  columns: {#contaId, #data},
)
@TableIndex(name: 'idx_extrato_transacoes_extrato', columns: {#extratoId})
class ExtratoTransacoes extends Table with ColunasPadrao {
  TextColumn get extratoId => text().references(ExtratosImportados, #id)();
  TextColumn get contaId => text().references(ContasFinanceiras, #id)();
  DateTimeColumn get data => dateTime()();
  TextColumn get descricao => text()();

  /// Identificação dada pelo banco (tipo da operação, documento, PIX...).
  TextColumn get identificacao => text().nullable()();

  /// `ENTRADA` ou `SAIDA`.
  TextColumn get tipo => text()();

  /// Valor sempre positivo (centavos).
  IntColumn get valor => integer()();

  /// Saldo após a movimentação, quando o banco informa (centavos).
  IntColumn get saldo => integer().nullable()();

  /// Chave única da movimentação na conta (código do banco ou, sem ele,
  /// data + valor + descrição + ordem). Impede duplicar ao reimportar.
  TextColumn get chave => text().unique()();

  /// `PENDENTE` (há sugestão), `NAO_IDENTIFICADA`, `CONCILIADA` ou
  /// `SEM_EFEITO` (ex.: transferência entre contas próprias).
  TextColumn get situacao => text()();
  TextColumn get observacoes => text().nullable()();

  /// Outra movimentação igual (mesmo dia e valor) que veio de outro
  /// arquivo: possível repetição, até o administrador decidir.
  TextColumn get duplicidadeDe => text().nullable()();
}

/// Ligação entre uma movimentação do extrato e o que ela paga ou recebe
/// no sistema. Desfazer guarda quem e por quê (nada é apagado).
@DataClassName('ConciliacaoRow')
@TableIndex(name: 'idx_conciliacoes_transacao', columns: {#transacaoId})
@TableIndex(name: 'idx_conciliacoes_baixa', columns: {#baixaId})
class Conciliacoes extends Table with ColunasPadrao {
  TextColumn get transacaoId => text().references(ExtratoTransacoes, #id)();
  TextColumn get baixaId => text().nullable().references(Baixas, #id)();
  TextColumn get pagamentoFaturaId =>
      text().nullable().references(PagamentosFatura, #id)();

  /// O recebimento (baixa) foi criado pela conciliação: desfazer também o
  /// estorna. Falso = já estava lançado e só foi ligado.
  BoolColumn get baixaCriada => boolean().withDefault(const Constant(false))();

  /// Diferença entre o extrato e o sistema (centavos; 0 = igual).
  IntColumn get diferenca => integer().withDefault(const Constant(0))();
  DateTimeColumn get desfeitaEm => dateTime().nullable()();
  TextColumn get desfeitaPor => text().nullable()();
  TextColumn get motivoDesfazer => text().nullable()();
}

/// Quem costuma pagar por um cliente (ex.: o PIX vem da esposa). Aprendido
/// quando o administrador confirma uma conciliação.
@DataClassName('PagadorConhecidoRow')
@TableIndex(name: 'idx_pagadores_chave', columns: {#chave})
class PagadoresConhecidos extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();

  /// CPF/CNPJ ou nome do pagador, como o extrato traz (sem acentos).
  TextColumn get chave => text()();
  TextColumn get transacaoId => text().references(ExtratoTransacoes, #id)();
}

/// Sobra de um pagamento maior que a fatura, guardada como crédito. O
/// dinheiro já entrou como receita; o crédito vira abatimento na próxima
/// fatura gerada.
@DataClassName('CreditoClienteRow')
@TableIndex(name: 'idx_creditos_cliente', columns: {#clienteId})
class CreditosClientes extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get transacaoId => text().references(ExtratoTransacoes, #id)();

  /// Receita da sobra.
  TextColumn get lancamentoId => text().references(Lancamentos, #id)();

  /// Centavos.
  IntColumn get valor => integer()();

  /// Abatimento em que foi usado (nulo = disponível).
  TextColumn get ajusteId => text().nullable().references(FaturaAjustes, #id)();
}

// ---------------------------------------------------------------------------
// Estoque da empresa e compras de fornecedor (Entrega F6)
// ---------------------------------------------------------------------------

/// Compra da AquaPlin num fornecedor (pode vir do XML da NF-e). Gera a
/// despesa no Financeiro e a entrada no estoque da empresa.
@DataClassName('CompraEmpresaRow')
@TableIndex(name: 'idx_compras_empresa_data', columns: {#data})
class ComprasEmpresa extends Table with ColunasPadrao {
  TextColumn get fornecedorId =>
      text().nullable().references(Fornecedores, #id)();
  DateTimeColumn get data => dateTime()();
  TextColumn get numeroNota => text().nullable()();

  /// Chave de 44 dígitos da NF-e: impede importar a mesma nota duas vezes.
  TextColumn get chaveNfe => text().nullable().unique()();

  /// Total da nota (centavos).
  IntColumn get valorTotal => integer()();
  TextColumn get lancamentoId =>
      text().nullable().references(Lancamentos, #id)();
  TextColumn get observacoes => text().nullable()();
}

/// Item da compra (na unidade do produto).
@DataClassName('CompraEmpresaItemRow')
@TableIndex(name: 'idx_compra_empresa_itens_compra', columns: {#compraId})
class CompraEmpresaItens extends Table with ColunasPadrao {
  TextColumn get compraId => text().references(ComprasEmpresa, #id)();
  TextColumn get produtoId => text().references(Produtos, #id)();
  RealColumn get quantidade => real()();

  /// Custo por unidade do produto (centavos).
  IntColumn get valorUnitario => integer()();
  DateTimeColumn get validade => dateTime().nullable()();

  /// Como estava escrito na nota (para conferência).
  TextColumn get descricaoNota => text().nullable()();
}

/// Movimentação do estoque da empresa (depósito da AquaPlin). O saldo é a
/// soma das movimentações; nada é apagado.
@DataClassName('MovimentacaoEmpresaRow')
@TableIndex(name: 'idx_mov_empresa_produto', columns: {#produtoId, #data})
class MovimentacoesEmpresa extends Table with ColunasPadrao {
  TextColumn get produtoId => text().references(Produtos, #id)();

  /// `COMPRA`, `TRANSFERENCIA_CLIENTE`, `APLICACAO_OS`, `AJUSTE_POSITIVO`,
  /// `AJUSTE_NEGATIVO` ou `PERDA`.
  TextColumn get motivo => text()();

  /// Positiva = entrada; negativa = saída (na unidade do produto).
  RealColumn get quantidade => real()();
  DateTimeColumn get data => dateTime()();

  /// Custo por unidade nesta movimentação (centavos): o da compra nas
  /// entradas, o custo médio nas saídas.
  IntColumn get custoUnitario => integer().nullable()();
  TextColumn get compraItemId =>
      text().nullable().references(CompraEmpresaItens, #id)();
  TextColumn get clienteId => text().nullable().references(Clientes, #id)();
  TextColumn get servicoId => text().nullable().references(Servicos, #id)();

  /// Entrada correspondente no estoque do cliente (transferência).
  TextColumn get movimentacaoClienteId => text().nullable()();
  TextColumn get observacoes => text().nullable()();
}

/// Orçamento para um cliente (Entrega F7). Aprovado, vira uma Ordem de
/// Serviço e a receita prevista; valores em centavos.
@DataClassName('OrcamentoRow')
@TableIndex(name: 'idx_orcamentos_cliente', columns: {#clienteId, #data})
class Orcamentos extends Table with ColunasPadrao {
  /// Número legível (ORC-00012). Dado pelo PC.
  IntColumn get numero => integer().nullable().unique()();
  TextColumn get clienteId => text().references(Clientes, #id)();

  /// Piscina do serviço (sai em "Local do serviço" no PDF).
  TextColumn get piscinaId => text().nullable().references(Piscinas, #id)();
  DateTimeColumn get data => dateTime()();

  /// Até quando o preço vale.
  DateTimeColumn get validoAte => dateTime().nullable()();

  /// `LIMPEZA`, `MANUTENCAO`, `ELETRICO`, `HIDRAULICO`, `INSTALACAO`,
  /// `MATERIAIS`, `EQUIPAMENTOS` ou `OUTROS`.
  TextColumn get tipo => text()();
  TextColumn get titulo => text()();

  /// `RASCUNHO`, `ENVIADO`, `APROVADO`, `RECUSADO` ou `CANCELADO`.
  TextColumn get situacao => text().withDefault(const Constant('RASCUNHO'))();

  /// Desconto sobre o total (centavos).
  IntColumn get desconto => integer().withDefault(const Constant(0))();
  TextColumn get condicoesPagamento => text().nullable()();
  TextColumn get prazoExecucao => text().nullable()();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get enviadoEm => dateTime().nullable()();
  DateTimeColumn get decididoEm => dateTime().nullable()();
  TextColumn get decididoPor => text().nullable()();
  TextColumn get motivoRecusa => text().nullable()();

  /// Ordem de Serviço criada na aprovação.
  TextColumn get servicoId => text().nullable().references(Servicos, #id)();
}

/// Item do orçamento: serviço, produto, material ou equipamento.
@DataClassName('OrcamentoItemRow')
@TableIndex(name: 'idx_orcamento_itens_orcamento', columns: {#orcamentoId})
class OrcamentoItens extends Table with ColunasPadrao {
  TextColumn get orcamentoId => text().references(Orcamentos, #id)();
  IntColumn get ordem => integer()();

  /// `SERVICO`, `PRODUTO`, `MATERIAL` ou `EQUIPAMENTO`.
  TextColumn get tipo => text()();
  TextColumn get produtoId => text().nullable().references(Produtos, #id)();
  TextColumn get descricao => text()();
  RealColumn get quantidade => real()();
  TextColumn get unidade => text().nullable()();

  /// Preço ao cliente por unidade (centavos).
  IntColumn get valorUnitario => integer()();

  /// Custo previsto por unidade (centavos; não aparece no PDF).
  IntColumn get custoUnitario => integer().nullable()();

  /// Composição de preço de onde o item veio (Composições, esquema 20).
  /// Serve para oferecer atualizar a mensalidade na aprovação.
  TextColumn get composicaoId => text().nullable()();
}

/// Modelo pronto de orçamento (agilidade da F7): título, itens e textos
/// que se repetem. Os itens ficam em JSON (lista de objetos).
@DataClassName('OrcamentoModeloRow')
class OrcamentoModelos extends Table with ColunasPadrao {
  TextColumn get nome => text()();
  TextColumn get tipo => text()();
  TextColumn get titulo => text()();
  TextColumn get itens => text()();
  IntColumn get desconto => integer().withDefault(const Constant(0))();
  TextColumn get condicoesPagamento => text().nullable()();
  TextColumn get prazoExecucao => text().nullable()();
  TextColumn get observacoes => text().nullable()();
}
