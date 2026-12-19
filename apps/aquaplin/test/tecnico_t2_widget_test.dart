import 'dart:io';

import 'package:aquaplin/dados/servicos.dart';
import 'package:aquaplin/dados/sincronizacao.dart';
import 'package:aquaplin/servicos/anexos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'financeiro_widget_test.dart' show adminId;
import 'widget_test.dart'
    show abrirAba, abrirApp, esperar, hasher, tocarEsperando;

void main() {
  testWidgets(
    'celular: equipamento, manutenção com foto, tarefas e aviso de produto',
    (tester) async {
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
        clienteId = await ServicoClientes(
          pc,
        ).criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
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
        await ServicoEstoque(pc).registrarEstoqueInicial(
          adm,
          clienteId,
          cloro,
          1,
          data: DateTime(2026),
        );
        await ServicoEstoque(pc)
            .definirItem(adm, clienteId, cloro, estoqueMinimo: 2);
        final central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
        servidor = await ServidorSincronizacao.iniciar(
          central,
          porta: 0,
          endereco: InternetAddress.loopbackIPv4,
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

      // Equipamentos do cliente.
      expect(
        find.byKey(const ValueKey('cel.equip.Motor da piscina')),
        findsOneWidget,
      );
      expect(find.textContaining('sem manutenção registrada'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('cel.equip.Motor da piscina')),
      );
      await esperar(tester);
      expect(find.text('Dancor'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('equip.registrarManutencao')),
      );
      await esperar(tester);
      await tester.enterText(
        find.byKey(const ValueKey('manutencao.descricao')),
        'Troca do selo mecânico',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('manutencao.salvar')),
      );
      await esperar(tester);
      expect(find.text('Manutenção guardada'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('anexos.galeria')).last,
      );
      await esperar(tester);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('anexo.confirmar')),
      );
      await esperar(tester);
      expect(find.text('Nenhuma foto ou documento.'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('fotosManutencao.concluir')),
      );
      await esperar(tester);
      await tester.scrollUntilVisible(
        find.textContaining('Troca do selo mecânico'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('Troca do selo mecânico'), findsOneWidget);
      await tester.pageBack();
      await esperar(tester);
      expect(find.textContaining('última manutenção'), findsOneWidget);

      // Produto acabando: avisar o escritório.
      expect(find.byKey(const ValueKey('cel.acabando')), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('cel.avisar.Cloro granulado')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('aviso.observacoes')),
        'Só para a próxima visita',
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('aviso.enviar')));
      await esperar(tester);
      expect(find.textContaining('escritório avisado'), findsOneWidget);

      // Serviço de limpeza com tarefas marcadas com um toque.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('cel.registrarServico')),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('cel.registrarServico')),
      );
      await esperar(tester);
      await tocarEsperando(tester, find.byKey(const ValueKey('servico.tipo')));
      await tocarEsperando(tester, find.text('Limpeza').last);
      expect(find.byKey(const ValueKey('servico.editarTarefas')), findsNothing);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.tarefa.Aspirar o fundo')),
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.tarefa.Retrolavar o filtro')),
      );
      // Já vem tudo marcado: o técnico só desmarca o que não fez.
      expect(find.text('Tarefas feitas (5 de 7)'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.salvar')),
      );
      await esperar(tester);

      await tester.pageBack();
      await esperar(tester);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('cel.sincronizar')),
      );
      await esperar(tester, 30);
      expect(find.text('Tudo enviado ao escritório'), findsOneWidget);

      await tester.runAsync(() async {
        final m = await ServicoAtendimentos(pc)
            .manutencoesDoCliente(adm, clienteId);
        expect(m.single.manutencao.descricao, 'Troca do selo mecânico');
        final fotos = await ServicoAnexos(pc, pasta: pastaPc.path).listar(
          adm,
          clienteId,
          entidade: EntidadeAnexo.manutencao,
          entidadeId: m.single.manutencao.id,
        );
        expect(fotos, hasLength(1));
        final s = (await ServicoAtendimentos(pc).listar(adm, clienteId)).single;
        expect(listaTarefas(s.servico.tarefas), [
          'Escovar paredes e bordas',
          'Peneirar a superfície',
          'Limpar o cesto do skimmer',
          'Limpar o pré-filtro da bomba',
          'Medir a água',
        ]);
        final avisos = await ServicoAvisosReposicao(pc).abertos(adm);
        expect(avisos.single.aviso.observacoes, 'Só para a próxima visita');
      });
    },
  );

  testWidgets('PC: sino mostra o aviso do técnico e tarefas são editáveis', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await tester.runAsync(() async {
      final adm = await adminId(db);
      final tec = await ServicoUsuarios(db, hasher: hasher).criar(
        executorId: adm,
        nome: 'Carlos',
        login: 'carlos',
        perfil: Perfil.tecnico,
        senhaProvisoria: 'Piscina123',
      );
      final cliente = await ServicoClientes(db).criar(
        adm,
        const DadosCliente(nome: 'Carla Lima', tipo: TipoCliente.fixo),
      );
      final cloro = await ServicoProdutos(db).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Genco',
          categoria: 'Cloro',
          nome: 'Cloro granulado',
          unidade: 'kg',
        ),
      );
      await ServicoAvisosReposicao(db).avisar(tec, cliente, cloro);
    });
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first))
        .read(versaoEstoqueProvider.notifier)
        .alterou();
    await esperar(tester);
    // O aviso chega (no uso real, com a sincronização).
    await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.cadastro.clientes')),
    );
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('notificacoes')));
    expect(
      find.textContaining('Cloro granulado – Genco acabando na casa de Carla'),
      findsOneWidget,
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('notificacoes.reposicao')),
    );
    await esperar(tester);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('aviso.resolver.Carla Lima')),
    );
    await esperar(tester);
    expect(find.text('Nenhum aviso em aberto.'), findsOneWidget);
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    // Tarefas do tipo "Limpeza": o escritório muda a lista.
    await tocarEsperando(tester, find.text('Carla Lima'));
    await esperar(tester);
    await abrirAba(tester, 'servicos');
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('servicos.novo.ROTINA')),
    );
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.tipo')));
    await tocarEsperando(tester, find.text('Limpeza').last);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('servico.editarTarefas')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('tarefas.texto')),
      'Aspirar\nEscovar\nLimpar a borda',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('tarefas.salvar')));
    await esperar(tester);
    expect(find.text('Tarefas feitas (0 de 3)'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('servico.todasTarefas')),
    );
    expect(find.text('Tarefas feitas (3 de 3)'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.salvar')));
    await esperar(tester);
    final s = await tester.runAsync(
      () async => (await ServicoAtendimentos(db).listar(
        (await (db.select(
          db.usuarios,
        )..where((u) => u.login.equals('emerson'))).getSingle()).id,
        (await db.select(db.clientes).getSingle()).id,
      )),
    );
    expect(listaTarefas(s!.single.servico.tarefas), [
      'Aspirar',
      'Escovar',
      'Limpar a borda',
    ]);
  });
}
