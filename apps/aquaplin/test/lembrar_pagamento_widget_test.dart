import 'package:aquaplin/financeiro/lembrar_pagamento.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show abrirMenuFinanceiro, adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

void main() {
  // Mês passado: sempre atrasado, qualquer que seja o dia do teste.
  final mes = somarMeses(DateTime.now(), -1, dia: 1);

  Future<void> criarMensalidades(AquaplinDb db) async {
    final adm = await adminId(db);
    final clientes = ServicoClientes(db);
    final ids = <String>{};
    for (final (nome, fone) in [
      ('Ana Castro', '(48) 99999-0001'),
      ('Bia Souza', '(48) 99999-0002'),
      ('Caio Sem Fone', null),
    ]) {
      final id = await clientes.criar(
        adm,
        DadosCliente(nome: nome, tipo: TipoCliente.fixo, telefone1: fone),
      );
      await clientes.reajustarMensalidade(
        adm,
        id,
        valor: 280,
        vigenteDesde: DateTime(2020),
      );
      ids.add(id);
    }
    await ServicoFinanceiro(db).gerarMensalidades(adm, mes, ids);
  }

  testWidgets('lembra todos os atrasados, um por vez', (tester) async {
    final abertas = <Uri>[];
    final db = await abrirApp(
      tester,
      overrides: [
        abrirConversaProvider.overrideWithValue((u) async {
          abertas.add(u);
          return true;
        }),
      ],
    );
    await tester.runAsync(() => criarMensalidades(db));
    await abrirMenuFinanceiro(tester, 'mensalidades');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('mensalidades.lembrar')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.descendant(
        of: find.byType(DialogoLembrarPagamentos),
        matching: find.byKey(const ValueKey('mes.anterior')),
      ),
    );
    await esperar(tester);
    expect(find.text('Lembrar todos os atrasados (2)'), findsOneWidget);
    expect(find.textContaining('sem telefone na ficha'), findsOneWidget);

    // Informa a chave Pix uma vez; ela vai na mensagem.
    expect(find.textContaining('Chave Pix não informada'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lembrar.mudarPix')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('pix.chave')),
      'pix@exemplo.com',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('pix.salvar')));
    await esperar(tester);
    expect(find.text('Chave Pix na mensagem: pix@exemplo.com'), findsOneWidget);

    final proximo = find.byKey(const ValueKey('lembrar.proximo'));
    await tocarEsperando(tester, proximo);
    await esperar(tester);
    expect(abertas.single.path, '/5548999990001');
    expect(abertas.single.toString(), isNot(contains('+')));
    expect(
      abertas.single.queryParameters['text'],
      allOf(
        contains('Olá, Ana!'),
        contains('R\$ 280,00'),
        contains('pix@exemplo.com'),
      ),
    );
    expect(find.text('Lembrar o próximo (2 de 2)'), findsOneWidget);
    expect(find.textContaining('lembrado em'), findsOneWidget);

    await tocarEsperando(tester, proximo);
    await esperar(tester);
    expect(abertas.last.path, '/5548999990002');
    expect(find.text('Todos os atrasados lembrados'), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(proximo).onPressed, isNull);
  });

  testWidgets('se o WhatsApp não abre, avisa e não marca', (tester) async {
    final db = await abrirApp(
      tester,
      overrides: [abrirConversaProvider.overrideWithValue((_) async => false)],
    );
    await tester.runAsync(() => criarMensalidades(db));
    await abrirMenuFinanceiro(tester, 'lancamentos');
    // Abre o detalhe da mensalidade do mês passado.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('mes.anterior')).first,
    );
    await esperar(tester);
    await tocarEsperando(tester, find.textContaining('Mensalidade').first);
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('detalhe.lembrar')));
    await esperar(tester);
    expect(find.text('Não foi possível abrir o WhatsApp.'), findsOneWidget);
    final campos = await tester.runAsync(
      () async => [
        for (final a in await db.select(db.auditoria).get()) a.campo,
      ],
    );
    expect(campos, isNot(contains('Lembrete por WhatsApp')));
  });
}
