import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late DateTime agora;
  late ServicoEstoque estoque;
  late ServicoRelatorios relatorios;
  late String cliente;
  late String cloro;
  late String algicida;

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    agora = DateTime(2026, 1, 20, 9);
    estoque = ServicoEstoque(db, relogio: () => agora);
    relatorios = ServicoRelatorios(db, relogio: () => agora);
    cliente = await ServicoClientes(
      db,
    ).criar(gestor, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
    final produtos = ServicoProdutos(db);
    cloro = await produtos.cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'Marca',
        categoria: 'Cloro',
        nome: 'Cloro',
        unidade: 'kg',
      ),
    );
    algicida = await produtos.cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'Marca',
        categoria: 'Algicida',
        nome: 'Algicida',
        unidade: 'L',
      ),
    );
    // Cloro: 100 kg desde 01/01/2025; 2 kg por mês em 2025 e 3 kg em
    // janeiro/2026 (até o dia 20).
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      100,
      data: DateTime(2025, 1, 1, 8),
    );
    for (var m = 1; m <= 12; m++) {
      await estoque.registrarSaida(
        tecnico,
        cliente,
        cloro,
        MotivoMovimentacao.aplicacao,
        2,
        data: DateTime(2025, m, 10, 9),
      );
    }
    await estoque.registrarSaida(
      tecnico,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      3,
      data: DateTime(2026, 1, 15, 9),
    );
    // Algicida: começou em 15/10/2025, 1 L por mês, acabou.
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      algicida,
      3,
      data: DateTime(2025, 10, 15, 8),
    );
    for (final (m, q) in [(10, 0.5), (11, 1.0), (12, 1.5)]) {
      await estoque.registrarSaida(
        tecnico,
        cliente,
        algicida,
        MotivoMovimentacao.aplicacao,
        q,
        data: DateTime(2025, m, 20, 9),
      );
    }
  });
  tearDown(() => db.close());

  test(
    'comparativo: mês, 3, 6 e 12 meses com diferença e percentual',
    () async {
      final c = {
        for (final x in await relatorios.comparativo(adm, cloro)) x.periodo: x,
      };
      final mes = c[PeriodoComparacao.mesAtual]!;
      expect(mes.atual, 3);
      expect(mes.anterior, 2);
      expect(mes.diferenca, 1);
      expect(mes.percentual, 50);

      final tres = c[PeriodoComparacao.tresMeses]!;
      expect(tres.atual, 7); // nov + dez + jan
      expect(tres.anterior, 6); // ago a out
      expect(tres.percentual, closeTo(16.667, 0.001));
      expect(tres.mediaMensal, closeTo(2.333, 0.001));

      final seis = c[PeriodoComparacao.seisMeses]!;
      expect(seis.atual, 13);
      expect(seis.anterior, 12);

      // Os 12 meses anteriores começam antes dos dados: sem comparação.
      final ano = c[PeriodoComparacao.anual]!;
      expect(ano.atual, 25);
      expect(ano.anterior, isNull);
      expect(ano.diferenca, isNull);
      expect(ano.percentual, isNull);
    },
  );

  test('sem dados suficientes não inventa comparação', () async {
    final c = {
      for (final x in await relatorios.comparativo(adm, algicida)) x.periodo: x,
    };
    // Dados desde 15/10/2025: o mês atual e o anterior estão cobertos...
    expect(c[PeriodoComparacao.mesAtual]!.atual, 0);
    expect(c[PeriodoComparacao.mesAtual]!.anterior, 1.5);
    expect(c[PeriodoComparacao.mesAtual]!.percentual, -100);
    // ...mas 3 meses atrás (novembro) e o período anterior (agosto) não.
    expect(c[PeriodoComparacao.tresMeses]!.atual, 2.5);
    expect(c[PeriodoComparacao.tresMeses]!.anterior, isNull);
    expect(c[PeriodoComparacao.seisMeses]!.atual, isNull);
    expect(c[PeriodoComparacao.anual]!.atual, isNull);
  });

  test('relatório: ranking, meses, média, variação e reposição', () async {
    final r = await relatorios.consumo(adm);
    expect(r.meses.first, const Mes(2025, 2));
    expect(r.meses.last, const Mes(2026, 1));
    expect(r.produtos.map((p) => p.produto.produto.nome), [
      'Cloro',
      'Algicida',
    ]);
    final c = r.produtos.first;
    expect(c.mensal.length, 12);
    expect(c.total12Meses, 25);
    expect(c.mediaMensal, 2); // fev a dez/2025 (jan/2026 ainda não acabou)
    expect(c.variacao, 0);

    final a = r.produtos.last;
    // Outubro começou no dia 15: aparece no gráfico, mas não na média.
    expect(a.mensal.keys.first, const Mes(2025, 10));
    expect(a.mesesCompletos.map((e) => e.key), [
      const Mes(2025, 11),
      const Mes(2025, 12),
    ]);
    expect(a.mediaMensal, 1.25);
    expect(a.mesMaior!.key, const Mes(2025, 12));
    expect(a.mesMenor!.key, const Mes(2025, 11));
    expect(a.variacao, isNull, reason: 'menos de 3 meses inteiros');

    expect(r.reposicoes.map((x) => x.linha.produto.produto.nome), ['Algicida']);
  });

  test('saída estornada não conta como consumo', () async {
    final s = await estoque.registrarSaida(
      tecnico,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      10,
      data: DateTime(2026, 1, 16, 9),
    );
    await estoque.estornar(adm, s.movimentacaoId, 'lançado errado');
    final mes = (await relatorios.comparativo(adm, cloro)).first;
    expect(mes.atual, 3);
  });

  test('filtro por cliente', () async {
    final outro = await ServicoClientes(db)
        .criar(gestor, const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo));
    final r = await relatorios.consumo(adm, clienteId: outro);
    expect(r.produtos, isEmpty);
    expect(await relatorios.clientesComEstoque(adm), hasLength(1));
  });

  test('gestor e técnico não veem relatórios de consumo', () async {
    for (final u in [gestor, tecnico]) {
      expect(() => relatorios.consumo(u), throwsA(isA<AcessoNegado>()));
      expect(
        () => relatorios.comparativo(u, cloro),
        throwsA(isA<AcessoNegado>()),
      );
    }
  });
}
