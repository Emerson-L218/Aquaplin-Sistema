import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

/// Clientes que no inverno passam a ter outra frequência e mensalidade.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AquaplinDb db;
  late String adm;
  late String tecnico;
  late ServicoClientes clientes;
  late ServicoAgenda agenda;
  final hoje = DateTime(2027, 5, 3, 7); // segunda-feira

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    clientes = ServicoClientes(db, relogio: () => hoje);
    agenda = ServicoAgenda(db, relogio: () => hoje);
  });
  tearDown(() => db.close());

  List<int> dias(List<VisitaPrevista> l, String id) => [
    for (final v in l)
      if (v.cliente.id == id) v.data.day,
  ];

  test('período do inverno: padrão, virar o ano e gravar', () async {
    final p = await agenda.periodoInverno();
    expect(p, PeriodoInverno.padrao);
    expect(p.texto, 'de junho a agosto');
    expect(p.contem(DateTime(2027, 6, 1)), isTrue);
    expect(p.contem(DateTime(2027, 8, 31)), isTrue);
    expect(p.contem(DateTime(2027, 9, 1)), isFalse);
    const virando = PeriodoInverno(11, 2);
    expect(virando.contem(DateTime(2027, 1, 10)), isTrue);
    expect(virando.contem(DateTime(2027, 3, 1)), isFalse);
    expect(virando.inicioAte(DateTime(2027, 1, 10)), DateTime(2026, 11));

    await agenda.definirPeriodoInverno(adm, const PeriodoInverno(5, 9));
    expect(await agenda.periodoInverno(), const PeriodoInverno(5, 9));
    expect(
      () => agenda.definirPeriodoInverno(tecnico, const PeriodoInverno(6, 8)),
      throwsA(isA<AcessoNegado>()),
    );
    expect(
      () => agenda.definirPeriodoInverno(adm, const PeriodoInverno(0, 8)),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('semanal o ano todo, quinzenal no inverno', () async {
    final id = await clientes.criar(
      adm,
      const DadosCliente(
        nome: 'Carlos',
        tipo: TipoCliente.fixo,
        diasAtendimento: {DiaSemana.seg},
        frequenciaVisita: FrequenciaVisita.semanal,
        frequenciaInverno: FrequenciaVisita.quinzenal,
      ),
    );
    final ficha = await clientes.ficha(adm, id);
    expect(ficha.frequenciaInverno, FrequenciaVisita.quinzenal);
    expect(ficha.dados.frequenciaInverno, FrequenciaVisita.quinzenal);

    // Maio (fora do inverno): toda segunda.
    expect(dias(await agenda.previaRotina(adm, DateTime(2027, 5)), id), [
      3,
      10,
      17,
      24,
      31,
    ]);
    // Junho: sem referência, conta a partir de 01/06 (semana de 31/05).
    expect(dias(await agenda.previaRotina(adm, DateTime(2027, 6)), id), [
      14,
      28,
    ]);
    // Setembro volta a ser toda semana.
    expect(dias(await agenda.previaRotina(adm, DateTime(2027, 9)), id), [
      6,
      13,
      20,
      27,
    ]);
    // A lista "Atendimento do dia" também respeita o inverno.
    Future<bool> noDia(DateTime d) async => (await clientes.pesquisar(
      adm,
      FiltroClientes(data: d),
    )).itens.any((c) => c.id == id);
    expect(await noDia(DateTime(2027, 6, 7)), isFalse);
    expect(await noDia(DateTime(2027, 6, 14)), isTrue);
    expect(await noDia(DateTime(2027, 5, 10)), isTrue);
  });

  test('a data de referência escolhe a semana do inverno', () async {
    final id = await clientes.criar(
      adm,
      DadosCliente(
        nome: 'Dora',
        tipo: TipoCliente.fixo,
        diasAtendimento: const {DiaSemana.seg},
        frequenciaVisita: FrequenciaVisita.semanal,
        frequenciaInverno: FrequenciaVisita.quinzenal,
        referenciaVisita: DateTime(2027, 6, 7),
      ),
    );
    final c = (await clientes.ficha(adm, id)).cliente;
    expect(c.referenciaVisita, DateTime(2027, 6, 7));
    expect(dias(await agenda.previaRotina(adm, DateTime(2027, 6)), id), [
      7,
      21,
    ]);
  });

  test('igual ao resto do ano grava nulo; voltar apaga', () async {
    final id = await clientes.criar(
      adm,
      const DadosCliente(
        nome: 'Eva',
        tipo: TipoCliente.fixo,
        diasAtendimento: {DiaSemana.seg},
        frequenciaVisita: FrequenciaVisita.quinzenal,
        frequenciaInverno: FrequenciaVisita.quinzenal,
      ),
    );
    expect((await clientes.ficha(adm, id)).cliente.frequenciaInverno, isNull);
    await clientes.alterar(
      adm,
      id,
      const DadosCliente(
        nome: 'Eva',
        tipo: TipoCliente.fixo,
        frequenciaVisita: FrequenciaVisita.quinzenal,
        frequenciaInverno: FrequenciaVisita.mensal,
      ),
    );
    expect(
      (await clientes.ficha(adm, id)).cliente.frequenciaInverno,
      'MENSAL',
    );
    // Importação (frequência nula) não mexe.
    await clientes.alterar(
      adm,
      id,
      const DadosCliente(nome: 'Eva', tipo: TipoCliente.fixo),
    );
    expect(
      (await clientes.ficha(adm, id)).cliente.frequenciaInverno,
      'MENSAL',
    );
    await clientes.alterar(
      adm,
      id,
      const DadosCliente(
        nome: 'Eva',
        tipo: TipoCliente.fixo,
        frequenciaVisita: FrequenciaVisita.quinzenal,
      ),
    );
    expect((await clientes.ficha(adm, id)).cliente.frequenciaInverno, isNull);
  });

  test('mensalidade de inverno entra e sai sozinha', () async {
    final id = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Fábio', tipo: TipoCliente.fixo),
    );
    await clientes.reajustarMensalidade(
      adm,
      id,
      valor: 400,
      vigenteDesde: DateTime(2027, 1, 1),
    );
    await clientes.reajustarMensalidade(
      adm,
      id,
      valor: 250,
      vigenteDesde: DateTime(2027, 1, 1),
      inverno: true,
    );
    // A normal continua sendo a "mensalidade atual".
    expect((await clientes.mensalidade(adm, id)).atual?.valor, 400);
    expect(
      (await clientes.mensalidade(adm, id, inverno: true)).atual?.valor,
      250,
    );
    expect(await clientes.historicoMensalidades(adm, id), hasLength(1));
    // Zero só vale para o inverno.
    expect(
      () => clientes.reajustarMensalidade(
        adm,
        id,
        valor: 0,
        vigenteDesde: DateTime(2027, 1, 1),
      ),
      throwsA(isA<ErroRegra>()),
    );

    final fin = ServicoFinanceiro(db, relogio: () => hoje);
    Future<PreviaMensalidade> mes(int m) async =>
        (await fin.previaMensalidades(
          adm,
          DateTime(2027, m),
        )).singleWhere((p) => p.cliente.id == id);
    expect((await mes(5)).valor, 40000);
    expect((await mes(6)).valor, 25000);
    expect((await mes(6)).inverno, isTrue);
    expect((await mes(8)).valor, 25000);
    expect((await mes(9)).valor, 40000);

    expect(await fin.gerarMensalidades(adm, DateTime(2027, 7), {id}), 1);
    final l = await (db.select(
      db.lancamentos,
    )..where((t) => t.clienteId.equals(id))).getSingle();
    expect(l.descricao, 'Mensalidade 07/2027 (inverno)');

    // Valor 0 no inverno = volta a cobrar o normal.
    await clientes.reajustarMensalidade(
      adm,
      id,
      valor: 0,
      vigenteDesde: DateTime(2027, 8, 1),
      inverno: true,
    );
    expect((await mes(8)).valor, 40000);
  });

  test('reajuste em lote inclui a mensalidade de inverno', () async {
    final id = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Gil', tipo: TipoCliente.fixo),
    );
    await clientes.reajustarMensalidade(
      adm,
      id,
      valor: 400,
      vigenteDesde: DateTime(2027, 1, 1),
    );
    await clientes.reajustarMensalidade(
      adm,
      id,
      valor: 200,
      vigenteDesde: DateTime(2027, 1, 1),
      inverno: true,
    );
    final previa = await clientes.previaReajusteEmLote(
      adm,
      percentual: 10,
      vigenteDesde: DateTime(2027, 6, 1),
    );
    expect(previa.map((p) => (p.inverno, p.valorNovo)), [
      (false, 440.0),
      (true, 220.0),
    ]);
    expect(
      await clientes.reajustarEmLote(
        adm,
        previa,
        vigenteDesde: DateTime(2027, 6, 1),
      ),
      2,
    );
    final h = DateTime(2027, 6, 2);
    final c2 = ServicoClientes(db, relogio: () => h);
    expect((await c2.mensalidade(adm, id)).atual?.valor, 440);
    expect((await c2.mensalidade(adm, id, inverno: true)).atual?.valor, 220);
  });
}
