import 'package:aquaplin/shell/estado_shell.dart';
import 'package:aquaplin/shell/janela_principal.dart';
import 'package:aquaplin/ui/rolagem.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirAba, abrirApp, esperar;

const _paginas = [
  Paginas.inicio,
  Paginas.sobre,
  Paginas.ajudaApp,
  Paginas.clientes,
  Paginas.historico,
  Paginas.usuarios,
  Paginas.backup,
  Paginas.sincronizacao,
  Paginas.atualizacao,
  Paginas.produtos,
  Paginas.importarProdutos,
  Paginas.pendenciasEstoque,
  Paginas.estoqueEmpresa,
  Paginas.relatoriosConsumo,
  Paginas.relatoriosFinanceiro,
  Paginas.financeiroPainel,
  Paginas.financeiroLancamentos,
  Paginas.financeiroMensalidades,
  Paginas.financeiroCartoes,
  Paginas.financeiroExtratos,
  Paginas.financeiroConciliacao,
  Paginas.fornecedores,
  Paginas.financeiroCadastros,
  Paginas.agenda,
  Paginas.orcamentos,
];

/// Clientes, produtos e lançamentos suficientes para as telas rolarem.
Future<String> _semear(WidgetTester tester, AquaplinDb db) async =>
    (await tester.runAsync(() async {
      final adm = await adminId(db);
      final clientes = ServicoClientes(db);
      late String ultimo;
      for (var i = 1; i <= 40; i++) {
        ultimo = await clientes.criar(
          adm,
          DadosCliente(
            nome: 'Cliente ${'$i'.padLeft(2, '0')}',
            tipo: TipoCliente.fixo,
          ),
        );
        await ServicoFinanceiro(db).registrar(
          adm,
          DadosLancamento(
            tipo: TipoLancamento.receita,
            descricao: 'Serviço $i',
            categoriaId: idCategoriaPadrao(
              TipoLancamento.receita,
              categoriaMensalidades,
            ),
            valorTotal: 10000 + i,
            dataOperacao: DateTime.now(),
            primeiroVencimento: DateTime.now(),
            clienteId: ultimo,
          ),
        );
      }
      return ultimo;
    }))!;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(JanelaPrincipal)));

/// Áreas de rolagem vertical visíveis que têm mais conteúdo do que cabe.
List<ScrollableState> _areas(WidgetTester tester) => [
  for (final s in tester.stateList<ScrollableState>(find.byType(Scrollable)))
    if (axisDirectionToAxis(s.axisDirection) == Axis.vertical &&
        s.widget.physics is! NeverScrollableScrollPhysics &&
        s.context.findAncestorWidgetOfExactType<EditableText>() == null &&
        s.position.hasContentDimensions &&
        s.position.maxScrollExtent > 0)
      s,
];

/// Toda área que rola tem uma barra sempre visível ligada a ela.
void _conferirBarras(WidgetTester tester, String onde) {
  final barras = [
    for (final b in tester.widgetList<Scrollbar>(find.byType(Scrollbar)))
      if (b.thumbVisibility ?? false) b.controller,
  ];
  for (final a in _areas(tester)) {
    expect(
      barras.any((c) => c != null && c.positions.contains(a.position)),
      isTrue,
      reason: '$onde: área com rolagem sem barra visível',
    );
  }
}

/// Junta os erros de desenho (ex.: conteúdo maior que a tela).
void _guardarErros(WidgetTester tester, String onde, List<String> lista) {
  for (Object? e; (e = tester.takeException()) != null;) {
    lista.add('$onde: $e');
  }
}

Future<void> _tecla(WidgetTester tester, LogicalKeyboardKey t) async {
  await tester.sendKeyEvent(t);
  await tester.pumpAndSettle();
}

/// Page Down, Page Up, End e Home movem alguma área da página.
Future<bool> _conferirTeclas(WidgetTester tester, String onde) async {
  if (_areas(tester).isEmpty) return false;
  double soma() => _areas(tester).fold(0, (s, a) => s + a.position.pixels);
  expect(soma(), 0, reason: onde);
  await _tecla(tester, LogicalKeyboardKey.pageDown);
  expect(soma(), greaterThan(0), reason: '$onde: Page Down');
  await _tecla(tester, LogicalKeyboardKey.pageUp);
  expect(soma(), 0, reason: '$onde: Page Up');
  await _tecla(tester, LogicalKeyboardKey.end);
  expect(
    _areas(tester).any((a) => a.position.extentAfter < 0.5),
    isTrue,
    reason: '$onde: End',
  );
  await _tecla(tester, LogicalKeyboardKey.home);
  expect(soma(), 0, reason: '$onde: Home');
  return true;
}

void main() {
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);

  for (final tamanho in const [Size(1366, 768), Size(1024, 600)]) {
    testWidgets(
      'todas as páginas em ${tamanho.width.toInt()}x${tamanho.height.toInt()}: '
      'barra visível e Page Up/Down, Home/End',
      (tester) async {
        final db = await abrirApp(tester);
        final cliente = await _semear(tester, db);
        tester.view.physicalSize = tamanho;
        final nav = _container(tester).read(paginaAtivaProvider.notifier);
        final rolaram = <String>[];
        final problemas = <String>[];
        for (final p in _paginas) {
          nav.abrir(p);
          await esperar(tester, 8);
          _guardarErros(tester, p, problemas);
          _conferirBarras(tester, p);
          if (await _conferirTeclas(tester, p)) rolaram.add(p);
        }
        expect(
          rolaram,
          containsAll([
            Paginas.ajudaApp,
            Paginas.clientes,
            Paginas.financeiroLancamentos,
          ]),
        );
        nav.abrir(Paginas.clientes);
        nav.abrirCliente(cliente);
        await esperar(tester);
        for (final a in const [
          'dados', 'piscinas', 'equipamentos', 'agua', 'estoque', 'compras', //
          'servicos', 'extras', 'manutencoes', 'historico', 'documentos',
        ]) {
          await abrirAba(tester, a);
          _guardarErros(tester, 'ficha $a', problemas);
          _conferirBarras(tester, 'ficha $a');
          FocusManager.instance.primaryFocus?.unfocus();
          await _tecla(tester, LogicalKeyboardKey.home);
          await _conferirTeclas(tester, 'ficha $a');
        }
        expect(problemas, isEmpty);
      },
      variant: windows,
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }

  testWidgets('digitação: Home/End ficam no campo e Page Down rola a tela', (
    tester,
  ) async {
    final controle = TextEditingController(text: 'texto');
    final varias = TextEditingController(text: 'a\nb\nc');
    addTearDown(controle.dispose);
    addTearDown(varias.dispose);
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const ComportamentoRolagem(),
        builder: (_, f) => RolagemPeloTeclado(child: f!),
        home: Material(
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextField(key: const ValueKey('um'), controller: controle),
                TextField(
                  key: const ValueKey('varios'),
                  controller: varias,
                  maxLines: 3,
                ),
                const SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      ),
    );
    ScrollPosition pos() => _areas(tester).single.position;
    await tester.tap(find.byKey(const ValueKey('um')));
    await tester.pumpAndSettle();
    controle.selection = const TextSelection.collapsed(offset: 2);
    await _tecla(tester, LogicalKeyboardKey.end);
    expect(controle.selection.baseOffset, 5);
    expect(pos().pixels, 0);
    await _tecla(tester, LogicalKeyboardKey.home);
    expect(controle.selection.baseOffset, 0);
    await _tecla(tester, LogicalKeyboardKey.pageDown);
    expect(pos().pixels, closeTo(pos().viewportDimension * 0.9, 1));
    await _tecla(tester, LogicalKeyboardKey.pageUp);
    expect(pos().pixels, 0);
    expect(controle.text, 'texto');

    // Campo de várias linhas: as teclas são do campo.
    await tester.tap(find.byKey(const ValueKey('varios')));
    await tester.pumpAndSettle();
    await _tecla(tester, LogicalKeyboardKey.pageDown);
    expect(pos().pixels, 0);
  }, variant: windows);

  testWidgets('duas áreas: rola a que foi clicada; janela aberta tem a vez', (
    tester,
  ) async {
    final a = ScrollController(), b = ScrollController();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    late BuildContext ctx;
    Widget lista(ScrollController c, String n) => ListView(
      controller: c,
      children: [
        for (var i = 0; i < 100; i++) SizedBox(height: 40, child: Text('$n$i')),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const ComportamentoRolagem(),
        builder: (_, f) => RolagemPeloTeclado(child: f!),
        home: Material(
          child: Builder(
            builder: (c) {
              ctx = c;
              return Row(
                children: [
                  Expanded(flex: 2, child: lista(a, 'a')),
                  Expanded(child: lista(b, 'b')),
                ],
              );
            },
          ),
        ),
      ),
    );
    // Sem clique: a maior.
    await _tecla(tester, LogicalKeyboardKey.pageDown);
    expect(a.offset, greaterThan(0));
    expect(b.offset, 0);
    await _tecla(tester, LogicalKeyboardKey.home);
    await tester.tap(find.text('b3'));
    await _tecla(tester, LogicalKeyboardKey.end);
    expect(a.offset, 0);
    expect(b.position.extentAfter, 0);

    final c = ScrollController();
    addTearDown(c.dispose);
    showDialog<void>(
      context: ctx,
      builder: (_) =>
          Dialog(child: SizedBox(height: 200, child: lista(c, 'c'))),
    );
    await tester.pumpAndSettle();
    final antes = b.offset;
    await _tecla(tester, LogicalKeyboardKey.pageDown);
    expect(c.offset, greaterThan(0));
    expect(b.offset, antes);
  }, variant: windows);

  testWidgets('tabela: cabeçalho continua visível e alinhado ao descer', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await _semear(tester, db);
    _container(tester)
        .read(paginaAtivaProvider.notifier)
        .abrir(Paginas.financeiroLancamentos);
    await esperar(tester);
    const fixo = ValueKey('tabela.cabecalhoFixo');
    expect(find.byKey(fixo), findsNothing);
    final original = [
      for (final e in find.text('Situação').evaluate())
        tester.getTopLeft(find.byWidget(e.widget)).dx,
    ];
    await _tecla(tester, LogicalKeyboardKey.pageDown);
    expect(find.byKey(fixo), findsOneWidget);
    final noFixo = find.descendant(
      of: find.byKey(fixo),
      matching: find.text('Situação'),
    );
    expect(noFixo, findsOneWidget);
    final x = tester.getTopLeft(noFixo).dx;
    expect(original.any((o) => (o - x).abs() < 1), isTrue);
    await _tecla(tester, LogicalKeyboardKey.home);
    expect(find.byKey(fixo), findsNothing);
  }, variant: windows);
}
