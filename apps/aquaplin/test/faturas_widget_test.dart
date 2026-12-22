import 'dart:typed_data';

import 'package:aquaplin/orcamentos/tela_orcamentos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show abrirMenuFinanceiro, adminId;
import 'widget_test.dart' show abrirApp, esperar, tocarEsperando;

Finder _k(String chave) => find.byKey(ValueKey(chave));

String _texto(WidgetTester t, String chave) => t.widget<Text>(_k(chave)).data!;

void main() {
  testWidgets('fatura: gerar, ajustar 350 para 320, emitir, receber e PDF', (
    tester,
  ) async {
    final pdfs = <String, Uint8List>{};
    final conversas = <Uri>[];
    final db = await abrirApp(
      tester,
      overrides: [
        salvarPdfProvider.overrideWithValue((nome, bytes) async {
          pdfs[nome] = bytes;
          return nome;
        }),
        enviarWhatsAppProvider.overrideWithValue((
          nome,
          bytes,
          uri, {
          subpasta = '',
        }) async {
          conversas.add(uri);
          return '$subpasta/$nome';
        }),
      ],
    );
    final adm = await adminId(db);
    final cliente = (await tester.runAsync(() async {
      final clientes = ServicoClientes(db);
      final c = await clientes.criar(
        adm,
        const DadosCliente(
          nome: 'Ana Castro',
          tipo: TipoCliente.fixo,
          whatsapp: '48999990000',
        ),
      );
      await clientes.reajustarMensalidade(
        adm,
        c,
        valor: 350,
        vigenteDesde: DateTime(2020),
      );
      return c;
    }))!;

    await abrirMenuFinanceiro(tester, 'mensalidades');
    await esperar(tester);
    await tocarEsperando(tester, _k('faturas.gerar'));
    await esperar(tester);
    await tocarEsperando(tester, _k('faturas.gerarRascunhos'));
    await esperar(tester);
    // Rascunho ainda não é conta a receber.
    expect(_texto(tester, 'faturas.resumo.rascunhos'), 'R\$ 350,00');
    expect(_texto(tester, 'faturas.resumo.faturado'), 'R\$ 0,00');

    await tocarEsperando(tester, find.text('Ana Castro'));
    await esperar(tester);
    await tocarEsperando(tester, _k('fatura.ajustar'));
    await tester.enterText(_k('ajuste.valor'), '30,00');
    await tester.pump();
    expect(_texto(tester, 'ajuste.previa'), 'De R\$ 350,00 para R\$ 320,00');
    // Sem justificativa não salva.
    await tocarEsperando(tester, _k('ajuste.salvar'));
    expect(find.text('Escreva a justificativa'), findsOneWidget);
    await tester.enterText(_k('ajuste.motivo'), 'Faltou uma visita');
    await tocarEsperando(tester, _k('ajuste.salvar'));
    await esperar(tester);
    expect(find.textContaining('Faltou uma visita'), findsWidgets);
    // Histórico em português, sem códigos.
    expect(
      find.textContaining('Valor final: de R\$ 350,00 para R\$ 320,00'),
      findsOneWidget,
    );

    // Rascunho não vai para o cliente.
    expect(_k('fatura.whatsapp'), findsNothing);
    await tocarEsperando(tester, _k('fatura.emitir'));
    await esperar(tester);
    expect(_texto(tester, 'fatura.titulo'), contains('·'));
    await tocarEsperando(tester, _k('fatura.pdf'));
    await esperar(tester);
    final mes = DateTime.now();
    expect(
      pdfs.keys.single,
      'Fatura_${mes.year}-${'${mes.month}'.padLeft(2, '0')}_Ana_Castro.pdf',
    );
    expect(String.fromCharCodes(pdfs.values.single.take(5)), '%PDF-');

    await tester.runAsync(
      () => ServicoFinanceiro(db).salvarChavePix(adm, 'pix@teste.com'),
    );
    // Enviar pelo WhatsApp: valor final da fatura, e fica no histórico.
    await tocarEsperando(tester, _k('fatura.whatsapp'));
    await esperar(tester);
    final texto = conversas.single.queryParameters['text']!;
    expect(conversas.single.path, contains('5548999990000'));
    expect(texto, contains('Olá, Ana! Segue a fatura de'));
    expect(texto, contains('R\$ 320,00'));
    expect(texto, contains('Chave Pix para pagamento: pix@teste.com'));
    expect(texto, isNot(contains('350')));
    expect(find.textContaining('Enviada pelo WhatsApp'), findsOneWidget);

    // Recebe 200 agora: fica parcialmente paga, faltando 120.
    await tocarEsperando(tester, _k('fatura.receber'));
    await esperar(tester);
    await tester.enterText(_k('baixa.valor'), '200,00');
    await tocarEsperando(tester, _k('baixa.salvar'));
    await esperar(tester);
    expect(_texto(tester, 'fatura.titulo'), contains('Parcialmente paga'));
    await tocarEsperando(tester, _k('fatura.fechar'));
    expect(_texto(tester, 'faturas.resumo.faturado'), 'R\$ 320,00');
    expect(_texto(tester, 'faturas.resumo.recebido'), 'R\$ 200,00');
    expect(_texto(tester, 'faturas.resumo.pendente'), 'R\$ 120,00');

    // Da lista, com um clique; agora avisa o que falta.
    await tocarEsperando(
      tester,
      find.byTooltip('Enviar a fatura pelo WhatsApp'),
    );
    await esperar(tester);
    expect(
      conversas.last.queryParameters['text'],
      contains('Falta pagar R\$ 120,00'),
    );

    // A mensalidade do cadastro não mudou.
    final m = (await tester.runAsync(
      () => db.select(db.mensalidades).getSingle(),
    ))!;
    expect(m.clienteId, cliente);
    expect(m.valor, 350);
  });

  testWidgets('emite todos os rascunhos com um clique e filtra', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    final adm = await adminId(db);
    await tester.runAsync(() async {
      final clientes = ServicoClientes(db);
      final ids = <String>{};
      for (final nome in ['Ana', 'Bia', 'Caio']) {
        final c = await clientes.criar(
          adm,
          DadosCliente(nome: nome, tipo: TipoCliente.fixo),
        );
        await clientes.reajustarMensalidade(
          adm,
          c,
          valor: 100,
          vigenteDesde: DateTime(2020),
        );
        ids.add(c);
      }
      await ServicoFinanceiro(db).gerarFaturas(adm, DateTime.now(), ids);
    });
    await abrirMenuFinanceiro(tester, 'mensalidades');
    await esperar(tester);
    await tocarEsperando(tester, _k('faturas.emitir'));
    await tocarEsperando(tester, _k('faturas.emitir.confirmar'));
    await esperar(tester);
    expect(_texto(tester, 'faturas.resumo.faturado'), 'R\$ 300,00');
    expect(_k('faturas.emitir'), findsNothing);

    await tester.enterText(_k('faturas.texto'), 'bia');
    await esperar(tester);
    expect(find.text('Bia'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);
  });
}
