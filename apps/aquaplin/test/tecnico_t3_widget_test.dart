import 'dart:io';

import 'package:aquaplin/dados/sincronizacao.dart';
import 'package:aquaplin/servicos/anexos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show abrirApp, esperar, hasher, tocarEsperando;

void main() {
  testWidgets('celular: registrar rápido e corrigir serviço, água e despesa', (
    tester,
  ) async {
    final httpAntes = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = httpAntes);
    final pc = AquaplinDb(NativeDatabase.memory());
    addTearDown(pc.close);
    final pastaPc = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('aquaplin_pc_'),
    ))!;
    addTearDown(() => pastaPc.delete(recursive: true));
    late ServidorSincronizacao servidor;
    late String codigo;
    late String clienteId;
    late String adm;
    await tester.runAsync(() async {
      adm = await ServicoAutenticacao(pc, hasher: hasher)
          .criarAdministradorInicial(
            nome: 'Emerson',
            login: 'emerson',
            senha: 'Aquaplin1',
          );
      final tec = await ServicoUsuarios(pc, hasher: hasher).criar(
        executorId: adm,
        nome: 'Carlos Técnico',
        login: 'carlos',
        perfil: Perfil.tecnico,
        senhaProvisoria: 'Piscina123',
      );
      await (pc.update(pc.usuarios)..where((u) => u.id.equals(tec))).write(
        const UsuariosCompanion(trocarSenha: Value(false)),
      );
      clienteId = await ServicoClientes(pc)
          .criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
      final eq = ServicoEquipamentos(pc);
      await eq.criar(
        adm,
        clienteId,
        DadosEquipamento(
          identificacao: 'Motor da piscina',
          categoriaId: (await eq.categorias(adm))
              .firstWhere((c) => c.nome == 'Motores')
              .id,
          marca: 'Dancor',
        ),
      );
      final cloro = await ServicoProdutos(pc).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Genco',
          categoria: 'Cloro',
          nome: 'Cloro granulado',
          unidade: 'kg',
        ),
      );
      await ServicoEstoque(
        pc,
      ).registrarEstoqueInicial(adm, clienteId, cloro, 1, data: DateTime(2026));
      await ServicoEstoque(pc)
          .definirItem(adm, clienteId, cloro, estoqueMinimo: 2);
      final central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
      servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: 0,
        endereco: InternetAddress.loopbackIPv4,
      );
      await ServicoFinanceiro(
        pc,
        pastaAnexos: pastaPc.path,
      ).registrarDespesaTecnico(
        tec,
        DadosDespesaTecnico(
          descricao: 'Gasolina',
          valor: 5000,
          categoriaId: idCategoriaPadrao(
            TipoLancamento.despesa,
            'Deslocamento',
          ),
          subcategoriaId: idCategoriaPadrao(
            TipoLancamento.despesa,
            'Deslocamento',
            'Combustível',
          ),
          data: DateTime.now(),
          forma: TipoFormaPagamento.pix,
        ),
      );
      codigo = (await central.iniciarPareamento(adm, tec, '')).codigo;
    });
    addTearDown(() => tester.runAsync(servidor.parar));

    await abrirApp(
      tester,
      tecnico: true,
      admin: false,
      overrides: [
        ...overridesCelular(),
        escolherFotosCelularProvider.overrideWithValue(
          (_) async => [(nome: 'selo.jpg', bytes: List.filled(600, 9))],
        ),
      ],
    );
    await tester.enterText(
      find.byKey(const ValueKey('cel.endereco')),
      '127.0.0.1:${servidor.porta}',
    );
    await tester.enterText(find.byKey(const ValueKey('cel.codigo')), codigo);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.conectar')));
    await esperar(tester, 40);
    await tester.enterText(find.byKey(const ValueKey('cel.login')), 'carlos');
    await tester.enterText(
      find.byKey(const ValueKey('cel.senha')),
      'Piscina123',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.entrar')));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.cliente.João')),
    );
    await esperar(tester);

    // Registrar serviço: já vem com Limpeza e todas as tarefas marcadas.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.registrarServico')),
    );
    await esperar(tester);
    expect(find.text('Tarefas feitas (7 de 7)'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('servico.descricao')),
      'Limpesa',
    );
    // "Salvar e medir água": a medição abre em seguida.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('servico.salvarMedir')),
    );
    await esperar(tester);
    expect(find.text('Medir a água'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('agua.valor.PH')), '7,4');
    await tester.enterText(
      find.byKey(const ValueKey('agua.valor.CLORO_LIVRE')),
      '1',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.salvar')));
    await esperar(tester);

    // Corrigir a medição: abre preenchida, troca só o pH.
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.corrigirAgua')),
    );
    await esperar(tester);
    expect(find.text('Corrigir a medição'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('agua.valor.PH')), '7,6');
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.salvar')));
    await esperar(tester);

    // Corrigir o serviço (erro de digitação na descrição).
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('cel.servico.Limpeza')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.servico.Limpeza')),
    );
    await esperar(tester);
    expect(find.text('Corrigir'), findsWidgets);
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.editar')));
    await esperar(tester);
    expect(find.text('Corrigir serviço'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('servico.descricao')),
      'Limpeza',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.salvar')));
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.fechar')));
    await esperar(tester);

    // Manutenção: registra e depois corrige pelo histórico do equipamento.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('cel.equip.Motor da piscina')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.equip.Motor da piscina')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('equip.registrarManutencao')),
    );
    await esperar(tester);
    await tester.enterText(
      find.byKey(const ValueKey('manutencao.descricao')),
      'Troca do selo',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('manutencao.salvar')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('fotosManutencao.concluir')),
    );
    await esperar(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('equip.evento.Manutenção')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('equip.evento.Manutenção')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('fotosManutencao.corrigir')),
    );
    await esperar(tester);
    expect(find.text('Corrigir manutenção'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('manutencao.descricao')),
      'Troca do selo mecânico',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('manutencao.salvar')),
    );
    await esperar(tester);
    expect(find.textContaining('Troca do selo mecânico'), findsOneWidget);
    await tester.pageBack();
    await esperar(tester);
    await tester.pageBack();
    await esperar(tester);

    // Despesa aguardando aprovação: toca e corrige o valor.
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.despesas')));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('despesas.item.Gasolina')),
    );
    await esperar(tester);
    expect(find.text('Corrigir despesa'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('despesa.valor')),
      '55,00',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('despesa.salvar')));
    await esperar(tester);
    // Nova despesa: "Gasolina" vira botão de um toque.
    await tocarEsperando(tester, find.byKey(const ValueKey('despesas.nova')));
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('despesa.rapida.Gasolina')),
    );
    expect(find.text('Deslocamento'), findsWidgets);
    expect(find.text('Combustível'), findsWidgets);
    await tester.pageBack();
    await esperar(tester);
    await tester.pageBack();
    await esperar(tester);

    await tocarEsperando(tester, find.byKey(const ValueKey('cel.sincronizar')));
    await esperar(tester, 40);

    await tester.runAsync(() async {
      final s = (await ServicoAtendimentos(pc).listar(adm, clienteId)).single;
      expect(s.servico.descricao, 'Limpeza');
      expect(listaTarefas(s.servico.tarefas), hasLength(7));
      final m = await ServicoAgua(pc).ultima(adm, clienteId);
      expect(m!.medicao.ph, 7.6);
      expect(m.medicao.servicoId, s.id);
      final d = await (pc.select(
        pc.lancamentos,
      )..where((l) => l.descricao.equals('Gasolina'))).getSingle();
      expect(d.valorTotal, 5500);
      final rejeitadas = await (pc.select(
        pc.operacoesRecebidas,
      )..where((o) => o.situacao.equals('REJEITADA'))).get();
      expect(rejeitadas, isEmpty);
    });
  });
}
