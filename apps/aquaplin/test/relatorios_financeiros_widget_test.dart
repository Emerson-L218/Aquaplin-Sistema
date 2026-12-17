import 'package:aquaplin/relatorios/tela_relatorios_financeiros.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

void main() {
  testWidgets('relatórios financeiros: abas, visão e planilha', (tester) async {
    String? planilha;
    final db = await abrirApp(
      tester,
      overrides: [
        salvarPlanilhaProvider.overrideWithValue((nome, csv) async {
          planilha = csv;
          return 'C:/teste/$nome';
        }),
      ],
    );
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final fin = ServicoFinanceiro(db);
      final hoje = DateTime.now();
      final cliente = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
      );
      Future<void> lancar(
        TipoLancamento t,
        String cat,
        int v, {
        bool pago = true,
        ClassificacaoDespesa? c,
      }) => fin.registrar(
        adm,
        DadosLancamento(
          tipo: t,
          descricao: 'Teste',
          categoriaId: idCategoriaPadrao(t, cat),
          classificacao: c,
          valorTotal: v,
          dataOperacao: DateTime(hoje.year, hoje.month, 1),
          clienteId: cliente,
          primeiroVencimento: DateTime(hoje.year, hoje.month, 1),
          pagoEm: pago ? DateTime(hoje.year, hoje.month, 1) : null,
          contaId: idContaCaixa,
          formaPagamentoId: idFormaPadrao(TipoFormaPagamento.pix),
        ),
      );
      await lancar(TipoLancamento.receita, categoriaMensalidades, 30000);
      await lancar(TipoLancamento.receita, 'Serviços extras', 45000);
      await lancar(
        TipoLancamento.despesa,
        'Produtos químicos',
        12000,
        c: ClassificacaoDespesa.direto,
      );
      await lancar(
        TipoLancamento.despesa,
        'Alimentação',
        5000,
        pago: false,
        c: ClassificacaoDespesa.indireto,
      );
    });
    await tester.tap(find.byKey(const ValueKey('menu.relatorios')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.relatorios.financeiro')),
    );
    await esperar(tester);
    final entradas = find.byKey(const ValueKey('relfin.entradas'));
    expect(tester.widget<Text>(entradas).data, 'R\$ 750,00');
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('relfin.saidas'))).data,
      'R\$ 170,00',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('relfin.resultado'))).data,
      'R\$ 580,00',
    );

    // Caixa: a despesa em aberto sai do total.
    await tocarEsperando(tester, find.text('Caixa'));
    await esperar(tester);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('relfin.saidas'))).data,
      'R\$ 120,00',
    );

    await tocarEsperando(tester, find.byKey(const ValueKey('relfin.exportar')));
    await esperar(tester);
    expect(planilha, contains('Mensalidades;Entrada;300,00'));

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('relfin.aba.cliente')),
    );
    await esperar(tester);
    expect(find.text('Ana Souza'), findsWidgets);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('relfin.aba.parcelas')),
    );
    await esperar(tester);
    expect(find.byKey(const ValueKey('relfin.parcelas.pagar')), findsOneWidget);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('relfin.aba.caixa')),
    );
    await esperar(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('relfin.caixa.final')))
          .data,
      'R\$ 630,00',
    );

    await tocarEsperando(tester, find.byKey(const ValueKey('relfin.aba.anos')));
    await esperar(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('relfin.anos.receitas')))
          .data,
      'R\$ 750,00',
    );
  });
}
