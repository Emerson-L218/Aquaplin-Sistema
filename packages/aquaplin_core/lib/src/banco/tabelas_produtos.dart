/// Tabelas da base oficial de produtos (Entrega 6).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';

/// Categoria de produto (ex.: Cloro, Algicida), vinda da planilha oficial.
@DataClassName('CategoriaProdutoRow')
class CategoriasProduto extends Table with ColunasPadrao {
  TextColumn get nome => text()();

  /// Nome sem acentos e em minúsculas — evita "Cloro" e "cloro" duplicados.
  TextColumn get chave => text().unique()();
}

/// Produto da base oficial única (usada por estoque, técnico, orçamentos e
/// financeiro). Só os 4 campos da planilha são oficiais; a unidade de medida
/// é um complemento definido pelo administrador.
@DataClassName('ProdutoRow')
@TableIndex(name: 'idx_produtos_busca', columns: {#indiceBusca})
class Produtos extends Table with ColunasPadrao {
  TextColumn get marca => text()();
  TextColumn get categoriaId => text().references(CategoriasProduto, #id)();
  TextColumn get nome => text()();

  /// Coluna "Função" da planilha (finalidade/classificação do produto).
  TextColumn get funcao => text().nullable()();

  /// Unidade de medida (kg, g, L, mL, un) — complemento do administrador.
  TextColumn get unidadeMedida => text().nullable()();

  /// Dose usual por m³ de água, na unidade do produto (ex.: 0,004 kg/m³).
  /// Complemento do administrador: sugere a quantidade no serviço pelo
  /// volume da piscina.
  RealColumn get dosePorM3 => real().nullable()();

  /// Correção da água (T1): parâmetro que o produto corrige (`PH`,
  /// `ALCALINIDADE`, `CLORO_LIVRE`)…
  TextColumn get correcaoParametro => text().nullable()();

  /// …quantidade por m³ (na unidade do produto)…
  RealColumn get correcaoDosePorM3 => real().nullable()();

  /// …e quanto essa quantidade muda o parâmetro (positivo sobe, negativo
  /// baixa). Ex.: 0,02 kg/m³ de barrilha sobe o pH em 0,2.
  RealColumn get correcaoEfeito => real().nullable()();

  /// Marca + produto normalizados: chave da reimportação (não duplica).
  TextColumn get chave => text().unique()();

  /// `PLANILHA` (base oficial) ou `MANUAL` (cadastro autorizado).
  TextColumn get origem => text().withDefault(const Constant('PLANILHA'))();

  /// Última importação que criou ou atualizou o produto.
  TextColumn get importacaoId => text().nullable()();

  /// Texto normalizado para a pesquisa (nome, marca, categoria, função).
  TextColumn get indiceBusca => text()();
}

/// Registro de cada importação da planilha (somente inclusão).
@DataClassName('ImportacaoProdutosRow')
class ImportacoesProdutos extends Table with ColunasPadrao {
  TextColumn get arquivo => text()();

  /// SHA-256 do arquivo importado.
  TextColumn get hashArquivo => text()();
  TextColumn get aba => text()();
  IntColumn get linhasLidas => integer()();
  IntColumn get criados => integer()();
  IntColumn get atualizados => integer()();
  IntColumn get iguais => integer()();
  IntColumn get rejeitadas => integer()();

  /// Divergências e rejeições, em texto (uma por linha).
  TextColumn get relatorio => text()();
}
