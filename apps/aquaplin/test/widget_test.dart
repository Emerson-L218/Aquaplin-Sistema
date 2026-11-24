import 'dart:io';

import 'package:aquaplin/dados/banco_local.dart';
import 'package:aquaplin/dados/servicos.dart';
import 'package:aquaplin/main.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final hasher = HasherSenha(parametros: ParametrosArgon2.testes);

/// Abre o app com um banco em memória. Com [admin], o banco já tem o
/// administrador "emerson" (senha Aquaplin1) e o login é feito pela tela.
Future<AquaplinDb> abrirApp(
  WidgetTester tester, {
  bool tecnico = false,
  bool admin = true,
  bool entrar = true,
}) async {
  tester.view.physicalSize = tecnico
      ? const Size(412, 915)
      : const Size(1366, 768);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = AquaplinDb(NativeDatabase.memory());
  addTearDown(db.close);
  final pastaBackups = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('aquaplin_widget_'),
  ))!;
  addTearDown(() => pastaBackups.delete(recursive: true));

  if (admin) {
    await tester.runAsync(
      () => ServicoAutenticacao(db, hasher: hasher).criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      ),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bancoProvider.overrideWithValue(db),
        caminhoBancoProvider.overrideWithValue('/dados/aquaplin.sqlite'),
        pastaBackupsProvider.overrideWithValue(pastaBackups.path),
        hasherProvider.overrideWithValue(hasher),
      ],
      child: AquaplinApp(modoTecnico: tecnico),
    ),
  );
  await tester.runAsync(() => db.customSelect('SELECT 1').get());
  await tester.pumpAndSettle();
  if (admin && entrar && !tecnico) {
    await fazerLogin(tester, 'emerson', 'Aquaplin1');
  }
  return db;
}

Future<void> fazerLogin(WidgetTester tester, String login, String senha) async {
  await tester.enterText(find.byKey(const ValueKey('login.usuario')), login);
  await tester.enterText(find.byKey(const ValueKey('login.senha')), senha);
  await tester.runAsync(() async {
    await tester.tap(find.byKey(const ValueKey('login.entrar')));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

/// Executa um toque que dispara trabalho assíncrono real (banco, hash).
Future<void> tocarEsperando(WidgetTester tester, Finder alvo) async {
  await tester.tap(alvo);
  for (var i = 0; i < 15; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('janela principal tem a barra de título e os menus da 1ª etapa', (
    tester,
  ) async {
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
      expect(
        find.byKey(ValueKey('menu.$codigo')),
        findsOneWidget,
        reason: 'menu $codigo',
      );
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
      find.byKey(const ValueKey('menu.cadastro.clientes')),
    );
    expect(clientes.onPressed, isNull);
    expect(find.text('Entrega 3'), findsOneWidget);
    expect(find.text('Entrega 8'), findsOneWidget);
  });

  testWidgets('página inicial mostra o estado real do banco', (tester) async {
    await abrirApp(tester);
    expect(find.text('Banco aberto e verificado'), findsOneWidget);
    expect(find.text('/dados/aquaplin.sqlite'), findsOneWidget);
    expect(find.byKey(const ValueKey('usuario.nome')), findsOneWidget);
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

  testWidgets('layout do técnico (celular) abre o banco local', (tester) async {
    await abrirApp(tester, tecnico: true);
    expect(find.text('Aplicativo do Técnico'), findsOneWidget);
    expect(find.text('Banco local funcionando'), findsOneWidget);
  });

  testWidgets('banco novo pede para criar o administrador', (tester) async {
    await abrirApp(tester, admin: false);
    expect(
      find.text('Bem-vindo! Crie o administrador do sistema'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('inicial.nome')),
      'Emerson',
    );
    await tester.enterText(
      find.byKey(const ValueKey('inicial.login')),
      'emerson',
    );
    await tester.enterText(
      find.byKey(const ValueKey('inicial.senha')),
      'Aquaplin1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('inicial.confirma')),
      'Aquaplin1',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('inicial.criar')));
    expect(find.text('SISTEMAS'), findsOneWidget);
    expect(find.text('Emerson'), findsWidgets);
    expect(find.text('Administrador'), findsOneWidget);
  });

  testWidgets('senha errada mostra erro e não entra', (tester) async {
    await abrirApp(tester, entrar: false);
    await fazerLogin(tester, 'emerson', 'errada123');
    expect(find.byKey(const ValueKey('acesso.erro')), findsOneWidget);
    expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
    expect(find.byKey(const ValueKey('menu.cadastro')), findsNothing);
  });

  testWidgets('trocar usuário volta para a tela de login', (tester) async {
    await abrirApp(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('usuario.sair')));
    expect(find.text('Entrar no AquaPlin Sistemas'), findsOneWidget);
  });

  testWidgets(
    'gestor troca a senha provisória e não vê Usuários nem Relatórios',
    (tester) async {
      final db = await abrirApp(tester, entrar: false);
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        await ServicoUsuarios(db, hasher: hasher).criar(
          executorId: adm.id,
          nome: 'Maria Gestora',
          login: 'maria',
          perfil: Perfil.gestor,
          senhaProvisoria: 'Provisoria1',
        );
      });
      await fazerLogin(tester, 'maria', 'Provisoria1');
      expect(find.text('Defina sua senha pessoal'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('senha.atual')),
        'Provisoria1',
      );
      await tester.enterText(
        find.byKey(const ValueKey('senha.nova')),
        'MinhaSenha9',
      );
      await tester.enterText(
        find.byKey(const ValueKey('senha.confirma')),
        'MinhaSenha9',
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('senha.salvar')));

      expect(find.text('Maria Gestora'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu.relatorios')),
        findsNothing,
        reason: 'relatórios de consumo são só do administrador',
      );
      await tester.tap(find.byKey(const ValueKey('menu.configuracoes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('menu.config.backup')), findsOneWidget);
      expect(find.byKey(const ValueKey('menu.config.usuarios')), findsNothing);
    },
  );

  testWidgets('administrador cadastra um técnico pela tela de usuários', (
    tester,
  ) async {
    final db = await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.configuracoes')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.config.usuarios')),
    );
    expect(find.text('Usuários e permissões'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('usuarios.novo')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('novo.nome')),
      'João Técnico',
    );
    await tester.enterText(find.byKey(const ValueKey('novo.login')), 'joao');
    await tester.enterText(
      find.byKey(const ValueKey('novo.senha')),
      'Provisoria1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('novo.confirma')),
      'Provisoria1',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('novo.salvar')));

    expect(find.text('João Técnico'), findsWidgets);
    final criado = await tester.runAsync(
      () => (db.select(
        db.usuarios,
      )..where((u) => u.login.equals('joao'))).getSingle(),
    );
    expect(criado!.perfil, Perfil.tecnico.codigo);
    expect(criado.trocarSenha, isTrue);
  });

  testWidgets('backup manual aparece na lista', (tester) async {
    await abrirApp(tester);
    await tester.tap(find.byKey(const ValueKey('menu.configuracoes')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.config.backup')),
    );
    expect(find.text('Nenhum backup na pasta.'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('backup.agora')));
    expect(find.text('Nenhum backup na pasta.'), findsNothing);
    expect(find.textContaining('aquaplin-'), findsWidgets);
  });
}
