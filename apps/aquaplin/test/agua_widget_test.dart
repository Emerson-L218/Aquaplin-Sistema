import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirAba, abrirApp, esperar, tocarEsperando;

void main() {
  testWidgets('aba Água: medição com cores, sugestão e aplicação', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    late String cliente;
    late String barrilha;
    await tester.runAsync(() async {
      final adm = await adminId(db);
      cliente = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Carla Lima', tipo: TipoCliente.fixo),
      );
      await ServicoPiscinas(db).criar(
        adm,
        cliente,
        const DadosPiscina(
          identificacao: 'Principal',
          medidas: MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: 8,
            largura: 4,
            profundidadeMinima: 1.25,
            profundidadeMaxima: 1.25,
          ),
        ),
      );
      final produtos = ServicoProdutos(db);
      barrilha = await produtos.cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Hidroazul',
          categoria: 'Químicos',
          nome: 'Barrilha',
          unidade: 'kg',
        ),
      );
      // 0,1 kg a cada 10 m³ sobe o pH em 0,2.
      await produtos.definirCorrecao(
        adm,
        barrilha,
        parametro: 'PH',
        dosePorM3: 0.01,
        efeito: 0.2,
      );
      await ServicoEstoque(db)
          .registrarEstoqueInicial(adm, cliente, barrilha, 3);
      // Medição anterior (para "repetir a última").
      await ServicoAgua(db).registrar(
        adm,
        cliente,
        DadosMedicao(
          data: DateTime.now().subtract(const Duration(days: 7)),
          ph: 7.4,
          cloroLivre: 2,
          alcalinidade: 100,
          aspecto: AspectoAgua.cristalina,
        ),
      );
    });

    await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.cadastro.clientes')),
    );
    await tocarEsperando(tester, find.text('Carla Lima'));
    await esperar(tester);
    await abrirAba(tester, 'agua');
    await esperar(tester);
    expect(find.text('Medições (1)'), findsOneWidget);

    await tocarEsperando(tester, find.byKey(const ValueKey('agua.nova')));
    await esperar(tester);
    // Última medição aparece e pode ser repetida.
    expect(find.textContaining('Última medição'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.repetir')));
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('agua.valor.ALCALINIDADE')),
          )
          .controller!
          .text,
      '100',
    );
    // pH baixo: vermelho; cloro total maior que o livre mostra o combinado.
    await tester.enterText(find.byKey(const ValueKey('agua.valor.PH')), '6,8');
    await tester.enterText(
      find.byKey(const ValueKey('agua.valor.CLORO_TOTAL')),
      '2,5',
    );
    await tester.pump();
    expect(find.text('Fora da faixa · ideal 7,2 a 7,6'), findsOneWidget);
    expect(find.textContaining('Cloro combinado: 0,5 ppm'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.salvar')));
    await esperar(tester);

    // Sugestão: 40 m³, pH 6,8 → 7,4 = 0,6 / 0,2 × 0,01 × 40 = 1,2 kg.
    expect(find.text('Medição guardada'), findsOneWidget);
    expect(find.text('Barrilha: 1,2 kg'), findsOneWidget);
    expect(find.text('O cliente tem 3 kg em casa'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('agua.aplicar.Barrilha')),
    );
    await esperar(tester);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('lancamento.quantidade')),
          )
          .controller!
          .text,
      '1,2',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.gravar')),
    );
    await esperar(tester);
    expect(find.text('Aplicado'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.concluir')));
    await esperar(tester);
    expect(find.text('Medições (2)'), findsOneWidget);

    final saldo = await tester.runAsync(
      () async =>
          ServicoEstoque(db).saldo(await adminId(db), cliente, barrilha),
    );
    expect(saldo, closeTo(1.8, 1e-9));
  });
}
