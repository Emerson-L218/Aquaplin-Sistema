import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String tecnico;
  late ServicoFinanceiro fin;
  late Directory pasta;
  late String ana;
  late String bruno;
  late String limpeza;
  final hoje = DateTime(2026, 12, 15, 10);

  String cat(TipoLancamento t, String nome, [String? sub]) =>
      idCategoriaPadrao(t, nome, sub);
  final mensalidades = cat(TipoLancamento.receita, categoriaMensalidades);
  final extras = cat(TipoLancamento.receita, 'Serviços extras');
  final orcamentos = cat(TipoLancamento.receita, 'Orçamentos aprovados');
  final quimicos = cat(TipoLancamento.despesa, 'Produtos químicos');
  final alimentacao = cat(TipoLancamento.despesa, 'Alimentação');
  final adminis = cat(TipoLancamento.despesa, 'Despesas administrativas');

  Future<String> os(String cliente, {String? tecnicoId}) async =>
      (await ServicoAtendimentos(db).registrar(
        adm,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.extra,
          data: DateTime(2026, 12, 10),
          tecnicoId: tecnicoId,
        ),
      )).servicoId;

  Future<void> lancar(
    TipoLancamento tipo,
    String categoria,
    int valor,
    DateTime data, {
    ClassificacaoDespesa? classe,
    String? cliente,
    String? servico,
    String? fornecedor,
    String? responsavel,
    OrigemLancamento origem = OrigemLancamento.manual,
    bool pago = true,
    int parcelas = 1,
  }) async {
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: tipo,
        descricao: 'Teste $valor',
        categoriaId: categoria,
        classificacao: tipo == TipoLancamento.despesa
            ? classe ?? ClassificacaoDespesa.indireto
            : null,
        valorTotal: valor,
        dataOperacao: data,
        clienteId: cliente,
        servicoId: servico,
        fornecedorId: fornecedor,
        responsavelId: responsavel,
        origem: origem,
        parcelas: parcelas,
        primeiroVencimento: data,
        pagoEm: pago ? data : null,
        contaId: idContaCaixa,
        formaPagamentoId: idFormaPadrao(TipoFormaPagamento.pix),
      ),
    );
  }

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    pasta = await Directory.systemTemp.createTemp('aquaplin_rel_');
    fin = ServicoFinanceiro(db, pastaAnexos: pasta.path, relogio: () => hoje);
    ana = await ServicoClientes(
      db,
    ).criar(adm, const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo));
    bruno = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Bruno Lima', tipo: TipoCliente.fixo),
    );
    limpeza = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
  });
  tearDown(() async {
    await db.close();
    await pasta.delete(recursive: true);
  });

  test('entradas e saídas por grupo, com o mês anterior', () async {
    final dez = DateTime(2026, 12, 5);
    await lancar(
      TipoLancamento.receita,
      mensalidades,
      30000,
      dez,
      cliente: ana,
    );
    await lancar(
      TipoLancamento.receita,
      mensalidades,
      25000,
      DateTime(2026, 11, 5),
      cliente: ana,
    );
    await lancar(TipoLancamento.receita, extras, 45000, dez, cliente: bruno);
    await lancar(TipoLancamento.receita, orcamentos, 155000, dez);
    await lancar(
      TipoLancamento.despesa,
      quimicos,
      12000,
      dez,
      classe: ClassificacaoDespesa.direto,
    );
    await lancar(TipoLancamento.despesa, alimentacao, 3000, dez);
    await lancar(TipoLancamento.despesa, adminis, 9900, dez);
    await lancar(
      TipoLancamento.despesa,
      alimentacao,
      2500,
      dez,
      origem: OrigemLancamento.tecnico,
    );
    await lancar(
      TipoLancamento.despesa,
      quimicos,
      50000,
      dez,
      classe: ClassificacaoDespesa.investimento,
    );

    final r = await fin.entradasESaidas(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
    );
    int e(String n) => r.entradas.firstWhere((g) => g.nome == n).valor;
    int s(String n) => r.saidas.firstWhere((g) => g.nome == n).valor;
    expect(e('Mensalidades'), 30000);
    expect(
      r.entradas.firstWhere((g) => g.nome == 'Mensalidades').anterior,
      25000,
    );
    expect(e('Serviços extras'), 45000);
    expect(e('Orçamentos executados'), 155000);
    expect(e('Vendas'), 0);
    expect(r.totalEntradas, 230000);
    expect(s('Custos diretos'), 12000);
    expect(s('Custos indiretos'), 3000);
    expect(s('Despesas administrativas'), 9900);
    expect(s('Despesas dos técnicos'), 2500);
    expect(s('Investimentos'), 50000);
    expect(r.totalSaidas, 77400);
    expect(r.resultado, 152600);
    expect(
      r.porClassificacao[ClassificacaoDespesa.indireto],
      3000 + 9900 + 2500,
    );
    expect(r.resultadoAnterior, 25000);

    // Caixa: uma receita em aberto não entra.
    await lancar(TipoLancamento.receita, extras, 10000, dez, pago: false);
    final comp = await fin.entradasESaidas(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
    );
    final caixa = await fin.entradasESaidas(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
      visao: VisaoFinanceira.caixa,
    );
    expect(comp.totalEntradas, 240000);
    expect(caixa.totalEntradas, 230000);
  });

  test('despesa do técnico aguardando aprovação fica à parte', () async {
    final osA = await os(ana, tecnicoId: tecnico);
    await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Cloro emergência',
        categoriaId: quimicos,
        valor: 4000,
        data: DateTime(2026, 12, 10),
        servicoId: osA,
        forma: TipoFormaPagamento.dinheiro,
      ),
    );
    final r = await fin.entradasESaidas(
      adm,
      DateTime(2026, 12),
      DateTime(2027),
    );
    expect(r.totalSaidas, 0);
    expect(r.aguardandoAprovacao, 4000);
    expect(r.quantidadeAguardando, 1);
  });

  test(
    'por técnico, cliente, fornecedor e categoria; resultado por OS',
    () async {
      final fornecedor = await ServicoFornecedores(db)
          .criar(adm, const DadosFornecedor(nome: 'Casa da Piscina'));
      final osA = await os(ana, tecnicoId: tecnico);
      final osB = await os(bruno);
      final dez = DateTime(2026, 12, 10);
      await lancar(TipoLancamento.receita, extras, 60000, dez, servico: osA);
      await lancar(
        TipoLancamento.despesa,
        quimicos,
        15000,
        dez,
        servico: osA,
        fornecedor: fornecedor,
        classe: ClassificacaoDespesa.direto,
      );
      await lancar(
        TipoLancamento.despesa,
        alimentacao,
        2000,
        dez,
        servico: osA,
      );
      await lancar(TipoLancamento.receita, extras, 20000, dez, servico: osB);
      await lancar(
        TipoLancamento.despesa,
        quimicos,
        25000,
        dez,
        servico: osB,
        classe: ClassificacaoDespesa.direto,
      );
      final ini = DateTime(2026, 12);
      final fim = DateTime(2027);

      final porOs = await fin.resultadoPorOs(adm, ini, fim);
      expect(porOs.map((o) => o.servicoId), [osA, osB]);
      expect(porOs.first.resultado, 45000);
      expect(porOs.first.outrosCustos, 2000);
      expect(porOs.first.cliente, 'Ana Souza');
      expect(porOs.last.resultado, -5000);

      final tec = await fin.agrupar(
        adm,
        ini,
        fim,
        AgrupamentoFinanceiro.tecnico,
      );
      expect(tec.map((l) => l.despesas), [25000, 17000]);

      final cli = await fin.agrupar(
        adm,
        ini,
        fim,
        AgrupamentoFinanceiro.cliente,
      );
      expect(cli.first.nome, 'Ana Souza');
      expect(cli.first.resultado, 43000);
      expect(cli.last.resultado, -5000);

      final forn = await fin.agrupar(
        adm,
        ini,
        fim,
        AgrupamentoFinanceiro.fornecedor,
      );
      expect(forn.first.nome, '(sem fornecedor)');
      expect(
        forn.firstWhere((l) => l.nome == 'Casa da Piscina').despesas,
        15000,
      );

      final cats = await fin.agrupar(
        adm,
        ini,
        fim,
        AgrupamentoFinanceiro.categoria,
      );
      expect(cats.first.nome, 'Produtos químicos');
      expect(cats.first.despesas, 40000);
      expect(cats.first.diretos, 40000);
    },
  );

  test('parcelas futuras e vencidas', () async {
    // Compra de R$ 1.200,00 em 3x (dez, jan, fev), nada pago.
    await lancar(
      TipoLancamento.despesa,
      quimicos,
      120000,
      DateTime(2026, 12, 20),
      pago: false,
      parcelas: 3,
    );
    // Receita vencida em novembro.
    await lancar(
      TipoLancamento.receita,
      extras,
      30000,
      DateTime(2026, 11, 20),
      pago: false,
    );
    final p = await fin.parcelasFuturas(adm, meses: 4);
    expect(p.vencidasReceber, 30000);
    expect(p.vencidasPagar, 0);
    expect(p.meses.map((m) => m.aPagar), [40000, 40000, 40000, 0]);
    expect(p.meses.first.aPagarParcelado, 40000);
    expect(p.totalPagar, 120000);
  });

  test('fluxo de caixa: realizado dia a dia e previsto à parte', () async {
    await lancar(TipoLancamento.receita, extras, 50000, DateTime(2026, 11, 28));
    await lancar(TipoLancamento.receita, extras, 30000, DateTime(2026, 12, 3));
    await lancar(TipoLancamento.despesa, quimicos, 8000, DateTime(2026, 12, 3));
    await lancar(TipoLancamento.despesa, quimicos, 2000, DateTime(2026, 12, 9));
    await lancar(
      TipoLancamento.receita,
      extras,
      40000,
      DateTime(2026, 12, 20),
      pago: false,
    );
    final f = await fin.fluxoDeCaixa(adm, DateTime(2026, 12), DateTime(2027));
    expect(f.saldoInicial, 50000);
    expect(f.dias.map((d) => d.saldo), [72000, 70000]);
    expect(f.entradas, 30000);
    expect(f.saidas, 10000);
    expect(f.saldoFinal, 70000);
    expect(f.previstoEntradas, 40000);
    expect(f.saldoPrevisto, 110000);
  });

  test('comparativo do ano com o anterior e planilha', () async {
    await lancar(TipoLancamento.receita, extras, 10000, DateTime(2025, 3, 5));
    await lancar(TipoLancamento.receita, extras, 15000, DateTime(2026, 3, 5));
    final (atual, anterior) = await fin.comparativoAnual(adm, 2026);
    expect(atual, hasLength(12));
    expect(atual[2].receitas, 15000);
    expect(anterior[2].receitas, 10000);
    expect(anterior[2].mes, DateTime(2025, 3));

    expect(
      csvRelatorio([
        ['Grupo', 'Valor'],
        ['Mensalidades; extras', reaisDePlanilha(123456)],
      ]),
      'Grupo;Valor\r\n"Mensalidades; extras";1234,56',
    );
    await expectLater(
      fin.entradasESaidas(tecnico, DateTime(2026, 12), DateTime(2027)),
      throwsA(isA<AcessoNegado>()),
    );
  });
}
