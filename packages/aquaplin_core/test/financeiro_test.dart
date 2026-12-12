import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late ServicoFinanceiro fin;
  late Directory pasta;
  var hoje = DateTime(2026, 12, 11, 10);

  String cat(TipoLancamento t, String nome, [String? sub]) =>
      idCategoriaPadrao(t, nome, sub);
  final alimentacao = cat(TipoLancamento.despesa, 'Alimentação');
  final materiais = cat(TipoLancamento.despesa, 'Materiais e peças');
  final conexoes = cat(
    TipoLancamento.despesa,
    'Materiais e peças',
    'Conexões hidráulicas',
  );
  final servicosExtras = cat(TipoLancamento.receita, 'Serviços extras');

  setUp(() async {
    hoje = DateTime(2026, 12, 11, 10);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    pasta = await Directory.systemTemp.createTemp('aquaplin_fin_');
    fin = ServicoFinanceiro(db, pastaAnexos: pasta.path, relogio: () => hoje);
  });
  tearDown(() async {
    await db.close();
    await pasta.delete(recursive: true);
  });

  group('Cálculos', () {
    test('divide parcelas com os centavos na última', () {
      expect(dividirEmParcelas(120000, 3), [40000, 40000, 40000]);
      expect(dividirEmParcelas(100000, 3), [33333, 33333, 33334]);
      expect(dividirEmParcelas(100, 1), [100]);
      expect(dividirEmParcelas(100000, 7).reduce((a, b) => a + b), 100000);
    });

    test('meses e vencimentos', () {
      expect(somarMeses(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(somarMeses(DateTime(2026, 12, 5), 2), DateTime(2027, 2, 5));
      expect(vencimentosMensais(DateTime(2026, 12, 31), 3), [
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
      ]);
    });

    test('lê e formata reais', () {
      expect(lerReais('1.234,56'), 123456);
      expect(lerReais('R\$ 250'), 25000);
      expect(lerReais('35,5'), 3550);
      expect(lerReais('10.5'), 1050);
      expect(lerReais('1.200'), 120000);
      expect(lerReais(''), isNull);
      expect(lerReais('abc'), isNull);
      expect(formatarDinheiro(123456), 'R\$ 1.234,56');
      expect(formatarDinheiro(5), 'R\$ 0,05');
      expect(formatarDinheiro(100000000), 'R\$ 1.000.000,00');
    });
  });

  test('catálogo padrão: categorias, formas e Caixa', () async {
    final despesas = await fin.categorias(adm, TipoLancamento.despesa);
    expect(despesas.map((c) => c.nome), contains('Alimentação'));
    final sub = despesas.firstWhere((c) => c.id == conexoes);
    expect(sub.paiId, materiais);
    expect(sub.classificacaoPadrao, 'DIRETO');
    expect(
      despesas.firstWhere((c) => c.id == alimentacao).classificacaoPadrao,
      'INDIRETO',
    );
    expect(
      (await fin.categorias(adm, TipoLancamento.receita)).map((c) => c.nome),
      contains(categoriaMensalidades),
    );
    expect((await fin.formasPagamento(adm)), hasLength(6));
    expect((await fin.contas(adm)).single.id, idContaCaixa);
    // Reabrir o catálogo não duplica nada.
    await db.sincronizarCatalogo();
    expect((await fin.formasPagamento(adm)), hasLength(6));
  });

  test('TESTE 3: despesa manual de R\$ 250,00 aparece sem extrato', () async {
    final ids = await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Conserto da roçadeira',
        categoriaId: cat(TipoLancamento.despesa, 'Ferramentas de uso geral'),
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 25000,
        dataOperacao: DateTime(2026, 12, 10),
        pagoEm: DateTime(2026, 12, 10),
        contaId: idContaCaixa,
        formaPagamentoId: idFormaPadrao(TipoFormaPagamento.dinheiro),
      ),
    );
    expect(ids, hasLength(1));
    final linhas = await fin.pesquisar(adm);
    expect(linhas, hasLength(1));
    expect(linhas.single.parcela.situacao, 'PAGO');
    expect(linhas.single.lancamento.origem, 'MANUAL');
    expect(linhas.single.lancamento.numero, 1);
    final r = await fin.resumo(adm, DateTime(2026, 12));
    expect(r.pago, 25000);
    expect(r.despesasCompetencia, 25000);
    expect(r.despesasPorClassificacao[ClassificacaoDespesa.indireto], 25000);
    expect(
      r.saldosContas.firstWhere((s) => s.$1.id == idContaCaixa).$2,
      -25000,
    );
    final d = await fin.detalhe(adm, ids.single);
    expect(d.nomes['responsavel'], 'Usuário Administrador');
    expect(d.nomes['conta'], 'Caixa (dinheiro)');
  });

  test('compra de R\$ 1.200,00 em 3x: dezembro, janeiro e fevereiro', () async {
    final cliente = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Cliente OS', tipo: TipoCliente.fixo),
    );
    final id = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Material hidráulico',
        categoriaId: materiais,
        subcategoriaId: conexoes,
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 120000,
        dataOperacao: DateTime(2026, 12, 3),
        parcelas: 3,
        primeiroVencimento: DateTime(2026, 12, 20),
        clienteId: cliente,
        formaPagamentoId: idFormaPadrao(TipoFormaPagamento.boleto),
      ),
    )).single;
    final d = await fin.detalhe(adm, id);
    expect([for (final p in d.parcelas) p.valor], [40000, 40000, 40000]);
    expect(
      [for (final p in d.parcelas) p.competencia],
      [DateTime(2026, 12), DateTime(2027, 1), DateTime(2027, 2)],
    );
    expect(
      [for (final p in d.parcelas) p.vencimento],
      [DateTime(2026, 12, 20), DateTime(2027, 1, 20), DateTime(2027, 2, 20)],
    );
    expect(d.parcelas.map((p) => '${p.numero}/${p.totalParcelas}'), [
      '1/3',
      '2/3',
      '3/3',
    ]);
    for (final mes in [
      DateTime(2026, 12),
      DateTime(2027, 1),
      DateTime(2027, 2),
    ]) {
      final r = await fin.resumo(adm, mes);
      expect(r.despesasCompetencia, 40000, reason: '$mes');
      expect(r.despesasPorClassificacao[ClassificacaoDespesa.direto], 40000);
    }
    // Todas as parcelas continuam ligadas ao cliente da compra original.
    final doCliente = await fin.pesquisar(
      adm,
      FiltroLancamentos(clienteId: cliente),
    );
    expect(doCliente, hasLength(3));
    expect(doCliente.map((l) => l.lancamento.id).toSet(), {id});
    expect(doCliente.first.subcategoria, 'Conexões hidráulicas');

    // Ajuste manual do vencimento da 2ª parcela.
    await fin.alterarVencimento(adm, d.parcelas[1].id, DateTime(2027, 1, 25));
    final d2 = await fin.detalhe(adm, id);
    expect(d2.parcelas[1].vencimento, DateTime(2027, 1, 25));
  });

  test('modo "tudo no mês da compra" e centavos na última parcela', () async {
    await fin.definirModoCompetencia(adm, ModoCompetenciaParcelas.compra);
    final id = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Ferramentas',
        categoriaId: cat(TipoLancamento.despesa, 'Investimentos'),
        classificacao: ClassificacaoDespesa.investimento,
        valorTotal: 100000,
        dataOperacao: DateTime(2026, 12, 3),
        parcelas: 3,
      ),
    )).single;
    final d = await fin.detalhe(adm, id);
    expect([for (final p in d.parcelas) p.valor], [33333, 33333, 33334]);
    expect(
      d.parcelas.every((p) => p.competencia == DateTime(2026, 12)),
      isTrue,
    );
    final r = await fin.resumo(adm, DateTime(2026, 12));
    expect(
      r.despesasPorClassificacao[ClassificacaoDespesa.investimento],
      100000,
    );
  });

  test('pagamento parcial, total e estorno', () async {
    final id = (await fin.registrar(
      gestor,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Instalação de bomba',
        categoriaId: servicosExtras,
        valorTotal: 50000,
        dataOperacao: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 5),
        pagoEm: DateTime(2026, 12, 2),
        valorPago: 20000,
        contaId: idContaCaixa,
      ),
    )).single;
    var d = await fin.detalhe(adm, id);
    final parcela = d.parcelas.single;
    expect(parcela.situacao, 'PARCIAL');
    expect(d.totalEmAberto, 30000);
    // Não aceita pagar mais do que falta.
    expect(
      () => fin.baixar(
        adm,
        parcela.id,
        DadosBaixa(data: DateTime(2026, 12, 6), valor: 30001),
      ),
      throwsA(isA<ErroRegra>()),
    );
    await fin.baixar(
      adm,
      parcela.id,
      DadosBaixa(data: DateTime(2026, 12, 6), valor: 30000),
    );
    d = await fin.detalhe(adm, id);
    expect(d.parcelas.single.situacao, 'PAGO');
    expect(d.parcelas.single.quitadaEm, DateTime(2026, 12, 6));
    var r = await fin.resumo(adm, DateTime(2026, 12));
    expect(r.recebido, 50000);
    expect(r.aReceberNoMes, 0);

    // Hoje é 11/12: uma receita aberta vencida em 05/12 aparece como vencida.
    final ultimaBaixa = d.baixas[parcela.id]!.last;
    expect(
      () => fin.estornarBaixa(adm, ultimaBaixa.id, ' '),
      throwsA(isA<ErroRegra>()),
    );
    await fin.estornarBaixa(adm, ultimaBaixa.id, 'Lançado em dobro');
    d = await fin.detalhe(adm, id);
    expect(d.parcelas.single.situacao, 'PARCIAL');
    expect(d.baixas[parcela.id], hasLength(2)); // o estorno fica guardado
    r = await fin.resumo(adm, DateTime(2026, 12));
    expect(r.recebido, 20000);
    expect(r.receitasVencidas, 30000);
    expect(
      await fin.pesquisar(
        adm,
        const FiltroLancamentos(situacao: FiltroSituacao.vencidas),
      ),
      hasLength(1),
    );

    // Histórico guarda quem fez e o que mudou.
    final h = await fin.historico(adm, id);
    expect(h.any((i) => i.registro.campo == 'situacao'), isTrue);
    expect(h.any((i) => i.registro.valorNovo == 'ESTORNADO'), isTrue);
  });

  test('classificação obrigatória e regras de cancelamento', () async {
    final base = DadosLancamento(
      tipo: TipoLancamento.despesa,
      descricao: 'Almoço',
      categoriaId: alimentacao,
      valorTotal: 3500,
      dataOperacao: DateTime(2026, 12, 11),
    );
    expect(() => fin.registrar(adm, base), throwsA(isA<ErroRegra>()));
    // Categoria de receita numa despesa: recusado.
    expect(
      () => fin.registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'x',
          categoriaId: servicosExtras,
          classificacao: ClassificacaoDespesa.indireto,
          valorTotal: 100,
          dataOperacao: hoje,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    final id = (await fin.registrar(
      gestor,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Almoço',
        categoriaId: alimentacao,
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 3500,
        dataOperacao: DateTime(2026, 12, 11),
        pagoEm: DateTime(2026, 12, 11),
      ),
    )).single;
    // Gestor não cancela; administrador só depois de estornar o pagamento.
    expect(
      () => fin.cancelar(gestor, id, 'Erro'),
      throwsA(isA<AcessoNegado>()),
    );
    expect(() => fin.cancelar(adm, id, 'Erro'), throwsA(isA<ErroRegra>()));
    final d = await fin.detalhe(adm, id);
    await fin.estornarBaixa(
      adm,
      d.baixas[d.parcelas.single.id]!.single.id,
      'Erro',
    );
    await fin.cancelar(adm, id, 'Lançado em duplicidade');
    final r = await fin.resumo(adm, DateTime(2026, 12));
    expect(r.despesasCompetencia, 0);
    final canceladas = await fin.pesquisar(
      adm,
      const FiltroLancamentos(situacao: FiltroSituacao.canceladas),
    );
    expect(
      canceladas.single.lancamento.motivoCancelamento,
      'Lançado em duplicidade',
    );
  });

  test('permissões: técnico não vê nem lança; gestor não aprova', () async {
    expect(() => fin.pesquisar(tecnico), throwsA(isA<AcessoNegado>()));
    expect(() => fin.resumo(tecnico, hoje), throwsA(isA<AcessoNegado>()));
    expect(
      () => fin.registrar(
        tecnico,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'x',
          categoriaId: alimentacao,
          classificacao: ClassificacaoDespesa.indireto,
          valorTotal: 100,
          dataOperacao: hoje,
        ),
      ),
      throwsA(isA<AcessoNegado>()),
    );
    expect(
      () => fin.criarCategoria(gestor, tipo: TipoLancamento.despesa, nome: 'X'),
      throwsA(isA<AcessoNegado>()),
    );
    expect(
      () => fin.salvarConta(gestor, nome: 'Banco', tipo: TipoConta.banco),
      throwsA(isA<AcessoNegado>()),
    );
    // Gestor não corrige lançamento de outra pessoa.
    final id = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Internet',
        categoriaId: cat(TipoLancamento.despesa, 'Despesas administrativas'),
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 9990,
        dataOperacao: hoje,
      ),
    )).single;
    final l = (await fin.detalhe(adm, id)).lancamento;
    final alteracao = AlteracaoLancamento(
      descricao: 'Internet fibra',
      categoriaId: l.categoriaId,
      classificacao: ClassificacaoDespesa.indireto,
      competencia: l.competencia,
    );
    expect(
      () => fin.alterar(gestor, id, alteracao),
      throwsA(isA<AcessoNegado>()),
    );
    await fin.alterar(adm, id, alteracao);
    final h = await fin.historico(adm, id);
    expect(
      h.any(
        (i) =>
            i.registro.campo == 'descricao' &&
            i.registro.valorNovo == 'Internet fibra',
      ),
      isTrue,
    );
  });

  test('recorrente: aluguel por 3 meses, cada mês um lançamento', () async {
    final ids = await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Aluguel',
        categoriaId: cat(TipoLancamento.despesa, 'Despesas administrativas'),
        subcategoriaId: cat(
          TipoLancamento.despesa,
          'Despesas administrativas',
          'Aluguel',
        ),
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 150000,
        dataOperacao: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 5),
        recorrenciaMeses: 3,
      ),
    );
    expect(ids, hasLength(3));
    final d = await fin.detalhe(adm, ids[1]);
    expect(d.lancamento.competencia, DateTime(2027, 1));
    expect(d.parcelas.single.vencimento, DateTime(2027, 1, 5));
    expect(d.recorrentes, hasLength(2));
    final r = await fin.resumo(adm, DateTime(2027, 2));
    expect(r.despesasCompetencia, 150000);
    expect(r.aPagarNoMes, 150000);
  });

  test(
    'despesa aguardando aprovação fica fora dos totais, mas visível',
    () async {
      final id = (await fin.registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'Combustível',
          categoriaId: cat(TipoLancamento.despesa, 'Deslocamento'),
          classificacao: ClassificacaoDespesa.indireto,
          valorTotal: 8000,
          dataOperacao: hoje,
        ),
      )).single;
      // Simula a despesa do técnico (Entrega F3).
      await (db.update(db.lancamentos)..where((l) => l.id.equals(id))).write(
        const LancamentosCompanion(aprovacao: Value('AGUARDANDO')),
      );
      var r = await fin.resumo(adm, DateTime(2026, 12));
      expect(r.despesasCompetencia, 0);
      expect(r.aguardandoAprovacao, 8000);
      expect(r.quantidadeAguardando, 1);
      expect(
        await fin.pesquisar(
          adm,
          const FiltroLancamentos(situacao: FiltroSituacao.aguardandoAprovacao),
        ),
        hasLength(1),
      );
      expect(
        () => fin.decidirAprovacao(gestor, id, aprovar: true),
        throwsA(isA<AcessoNegado>()),
      );
      await fin.decidirAprovacao(adm, id, aprovar: true);
      r = await fin.resumo(adm, DateTime(2026, 12));
      expect(r.despesasCompetencia, 8000);
      expect(r.aguardandoAprovacao, 0);
    },
  );

  test(
    'mensalidades do mês: prévia, dia de vencimento e sem duplicar',
    () async {
      final clientes = ServicoClientes(db, relogio: () => hoje);
      final ana = await clientes.criar(
        adm,
        const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo),
      );
      final bia = await clientes.criar(
        adm,
        const DadosCliente(nome: 'Bia', tipo: TipoCliente.fixo),
      );
      final caio = await clientes.criar(
        adm,
        const DadosCliente(nome: 'Caio', tipo: TipoCliente.avulso),
      );
      await clientes.criar(
        adm,
        const DadosCliente(nome: 'Sem valor', tipo: TipoCliente.fixo),
      );
      await clientes.reajustarMensalidade(
        adm,
        ana,
        valor: 250,
        vigenteDesde: DateTime(2026, 1, 1),
      );
      // Reajuste a partir de 15/02: em fevereiro vale o valor de 31/01... e
      // para Bia, que vence dia 31, em fevereiro o vencimento é 28/02.
      await clientes.reajustarMensalidade(
        adm,
        ana,
        valor: 280,
        vigenteDesde: DateTime(2027, 2, 15),
      );
      await clientes.reajustarMensalidade(
        adm,
        bia,
        valor: 199.9,
        vigenteDesde: DateTime(2026, 6, 1),
      );
      await clientes.reajustarMensalidade(
        adm,
        caio,
        valor: 100,
        vigenteDesde: DateTime(2026, 6, 1),
      );
      await clientes.definirDiaVencimento(adm, bia, 31);
      expect(
        () => clientes.definirDiaVencimento(adm, bia, 32),
        throwsA(isA<ErroRegra>()),
      );
      expect(
        () => clientes.definirDiaVencimento(tecnico, bia, 5),
        throwsA(isA<AcessoNegado>()),
      );

      final fev = await fin.previaMensalidades(adm, DateTime(2027, 2));
      expect(fev.map((p) => p.cliente.nome), ['Ana', 'Bia']); // sem avulso
      expect(fev[0].valor, 25000);
      expect(fev[0].vencimento, DateTime(2027, 2, 10));
      expect(fev[1].valor, 19990);
      expect(fev[1].vencimento, DateTime(2027, 2, 28));

      final mar = await fin.previaMensalidades(adm, DateTime(2027, 3));
      expect(mar[0].valor, 28000);

      // Gera só a da Ana; depois as duas: a da Ana não duplica.
      expect(await fin.gerarMensalidades(adm, DateTime(2027, 2), {ana}), 1);
      expect(
        await fin.gerarMensalidades(adm, DateTime(2027, 2), {ana, bia}),
        1,
      );
      expect(
        await fin.gerarMensalidades(adm, DateTime(2027, 2), {ana, bia}),
        0,
      );
      final previa = await fin.previaMensalidades(adm, DateTime(2027, 2));
      expect(previa.every((p) => p.jaGerada), isTrue);
      final linhas = await fin.pesquisar(
        adm,
        const FiltroLancamentos(tipo: TipoLancamento.receita),
      );
      expect(linhas, hasLength(2));
      expect(linhas.first.lancamento.origem, 'MENSALIDADE');
      expect(linhas.first.lancamento.descricao, 'Mensalidade 02/2027');
      expect(linhas.first.categoria, categoriaMensalidades);
      final r = await fin.resumo(adm, DateTime(2027, 2));
      expect(r.receitasCompetencia, 25000 + 19990);
      expect(r.aReceberNoMes, 25000 + 19990);
      expect(r.recebido, 0); // previsto não é recebido
      // Técnico não gera mensalidades.
      expect(
        () => fin.previaMensalidades(tecnico, DateTime(2027, 2)),
        throwsA(isA<AcessoNegado>()),
      );
    },
  );

  test('oferece gerar as mensalidades uma vez por mês', () async {
    final clientes = ServicoClientes(db);
    final c = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Mensalista', tipo: TipoCliente.fixo),
    );
    await clientes.reajustarMensalidade(
      adm,
      c,
      valor: 250,
      vigenteDesde: DateTime(2026),
    );
    expect(await fin.mensalidadesParaOferecer(tecnico), 0);
    expect(await fin.mensalidadesParaOferecer(adm), 1);
    // Já ofereceu neste mês: não pergunta de novo.
    expect(await fin.mensalidadesParaOferecer(adm), 0);
    hoje = DateTime(2027, 1, 2, 8);
    await fin.gerarMensalidades(adm, DateTime(2027), {c});
    expect(await fin.mensalidadesParaOferecer(adm), 0);
  });

  test('comprovantes ficam guardados e entram no histórico', () async {
    final id = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Cloro',
        categoriaId: cat(TipoLancamento.despesa, 'Produtos químicos'),
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 18000,
        dataOperacao: hoje,
      ),
    )).single;
    final cid = await fin.adicionarComprovante(
      adm,
      id,
      tipo: TipoComprovante.notaFiscal,
      nomeArquivo: r'C:\notas\nota 123.PDF',
      bytes: [1, 2, 3, 4],
    );
    final d = await fin.detalhe(adm, id);
    expect(d.comprovantes.single.id, cid);
    expect(d.comprovantes.single.extensao, 'pdf');
    expect(d.comprovantes.single.nomeOriginal, 'nota 123.PDF');
    expect(
      await fin.arquivoComprovante(d.comprovantes.single).exists(),
      isTrue,
    );
    expect(
      (await fin.historico(adm, id)).any((i) => i.descricao == 'Comprovante'),
      isTrue,
    );
    await fin.removerComprovante(adm, cid);
    expect((await fin.detalhe(adm, id)).comprovantes, isEmpty);
  });

  test('sugestões para preencher mais rápido', () async {
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Almoço do técnico',
        categoriaId: alimentacao,
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 3500,
        dataOperacao: hoje,
        formaPagamentoId: idFormaPadrao(TipoFormaPagamento.pix),
      ),
    );
    final u = await fin.ultimoParecido(adm, TipoLancamento.despesa, 'Almo');
    expect(u?.categoriaId, alimentacao);
    expect(u?.formaPagamentoId, idFormaPadrao(TipoFormaPagamento.pix));
    expect(await fin.descricoesUsadas(adm, TipoLancamento.despesa), [
      'Almoço do técnico',
    ]);
  });

  test('fornecedores: cadastro, pesquisa e documento único', () async {
    final forn = ServicoFornecedores(db);
    final id = await forn.criar(
      gestor,
      const DadosFornecedor(
        nome: 'Casa das Piscinas',
        documento: '11.222.333/0001-81',
        telefone: '(51) 99999-0000',
      ),
    );
    expect((await forn.fornecedor(adm, id)).codigo, 1);
    expect(
      () => forn.criar(
        adm,
        const DadosFornecedor(nome: 'Outro', documento: '11222333000181'),
      ),
      throwsA(isA<ErroRegra>()),
    );
    expect(
      () => forn.criar(tecnico, const DadosFornecedor(nome: 'X')),
      throwsA(isA<AcessoNegado>()),
    );
    expect((await forn.pesquisar(adm, texto: 'piscinas')), hasLength(1));
    expect((await forn.pesquisar(adm, texto: 'FOR-000001')), hasLength(1));
    await forn.alterar(
      adm,
      id,
      const DadosFornecedor(nome: 'Casa das Piscinas Ltda'),
    );
    await forn.arquivar(adm, id, true);
    expect(await forn.pesquisar(adm), isEmpty);
    expect(await forn.pesquisar(adm, incluirArquivados: true), hasLength(1));

    final lanc = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Bomba',
        categoriaId: materiais,
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 90000,
        dataOperacao: hoje,
        fornecedorId: id,
      ),
    )).single;
    final porFornecedor = await fin.pesquisar(
      adm,
      FiltroLancamentos(fornecedorId: id),
    );
    expect(porFornecedor.single.lancamento.id, lanc);
    expect(porFornecedor.single.fornecedor, 'Casa das Piscinas Ltda');
  });

  test('banco da versão 0.13 ganha o Financeiro sem perder dados', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Antigo', tipo: TipoCliente.fixo));
    await ServicoClientes(banco)
        .reajustarMensalidade(a, c, valor: 300, vigenteDesde: DateTime(2026));
    for (final t in [
      'pagamentos_fatura',
      'faturas_cartao',
      'cartoes_credito',
      'comprovantes_financeiros',
      'baixas',
      'lancamento_parcelas',
      'lancamentos',
      'fornecedores',
      'formas_pagamento',
      'categorias_financeiras',
      'contas_financeiras',
    ]) {
      await banco.customStatement('DROP TABLE $t');
    }
    await banco.customStatement(
      'ALTER TABLE clientes DROP COLUMN dia_vencimento',
    );
    await banco.customStatement('PRAGMA user_version = 9');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final f = ServicoFinanceiro(banco, relogio: () => DateTime(2026, 12, 11));
    final previa = await f.previaMensalidades(a, DateTime(2026, 12));
    expect(previa.single.cliente.nome, 'Antigo');
    expect(previa.single.valor, 30000);
    expect(previa.single.vencimento, DateTime(2026, 12, 10));
    expect(await f.formasPagamento(a), hasLength(6));
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });

  test('painel: mês a mês e resumo por categoria', () async {
    Future<void> lancar(
      TipoLancamento tipo,
      String cat,
      int valor,
      DateTime data, {
      String? sub,
      bool pago = true,
    }) => fin.registrar(
      adm,
      DadosLancamento(
        tipo: tipo,
        descricao: 'x',
        categoriaId: cat,
        subcategoriaId: sub,
        classificacao: tipo == TipoLancamento.despesa
            ? ClassificacaoDespesa.direto
            : null,
        valorTotal: valor,
        dataOperacao: data,
        pagoEm: pago ? data : null,
        contaId: idContaCaixa,
      ),
    );
    await lancar(
      TipoLancamento.receita,
      servicosExtras,
      100000,
      DateTime(2026, 11, 5),
    );
    await lancar(
      TipoLancamento.despesa,
      materiais,
      30000,
      DateTime(2026, 11, 6),
      sub: conexoes,
    );
    await lancar(
      TipoLancamento.despesa,
      materiais,
      20000,
      DateTime(2026, 12, 6),
    );
    await lancar(
      TipoLancamento.despesa,
      alimentacao,
      5000,
      DateTime(2026, 12, 7),
      pago: false,
    );
    await lancar(
      TipoLancamento.receita,
      servicosExtras,
      80000,
      DateTime(2026, 12, 2),
    );

    final meses = await fin.evolucaoMensal(adm, DateTime(2026, 12), meses: 3);
    expect(meses.map((m) => m.mes.month), [10, 11, 12]);
    expect(meses[1].receitas, 100000);
    expect(meses[1].despesas, 30000);
    expect(meses[2].despesas, 25000);
    expect(meses[2].pago, 20000);
    expect(meses[2].resultado, 55000);
    expect(meses[0].receitas, 0);

    final r = await fin.resumoPorCategoria(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
    );
    expect(r.totalDespesas, 25000);
    final mat = r.despesas.firstWhere(
      (l) => l.categoria == 'Materiais e peças',
    );
    expect(mat.total, 20000);
    expect(mat.anterior, 30000);
    expect(mat.quantidade, 1);
    expect(r.despesas.first.categoria, 'Materiais e peças');
    final novembro = await fin.resumoPorCategoria(
      adm,
      DateTime(2026, 11),
      DateTime(2026, 12),
    );
    final matNov = novembro.despesas.single;
    expect(matNov.subcategorias.single, ('Conexões hidráulicas', 30000));
    expect(r.receitas.single.anterior, 100000);
  });
}
