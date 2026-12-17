import 'dart:convert';

import 'package:aquaplin/estoque/tela_estoque_empresa.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

/// NF-e de exemplo (só os campos que o sistema lê).
const nfeTesteWidget = '''<?xml version="1.0" encoding="UTF-8"?>
<nfeProc xmlns="http://www.portalfiscal.inf.br/nfe"><NFe><infNFe Id="NFe35261211222333000181550010000012341000012345">
<ide><nNF>1234</nNF><dhEmi>2026-12-05T10:30:00-03:00</dhEmi></ide>
<emit><CNPJ>11222333000181</CNPJ><xNome>DISTRIBUIDORA AGUA LIMPA LTDA</xNome><xFant>Água Limpa</xFant></emit>
<det nItem="1"><prod><xProd>CLORO GRANULADO HIDROAZUL 10KG</xProd><uCom>BD</uCom><qCom>2</qCom><vUnCom>250.00</vUnCom><vProd>500.00</vProd></prod></det>
<det nItem="2"><prod><xProd>ALGICIDA MANUTENCAO GENCO 1L</xProd><uCom>UN</uCom><qCom>5</qCom><vUnCom>30.00</vUnCom><vProd>150.00</vProd></prod></det>
<total><ICMSTot><vNF>670.00</vNF></ICMSTot></total>
<cobr><dup><nDup>001</nDup><dVenc>2027-01-05</dVenc><vDup>335.00</vDup></dup><dup><nDup>002</nDup><dVenc>2027-02-05</dVenc><vDup>335.00</vDup></dup></cobr>
</infNFe></NFe></nfeProc>''';

Future<void> abrirEstoqueEmpresa(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('menu.produtos')));
  await tester.pumpAndSettle();
  await tocarEsperando(
    tester,
    find.byKey(const ValueKey('menu.produtos.empresa')),
  );
  await esperar(tester);
}

void main() {
  testWidgets('compra pelo XML da nota: despesa + depósito, e ajuste', (
    tester,
  ) async {
    final db = await abrirApp(
      tester,
      overrides: [
        escolherNfeProvider.overrideWithValue(
          () async => utf8.encode(nfeTesteWidget),
        ),
      ],
    );
    late String cloro;
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final produtos = ServicoProdutos(db);
      cloro = await produtos.cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Hidroazul',
          categoria: 'Cloro',
          nome: 'Cloro granulado',
          unidade: 'kg',
        ),
      );
      await produtos.cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Genco',
          categoria: 'Algicida',
          nome: 'Algicida manutenção',
          unidade: 'L',
        ),
      );
    });
    await abrirEstoqueEmpresa(tester);
    expect(find.textContaining('Nenhum produto no depósito'), findsOneWidget);

    await tocarEsperando(tester, find.byKey(const ValueKey('empresa.xml')));
    await esperar(tester);
    expect(find.text('Compra pela nota fiscal 1234'), findsOneWidget);
    // Produtos sugeridos pelo nome e boletos da nota.
    expect(find.text('Cloro granulado – Hidroazul'), findsOneWidget);
    expect(find.text('Algicida manutenção – Genco'), findsOneWidget);
    expect(find.byKey(const ValueKey('compra.boletos')), findsOneWidget);
    // 2 baldes de 10 kg = 20 kg a R$ 25,00.
    await tester.enterText(find.byKey(const ValueKey('compra.qtd.0')), '20');
    await tester.enterText(
      find.byKey(const ValueKey('compra.valor.0')),
      '25,00',
    );
    await tester.pump();
    await tocarEsperando(tester, find.byKey(const ValueKey('compra.salvar')));
    await esperar(tester);

    String texto(String chave) =>
        tester.widget<Text>(find.byKey(ValueKey(chave))).data!;
    expect(texto('empresa.saldo.$cloro'), '20 kg');
    expect(texto('empresa.valorTotal'), contains('R\$ 650,00'));
    final (lanc, forn) = (await tester.runAsync(
      () async => (
        await db.select(db.lancamentos).getSingle(),
        await db.select(db.fornecedores).getSingle(),
      ),
    ))!;
    expect(lanc.valorTotal, 67000);
    expect(lanc.origem, OrigemLancamento.compra.codigo);
    expect(lanc.fornecedorId, forn.id);
    expect(forn.nome, 'Água Limpa');

    // Ajuste: tirar 2 kg (perda).
    await tocarEsperando(
      tester,
      find.byKey(ValueKey('empresa.ajustar.$cloro')),
    );
    await tester.enterText(find.byKey(const ValueKey('mov.qtd')), '2');
    await tester.enterText(
      find.byKey(const ValueKey('mov.obs')),
      'Saco rasgou',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('mov.salvar')));
    await esperar(tester);
    expect(texto('empresa.saldo.$cloro'), '18 kg');

    // A mesma nota de novo: avisa e não repete.
    await tocarEsperando(tester, find.byKey(const ValueKey('empresa.xml')));
    await esperar(tester);
    expect(find.textContaining('já foi lançada'), findsOneWidget);
  });

  testWidgets('compras antigas dos clientes viram despesa em lote', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final cliente = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
      );
      final produto = await ServicoProdutos(db).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'M',
          categoria: 'Cloro',
          nome: 'Cloro',
          unidade: 'kg',
        ),
      );
      for (final v in [10.0, 12.5]) {
        await ServicoEstoque(db).registrarCompra(
          adm,
          cliente,
          DadosCompra(
            data: DateTime(2026, 11, 20),
            fornecedor: 'Loja X',
            itens: [
              ItemCompraDados(
                produtoId: produto,
                quantidade: 2,
                valorUnitario: v,
              ),
            ],
          ),
        );
      }
    });
    await abrirEstoqueEmpresa(tester);
    expect(find.byKey(const ValueKey('empresa.avisoAntigas')), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('empresa.antigas')));
    await esperar(tester);
    await tester.tap(find.byKey(const ValueKey('antigas.todas')));
    await tester.pump();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('antigas.aquaplin')),
    );
    await esperar(tester);
    expect(find.text('Todas as compras já foram resolvidas.'), findsOneWidget);
    final lanc = (await tester.runAsync(
      () => db.select(db.lancamentos).get(),
    ))!;
    expect(lanc.map((l) => l.valorTotal).toSet(), {2000, 2500});
  });
}
