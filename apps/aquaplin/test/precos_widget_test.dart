import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'orcamentos_widget_test.dart' show abrirOrcamentos;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

Future<String> _cliente(AquaplinDb db) async {
  final adm = await adminId(db);
  final id = await ServicoClientes(db).criar(
    adm,
    const DadosCliente(
      nome: 'Ana Castro',
      tipo: TipoCliente.fixo,
      telefone1: '48999990000',
    ),
  );
  await ServicoPiscinas(db).criar(
    adm,
    id,
    const DadosPiscina(
      identificacao: 'Piscina da casa',
      medidas: MedidasPiscina(
        formato: FormatoPiscina.retangular,
        comprimento: 6,
        largura: 4,
        profundidadeMinima: 1.2,
        profundidadeMaxima: 1.3,
      ),
    ),
  );
  await ServicoClientes(db).reajustarMensalidade(
    adm,
    id,
    valor: 300,
    vigenteDesde: DateTime(2026, 1, 1),
  );
  return id;
}

String? _texto(WidgetTester tester, String chave) => tester
    .widget<Text>(
      find
          .descendant(
            of: find.byKey(ValueKey(chave), skipOffstage: false),
            matching: find.byType(Text, skipOffstage: false),
            matchRoot: true,
            skipOffstage: false,
          )
          .first,
    )
    .data;

void main() {
  testWidgets('custos da empresa: mudar retirada mostra a prévia e salva', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await abrirOrcamentos(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamentos.aba.custos')),
    );
    await esperar(tester);
    expect(_texto(tester, 'custos.horaTecnica'), 'R\$ 37,95');
    expect(_texto(tester, 'custos.das'), '86,05');
    // Retirada 3.000 → 3.500.
    final retirada = find.widgetWithText(TextField, '3.000,00');
    await tester.enterText(retirada, '3500');
    await tester.pump();
    expect(find.byKey(const ValueKey('precos.naoSalvo')), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('precos.salvar')));
    await esperar(tester);
    expect(find.byKey(const ValueKey('precos.previa')), findsOneWidget);
    expect(find.text('Visita de manutenção (mensal)'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('precos.previa.salvar')),
    );
    await esperar(tester);
    final salvo = await tester.runAsync(
      () async => ServicoPrecos(db).carregar(await adminId(db)),
    );
    expect(salvo!.parametros.retirada, 3500);

    // Sub-aba de custos fixos: total da planilha com a retirada nova.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('custos.sub.fixos')),
    );
    await esperar(tester);
    expect(_texto(tester, 'custos.totalFixos'), '4.689,38');
  });

  testWidgets('composição da visita para um cliente e inserir no orçamento; '
      'aprovar oferece atualizar a mensalidade', (tester) async {
    final db = await abrirApp(tester);
    await tester.runAsync(() => _cliente(db));
    await abrirOrcamentos(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamentos.aba.composicoes')),
    );
    await esperar(tester);
    expect(_texto(tester, 'composicao.preco.comp.visita'), 'R\$ 87,04');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('composicao.abrir.comp.visita')),
    );
    await esperar(tester);
    expect(_texto(tester, 'cpu.preco'), 'R\$ 87,04');
    expect(find.textContaining('ATENÇÃO'), findsOneWidget);

    // Puxar dados da Ana: 6 × 4 × 1,25 = 30 m³, 4 visitas.
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('composicao.cliente')),
        matching: find.byType(TextField),
      ),
      'Ana',
    );
    await esperar(tester);
    await tocarEsperando(tester, find.textContaining('Ana Castro (').last);
    await esperar(tester);
    expect(find.textContaining('Simulação para Ana Castro'), findsOneWidget);
    expect(_texto(tester, 'cpu.mensalidadeAtual'), startsWith('R\$ 300,00'));

    // Inserir em orçamento: abre o orçamento novo já com o item.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('composicao.inserir')),
    );
    await esperar(tester);
    expect(find.text('Novo orçamento'), findsOneWidget);
    expect(find.text('da composição'), findsOneWidget);
    expect(find.byKey(const ValueKey('orc.lucroPrevisto')), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('orc.salvar')));
    await esperar(tester);
    final itens = await tester.runAsync(
      () => db.select(db.orcamentoItens).get(),
    );
    expect(itens!.single.composicaoId, 'comp.visita');
    expect(itens.single.quantidade, 4);
    expect(itens.single.valorUnitario, 8704);
    expect(itens.single.custoUnitario, 7266);

    // Aprovar: oferece atualizar a mensalidade (ideia e).
    await tocarEsperando(tester, find.textContaining('Ana Castro ·').first);
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.aprovar')),
    );
    await esperar(tester);
    expect(
      find.text(
        'Atualizar a mensalidade do cliente de R\$ 300,00 para R\$ 348,16',
      ),
      findsOneWidget,
    );
    // Só visitas: a receita entra pela mensalidade (sem cobrar 2 vezes).
    expect(find.textContaining('Nada a lançar agora'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('aprovar.confirmar')),
    );
    await esperar(tester);
    final mensalidades = await tester.runAsync(
      () => db.select(db.mensalidades).get(),
    );
    expect(mensalidades!.map((m) => m.valor), containsAll([300.0, 348.16]));
    final lancamentos = await tester.runAsync(
      () => db.select(db.lancamentos).get(),
    );
    expect(
      lancamentos!.where((l) => l.origem == OrigemLancamento.orcamento.codigo),
      isEmpty,
    );
  });

  testWidgets('inserir da composição dentro do orçamento novo', (tester) async {
    await abrirApp(tester);
    await abrirOrcamentos(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('orcamentos.novo')));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orc.inserirComposicao')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('inserir.comp.choque')),
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('inserir.confirmar')),
    );
    await esperar(tester);
    expect(find.text('Subtotal R\$ 101,11 · Total R\$ 101,11'), findsOneWidget);
    expect(find.text('da composição'), findsOneWidget);
  });
}
