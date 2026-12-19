import 'package:aquaplin/shell/conteudo_ajuda.dart';
import 'package:aquaplin/shell/estado_shell.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show abrirApp;

void main() {
  test('todo item do menu tem um assunto na ajuda', () {
    final ids = topicosAjuda.map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'ids repetidos');
    for (final modulo in modulosDoMenu) {
      for (final item in modulo.itens) {
        expect(
          topicoDaPagina(item.codigo),
          isNot('comecar'),
          reason: 'sem ajuda para ${item.codigo}',
        );
      }
    }
    for (final t in topicosAjuda) {
      expect(gruposAjuda, contains(t.grupo));
    }
    expect(topicoDaPagina(Paginas.clientes, fichaAberta: true), 'ficha');
    expect(topicoDaPagina(Paginas.agenda), 'agenda');
  });

  test('pesquisa ignora acentos', () {
    expect(semAcentos('Orçamento Mês'), 'orcamento mes');
  });

  testWidgets('Ajuda › App Sistema abre a ajuda e pesquisa', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.ajuda')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu.ajuda.app')));
    await tester.pumpAndSettle();

    expect(find.text('Ajuda do App Sistema'), findsOneWidget);
    // Aberta a partir do Início: assunto da tela Início.
    expect(find.byKey(const ValueKey('ajuda.conteudo.inicio')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('ajuda.pesquisa')),
      'fatura',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ajuda.topico.cartoes')), findsOneWidget);
    expect(find.byKey(const ValueKey('ajuda.topico.agenda')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('ajuda.topico.cartoes')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('ajuda.conteudo.cartoes')),
      findsOneWidget,
    );

    // "Abrir esta tela" leva aos Cartões.
    await tester.tap(find.byKey(const ValueKey('ajuda.abrirTela')));
    await tester.pumpAndSettle();
    expect(find.text('Ajuda do App Sistema'), findsNothing);
  });

  testWidgets('F1 na Agenda abre a ajuda da Agenda e Voltar retorna', (
    tester,
  ) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.agenda')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu.agenda.calendario')));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.f1);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ajuda.conteudo.agenda')), findsOneWidget);
    expect(find.textContaining('Gerar visitas do mês'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('ajuda.voltar')));
    await tester.pumpAndSettle();
    expect(find.text('Ajuda do App Sistema'), findsNothing);
    expect(find.byKey(const ValueKey('ajuda.voltar')), findsNothing);
  });
}
