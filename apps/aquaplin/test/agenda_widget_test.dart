import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

void main() {
  testWidgets('agenda: gerar visitas do mês, ver o dia e cancelar', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    final hoje = DateTime.now();
    await tester.runAsync(() async {
      final adm = await adminId(db);
      await ServicoClientes(db).criar(
        adm,
        DadosCliente(
          nome: 'Ana Souza',
          tipo: TipoCliente.fixo,
          diasAtendimento: DiaSemana.values.toSet(),
        ),
      );
    });
    await tester.tap(find.byKey(const ValueKey('menu.agenda')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.agenda.calendario')),
    );
    await esperar(tester);
    expect(find.text('Agenda de serviços'), findsWidgets);

    await tocarEsperando(tester, find.byKey(const ValueKey('agenda.gerar')));
    await esperar(tester);
    final ultimo = DateTime(hoje.year, hoje.month + 1, 0).day;
    final esperadas = ultimo - hoje.day + 1;
    expect(
      find.text('$esperadas visita(s) para 1 cliente(s):'),
      findsOneWidget,
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('rotina.gerar')));
    await esperar(tester);
    final servicos = (await tester.runAsync(
      () => db.select(db.servicos).get(),
    ))!;
    expect(servicos, hasLength(esperadas));
    expect(servicos.every((s) => s.situacao == 'AGENDADO'), isTrue);

    // O dia de hoje está selecionado: a visita aparece na lista do dia.
    expect(find.byKey(const ValueKey('agenda.item.Ana Souza')), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('agenda.menu.Ana Souza')),
    );
    await tocarEsperando(tester, find.text('Cancelar visita'));
    await tester.enterText(find.byKey(const ValueKey('pedir.texto')), 'Chuva');
    await tocarEsperando(tester, find.byKey(const ValueKey('pedir.confirmar')));
    await esperar(tester);
    final cancelada = (await tester.runAsync(
      () => (db.select(
        db.servicos,
      )..where((s) => s.situacao.equals('CANCELADO'))).getSingle(),
    ))!;
    expect(cancelada.observacoes, contains('Chuva'));
  });
}
