import 'dart:convert';
import 'dart:io';

import 'package:aquaplin/dados/sincronizacao.dart';
import 'package:aquaplin/servicos/anexos.dart';
import 'package:aquaplin/tecnico/tela_principal_tecnico.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show abrirApp, esperar, hasher, tocarEsperando;

void main() {
  testWidgets('celular: ver foto antiga do PC e corrigir produto sem serviço', (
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
      await ServicoAnexos(pc, pasta: pastaPc.path).adicionar(
        adm,
        clienteId: clienteId,
        entidade: EntidadeAnexo.cliente,
        entidadeId: clienteId,
        nomeArquivo: 'casa.jpg',
        bytes: base64Decode(_png),
        legenda: 'Casa de máquinas',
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

    // A foto foi tirada no escritório: aparece como "Ver foto".
    final foto = find.byKey(const ValueKey('anexo.casa.jpg'));
    await tester.scrollUntilVisible(
      foto,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ver foto'), findsOneWidget);
    await tester.tap(foto);
    await esperar(tester, 40);
    expect(find.byKey(const ValueKey('anexo.foto')), findsOneWidget);
    expect(find.text('Casa de máquinas'), findsWidgets);
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Ver foto'), findsNothing);

    // Aplicar produto sem serviço e corrigir a quantidade.
    final cloro = find.textContaining('Cloro granulado').first;
    await tester.scrollUntilVisible(
      cloro,
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tocarEsperando(tester, cloro);
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.quantidade')),
      '0,5',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.gravar')),
    );
    await esperar(tester);
    final corrigir = find.byKey(
      const ValueKey('cel.corrigirAvulsa.Cloro granulado'),
    );
    expect(corrigir, findsOneWidget);
    await tocarEsperando(tester, corrigir);
    await tester.enterText(
      find.byKey(const ValueKey('corrigirAvulsa.campo')),
      '0,3',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('corrigirAvulsa.salvar')),
    );
    await esperar(tester);
    expect(find.textContaining('0,3'), findsWidgets);

    // Fotos do escritório: espaço usado e a opção da agenda.
    await tester.pageBack();
    await esperar(tester);
    await tester.tap(find.byKey(const ValueKey('cel.menu')));
    await tester.pumpAndSettle();
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.menuFotos')));
    expect(find.byKey(const ValueKey('cel.fotosEspaco')), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.fotosAgenda')));
    final sw = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('cel.fotosAgenda')),
    );
    expect(sw.value, isFalse);

    // Sincroniza: a correção chega ao PC.
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.sincronizar')));
    await esperar(tester, 40);
    final saidas = (await tester.runAsync(
      () => (pc.select(
        pc.movimentacoesEstoque,
      )..where((m) => m.tipo.equals('SAIDA'))).get(),
    ))!;
    expect(
      saidas.where((m) => m.situacao != 'ESTORNADA').map((m) => m.quantidade),
      [0.3],
    );
    expect(mostrarFotosDoEscritorio, isNotNull);
  });
}

/// Imagem de 1×1 pixel (a tela precisa de uma foto de verdade).
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
