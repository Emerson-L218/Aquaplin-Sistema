import 'dart:convert';

import 'package:aquaplin/financeiro/tela_extratos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show abrirMenuFinanceiro, adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

/// Extrato OFX com entradas (dia, valor, texto) no mês de [mes].
List<int> ofxEntradas(DateTime mes, List<(int, String, String)> linhas) {
  final m = '${mes.year}${'${mes.month}'.padLeft(2, '0')}';
  return utf8.encode(
    [
      '<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS>',
      '<BANKACCTFROM><ACCTID>12345-6</BANKACCTFROM><BANKTRANLIST>',
      for (final (i, (dia, valor, texto)) in linhas.indexed)
        '<STMTTRN><TRNTYPE>CREDIT<DTPOSTED>$m${'$dia'.padLeft(2, '0')}'
            '<TRNAMT>$valor<FITID>E2E00$m$i<MEMO>$texto</STMTTRN>',
      '</BANKTRANLIST></STMTRS></STMTTRNRS></BANKMSGSRSV1></OFX>',
    ].join('\n'),
  );
}

/// Clientes com fatura emitida no [mes] (nome → mensalidade em reais).
Future<Map<String, String>> criarFaturas(
  AquaplinDb db,
  DateTime mes,
  Map<String, double> dados,
) async {
  final adm = await adminId(db);
  final clientes = ServicoClientes(db);
  final fin = ServicoFinanceiro(db);
  await fin.salvarConta(
    adm,
    nome: 'Itaú',
    tipo: TipoConta.banco,
    numero: '12345-6',
  );
  final ids = <String>{};
  for (final MapEntry(key: nome, value: valor) in dados.entries) {
    final c = await clientes.criar(
      adm,
      DadosCliente(nome: nome, tipo: TipoCliente.fixo),
    );
    await clientes.reajustarMensalidade(
      adm,
      c,
      valor: valor,
      vigenteDesde: DateTime(2020),
    );
    ids.add(c);
  }
  await fin.gerarMensalidades(adm, mes, ids);
  return {
    for (final f in await fin.faturasClientes(adm, mes: mes))
      f.cliente.nome: f.fatura.id,
  };
}

void main() {
  Finder k(String chave) => find.byKey(ValueKey(chave));
  String texto(WidgetTester t, String chave) => t.widget<Text>(k(chave)).data!;
  String resumo(WidgetTester t, String c) => texto(t, 'conciliacao.resumo.$c');

  testWidgets('conciliação: importar, seguras, divergente com crédito, não '
      'identificado e desfazer', (tester) async {
    final mes = inicioDoMes(DateTime.now());
    final db = await abrirApp(
      tester,
      overrides: [
        escolherExtratoProvider.overrideWithValue(
          () async => (
            nome: 'itau.ofx',
            bytes: ofxEntradas(mes, [
              (9, '320.00', 'PIX RECEBIDO ANA P SOUZA'),
              (12, '330.00', 'PIX RECEBIDO DORA MELO'),
              (18, '350.00', 'PIX RECEBIDO J P NOGUEIRA'),
            ]),
          ),
        ),
      ],
    );
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final f = await criarFaturas(db, mes, {
        'Ana Souza': 350,
        'Bruno Alves': 350,
        'Dora Melo': 300,
        'Edu Ramos': 350,
      });
      await ServicoFinanceiro(db).ajustarFatura(
        adm,
        f['Ana Souza']!,
        tipo: TipoAjusteFatura.desconto,
        valor: 3000,
        justificativa: 'Faltou uma visita',
      );
    });

    await abrirMenuFinanceiro(tester, 'conciliacao');
    await esperar(tester);
    expect(resumo(tester, 'faturas'), '4');
    expect(resumo(tester, 'faturado'), 'R\$ 1.320,00');
    await tocarEsperando(tester, k('conciliacao.importar'));
    await esperar(tester);
    await tocarEsperando(tester, k('extrato.importar.confirmar'));
    await esperar(tester);
    expect(resumo(tester, 'recebido'), 'R\$ 1.000,00');
    expect(resumo(tester, 'divergencias'), '1');
    expect(resumo(tester, 'naoIdentificados'), '1');

    // Só a da Ana é segura: 320 é o valor final da fatura.
    expect(find.text('Confirmar sugestões seguras (1)'), findsOneWidget);
    await tocarEsperando(tester, k('conciliacao.seguras'));
    await esperar(tester);
    expect(resumo(tester, 'conciliado'), 'R\$ 320,00');

    // Dora pagou 30 a mais: a sobra vira crédito.
    await tocarEsperando(tester, find.text('Resolver'));
    await esperar(tester);
    expect(texto(tester, 'escolher.resto'), contains('Sobram R\$ 30,00'));
    await tocarEsperando(tester, k('escolher.salvar'));
    await esperar(tester);
    expect(resumo(tester, 'conciliado'), 'R\$ 620,00');
    expect(resumo(tester, 'divergencias'), '0');

    // Não identificado: escolhe a fatura do Edu.
    await tocarEsperando(tester, find.text('Escolher fatura'));
    await esperar(tester);
    await tester.enterText(k('escolher.busca'), 'edu');
    await tester.pump();
    await tester.tap(find.textContaining('Edu Ramos ·'));
    await tester.pump();
    await tocarEsperando(tester, k('escolher.salvar'));
    await esperar(tester);
    expect(resumo(tester, 'conciliado'), 'R\$ 970,00');
    expect(resumo(tester, 'pendente'), 'R\$ 350,00'); // só o Bruno

    // Desfazer pede motivo e reabre a fatura.
    await tocarEsperando(
      tester,
      find
          .descendant(
            of: find.byKey(const ValueKey('conciliacao.lista')),
            matching: find.text('Desfazer'),
          )
          .first,
    );
    await esperar(tester);
    await tester.enterText(find.byType(TextField).last, 'Cliente errado');
    await tocarEsperando(tester, find.text('Desfazer').last);
    await esperar(tester);
    expect(resumo(tester, 'conciliado'), 'R\$ 670,00'); // a da Dora
    expect(resumo(tester, 'pendente'), 'R\$ 650,00');

    // Filtros.
    await tester.enterText(k('conciliacao.texto'), 'bruno');
    await esperar(tester);
    expect(resumo(tester, 'faturas'), '1');
    expect(find.text('Ainda não apareceu no extrato'), findsOneWidget);
  });
}
