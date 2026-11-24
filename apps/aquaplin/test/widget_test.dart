import 'package:aquaplin/dados/banco_local.dart';
import 'package:aquaplin/main.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<AquaplinDb> abrirApp(WidgetTester tester, {bool tecnico = false}) async {
  tester.view.physicalSize =
      tecnico ? const Size(412, 915) : const Size(1366, 768);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = AquaplinDb(NativeDatabase.memory());
  addTearDown(db.close);

  await tester.pumpWidget(ProviderScope(
    overrides: [
      bancoProvider.overrideWithValue(db),
      caminhoBancoProvider.overrideWithValue('/dados/aquaplin.sqlite'),
    ],
    child: AquaplinApp(modoTecnico: tecnico),
  ));
  // Deixa o banco abrir e o FutureProvider concluir.
  await tester.runAsync(() => db.customSelect('SELECT 1').get());
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('janela principal tem a barra de título e os menus da 1ª etapa',
      (tester) async {
    await abrirApp(tester);

    expect(find.text('SISTEMAS'), findsOneWidget);
    expect(find.text('Início'), findsOneWidget);
    for (final codigo in [
      'cadastro',
      'produtos',
      'relatorios',
      'configuracoes',
      'ajuda',
    ]) {
      expect(find.byKey(ValueKey('menu.$codigo')), findsOneWidget,
          reason: 'menu $codigo');
    }
    // Módulos futuros não entram no menu (sem telas fictícias).
    expect(find.byKey(const ValueKey('menu.financeiro')), findsNothing);
    expect(find.byKey(const ValueKey('menu.agenda')), findsNothing);
  });

  testWidgets('barra lateral não tem a foto da piscina', (tester) async {
    await abrirApp(tester);
    final imagens = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => (i.image as AssetImage).assetName)
        .toSet();
    expect(imagens, {
      'assets/marca/logo_branco.png',
      'assets/marca/logo_azul.png',
    });
  });

  testWidgets('menu Cadastro oferece Clientes e Histórico', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
    await tester.pumpAndSettle();

    expect(find.text('Clientes'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    // Ainda não entregues: aparecem desabilitados, com a entrega prevista.
    final clientes = tester.widget<MenuItemButton>(
        find.byKey(const ValueKey('menu.cadastro.clientes')));
    expect(clientes.onPressed, isNull);
    expect(find.text('Entrega 3'), findsOneWidget);
    expect(find.text('Entrega 8'), findsOneWidget);
  });

  testWidgets('página inicial mostra o estado real do banco', (tester) async {
    await abrirApp(tester);
    expect(find.text('Banco aberto e verificado'), findsOneWidget);
    expect(find.text('/dados/aquaplin.sqlite'), findsOneWidget);
    expect(find.text('${catalogoPermissoes.length}'), findsOneWidget);
    expect(find.text('Banco de dados OK'), findsOneWidget);
    expect(find.text('v$versaoSistema'), findsOneWidget);
  });

  testWidgets('Ajuda > Sobre abre a página com a versão', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.ajuda')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu.ajuda.sobre')));
    await tester.pumpAndSettle();
    expect(find.text('Sobre o AquaPlin Sistemas'), findsOneWidget);
    expect(find.text('AquaPlin Serviços em Piscinas'), findsOneWidget);
  });

  testWidgets('layout do técnico (celular) abre o banco local',
      (tester) async {
    await abrirApp(tester, tecnico: true);
    expect(find.text('Aplicativo do Técnico'), findsOneWidget);
    expect(find.text('Banco local funcionando'), findsOneWidget);
  });
}
