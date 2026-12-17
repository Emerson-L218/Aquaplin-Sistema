import 'dart:convert';

import 'package:aquaplin/financeiro/tela_extratos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show abrirMenuFinanceiro, adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

const ofxTeste = '''
<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS>
<BANKACCTFROM><BANKID>0341<ACCTID>12345-6</BANKACCTFROM>
<BANKTRANLIST><DTSTART>20261201<DTEND>20261231
<STMTTRN><TRNTYPE>CREDIT<DTPOSTED>20261203<TRNAMT>500.00<FITID>A001<MEMO>PIX RECEBIDO ANA SOUZA</STMTTRN>
<STMTTRN><TRNTYPE>DEBIT<DTPOSTED>20261205<TRNAMT>-250.00<FITID>A002<MEMO>COMPRA DEBITO CASA DAS PISCINAS</STMTTRN>
<STMTTRN><TRNTYPE>FEE<DTPOSTED>20261208<TRNAMT>-12.90<FITID>A003<MEMO>TARIFA PACOTE</STMTTRN>
</BANKTRANLIST>
<LEDGERBAL><BALAMT>5237.10<DTASOF>20261208</LEDGERBAL>
</STMTRS></STMTTRNRS></BANKMSGSRSV1></OFX>
''';

void main() {
  testWidgets('extrato: importar, colunas separadas, conciliar e lançar', (
    tester,
  ) async {
    final db = await abrirApp(
      tester,
      overrides: [
        escolherExtratoProvider.overrideWithValue(
          () async => (nome: 'itau.ofx', bytes: utf8.encode(ofxTeste)),
        ),
      ],
    );
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final fin = ServicoFinanceiro(db);
      final conta = await fin.salvarConta(
        adm,
        nome: 'Itaú',
        tipo: TipoConta.banco,
        numero: '12345-6',
        saldoInicial: 500000,
        saldoInicialEm: DateTime(2026, 12),
      );
      await fin.registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'Material Casa das Piscinas',
          categoriaId: idCategoriaPadrao(
            TipoLancamento.despesa,
            'Materiais e peças',
          ),
          classificacao: ClassificacaoDespesa.direto,
          valorTotal: 25000,
          dataOperacao: DateTime(2026, 12, 5),
          pagoEm: DateTime(2026, 12, 5),
          contaId: conta,
        ),
      );
    });
    await abrirMenuFinanceiro(tester, 'extratos');
    await esperar(tester);
    expect(find.text('Extratos e conciliação'), findsWidgets);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('extratos.importar')),
    );
    await esperar(tester);
    expect(find.text('Importar 3 movimentação(ões)'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('extrato.importar.confirmar')),
    );
    await esperar(tester);

    // A tela foi para dezembro/2026 (mês do extrato).
    String texto(String chave) =>
        tester.widget<Text>(find.byKey(ValueKey(chave))).data!;
    expect(texto('extratos.entradas'), 'R\$ 500,00');
    expect(texto('extratos.saidas'), 'R\$ 262,90');
    expect(texto('extratos.saldoFinal'), 'R\$ 5.237,10');
    expect(texto('extratos.pendentes'), '1');
    expect(texto('extratos.naoIdentificadas'), '2');

    // Saída sugerida: confirmar.
    await tocarEsperando(
      tester,
      find.byKey(
        const ValueKey('extratos.linha.COMPRA DEBITO CASA DAS PISCINAS'),
      ),
    );
    await esperar(tester);
    expect(find.text('Material Casa das Piscinas'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('conciliar.confirmar.0')),
    );
    await esperar(tester);
    expect(texto('extratos.conciliadas'), '1');

    // Tarifa sem correspondência: lançar a despesa já classificada.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('extratos.linha.TARIFA PACOTE')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('conciliar.lancar')),
    );
    await esperar(tester);
    await tester.tap(find.byKey(const ValueKey('lancarExtrato.categoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesas administrativas').last);
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancarExtrato.salvar')),
    );
    await esperar(tester);
    expect(texto('extratos.conciliadas'), '2');
    final lanc = (await tester.runAsync(
      () => db.select(db.lancamentos).get(),
    ))!;
    expect(lanc, hasLength(2));
    expect(
      lanc
          .where((l) => l.origem == OrigemLancamento.extrato.codigo)
          .single
          .valorTotal,
      1290,
    );
  });
}
