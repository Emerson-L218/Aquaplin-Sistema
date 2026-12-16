import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late String ana;
  late String bruno;
  late String limpeza;
  late ServicoAgenda agenda;
  var agora = DateTime(2026, 12, 14, 7); // segunda-feira

  setUp(() async {
    agora = DateTime(2026, 12, 14, 7);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    ana = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(
        nome: 'Ana',
        tipo: TipoCliente.fixo,
        diasAtendimento: {DiaSemana.seg, DiaSemana.qui},
      ),
    );
    bruno = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(
        nome: 'Bruno',
        tipo: TipoCliente.avulso,
        diasAtendimento: {DiaSemana.seg},
      ),
    );
    limpeza = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    agenda = ServicoAgenda(db, relogio: () => agora);
  });
  tearDown(() => db.close());

  test('agendar, reagendar e cancelar (só administrador e gestor)', () async {
    final id = await agenda.agendar(
      gestor,
      bruno,
      DadosAgendamento(
        tipoId: limpeza,
        dataHora: DateTime(2026, 12, 15, 14, 30),
        natureza: NaturezaServico.extra,
        tecnicoId: tecnico,
        duracaoMin: 90,
        descricao: 'Troca de areia',
      ),
    );
    expect(
      () => agenda.agendar(
        tecnico,
        bruno,
        DadosAgendamento(tipoId: limpeza, dataHora: DateTime(2026, 12, 15)),
      ),
      throwsA(isA<AcessoNegado>()),
    );
    var lista = await agenda.periodo(adm, DateTime(2026, 12), DateTime(2027));
    final item = lista.single;
    expect(item.situacao, SituacaoServico.agendado);
    expect(item.servico.numeroOs, 1);
    expect(item.servico.duracaoMin, 90);
    expect(item.tecnico, isNotNull);
    expect(item.temHora, isTrue);

    await agenda.reagendar(adm, id, DateTime(2026, 12, 16, 9));
    lista = await agenda.periodo(
      adm,
      DateTime(2026, 12, 16),
      DateTime(2026, 12, 17),
      tecnicoId: tecnico,
    );
    expect(lista.single.servico.data, DateTime(2026, 12, 16, 9));
    expect(
      await agenda.periodo(
        adm,
        DateTime(2026, 12),
        DateTime(2027),
        tecnicoId: '',
      ),
      isEmpty,
    );

    expect(() => agenda.cancelar(adm, id, ' '), throwsA(isA<ErroRegra>()));
    await agenda.cancelar(adm, id, 'Cliente viajou');
    lista = await agenda.periodo(adm, DateTime(2026, 12), DateTime(2027));
    expect(lista.single.situacao, SituacaoServico.cancelado);
    expect(lista.single.servico.observacoes, contains('Cliente viajou'));
    expect(
      () => agenda.reagendar(adm, id, DateTime(2026, 12, 20)),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('rotina do mês pelos dias de atendimento, sem duplicar', () async {
    // Ana já tem serviço feito na quinta 17.
    await ServicoAtendimentos(db).registrar(
      adm,
      ana,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 12, 17, 10),
      ),
    );
    final previa = await agenda.previaRotina(adm, DateTime(2026, 12));
    // Dezembro a partir de 14/12 (segunda): seg 14, 21, 28 e qui 24, 31
    // (17 já tem serviço). Avulso (Bruno) fica de fora.
    expect(previa.map((v) => v.data.day).toList(), [14, 21, 24, 28, 31]);
    expect(previa.every((v) => v.cliente.id == ana), isTrue);

    final n = await agenda.gerarRotina(
      adm,
      DateTime(2026, 12),
      tipoId: limpeza,
      tecnicoId: tecnico,
    );
    expect(n, 5);
    expect(
      await agenda.gerarRotina(adm, DateTime(2026, 12), tipoId: limpeza),
      0,
    );
    final lista = await agenda.periodo(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
      situacoes: {SituacaoServico.agendado},
    );
    expect(lista, hasLength(5));
    expect(lista.first.servico.data, DateTime(2026, 12, 14, 8));
    expect(lista.first.servico.chaveAgenda, startsWith('ROTINA:'));
    // Visita da rotina cancelada não volta ao gerar de novo.
    await agenda.cancelar(adm, lista.first.servico.id, 'Feriado');
    expect(await agenda.previaRotina(adm, DateTime(2026, 12)), isEmpty);
  });

  test('técnico: agenda do dia, check-in e concluir com produto', () async {
    final cloro = await ServicoProdutos(db).cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'M',
        categoria: 'Cloro',
        nome: 'Cloro',
        unidade: 'kg',
      ),
    );
    await ServicoEstoque(
      db,
      relogio: () => agora,
    ).registrarEstoqueInicial(adm, ana, cloro, 5, data: DateTime(2026, 12));
    await agenda.gerarRotina(
      adm,
      DateTime(2026, 12),
      tipoId: limpeza,
      tecnicoId: tecnico,
    );
    final outro = await criarUsuario(db, Perfil.tecnico, login: 'outro');
    expect(await agenda.doDia(outro, agora), isEmpty);
    final hoje = await agenda.doDia(tecnico, agora);
    expect(hoje, hasLength(1));
    final id = hoje.single.servico.id;
    // A rota do dia ainda não conta a visita agendada como atendida.
    expect(
      await ServicoAtendimentos(db).atendidosNoDia(tecnico, agora),
      isEmpty,
    );
    expect(
      (await agenda.agendadaDoCliente(tecnico, ana, agora))?.servico.id,
      id,
    );

    agora = DateTime(2026, 12, 14, 8, 5);
    await agenda.checkin(tecnico, id);
    agora = DateTime(2026, 12, 14, 9);
    await agenda.checkin(tecnico, id); // repetir não muda
    var s = (await agenda.doDia(tecnico, agora)).single.servico;
    expect(s.situacao, SituacaoServico.emAndamento.codigo);
    expect(s.checkinEm, DateTime(2026, 12, 14, 8, 5));

    agora = DateTime(2026, 12, 14, 9, 10);
    final dados = DadosServico(
      tipoId: limpeza,
      natureza: NaturezaServico.rotina,
      data: DateTime(2026, 12, 14, 8),
      descricao: 'Aspiração e cloro',
      tecnicoId: tecnico,
    );
    await agenda.concluir(
      tecnico,
      id,
      dados,
      aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 2)],
    );
    // Reenvio não aplica de novo.
    await agenda.concluir(
      tecnico,
      id,
      dados,
      aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 2)],
    );
    expect(await ServicoEstoque(db).saldo(adm, ana, cloro), 3);
    s = await (db.select(
      db.servicos,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(s.situacao, SituacaoServico.concluido.codigo);
    expect(s.descricao, 'Aspiração e cloro');
    expect(s.checkoutEm, DateTime(2026, 12, 14, 9, 10));
    expect(s.numeroOs, isNotNull);
    expect(await agenda.doDia(tecnico, agora), isEmpty);
    expect(await ServicoAtendimentos(db).atendidosNoDia(tecnico, agora), {ana});
    // Um registro só para a visita.
    final doDia = await agenda.periodo(
      adm,
      DateTime(2026, 12, 14),
      DateTime(2026, 12, 15),
    );
    expect(doDia, hasLength(1));
  });

  test('aviso: visitas de dias anteriores que ficaram sem concluir', () async {
    Future<String> marcar(String cli, int dia, {String? tec}) => agenda.agendar(
      adm,
      cli,
      DadosAgendamento(
        tipoId: limpeza,
        dataHora: DateTime(2026, 12, dia, 9),
        tecnicoId: tec,
      ),
    );
    final v15 = await marcar(ana, 15, tec: tecnico);
    await marcar(bruno, 17, tec: tecnico);
    final semTecnico = await marcar(bruno, 16);
    await marcar(ana, 18, tec: tecnico); // hoje: não é pendência
    expect(await agenda.pendentesDeConcluir(tecnico, agora), isEmpty);

    agora = DateTime(2026, 12, 18, 8);
    var pend = await agenda.pendentesDeConcluir(tecnico, agora);
    expect(pend.map((i) => i.servico.data.day), [15, 17]);

    // Sem técnico só conta se ele marcou "Cheguei" (vira dele).
    await agenda.checkin(tecnico, semTecnico, em: DateTime(2026, 12, 16, 9));
    pend = await agenda.pendentesDeConcluir(tecnico, agora);
    expect(pend.map((i) => i.servico.data.day), [15, 16, 17]);

    // Concluir a visita de um dia passado tira o aviso.
    await agenda.concluir(
      tecnico,
      v15,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 12, 15, 9),
        tecnicoId: tecnico,
      ),
    );
    pend = await agenda.pendentesDeConcluir(tecnico, agora);
    expect(pend.map((i) => i.servico.data.day), [16, 17]);
    final outro = await criarUsuario(db, Perfil.tecnico, login: 'outro2');
    expect(await agenda.pendentesDeConcluir(outro, agora), isEmpty);
  });

  test('banco da versão 0.16 ganha a agenda sem perder dados', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig14_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Antigo', tipo: TipoCliente.fixo));
    final tipo = (await ServicoAtendimentos(banco).tipos(a))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    await ServicoAtendimentos(banco).registrar(
      a,
      c,
      DadosServico(
        tipoId: tipo,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 11, 3),
      ),
    );
    await banco.customStatement('DROP INDEX IF EXISTS idx_servicos_data');
    for (final col in ['duracao_min', 'checkin_em', 'checkout_em']) {
      await banco.customStatement('ALTER TABLE servicos DROP COLUMN $col');
    }
    await banco.customStatement('PRAGMA user_version = 13');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final lista = await ServicoAgenda(banco)
        .periodo(a, DateTime(2026, 11), DateTime(2026, 12));
    expect(lista.single.cliente.nome, 'Antigo');
    expect(lista.single.servico.checkinEm, isNull);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });

  test('frequência: quinzenal e mensal só na semana certa', () async {
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'QUINZENAL',
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 28),
      ),
      isTrue,
    );
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'QUINZENAL',
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 21),
      ),
      isFalse,
    );
    // Também para trás e atravessando o ano.
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'QUINZENAL',
        DateTime(2026, 12, 14),
        DateTime(2026, 11, 30),
      ),
      isTrue,
    );
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'QUINZENAL',
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 11),
      ),
      isTrue,
    );
    // Mensal: 2ª segunda do mês.
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'MENSAL',
        DateTime(2026, 12, 14),
        DateTime(2027, 1, 11),
      ),
      isTrue,
    );
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'MENSAL',
        DateTime(2026, 12, 14),
        DateTime(2027, 1, 4),
      ),
      isFalse,
    );
    // Mensal no fim do mês = última semana.
    expect(
      visitaPrevistaNoDia(
        'SEG',
        'MENSAL',
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 28),
      ),
      isTrue,
    );
    // Sem dia de atendimento, nunca.
    expect(
      visitaPrevistaNoDia(null, null, null, DateTime(2026, 12, 14)),
      isFalse,
    );

    final carla = await ServicoClientes(db).criar(
      adm,
      DadosCliente(
        nome: 'Carla',
        tipo: TipoCliente.fixo,
        diasAtendimento: const {DiaSemana.seg},
        frequenciaVisita: FrequenciaVisita.quinzenal,
        referenciaVisita: DateTime(2026, 12, 14),
      ),
    );
    final ficha = await ServicoClientes(db).ficha(adm, carla);
    expect(ficha.frequenciaVisita, FrequenciaVisita.quinzenal);
    final previa = await agenda.previaRotina(adm, DateTime(2026, 12));
    expect(previa.where((v) => v.cliente.id == carla).map((v) => v.data.day), [
      14,
      28,
    ]);
    // "Atendimento de hoje" no celular respeita a frequência.
    Future<List<String>> doDia(DateTime d) async => [
      for (final c in (await ServicoClientes(
        db,
      ).pesquisar(adm, FiltroClientes(data: d))).itens)
        c.cliente.nome,
    ];
    expect(await doDia(DateTime(2026, 12, 14)), containsAll(['Carla', 'Ana']));
    expect(await doDia(DateTime(2026, 12, 21)), isNot(contains('Carla')));
    final pagina = await ServicoClientes(db)
        .pesquisar(adm, FiltroClientes(data: DateTime(2026, 12, 21)));
    expect(pagina.total, pagina.itens.length);
    // Voltar para semanal apaga a referência.
    await ServicoClientes(db).alterar(
      adm,
      carla,
      const DadosCliente(
        nome: 'Carla',
        tipo: TipoCliente.fixo,
        diasAtendimento: {DiaSemana.seg},
        frequenciaVisita: FrequenciaVisita.semanal,
      ),
    );
    expect(await doDia(DateTime(2026, 12, 21)), contains('Carla'));
  });
}
