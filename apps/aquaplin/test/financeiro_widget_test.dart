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
  testWidgets('menu Financeiro tem as cinco telas', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.financeiro')));
    await tester.pumpAndSettle();
    for (final i in [
      'painel',
      'lancamentos',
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
    expect(find.textContaining('Ana Piscinas'), findsOneWidget);
    expect(find.text('R\$ 280,00'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('mensalidades.gerar')),
    );
    await esperar(tester);
    expect(find.textContaining('já gerada'), findsOneWidget);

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
}
