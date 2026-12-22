/// Tipos, classificações e itens padrão do Financeiro.
library;

import 'package:drift/drift.dart';

import '../banco/banco.dart';
import '../ids.dart';

/// Receita (entrada) ou despesa (saída).
enum TipoLancamento {
  receita('RECEITA', 'Receita'),
  despesa('DESPESA', 'Despesa');

  const TipoLancamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoLancamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c);
}

/// Classificação obrigatória das despesas (pedido, item 3).
enum ClassificacaoDespesa {
  direto('DIRETO', 'Custo direto', 'Ligado a um serviço ou OS'),
  indireto('INDIRETO', 'Custo indireto', 'Funcionamento da empresa'),
  investimento('INVESTIMENTO', 'Investimento', 'Bens duráveis e equipamentos');

  const ClassificacaoDespesa(this.codigo, this.nome, this.explicacao);
  final String codigo;
  final String nome;
  final String explicacao;

  static ClassificacaoDespesa? doCodigo(String? c) =>
      values.where((t) => t.codigo == c).firstOrNull;
}

/// De onde veio o lançamento (pedido, item 5.3).
enum OrigemLancamento {
  manual('MANUAL', 'Manual'),
  tecnico('TECNICO', 'Técnico'),
  os('OS', 'Ordem de Serviço'),
  compra('COMPRA', 'Compra'),
  fornecedor('FORNECEDOR', 'Fornecedor'),
  mensalidade('MENSALIDADE', 'Mensalidade'),
  orcamento('ORCAMENTO', 'Orçamento'),
  extrato('EXTRATO', 'Extrato bancário'),
  outros('OUTROS', 'Outros');

  const OrigemLancamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static OrigemLancamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => outros);
}

/// Situação de aprovação do lançamento.
enum AprovacaoLancamento {
  aprovado('APROVADO', 'Aprovado'),
  aguardando('AGUARDANDO', 'Aguardando aprovação'),
  recusado('RECUSADO', 'Recusado');

  const AprovacaoLancamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static AprovacaoLancamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c);
}

/// Situação de pagamento de uma parcela.
enum SituacaoParcela {
  pendente('PENDENTE', 'Pendente'),
  parcial('PARCIAL', 'Pago em parte'),
  pago('PAGO', 'Pago');

  const SituacaoParcela(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static SituacaoParcela doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c);

  /// Nome usado nas receitas ("Recebido" em vez de "Pago").
  String nomePara(TipoLancamento tipo) => tipo == TipoLancamento.despesa
      ? nome
      : switch (this) {
          pendente => 'A receber',
          parcial => 'Recebido em parte',
          pago => 'Recebido',
        };
}

enum TipoConta {
  caixa('CAIXA', 'Caixa (dinheiro)'),
  banco('BANCO', 'Conta bancária'),
  carteira('CARTEIRA', 'Carteira digital');

  const TipoConta(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoConta doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c);
}

enum TipoFormaPagamento {
  dinheiro('DINHEIRO', 'Dinheiro'),
  pix('PIX', 'PIX'),
  debito('DEBITO', 'Cartão de débito'),
  credito('CREDITO', 'Cartão de crédito'),
  boleto('BOLETO', 'Boleto'),
  transferencia('TRANSFERENCIA', 'Transferência'),
  outro('OUTRO', 'Outro');

  const TipoFormaPagamento(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoFormaPagamento doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => outro);
}

enum TipoComprovante {
  notaFiscal('NOTA_FISCAL', 'Nota fiscal'),
  cupom('CUPOM', 'Cupom fiscal'),
  pix('PIX', 'Comprovante PIX'),
  cartao('CARTAO', 'Comprovante de cartão'),
  recibo('RECIBO', 'Recibo'),
  outro('OUTRO', 'Outro');

  const TipoComprovante(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static TipoComprovante doCodigo(String c) =>
      values.firstWhere((t) => t.codigo == c, orElse: () => outro);
}

/// Categoria padrão (com subcategorias).
class CategoriaPadrao {
  const CategoriaPadrao(
    this.nome, {
    this.classificacao,
    this.subcategorias = const [],
  });
  final String nome;
  final ClassificacaoDespesa? classificacao;
  final List<String> subcategorias;
}

/// Nome da categoria de receita usada pelas mensalidades geradas.
const categoriaMensalidades = 'Mensalidades';

/// Categoria das faturas avulsas.
const categoriaServicosExtras = 'Serviços extras';

const categoriasReceitaPadrao = [
  CategoriaPadrao(categoriaMensalidades),
  CategoriaPadrao(categoriaServicosExtras),
  CategoriaPadrao('Instalações'),
  CategoriaPadrao('Manutenções'),
  CategoriaPadrao('Venda de produtos'),
  CategoriaPadrao('Orçamentos aprovados'),
  CategoriaPadrao('Outras receitas'),
];

const categoriasDespesaPadrao = [
  CategoriaPadrao(
    'Produtos químicos',
    classificacao: ClassificacaoDespesa.direto,
  ),
  CategoriaPadrao(
    'Materiais e peças',
    classificacao: ClassificacaoDespesa.direto,
    subcategorias: [
      'Conexões hidráulicas',
      'Areia para filtro',
      'Materiais elétricos',
      'Peças de bombas',
      'Outros materiais',
    ],
  ),
  CategoriaPadrao(
    'Serviços terceirizados',
    classificacao: ClassificacaoDespesa.direto,
  ),
  CategoriaPadrao(
    'Deslocamento',
    classificacao: ClassificacaoDespesa.indireto,
    subcategorias: ['Combustível', 'Pedágio e estacionamento'],
  ),
  CategoriaPadrao('Alimentação', classificacao: ClassificacaoDespesa.indireto),
  CategoriaPadrao(
    'Veículos',
    classificacao: ClassificacaoDespesa.indireto,
    subcategorias: ['Manutenção da motocicleta', 'Manutenção do veículo'],
  ),
  CategoriaPadrao(
    'Ferramentas de uso geral',
    classificacao: ClassificacaoDespesa.indireto,
  ),
  CategoriaPadrao(
    'Despesas administrativas',
    classificacao: ClassificacaoDespesa.indireto,
    subcategorias: [
      'Telefonia',
      'Internet',
      'Energia elétrica',
      'Aluguel',
      'Material de escritório',
    ],
  ),
  CategoriaPadrao(
    'Impostos e taxas',
    classificacao: ClassificacaoDespesa.indireto,
  ),
  CategoriaPadrao(
    'Investimentos',
    classificacao: ClassificacaoDespesa.investimento,
    subcategorias: [
      'Ferramentas duráveis',
      'Equipamentos de trabalho',
      'Computadores',
      'Veículos',
    ],
  ),
  CategoriaPadrao(
    'Outras despesas',
    classificacao: ClassificacaoDespesa.indireto,
  ),
];

/// ID fixo de uma categoria padrão (igual em todas as instalações).
String idCategoriaPadrao(TipoLancamento tipo, String nome, [String? sub]) =>
    idFixo(
      'categoria-financeira/${tipo.codigo}/$nome${sub == null ? '' : '/$sub'}',
    );

/// ID fixo de uma forma de pagamento padrão.
String idFormaPadrao(TipoFormaPagamento t) =>
    idFixo('forma-pagamento/${t.codigo}');

/// ID fixo da conta "Caixa (dinheiro)".
final idContaCaixa = idFixo('conta-financeira/caixa');

/// Cria (uma vez) categorias, formas de pagamento e a conta Caixa padrão.
/// Itens já existentes não são alterados (preserva ajustes do administrador).
Future<void> semearCatalogoFinanceiro(AquaplinDb db, DateTime agora) async {
  Future<void> categoria(TipoLancamento tipo, CategoriaPadrao c) async {
    final idPai = idCategoriaPadrao(tipo, c.nome);
    await db
        .into(db.categoriasFinanceiras)
        .insert(
          CategoriasFinanceirasCompanion.insert(
            id: idPai,
            criadoEm: agora,
            atualizadoEm: agora,
            nome: c.nome,
            tipo: tipo.codigo,
            classificacaoPadrao: Value(c.classificacao?.codigo),
            padrao: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    for (final sub in c.subcategorias) {
      await db
          .into(db.categoriasFinanceiras)
          .insert(
            CategoriasFinanceirasCompanion.insert(
              id: idCategoriaPadrao(tipo, c.nome, sub),
              criadoEm: agora,
              atualizadoEm: agora,
              nome: sub,
              tipo: tipo.codigo,
              paiId: Value(idPai),
              classificacaoPadrao: Value(c.classificacao?.codigo),
              padrao: const Value(true),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  for (final c in categoriasReceitaPadrao) {
    await categoria(TipoLancamento.receita, c);
  }
  for (final c in categoriasDespesaPadrao) {
    await categoria(TipoLancamento.despesa, c);
  }
  for (final t in TipoFormaPagamento.values) {
    if (t == TipoFormaPagamento.outro) continue;
    await db
        .into(db.formasPagamento)
        .insert(
          FormasPagamentoCompanion.insert(
            id: idFormaPadrao(t),
            criadoEm: agora,
            atualizadoEm: agora,
            nome: t.nome,
            tipo: t.codigo,
            padrao: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
  await db
      .into(db.contasFinanceiras)
      .insert(
        ContasFinanceirasCompanion.insert(
          id: idContaCaixa,
          criadoEm: agora,
          atualizadoEm: agora,
          nome: 'Caixa (dinheiro)',
          tipo: TipoConta.caixa.codigo,
        ),
        mode: InsertMode.insertOrIgnore,
      );
}
