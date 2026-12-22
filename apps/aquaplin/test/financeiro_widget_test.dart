import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

Future<void> abrirMenuFinanceiro(WidgetTester tester, String item) async {
  await tester.tap(find.byKey(const ValueKey('menu.financeiro')));
  await tester.pumpAndSettle();
  await tocarEsperando(tester, find.byKey(ValueKey('menu.financeiro.$item')));
}

Future<String> adminId(AquaplinDb db) async =>
    (await db.select(db.usuarios).get()).single.id;

void main() {
  testWidgets('menu Financeiro tem as oito telas', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.financeiro')));
    await tester.pumpAndSettle();
    for (final i in [
      'painel',
      'lancamentos',
      'cartoes',
      'extratos',
      'conciliacao',
      'mensalidades',
      'fornecedores',
      'cadastros',
    ]) {
      expect(find.byKey(ValueKey('menu.financeiro.$i')), findsOneWidget);
    }
  });

  testWidgets('lança despesa manual: aparece na coluna Saídas', (tester) async {
    final db = await abrirApp(tester);
    await abrirMenuFinanceiro(tester, 'lancamentos');
    expect(find.text('Nenhum lançamento neste filtro.'), findsOneWidget);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamentos.despesa')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.descricao')),
      'Almoço do técnico',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.valor')),
      '35,00',
    );
    await tester.tap(find.byKey(const ValueKey('lancamento.categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentação').last);
    await tester.pumpAndSettle();
    // A categoria já sugere a classificação (custo indireto).
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('lancamento.classificacao.INDIRETO')),
    );
    expect(chip.selected, isTrue);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.salvar')),
    );
    await esperar(tester);

    expect(find.text('Almoço do técnico'), findsOneWidget);
    expect(find.text('35,00'), findsOneWidget);
    final l = (await tester.runAsync(
      () => db.select(db.lancamentos).getSingle(),
    ))!;
    expect(l.valorTotal, 3500);
    expect(l.classificacao, 'INDIRETO');
    expect(l.origem, 'MANUAL');

    // Abre o detalhe (rastreabilidade) e fecha.
    await tocarEsperando(tester, find.text('Almoço do técnico'));
    expect(
      find.textContaining('Por que este lançamento existe'),
      findsOneWidget,
    );
    expect(find.text('Custo indireto'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('detalhe.fechar')));
  });

  testWidgets('parcelado mostra a divisão antes de lançar', (tester) async {
    await abrirApp(tester);
    await abrirMenuFinanceiro(tester, 'lancamentos');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamentos.despesa')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.valor')),
      '1.000,00',
    );
    await tester.tap(find.text('Parcelado'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.parcelas')),
      '3',
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('2× de R\$ 333,33 + 1× de R\$ 333,34'),
      findsOneWidget,
    );
  });

  testWidgets('painel e geração das mensalidades do mês', (tester) async {
    final db = await abrirApp(tester);
    final adm = await adminId(db);
    await tester.runAsync(() async {
      final c = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Ana Piscinas', tipo: TipoCliente.fixo),
      );
      await ServicoClientes(
        db,
      ).reajustarMensalidade(adm, c, valor: 280, vigenteDesde: DateTime(2020));
    });
    await abrirMenuFinanceiro(tester, 'mensalidades');
    await esperar(tester);
    expect(find.text('Gerar faturas do mês (1)'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('faturas.gerar')));
    await esperar(tester);
    expect(find.textContaining('Ana Piscinas'), findsOneWidget);
    expect(find.text('R\$ 280,00'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('faturas.gerarEmitir')),
    );
    await esperar(tester);
    expect(find.text('Ana Piscinas'), findsOneWidget);
    // Gerar de novo não repete.
    await tocarEsperando(tester, find.byKey(const ValueKey('faturas.gerar')));
    await esperar(tester);
    expect(find.textContaining('já gerada'), findsOneWidget);
    await tocarEsperando(tester, find.text('Voltar'));

    await abrirMenuFinanceiro(tester, 'painel');
    await esperar(tester);
    final receitas = tester.widget<Text>(
      find.byKey(const ValueKey('painel.receitasCompetencia')),
    );
    expect(receitas.data, 'R\$ 280,00');
    final recebido = tester.widget<Text>(
      find.byKey(const ValueKey('painel.recebido')),
    );
    expect(recebido.data, 'R\$ 0,00'); // previsto não é recebido

    // Mês a mês e resumo por categoria.
    expect(
      find.byKey(ValueKey('painel.mes.${mesAno(DateTime.now())}')),
      findsOneWidget,
    );
    final categoria = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('painel.categoria.'),
    );
    expect(categoria, findsOneWidget);
    await tester.ensureVisible(find.text('3 meses'));
    await tocarEsperando(tester, find.text('3 meses'));
    await esperar(tester);
    expect(categoria, findsOneWidget);
    expect(find.text('novo'), findsOneWidget); // não havia no período anterior
  });

  testWidgets('fornecedores: cadastro pela tela', (tester) async {
    await abrirApp(tester);
    await abrirMenuFinanceiro(tester, 'fornecedores');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('fornecedores.novo')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('fornecedor.nome')),
      'Casa das Piscinas',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('fornecedor.salvar')),
    );
    await esperar(tester);
    expect(find.text('Casa das Piscinas'), findsOneWidget);
    expect(find.textContaining('FOR-000001'), findsOneWidget);
  });

  testWidgets('cadastros: contas, categorias e formas', (tester) async {
    await abrirApp(tester);
    await abrirMenuFinanceiro(tester, 'cadastros');
    await esperar(tester);
    expect(find.text('Caixa (dinheiro)'), findsOneWidget);
    await tester.tap(find.text('Categorias de despesa'));
    await tester.pumpAndSettle();
    expect(find.text('Deslocamento'), findsOneWidget);
    expect(find.text('Combustível'), findsOneWidget);
  });

  testWidgets('painel oferece gerar as mensalidades na 1ª abertura do mês', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    final adm = await adminId(db);
    await tester.runAsync(() async {
      final c = await ServicoClientes(
        db,
      ).criar(adm, const DadosCliente(nome: 'Bruno', tipo: TipoCliente.fixo));
      await ServicoClientes(
        db,
      ).reajustarMensalidade(adm, c, valor: 200, vigenteDesde: DateTime(2020));
    });
    await abrirMenuFinanceiro(tester, 'painel');
    await esperar(tester);
    expect(find.textContaining('Falta gerar a fatura'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('painel.oferta.ver')),
    );
    expect(find.byKey(const ValueKey('faturas.gerar')), findsOneWidget);
    // Na segunda vez no mesmo mês não pergunta de novo.
    await abrirMenuFinanceiro(tester, 'painel');
    await esperar(tester);
    expect(find.textContaining('Falta gerar a fatura'), findsNothing);
  });

  testWidgets('cartão: cadastro, compra em 3x, fatura e pagamento', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await abrirMenuFinanceiro(tester, 'cartoes');
    expect(find.textContaining('Nenhum cartão cadastrado'), findsOneWidget);

    await tocarEsperando(tester, find.byKey(const ValueKey('cartoes.novo')));
    await tester.enterText(
      find.byKey(const ValueKey('cartao.nome')),
      'Cartão empresa',
    );
    await tester.enterText(find.byKey(const ValueKey('cartao.final')), '4321');
    await tester.enterText(find.byKey(const ValueKey('cartao.fecha')), '5');
    await tester.enterText(find.byKey(const ValueKey('cartao.vence')), '12');
    await tocarEsperando(tester, find.byKey(const ValueKey('cartao.salvar')));
    await esperar(tester);
    expect(find.textContaining('Cartão empresa · final 4321'), findsOneWidget);

    await tocarEsperando(tester, find.byKey(const ValueKey('cartoes.compra')));
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.descricao')),
      'Bomba nova',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.valor')),
      '1.200,00',
    );
    await tester.tap(find.byKey(const ValueKey('lancamento.categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Materiais e peças').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.parcelasCartao')),
      '3',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('lancamento.previaCartao')),
      findsOneWidget,
    );
    expect(find.textContaining('3× de R\$ 400,00'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.salvar')),
    );
    await esperar(tester);

    final l = (await tester.runAsync(
      () => db.select(db.lancamentos).getSingle(),
    ))!;
    expect(l.cartaoId, isNotNull);
    final parcelas = (await tester.runAsync(
      () => db.select(db.lancamentoParcelas).get(),
    ))!;
    expect(parcelas.map((p) => p.valor), [40000, 40000, 40000]);
    expect(parcelas.every((p) => p.faturaId != null), isTrue);
    expect(find.byKey(const ValueKey('cartoes.faturas')), findsOneWidget);

    // Paga a primeira fatura que já pode ser paga (a mais antiga).
    final pagar = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('cartoes.pagar.'),
    );
    if (pagar.evaluate().isNotEmpty) {
      await tocarEsperando(tester, pagar.first);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('pagarFatura.confirmar')),
      );
      await esperar(tester);
      final qtd = (await tester.runAsync(
        () => db.select(db.lancamentos).get(),
      ))!.length;
      expect(qtd, 1); // pagar a fatura não cria despesa nova
      final pagamentos = (await tester.runAsync(
        () => db.select(db.pagamentosFatura).get(),
      ))!;
      expect(pagamentos.single.valor, 40000);
    }
  });

  testWidgets('lançar parecido e pagar direto na lista', (tester) async {
    final db = await abrirApp(tester);
    final adm = await adminId(db);
    await tester.runAsync(
      () => ServicoFinanceiro(db).registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'Combustível',
          categoriaId: idCategoriaPadrao(
            TipoLancamento.despesa,
            'Deslocamento',
          ),
          classificacao: ClassificacaoDespesa.indireto,
          valorTotal: 15000,
          dataOperacao: DateTime.now(),
        ),
      ),
    );
    await abrirMenuFinanceiro(tester, 'lancamentos');
    await esperar(tester);
    final linha = (await tester.runAsync(
      () => db.select(db.lancamentoParcelas).getSingle(),
    ))!;
    await tocarEsperando(
      tester,
      find.byKey(ValueKey('lancamentos.quitar.${linha.id}')),
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('baixa.salvar')));
    await esperar(tester);
    final paga = (await tester.runAsync(
      () => db.select(db.lancamentoParcelas).getSingle(),
    ))!;
    expect(paga.valorPago, 15000);

    await tocarEsperando(tester, find.text('Combustível'));
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('detalhe.parecido')),
    );
    expect(find.textContaining('Copiado de LAN-'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.salvar')),
    );
    await esperar(tester);
    final todos = (await tester.runAsync(
      () => db.select(db.lancamentos).get(),
    ))!;
    expect(todos, hasLength(2));
    expect(todos.map((l) => l.valorTotal).toSet(), {15000});
  });

  testWidgets('despesa dividida entre duas OS em partes iguais', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final tipo = (await ServicoAtendimentos(db).tipos(adm))
          .firstWhere((t) => t.nome == 'Limpeza')
          .id;
      for (final nome in ['Ana', 'Bruno']) {
        final c = await ServicoClientes(db)
            .criar(adm, DadosCliente(nome: nome, tipo: TipoCliente.fixo));
        await ServicoAtendimentos(db).registrar(
          adm,
          c,
          DadosServico(
            tipoId: tipo,
            natureza: NaturezaServico.rotina,
            data: DateTime(2026, 12, 11),
          ),
        );
      }
    });
    await abrirMenuFinanceiro(tester, 'lancamentos');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamentos.despesa')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.descricao')),
      'Tubos e conexões',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.valor')),
      '300,00',
    );
    await tester.tap(find.byKey(const ValueKey('lancamento.categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Materiais e peças').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('lancamento.dividir')),
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.dividir')),
    );
    for (final (i, nome) in [(0, 'Ana'), (1, 'Bruno')]) {
      final campo = find.descendant(
        of: find.byKey(ValueKey('lancamento.rateio.os.$i')),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(campo);
      await tester.enterText(campo, nome);
      await esperar(tester);
      await tocarEsperando(tester, find.textContaining('· $nome ·').last);
    }
    await tester.ensureVisible(
      find.byKey(const ValueKey('lancamento.rateio.igual')),
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.rateio.igual')),
    );
    expect(find.text('150,00'), findsNWidgets(2));
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.salvar')),
    );
    await esperar(tester);
    final rateios = (await tester.runAsync(
      () => db.select(db.lancamentoRateios).get(),
    ))!;
    expect(rateios.map((r) => r.valor), [15000, 15000]);

    // O detalhe mostra a divisão.
    await tocarEsperando(tester, find.text('Tubos e conexões'));
    expect(find.text('Dividido entre 2 Ordens de Serviço'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('detalhe.fechar')));
  });
}
