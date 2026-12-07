/// Tabelas de equipamentos e consumo de energia (Entrega 5).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';
import 'tabelas_piscinas.dart';

/// Categoria de equipamento (ex.: Motores, Filtros). As categorias padrão
/// têm ID fixo; o usuário pode criar outras.
@DataClassName('CategoriaEquipamentoRow')
@TableIndex(
  name: 'idx_categorias_equipamento_nome',
  columns: {#grupo, #nome},
  unique: true,
)
class CategoriasEquipamento extends Table with ColunasPadrao {
  /// `HIDRAULICO`, `ELETRICO`, `TRATAMENTO` ou `ACESSORIO`.
  TextColumn get grupo => text()();
  TextColumn get nome => text().withLength(min: 1, max: 60)();

  /// Verdadeiro para as categorias que vêm com o sistema.
  BoolColumn get padrao => boolean().withDefault(const Constant(false))();
}

/// Equipamento instalado em um cliente (opcionalmente ligado a uma
/// piscina). Nunca é apagado: retirar ou substituir muda a situação e o
/// histórico continua ligado a ele.
@DataClassName('EquipamentoRow')
@TableIndex(name: 'idx_equipamentos_cliente', columns: {#clienteId})
class Equipamentos extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get piscinaId => text().nullable().references(Piscinas, #id)();
  TextColumn get categoriaId => text().references(CategoriasEquipamento, #id)();

  /// Identificação única no cliente (ex.: "Motor da cascata").
  TextColumn get identificacao => text().withLength(min: 1, max: 80)();
  TextColumn get nome => text().nullable()();
  TextColumn get marca => text().nullable()();
  TextColumn get modelo => text().nullable()();
  TextColumn get numeroSerie => text().nullable()();

  /// Potência nominal (da placa), na unidade de [potenciaUnidade].
  RealColumn get potenciaValor => real().nullable()();

  /// `W`, `KW` ou `CV`.
  TextColumn get potenciaUnidade => text().nullable()();
  TextColumn get tensao => text().nullable()();
  DateTimeColumn get dataInstalacao => dateTime().nullable()();

  /// `NOVO`, `BOM`, `REGULAR` ou `RUIM`.
  TextColumn get estadoConservacao => text().nullable()();

  /// `EM_USO`, `RETIRADO` ou `SUBSTITUIDO`.
  TextColumn get situacao => text().withDefault(const Constant('EM_USO'))();

  /// Data em que foi retirado ou substituído.
  DateTimeColumn get retiradoEm => dateTime().nullable()();
  TextColumn get motivoRetirada => text().nullable()();

  /// Equipamento que entrou no lugar deste.
  TextColumn get substituidoPorId => text().nullable()();
  TextColumn get observacoes => text().nullable()();
}

/// Regime de funcionamento (horário) de um equipamento elétrico. Alterar o
/// horário encerra o regime vigente e cria outro — o anterior fica no
/// histórico.
@DataClassName('RegimeFuncionamentoRow')
@TableIndex(name: 'idx_regimes_equipamento', columns: {#equipamentoId})
class RegimesFuncionamento extends Table with ColunasPadrao {
  TextColumn get equipamentoId => text().references(Equipamentos, #id)();
  IntColumn get quantidade => integer().withDefault(const Constant(1))();
  RealColumn get horasDia => real()();
  RealColumn get diasMes => real()();
  DateTimeColumn get vigenteDesde => dateTime()();
  DateTimeColumn get vigenteAte => dateTime().nullable()();
}

/// Tarifa de energia do cliente em R$/kWh. A mais recente vale; as
/// anteriores ficam no histórico.
@DataClassName('TarifaEnergiaRow')
@TableIndex(name: 'idx_tarifas_cliente', columns: {#clienteId})
class TarifasEnergia extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  RealColumn get valorKwh => real()();
  DateTimeColumn get vigenteDesde => dateTime()();
}
