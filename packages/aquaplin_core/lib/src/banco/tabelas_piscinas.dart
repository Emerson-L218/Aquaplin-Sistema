/// Tabelas do cadastro de piscinas (Entrega 4).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';

/// Piscina de um cliente. Um cliente pode ter várias (ex.: adulto e infantil,
/// ou uma na casa de praia). Nunca é apagada: desativar marca
/// `arquivado_em`; a exclusão (só para cadastro feito por engano) marca
/// `excluido_em`.
///
/// Todas as medidas ficam em metros. O volume e a memória de cálculo são
/// sempre calculados pelo núcleo ao gravar (nunca digitados).
@DataClassName('PiscinaRow')
@TableIndex(name: 'idx_piscinas_cliente', columns: {#clienteId})
class Piscinas extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();

  /// Endereço onde fica a piscina, quando não é o endereço principal do
  /// cliente (ex.: casa de praia). Nulo = endereço principal.
  TextColumn get enderecoId => text().nullable().references(Enderecos, #id)();

  /// Nome da piscina dentro do cliente (ex.: "Piscina principal").
  TextColumn get identificacao => text().withLength(min: 1, max: 80)();

  TextColumn get tipo => text().nullable()();
  TextColumn get fabricante => text().nullable()();
  TextColumn get material => text().nullable()();

  /// `RETANGULAR`, `QUADRADA`, `CIRCULAR` ou `OVAL`.
  TextColumn get formato => text()();

  /// Comprimento (na quadrada, o lado), em metros.
  RealColumn get comprimento => real().nullable()();
  RealColumn get largura => real().nullable()();
  RealColumn get diametro => real().nullable()();
  RealColumn get profundidadeMinima => real().nullable()();
  RealColumn get profundidadeMaxima => real().nullable()();

  /// Profundidade média usada no cálculo (calculada ou informada).
  RealColumn get profundidadeMedia => real()();

  /// Verdadeiro quando a profundidade média foi informada manualmente.
  BoolColumn get profundidadeMediaManual =>
      boolean().withDefault(const Constant(false))();

  /// Volume calculado, em m³.
  RealColumn get volumeM3 => real()();

  /// Conta mostrada ao usuário para conferência.
  TextColumn get memoriaCalculo => text()();

  TextColumn get sistemaTratamento => text().nullable()();
  TextColumn get revestimento => text().nullable()();
  TextColumn get tipoAgua => text().nullable()();
  TextColumn get filtragem => text().nullable()();
  TextColumn get cloracao => text().nullable()();
  TextColumn get aquecimento => text().nullable()();
  BoolColumn get hidromassagem =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get cascata => boolean().withDefault(const Constant(false))();
  BoolColumn get iluminacao => boolean().withDefault(const Constant(false))();
  BoolColumn get gerador => boolean().withDefault(const Constant(false))();
  TextColumn get outrosAcessorios => text().nullable()();
  TextColumn get observacoes => text().nullable()();

  /// Motivo informado ao desativar.
  TextColumn get motivoArquivamento => text().nullable()();
}
