import 'dart:typed_data';

import 'package:aquaplin/orcamentos/tela_orcamentos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

Future<void> abrirOrcamentos(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('menu.agenda')));
  await tester.pumpAndSettle();
  await tocarEsperando(
    tester,
    find.byKey(const ValueKey('menu.agenda.orcamentos')),
  );
  await esperar(tester);
}

Future<String> criarOrcamentoTeste(AquaplinDb db, {int validade = 15}) async {
  final adm = await adminId(db);
  final cliente = await ServicoClientes(db).criar(
    adm,
    const DadosCliente(
      nome: 'Ana Souza',
      tipo: TipoCliente.fixo,
      whatsapp: '48999990000',
    ),
  );
  return ServicoOrcamentos(db).criar(
    adm,
    DadosOrcamento(
      clienteId: cliente,
      tipo: TipoOrcamento.instalacao,
      titulo: 'Troca da bomba',
      data: DateTime.now(),
      validoAte: DateTime.now().add(Duration(days: validade)),
      condicoesPagamento: 'À vista',
      itens: const [
        ItemOrcamentoDados(
          tipo: TipoItemOrcamento.equipamento,
          descricao: 'Bomba 1/2 CV',
          quantidade: 1,
          unidade: 'un',
          valorUnitario: 120000,
          custoUnitario: 85000,
        ),
        ItemOrcamentoDados(
          descricao: 'Mão de obra',
          quantidade: 1,
          valorUnitario: 35000,
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('orçamento: PDF, aprovar vira OS e receita', (tester) async {
    Uint8List? pdf;
    final db = await abrirApp(
      tester,
      overrides: [
        salvarPdfProvider.overrideWithValue((nome, bytes) async {
          pdf = bytes;
          return 'C:/teste/$nome';
        }),
      ],
    );
    await tester.runAsync(() => criarOrcamentoTeste(db));
    await abrirOrcamentos(tester);
    expect(find.text('Ana Souza · Troca da bomba'), findsOneWidget);
    expect(find.text('Em aberto: 1 · R\$ 1.550,00'), findsOneWidget);

    await tocarEsperando(tester, find.text('Ana Souza · Troca da bomba'));
    await esperar(tester);
    expect(find.text('Total ao cliente: R\$ 1.550,00'), findsOneWidget);
    expect(find.text('Resultado previsto: R\$ 700,00'), findsOneWidget);

    await tocarEsperando(tester, find.byKey(const ValueKey('orcamento.pdf')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await esperar(tester);
    expect(pdf, isNotNull);
    expect(String.fromCharCodes(pdf!.take(5)), '%PDF-');
    expect(find.text('Enviado'), findsWidgets);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.aprovar')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('aprovar.confirmar')),
    );
    await esperar(tester);
    expect(find.text('Aprovado'), findsWidgets);
    final (servicos, lancamentos) = (await tester.runAsync(
      () async => (
        await db.select(db.servicos).get(),
        await db.select(db.lancamentos).get(),
      ),
    ))!;
    expect(servicos.single.situacao, SituacaoServico.agendado.codigo);
    expect(lancamentos.single.valorTotal, 155000);
    expect(lancamentos.single.servicoId, servicos.single.id);
    expect(lancamentos.single.origem, OrigemLancamento.orcamento.codigo);
  });

  testWidgets('orçamento: editar a quantidade e duplicar', (tester) async {
    final db = await abrirApp(tester);
    await tester.runAsync(() => criarOrcamentoTeste(db));
    await abrirOrcamentos(tester);
    await tocarEsperando(tester, find.text('Ana Souza · Troca da bomba'));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.editar')),
    );
    await esperar(tester);
    await tester.enterText(find.byKey(const ValueKey('orc.qtd.0')), '2');
    await tester.pump();
    expect(
      find.text('Subtotal R\$ 2.750,00 · Total R\$ 2.750,00'),
      findsOneWidget,
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('orc.salvar')));
    await esperar(tester);
    expect(find.text('Total ao cliente: R\$ 2.750,00'), findsOneWidget);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.duplicar')),
    );
    await esperar(tester);
    expect(find.textContaining('ORC-0002 · Troca da bomba'), findsOneWidget);
    expect(find.text('Total ao cliente: R\$ 2.750,00'), findsOneWidget);
    final n = (await tester.runAsync(
      () async => (await db.select(db.orcamentos).get()).length,
    ))!;
    expect(n, 2);
  });

  testWidgets('orçamento: aviso de vencendo, WhatsApp e modelo pronto', (
    tester,
  ) async {
    Uri? conversa;
    String? arquivo;
    final db = await abrirApp(
      tester,
      overrides: [
        enviarWhatsAppProvider.overrideWithValue((
          nome,
          bytes,
          uri, {
          subpasta = '',
        }) async {
          arquivo = nome;
          conversa = uri;
          return 'C:/teste/$nome';
        }),
      ],
    );
    await tester.runAsync(() => criarOrcamentoTeste(db, validade: 2));
    await abrirOrcamentos(tester);
    expect(
      find.byKey(const ValueKey('orcamentos.aviso_vencendo')),
      findsOneWidget,
    );
    expect(find.textContaining('vence em 2 dias'), findsOneWidget);

    await tocarEsperando(tester, find.text('Ana Souza · Troca da bomba'));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.whatsapp')),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await esperar(tester);
    expect(arquivo, 'Orcam_0001_Ana_Souza.pdf');
    expect(conversa!.host, 'wa.me');
    expect(conversa!.path, '/5548999990000');
    expect(conversa!.queryParameters['text'], startsWith('Olá, Ana!'));
    expect(find.text('Enviado'), findsWidgets);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('orcamento.modelo')),
    );
    await esperar(tester);
    await tester.enterText(
      find.byKey(const ValueKey('pedir.texto')),
      'Troca de bomba',
    );
    await tocarEsperando(tester, find.text('Salvar modelo'));
    await esperar(tester);
    await tocarEsperando(tester, find.text('Fechar'));
    await esperar(tester);

    await tocarEsperando(tester, find.byKey(const ValueKey('orcamentos.novo')));
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('orc.modelo')));
    await tocarEsperando(tester, find.textContaining('Troca de bomba ·').last);
    await esperar(tester);
    expect(
      find.text('Subtotal R\$ 1.550,00 · Total R\$ 1.550,00'),
      findsOneWidget,
    );
    expect(find.text('Bomba 1/2 CV'), findsOneWidget);
  });
}
