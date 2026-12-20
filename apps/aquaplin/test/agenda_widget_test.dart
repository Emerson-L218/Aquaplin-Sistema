import 'package:aquaplin/servicos/servicos_cliente.dart';
import 'package:aquaplin/tecnico/agenda_tecnico.dart';
import 'package:aquaplin/ui/formatos.dart';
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

    // Arrastar a visita de hoje (na grade do mês) para outro dia.
    final destino = hoje.day < 28
        ? DateTime(hoje.year, hoje.month, hoje.day + 1)
        : DateTime(hoje.year, hoje.month, hoje.day - 1);
    final origem = find.descendant(
      of: find.byKey(ValueKey('agenda.dia.${formatarData(hoje)}')),
      matching: find.textContaining('Ana Souza'),
    );
    final gesto = await tester.startGesture(tester.getCenter(origem));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveBy(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(
      tester.getCenter(
        find.byKey(ValueKey('agenda.dia.${formatarData(destino)}')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.up();
    await esperar(tester);
    expect(
      find.textContaining('passou para ${formatarData(destino)}'),
      findsOneWidget,
    );
    final movidas = (await tester.runAsync(
      () => db.select(db.servicos).get(),
    ))!;
    final doDestino = movidas.where(
      (s) =>
          s.data.year == destino.year &&
          s.data.month == destino.month &&
          s.data.day == destino.day,
    );
    expect(doDestino, hasLength(destino.isBefore(hoje) ? 1 : 2));
    expect(doDestino.every((s) => s.data.hour == 8), isTrue);
    // Desfazer devolve para hoje.
    await tocarEsperando(tester, find.text('Desfazer'));
    await esperar(tester);
    await tester.tap(find.byKey(ValueKey('agenda.dia.${formatarData(hoje)}')));
    await esperar(tester);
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

  testWidgets('agenda: alterar os meses do inverno', (tester) async {
    final db = await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.agenda')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.agenda.calendario')),
    );
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('agenda.gerar')));
    await esperar(tester);
    expect(find.textContaining('Inverno: de junho a agosto'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('rotina.mudarInverno')),
    );
    await tester.tap(find.byKey(const ValueKey('inverno.inicio')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('maio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inverno.fim')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('setembro').last);
    await tester.pumpAndSettle();
    await tocarEsperando(tester, find.byKey(const ValueKey('inverno.salvar')));
    await esperar(tester);
    expect(find.textContaining('Inverno: de maio a setembro'), findsOneWidget);
    final p = await tester.runAsync(() => lerPeriodoInverno(db));
    expect(p, const PeriodoInverno(5, 9));
  });

  testWidgets('celular avisa a visita de ontem que ficou sem concluir', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    final ontem = DateTime.now().subtract(const Duration(days: 1));
    late String visita;
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final ana = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
      );
      final tipo = (await ServicoAtendimentos(db).tipos(adm))
          .firstWhere((t) => t.nome == 'Limpeza')
          .id;
      visita = await ServicoAgenda(db).agendar(
        adm,
        ana,
        DadosAgendamento(
          tipoId: tipo,
          dataHora: DateTime(ontem.year, ontem.month, ontem.day, 9),
          tecnicoId: adm,
        ),
      );
    });
    final nav = Navigator.of(tester.element(find.byType(Scaffold).first));
    nav.push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          body: ListView(
            children: [
              AgendaDeHoje(
                aoConcluir: (v) => showDialog<void>(
                  context: context,
                  builder: (_) => DialogoServico(
                    clienteId: v.cliente.id,
                    natureza: NaturezaServico.rotina,
                    visita: v,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await esperar(tester);
    expect(find.text('Esqueceu de concluir 1 visita'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.pendente.concluir.Ana Souza')),
    );
    await esperar(tester);
    expect(find.byKey(const ValueKey('servico.agendado')), findsOneWidget);
    final campoData = tester.widget<TextField>(
      find.byKey(const ValueKey('servico.data')),
    );
    expect(campoData.controller!.text, formatarData(ontem));
    await tester.ensureVisible(find.byKey(const ValueKey('servico.salvar')));
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.salvar')));
    await esperar(tester);
    final s = (await tester.runAsync(
      () => (db.select(
        db.servicos,
      )..where((t) => t.id.equals(visita))).getSingle(),
    ))!;
    expect(s.situacao, 'CONCLUIDO');
    expect(
      (await tester.runAsync(() => db.select(db.servicos).get()))!,
      hasLength(1),
    ); // concluiu a visita, não criou outra
  });
}
