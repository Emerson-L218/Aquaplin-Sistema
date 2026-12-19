/// Tabelas dos parâmetros da água (Entrega T1).
library;

import 'package:drift/drift.dart';

import 'tabelas.dart';
import 'tabelas_clientes.dart';
import 'tabelas_piscinas.dart';
import 'tabelas_servicos.dart';

/// Faixa de cada parâmetro da água (pH, cloro livre…). Dentro de
/// `minIdeal..maxIdeal` é verde; dentro de `minAceitavel..maxAceitavel` é
/// amarelo; fora disso é vermelho. O administrador pode mudar.
@DataClassName('FaixaAguaRow')
class FaixasAgua extends Table {
  /// `PH`, `ALCALINIDADE`, `CLORO_LIVRE` ou `CLORO_TOTAL`.
  TextColumn get parametro => text()();
  RealColumn get minIdeal => real()();
  RealColumn get maxIdeal => real()();
  RealColumn get minAceitavel => real()();
  RealColumn get maxAceitavel => real()();
  DateTimeColumn get atualizadoEm => dateTime()();
  TextColumn get atualizadoPor => text().nullable()();

  @override
  Set<Column> get primaryKey => {parametro};
}

/// Uma medição da água feita na piscina do cliente.
@DataClassName('MedicaoAguaRow')
@TableIndex(name: 'idx_medicoes_agua_cliente', columns: {#clienteId, #data})
class MedicoesAgua extends Table with ColunasPadrao {
  TextColumn get clienteId => text().references(Clientes, #id)();
  TextColumn get piscinaId => text().nullable().references(Piscinas, #id)();

  /// Serviço em que a medição foi feita (opcional).
  TextColumn get servicoId => text().nullable().references(Servicos, #id)();
  DateTimeColumn get data => dateTime()();
  TextColumn get tecnicoId => text().nullable()();
  RealColumn get ph => real().nullable()();
  RealColumn get alcalinidade => real().nullable()();
  RealColumn get cloroLivre => real().nullable()();
  RealColumn get cloroTotal => real().nullable()();

  /// `CRISTALINA`, `TURVA`, `VERDE` ou `LEITOSA`.
  TextColumn get aspecto => text().nullable()();
  TextColumn get observacoes => text().nullable()();
}
