import 'dart:io';

import 'package:aquaplin/clientes/importacao_clientes.dart';
import 'package:aquaplin/dados/atualizacao.dart';
import 'package:aquaplin/dados/banco_local.dart';
import 'package:aquaplin/dados/servicos.dart';
import 'package:aquaplin/dados/sincronizacao.dart';
import 'package:aquaplin/main.dart';
import 'package:aquaplin/servicos/anexos.dart';
import 'package:aquaplin/tecnico/leitor_cupom.dart';
import 'package:aquaplin/produtos/tela_importacao_produtos.dart';
import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

final hasher = HasherSenha(parametros: ParametrosArgon2.testes);

/// ViaCEP simulado: os testes não dependem de internet.
final cepFixo = ServicoCep(
  buscar: (url) async => url.path.contains('88130000')
      ? '{"cep":"88130-000","logradouro":"Rua das Piscinas",'
            '"bairro":"Centro","localidade":"Palhoça","uf":"SC"}'
      : '{"erro": "true"}',
);

/// Abre o app com um banco em memória. Com [admin], o banco já tem o
/// administrador "emerson" (senha Aquaplin1) e o login é feito pela tela.
Future<AquaplinDb> abrirApp(
  WidgetTester tester, {
  bool tecnico = false,
  bool admin = true,
  bool entrar = true,
  ServicoCep? cep,
  List<Override> overrides = const [],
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
        pastaAnexosProvider.overrideWithValue('${pastaBackups.path}/anexos'),
        hasherProvider.overrideWithValue(hasher),
        servicoCepProvider.overrideWithValue(cep ?? cepFixo),
        ...overrides,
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

/// Deixa terminar trabalho assíncrono real (banco) disparado pela tela.
Future<void> esperar(WidgetTester tester, [int vezes = 15]) async {
  for (var i = 0; i < vezes; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

/// Abre uma aba da ficha do cliente (ex.: 'piscinas', 'historico').
Future<void> abrirAba(WidgetTester tester, String aba) =>
    tocarEsperando(tester, find.byKey(ValueKey('ficha.aba.$aba')));

/// Executa um toque que dispara trabalho assíncrono real (banco, hash).
Future<void> tocarEsperando(WidgetTester tester, Finder alvo) async {
  // Duas vezes: a primeira rolagem pode mudar a altura da tela (campos que
  // se ajustam ao espaço), deixando o alvo ainda na borda.
  for (var i = 0; i < 2; i++) {
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
  }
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
      'financeiro',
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
    // Agenda entrou na F4 (financeiro).
    expect(find.byKey(const ValueKey('menu.agenda')), findsOneWidget);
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
    final clientes = tester.widget<MenuItemButton>(
      find.byKey(const ValueKey('menu.cadastro.clientes')),
    );
    expect(clientes.onPressed, isNotNull);
    final historico = tester.widget<MenuItemButton>(
      find.byKey(const ValueKey('menu.cadastro.historico')),
    );
    expect(historico.onPressed, isNotNull);
  });

  testWidgets('página inicial mostra o estado real do banco', (tester) async {
    await abrirApp(tester);
    expect(find.text('Banco aberto e verificado'), findsOneWidget);
    expect(find.text('/dados/aquaplin.sqlite'), findsOneWidget);
    expect(find.byKey(const ValueKey('usuario.nome')), findsOneWidget);
    expect(find.text('${catalogoPermissoes.length}'), findsOneWidget);
    expect(find.text('Banco de dados OK'), findsOneWidget);
    expect(find.text('v$versaoSistema'), findsWidgets);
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

  testWidgets('celular conecta ao PC, aplica produto sem rede e sincroniza', (
    tester,
  ) async {
    // Rede de verdade (localhost): o teste de tela bloqueia HTTP por padrão.
    final httpAntes = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = httpAntes);
    // PC do escritório (banco próprio + servidor real em localhost).
    final pc = AquaplinDb(NativeDatabase.memory());
    addTearDown(pc.close);
    final pastaPc = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('aquaplin_pc_'),
    ))!;
    addTearDown(() => pastaPc.delete(recursive: true));
    late ServidorSincronizacao servidor;
    late String codigo;
    late String clienteId;
    late String cloro;
    late String adm;
    await tester.runAsync(() async {
      final auth = ServicoAutenticacao(pc, hasher: hasher);
      adm = await auth.criarAdministradorInicial(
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
      clienteId = await ServicoClientes(pc).criar(
        adm,
        DadosCliente(
          nome: 'João',
          tipo: TipoCliente.fixo,
          whatsapp: '(48) 99999-1234',
          diasAtendimento: DiaSemana.values.toSet(),
        ),
      );
      cloro = await ServicoProdutos(pc).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'Genco',
          categoria: 'Cloro',
          nome: 'Cloro granulado',
          unidade: 'kg',
        ),
      );
      await ServicoEstoque(pc)
          .registrarEstoqueInicial(adm, clienteId, cloro, 5);
      // O PC já tem uma versão nova do app do técnico para entregar.
      await Directory('${pastaPc.path}/apk').create();
      await File('${pastaPc.path}/apk/AquaPlin-Tecnico-9.9.9.apk')
          .writeAsString('app novo');
      final central = SincronizacaoCentral(
        pc,
        pastaAnexos: pastaPc.path,
        pacotes: PacotesAtualizacao('${pastaPc.path}/apk'),
      );
      servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: 0,
        endereco: InternetAddress.loopbackIPv4,
      );
      codigo = (await central.iniciarPareamento(adm, tec, '')).codigo;
    });
    addTearDown(() => tester.runAsync(servidor.parar));

    // Celular novo: pede para conectar.
    await abrirApp(
      tester,
      tecnico: true,
      admin: false,
      overrides: [
        ...overridesCelular(),
        escolherFotosCelularProvider.overrideWithValue(
          (_) async => [(nome: 'cupom.jpg', bytes: List.filled(800, 7))],
        ),
        lerTextoDaFotoProvider.overrideWithValue(
          (_, _) async => 'CASA DAS PISCINAS\nSUBTOTAL 36,00\nTOTAL R\$ 35,90',
        ),
      ],
    );
    expect(find.text('Conectar ao computador do escritório'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('cel.endereco')),
      '127.0.0.1:${servidor.porta}',
    );
    await tester.enterText(find.byKey(const ValueKey('cel.codigo')), codigo);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.conectar')));
    await esperar(tester, 40);
    expect(find.byKey(const ValueKey('cel.login')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('cel.login')), 'carlos');
    await tester.enterText(
      find.byKey(const ValueKey('cel.senha')),
      'Piscina123',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.entrar')));
    await esperar(tester);
    expect(find.text('Tudo enviado ao escritório'), findsOneWidget);

    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.cliente.João')),
    );
    await esperar(tester);
    expect(find.text('Produtos na casa do cliente'), findsOneWidget);
    expect(find.text('5 kg'), findsOneWidget);
    expect(find.byKey(const ValueKey('contato.whatsapp')), findsOneWidget);
    await tocarEsperando(tester, find.text('Cloro granulado – Genco'));
    await tester.enterText(
      find.byKey(const ValueKey('lancamento.quantidade')),
      '2',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('lancamento.gravar')),
    );
    await esperar(tester);
    expect(find.text('3 kg'), findsOneWidget);

    // Medição da água: botões + e − e a cor aparecem na hora.
    expect(find.text('Nenhuma medição ainda.'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.medirAgua')));
    await esperar(tester);
    await tester.enterText(find.byKey(const ValueKey('agua.valor.PH')), '7,4');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('agua.mais.PH')));
      await tester.pump();
    }
    expect(find.text('7,7'), findsOneWidget);
    expect(find.text('Atenção · ideal 7,2 a 7,6'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('agua.valor.CLORO_LIVRE')),
      '2',
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('agua.salvar')));
    await esperar(tester);
    expect(find.textContaining('Última medição'), findsOneWidget);
    expect(find.text('pH 7,7'), findsOneWidget);

    await tester.pageBack();
    await esperar(tester);
    expect(find.text('2 registro(s) aguardando envio'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.sincronizar')));
    await esperar(tester, 30);
    expect(find.text('Tudo enviado ao escritório'), findsOneWidget);
    final medicoes = (await tester.runAsync(
      () => pc.select(pc.medicoesAgua).get(),
    ))!;
    expect(medicoes.single.ph, closeTo(7.7, 1e-9));
    expect(medicoes.single.cloroLivre, 2);
    // Depois de sincronizar, o celular avisa que o PC tem app novo.
    expect(find.byKey(const ValueKey('cel.atualizacao')), findsOneWidget);
    expect(find.textContaining('v9.9.9'), findsOneWidget);

    // Rota do dia: "Atendido" abre o registro pronto (limpeza) e marca.
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.soHoje')));
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('cel.atendido.João')),
    );
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('servico.salvar')));
    await esperar(tester);
    expect(find.byKey(const ValueKey('cel.atendido.João')), findsNothing);
    expect(find.text('Atendido'), findsOneWidget);
    expect(find.text('1 registro(s) aguardando envio'), findsOneWidget);
    final saldo = await tester.runAsync(
      () => ServicoEstoque(pc).saldo(adm, clienteId, cloro),
    );
    expect(saldo, 3);

    // Despesa do técnico: foto do cupom preenche o valor e a OS de hoje
    // já vem sugerida.
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.despesas')));
    await tocarEsperando(tester, find.byKey(const ValueKey('despesas.nova')));
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('despesa.foto')));
    await esperar(tester);
    expect(
      find.textContaining('Valor lido do cupom: R\$ 35,90'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('despesa.descricao')),
      'Luva de 50 mm',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('despesa.categoria')),
    );
    await tocarEsperando(tester, find.text('Materiais e peças').last);
    expect(find.textContaining('João'), findsWidgets);
    await tester.ensureVisible(find.byKey(const ValueKey('despesa.salvar')));
    await tocarEsperando(tester, find.byKey(const ValueKey('despesa.salvar')));
    await esperar(tester);
    expect(find.text('Luva de 50 mm'), findsOneWidget);
    expect(find.text('Aguardando envio'), findsOneWidget);
    await tester.pageBack();
    await esperar(tester);
    await tocarEsperando(tester, find.byKey(const ValueKey('cel.sincronizar')));
    await esperar(tester, 30);
    expect(find.text('Tudo enviado ao escritório'), findsOneWidget);
    final despesa = (await tester.runAsync(
      () => pc.select(pc.lancamentos).getSingle(),
    ))!;
    expect(despesa.valorTotal, 3590);
    expect(despesa.aprovacao, 'AGUARDANDO');
    expect(despesa.servicoId, isNotNull);
    expect(despesa.clienteId, clienteId);
    final comprovantes = await tester.runAsync(
      () => pc.select(pc.comprovantesFinanceiros).get(),
    );
    expect(comprovantes, hasLength(1));
  });

  testWidgets('administrador cola a chave e vê a versão nova para instalar', (
    tester,
  ) async {
    final pasta = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('aquaplin_atu_'),
    ))!;
    addTearDown(() => pasta.delete(recursive: true));
    final github = MockClient((r) async {
      if (r.headers['authorization'] != 'Bearer github_pat_teste') {
        return http.Response('', 404);
      }
      if (r.url.path.endsWith('releases/latest')) {
        return http.Response(
          '{"tag_name":"v9.9.9-dev","published_at":"2026-12-11T10:00:00Z",'
          '"assets":[{"name":"AquaPlin-Sistemas-Setup-9.9.9.exe","size":1,'
          '"url":"https://api.github.com/x/1"},'
          '{"name":"AquaPlin-Tecnico-9.9.9.apk","size":3,'
          '"url":"https://api.github.com/x/2"}]}',
          200,
        );
      }
      return http.Response('apk', 200);
    });
    await abrirApp(
      tester,
      overrides: [
        pastaAtualizacoesProvider.overrideWithValue(pasta.path),
        servicoAtualizacaoProvider.overrideWithValue(
          ServicoAtualizacao(pastaDownloads: pasta.path, cliente: github),
        ),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('menu.ajuda')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.ajuda.atualizacao')),
    );
    expect(find.text('Atualização do sistema'), findsWidgets);
    expect(find.text('v$versaoSistema'), findsWidgets);
    await tester.enterText(
      find.byKey(const ValueKey('atualizacao.chave')),
      'github_pat_teste',
    );
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('atualizacao.salvarChave')),
    );
    await esperar(tester, 20);
    expect(find.text('Há uma versão nova: v9.9.9.'), findsOneWidget);
    expect(find.text('Baixar e instalar a v9.9.9'), findsOneWidget);
    expect(find.text('Chave cadastrada.'), findsOneWidget);
    // O app do técnico já ficou no PC para os celulares.
    expect(
      File('${pasta.path}/AquaPlin-Tecnico-9.9.9.apk').existsSync(),
      isTrue,
    );
    expect(find.text('v9.9.9'), findsWidgets);
  });

  testWidgets('PC gera o código para conectar o celular do técnico', (
    tester,
  ) async {
    final db = await abrirApp(
      tester,
      overrides: [portaSyncProvider.overrideWithValue(0)],
    );
    await tester.runAsync(() async {
      final adm = (await db.select(db.usuarios).getSingle()).id;
      await ServicoUsuarios(db, hasher: hasher).criar(
        executorId: adm,
        nome: 'Carlos Técnico',
        login: 'carlos',
        perfil: Perfil.tecnico,
        senhaProvisoria: 'Piscina123',
      );
    });
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp).first),
    );
    await tester.runAsync(
      () => container.read(servidorSyncProvider.notifier).ligar(),
    );
    addTearDown(() => tester.runAsync(() async => container.dispose()));
    await tester.tap(find.byKey(const ValueKey('menu.configuracoes')));
    await tester.pumpAndSettle();
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('menu.config.sincronizacao')),
    );
    expect(find.text('Pronto para receber os celulares'), findsOneWidget);
    await tocarEsperando(tester, find.byKey(const ValueKey('sync.conectar')));
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('sync.gerarCodigo')),
    );
    await esperar(tester, 30);
    final codigo = tester
        .widget<SelectableText>(find.byKey(const ValueKey('sync.codigo')))
        .data!;
    expect(codigo, matches(RegExp(r'^[A-Z2-9]{5}-[A-Z2-9]{5}$')));
    await tocarEsperando(tester, find.byKey(const ValueKey('sync.pronto')));
    expect(find.text('Aguardando o código no celular'), findsOneWidget);
    await tocarEsperando(
      tester,
      find.byKey(const ValueKey('sync.desconectar.Celular de Carlos Técnico')),
    );
    await tocarEsperando(tester, find.byKey(const ValueKey('confirmar.ok')));
    expect(find.textContaining('Desconectado em'), findsOneWidget);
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
      // O gestor vê o relatório financeiro, mas não o de consumo.
      await tester.tap(find.byKey(const ValueKey('menu.relatorios')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('menu.relatorios.consumo')),
        findsNothing,
        reason: 'relatórios de consumo são só do administrador',
      );
      expect(
        find.byKey(const ValueKey('menu.relatorios.financeiro')),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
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

  group('Clientes', () {
    Future<void> abrirListaClientes(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('menu.cadastro.clientes')),
      );
    }

    Future<String> criarCliente(
      WidgetTester tester,
      AquaplinDb db,
      String nome, {
      TipoCliente tipo = TipoCliente.fixo,
      String? telefone,
    }) async {
      return (await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        return ServicoClientes(db).criar(
          adm.id,
          DadosCliente(nome: nome, tipo: tipo, telefone1: telefone),
        );
      }))!;
    }

    testWidgets('F2 abre cadastro novo, CNPJ preenche e cidade sugere', (
      tester,
    ) async {
      final db = await abrirApp(
        tester,
        overrides: [
          servicoCnpjProvider.overrideWithValue(
            ServicoCnpj(
              buscar: (_) async =>
                  '{"razao_social":"PISCINAS SOL LTDA","nome_fantasia":"SOL",'
                  '"ddd_telefone_1":"4833334444","cep":"88130000",'
                  '"logradouro":"RUA DAS FLORES","numero":"100",'
                  '"bairro":"CENTRO","municipio":"Palhoça","uf":"SC"}',
            ),
          ),
        ],
      );
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        await ServicoClientes(db).criar(
          adm.id,
          const DadosCliente(
            nome: 'Antigo',
            tipo: TipoCliente.fixo,
            cep: '88130000',
            cidade: 'Florianópolis',
          ),
        );
      });
      await tester.sendKeyEvent(LogicalKeyboardKey.f2);
      await esperar(tester);
      expect(find.text('Cadastro de Cliente — novo'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('ficha.documento')),
        '11.222.333/0001-81',
      );
      await esperar(tester, 5);
      expect(find.text('PISCINAS SOL LTDA'), findsOneWidget);
      expect(find.text('RUA DAS FLORES'), findsOneWidget);
      expect(find.text('Palhoça'), findsOneWidget);
      expect(find.byKey(const ValueKey('ficha.mensagemCnpj')), findsOneWidget);

      // Cidade: ao digitar, aparece o que já foi usado antes.
      await tester.enterText(
        find.byKey(const ValueKey('ficha.cidade')),
        'flor',
      );
      await esperar(tester, 5);
      await tester.tap(find.byKey(const ValueKey('sugestao.Florianópolis')));
      await tester.pumpAndSettle();
      final cidade = tester.widget<TextFormField>(
        find.byKey(const ValueKey('ficha.cidade')),
      );
      expect(cidade.controller!.text, 'Florianópolis');
    });

    testWidgets('reajuste em lote mostra a prévia e grava o histórico', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final s = ServicoClientes(db);
        for (final (nome, valor) in [('Ana', 200.0), ('Bia', 300.0)]) {
          final id = await s.criar(
            adm.id,
            DadosCliente(nome: nome, tipo: TipoCliente.fixo),
          );
          await s.reajustarMensalidade(
            adm.id,
            id,
            valor: valor,
            vigenteDesde: DateTime(2026, 1, 1),
          );
        }
      });
      await abrirListaClientes(tester);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('clientes.reajusteLote')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('lote.percentual')),
        '10',
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('lote.calcular')));
      expect(find.text('R\$ 200,00 → R\$ 220,00'), findsOneWidget);
      expect(
        find.text('2 cliente(s). Total por mês: R\$ 500,00 → R\$ 550,00.'),
        findsOneWidget,
      );
      // Tira a Bia do reajuste.
      await tester.tap(find.byKey(const ValueKey('lote.cliente.Bia')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(const ValueKey('lote.aplicar')));
      expect(
        find.text('Mensalidade reajustada em 1 cliente(s).'),
        findsOneWidget,
      );
      final ms = await tester.runAsync(() => db.select(db.mensalidades).get());
      expect(ms!.map((m) => m.valor).toList()..sort(), [200, 220, 300]);
      expect(ms.firstWhere((m) => m.valor == 220).motivo, 'Reajuste de 10%');
    });

    testWidgets('cadastra cliente fixo com endereço pelo CEP', (tester) async {
      final db = await abrirApp(tester);
      await abrirListaClientes(tester);
      expect(
        find.text('Nenhum cliente cadastrado nesta situação.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('clientes.novo')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('ficha.nome')),
        'Ana Souza',
      );
      await tester.enterText(
        find.byKey(const ValueKey('ficha.telefone1')),
        '48999990000',
      );
      // Digitar os 8 números do CEP já busca o endereço.
      await tester.enterText(
        find.byKey(const ValueKey('ficha.cep')),
        '88130000',
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.text('Rua das Piscinas'), findsOneWidget);
      expect(find.text('Palhoça'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('ficha.numero')), '10');

      // Sem o tipo, não salva.
      await tocarEsperando(tester, find.byKey(const ValueKey('ficha.salvar')));
      expect(find.text('O tipo de cliente é obrigatório.'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('ficha.tipo.FIXO')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ficha.tipo.FIXO')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(const ValueKey('ficha.salvar')));

      expect(find.byKey(const ValueKey('ficha.codigo')), findsOneWidget);
      expect(find.text('CLI-000001'), findsOneWidget);
      await abrirAba(tester, 'historico');
      expect(find.text('Cadastro criado'), findsOneWidget);
      final c = await tester.runAsync(() => db.select(db.clientes).getSingle());
      expect(c!.nome, 'Ana Souza');
      expect(c.telefone1, '48999990000');
      final e = await tester.runAsync(
        () => db.select(db.enderecos).getSingle(),
      );
      expect(e!.cidade, 'Palhoça');
      expect(e.numero, '10');
      // Indicador da barra lateral.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lateral.ativos')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('importa clientes da planilha com prévia e confirmação', (
      tester,
    ) async {
      final bytes = File('test/dados/clientes_exemplo.xlsx').readAsBytesSync();
      final db = await abrirApp(
        tester,
        overrides: [
          escolherPlanilhaClientesProvider.overrideWithValue(
            () async => (nome: 'clientes_exemplo.xlsx', bytes: bytes),
          ),
        ],
      );
      await criarCliente(tester, db, 'Bruno Exemplo', telefone: '48999990002');
      await abrirListaClientes(tester);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('clientes.importar')),
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importarClientes.escolher')),
      );
      await esperar(tester, 30);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('importarClientes.resumo')))
            .data,
        contains('3 linha(s) — 2 novo(s), 1 possível(is) repetido(s)'),
      );
      // Nada gravado ainda (só o cliente criado antes do teste).
      expect(
        await tester.runAsync(() => db.select(db.clientes).get()),
        hasLength(1),
      );
      expect(find.text('Importar 2 clientes'), findsOneWidget);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importarClientes.confirmar')),
      );
      await esperar(tester, 30);
      expect(
        find.textContaining('Importação concluída: 2 clientes cadastrados'),
        findsOneWidget,
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importarClientes.fechar')),
      );
      expect(find.text('Ana Exemplo'), findsOneWidget);
      // Carla estava inativa: foi importada já arquivada.
      expect(find.text('Carla Exemplo'), findsNothing);
      final piscinas = await tester.runAsync(
        () => db.select(db.piscinas).get(),
      );
      expect(piscinas!.single.volumeM3, closeTo(22.5, 0.001));
    });

    testWidgets('CEP sem internet permite preencher à mão', (tester) async {
      await abrirApp(
        tester,
        cep: ServicoCep(buscar: (_) async => throw const SocketException('x')),
      );
      await abrirListaClientes(tester);
      await tester.tap(find.byKey(const ValueKey('clientes.novo')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('ficha.cep')),
        '88130000',
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(
        find.textContaining('Preencha o endereço manualmente'),
        findsOneWidget,
      );
      final logradouro = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('ficha.logradouro')),
          matching: find.byType(TextField),
        ),
      );
      expect(logradouro.readOnly, isFalse);
    });

    testWidgets('avisa cliente repetido pelo telefone', (tester) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'José da Silva', telefone: '48999990000');
      await abrirListaClientes(tester);
      await tester.tap(find.byKey(const ValueKey('clientes.novo')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('ficha.nome')),
        'Maria Oliveira',
      );
      await tester.enterText(
        find.byKey(const ValueKey('ficha.telefone1')),
        '(48) 99999-0000',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('ficha.tipo.AVULSO')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ficha.tipo.AVULSO')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(const ValueKey('ficha.salvar')));
      expect(find.text('Possível cliente repetido'), findsOneWidget);
      expect(find.text('CLI-000001 – José da Silva'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('duplicidade.salvar')),
      );
      expect(find.text('CLI-000002'), findsOneWidget);
    });

    testWidgets('pesquisa rápida da barra lateral abre a ficha', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'João Conceição');
      await criarCliente(tester, db, 'Maria');
      await tester.enterText(
        find.byKey(const ValueKey('lateral.pesquisa')),
        'conceicao',
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      expect(
        find.byKey(const ValueKey('lateral.resultado.CLI-000001')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('lateral.resultado.CLI-000002')),
        findsNothing,
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('lateral.resultado.CLI-000001')),
      );
      expect(find.text('Cadastro de Cliente — CLI-000001'), findsOneWidget);
    });

    testWidgets('arquivar e reativar mantém o mesmo código', (tester) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'Cliente Fixo');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('Cliente Fixo'));

      await tester.ensureVisible(find.byKey(const ValueKey('ficha.arquivar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ficha.arquivar')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('arquivar.motivo')),
        'Encerrou contrato',
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('arquivar.ok')));
      expect(find.textContaining('Arquivado em'), findsOneWidget);
      expect(find.textContaining('Encerrou contrato'), findsOneWidget);
      expect(find.byKey(const ValueKey('ficha.salvar')), findsNothing);

      await tester.ensureVisible(find.byKey(const ValueKey('ficha.reativar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ficha.reativar')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(const ValueKey('confirmar.ok')));
      expect(find.text('Ativo'), findsOneWidget);
      expect(find.text('CLI-000001'), findsOneWidget);
      await abrirAba(tester, 'historico');
      expect(find.text('Cliente reativado'), findsOneWidget);
    });
    testWidgets('dias de atendimento e mensalidade com histórico', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'Ana Souza');
      await criarCliente(tester, db, 'Bruno Lima');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('Ana Souza'));

      expect(find.text('Atendimento e mensalidade'), findsOneWidget);
      expect(find.text('Não informada'), findsOneWidget);
      for (final d in ['SEG', 'QUI']) {
        await tester.ensureVisible(find.byKey(ValueKey('ficha.dia.$d')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('ficha.dia.$d')));
        await tester.pumpAndSettle();
      }
      await tocarEsperando(tester, find.byKey(const ValueKey('ficha.salvar')));
      final c = await tester.runAsync(
        () => (db.select(
          db.clientes,
        )..where((c) => c.nome.equals('Ana Souza'))).getSingle(),
      );
      expect(c!.diasAtendimento, 'SEG,QUI');

      // Primeiro valor.
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('ficha.mensalidade.reajustar')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.valor')),
        '250',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.data')),
        '01/01/2026',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('reajuste.salvar')),
      );
      expect(find.text('R\$ 250,00'), findsWidgets);
      expect(find.text('Reajustar'), findsOneWidget);

      // Reajuste com motivo: o valor anterior fica no histórico.
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('ficha.mensalidade.reajustar')),
      );
      expect(find.text('Valor atual: R\$ 250,00'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('reajuste.valor')), '0');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('reajuste.salvar')),
      );
      expect(find.text('Maior que zero'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.valor')),
        '280,50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.data')),
        '01/02/2026',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.motivo')),
        'Reajuste anual',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('reajuste.salvar')),
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('ficha.mensalidade.valor')))
            .data,
        'R\$ 280,50',
      );
      expect(find.textContaining('Reajuste anual'), findsOneWidget);
      expect(find.textContaining('(primeiro valor)'), findsOneWidget);
      expect(
        (await tester.runAsync(() => db.select(db.mensalidades).get()))!.length,
        2,
      );

      // Histórico de alterações mostra os dias por extenso.
      await abrirAba(tester, 'historico');
      expect(
        find.text('Dias de atendimento: Não informado → Seg, Qui'),
        findsOneWidget,
      );

      // Filtro da lista por dia.
      await abrirListaClientes(tester);
      await tester.tap(find.byKey(const ValueKey('clientes.filtroDia')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.text('Quinta').last);
      expect(find.text('Ana Souza'), findsOneWidget);
      expect(find.text('Bruno Lima'), findsNothing);
      expect(find.text('Seg, Qui'), findsOneWidget);
    });

    testWidgets('frequência e mensalidade de inverno na ficha', (tester) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'Ana Souza');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('Ana Souza'));

      expect(find.text('No inverno (de abril a setembro)'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('ficha.dia.SEG')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ficha.dia.SEG')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('ficha.frequenciaInverno')),
      );
      await tester.tap(find.text(FrequenciaVisita.quinzenal.nome).last);
      await tester.pumpAndSettle();
      // Quinzenal no inverno pede a visita de referência.
      expect(
        find.byKey(const ValueKey('ficha.referenciaVisita')),
        findsOneWidget,
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('ficha.salvar')));
      final c = await tester.runAsync(
        () => (db.select(
          db.clientes,
        )..where((c) => c.nome.equals('Ana Souza'))).getSingle(),
      );
      expect(c!.frequenciaVisita, isNull);
      expect(c.frequenciaInverno, 'QUINZENAL');

      // Mensalidade de inverno.
      expect(find.text('Igual à mensalidade normal'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('ficha.mensalidade.invernoBotao')),
      );
      expect(find.text('Mensalidade de inverno'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('reajuste.valor')),
        '180',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('reajuste.salvar')),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('ficha.mensalidade.inverno')),
            )
            .data,
        'R\$ 180,00',
      );
      expect(find.text('Não informada'), findsOneWidget);
      final m = (await tester.runAsync(
        () => db.select(db.mensalidades).get(),
      ))!;
      expect(m.single.inverno, isTrue);
    });

    testWidgets('cadastra piscina com volume calculado na hora', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'João da Silva');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('João da Silva'));
      await abrirAba(tester, 'piscinas');
      expect(find.textContaining('Nenhuma piscina cadastrada'), findsOneWidget);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('piscinas.adicionar')),
      );
      expect(find.text('Nova piscina'), findsOneWidget);
      expect(find.text('Piscina principal'), findsOneWidget);

      Future<void> digitar(String campo, String valor) async {
        final alvo = find.byKey(ValueKey('piscina.$campo'));
        await tester.ensureVisible(alvo);
        await tester.enterText(alvo, valor);
        await tester.pump();
      }

      await digitar('comprimento', '8');
      await digitar('largura', '4');
      await digitar('profMin', '1,2');
      await digitar('profMax', '1,6');
      expect(find.text('44,80 m³'), findsOneWidget);
      expect(find.text('44.800 litros'), findsOneWidget);
      expect(
        find.text('Profundidade média = (1,20 + 1,60) ÷ 2 = 1,40 m'),
        findsOneWidget,
      );

      // Trocar para circular recalcula com o diâmetro.
      await tester.ensureVisible(
        find.byKey(const ValueKey('piscina.formato.CIRCULAR')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('piscina.formato.CIRCULAR')));
      await tester.pump();
      expect(find.text('Informe o diâmetro.'), findsOneWidget);
      await digitar('diametro', '4');
      expect(find.text('17,59 m³'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('piscina.formato.RETANGULAR')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('piscina.formato.RETANGULAR')),
      );
      await tester.pump();
      expect(find.text('44,80 m³'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('piscina.marca.Cascata')),
      );
      await tester.tap(find.byKey(const ValueKey('piscina.marca.Cascata')));
      await tester.pump();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('piscina.salvar')),
      );

      expect(find.text('Nova piscina'), findsNothing);
      expect(
        find.byKey(const ValueKey('piscina.Piscina principal')),
        findsOneWidget,
      );
      expect(find.textContaining('Acessórios: Cascata'), findsOneWidget);
      await abrirAba(tester, 'historico');
      expect(
        find.text('Piscina "Piscina principal" cadastrada'),
        findsOneWidget,
      );
      final p = await tester.runAsync(() => db.select(db.piscinas).getSingle());
      expect(p!.volumeM3, closeTo(44.8, 1e-9));
      expect(p.formato, 'RETANGULAR');
      expect(p.diametro, isNull, reason: 'só guarda medidas do formato');
      expect(p.cascata, isTrue);
    });

    testWidgets('medidas faltando não deixam salvar a piscina', (tester) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'Maria');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('Maria'));
      await abrirAba(tester, 'piscinas');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('piscinas.adicionar')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('piscina.comprimento')),
        '8',
      );
      await tester.pump();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('piscina.salvar')),
      );
      expect(find.text('Confira os dados da piscina'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('piscina.aviso.ok')));
      await tester.pumpAndSettle();
      expect(find.text('Nova piscina'), findsOneWidget);
      expect(
        (await tester.runAsync(() => db.select(db.piscinas).get()))!,
        isEmpty,
      );
    });
    testWidgets('cadastra motor com consumo estimado e tarifa', (tester) async {
      final db = await abrirApp(tester);
      await criarCliente(tester, db, 'João da Silva');
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('João da Silva'));
      await abrirAba(tester, 'equipamentos');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('equipamentos.adicionar')),
      );
      expect(find.text('Novo equipamento'), findsOneWidget);

      Future<void> digitar(String campo, String valor) async {
        final alvo = find.byKey(ValueKey('equipamento.$campo'));
        await tester.ensureVisible(alvo);
        await tester.enterText(alvo, valor);
        await tester.pump();
      }

      await digitar('identificacao', 'Motor da piscina');
      await tester.tap(find.byKey(const ValueKey('equipamento.categoria')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Elétricos › Motores'),
        100,
        scrollable: find
            .ancestor(
              of: find.text('Hidráulicos › Filtros').last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Elétricos › Motores').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elétricos › Motores').last);
      await tester.pumpAndSettle();
      await digitar('potencia', '1000');
      expect(find.text('= 1,000 kW'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('equipamento.temHorario')),
      );
      await tester.tap(find.byKey(const ValueKey('equipamento.temHorario')));
      await tester.pump();
      await digitar('horasDia', '8');
      expect(find.text('240,00 kWh/mês'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('equipamento.salvar')),
      );

      expect(find.text('Novo equipamento'), findsNothing);
      expect(
        find.byKey(const ValueKey('equipamento.Motor da piscina')),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('consumo.total'))).data,
        '240,00 kWh/mês',
      );
      await esperar(tester);
      await abrirAba(tester, 'historico');
      expect(
        find.text('Equipamento "Motor da piscina" cadastrado'),
        findsOneWidget,
      );
      await abrirAba(tester, 'equipamentos');

      await tester.ensureVisible(find.byKey(const ValueKey('consumo.tarifa')));
      await tester.enterText(
        find.byKey(const ValueKey('consumo.tarifa')),
        '0,85',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('consumo.salvarTarifa')),
      );
      expect(find.text('Custo mensal estimado: R\$ 204,00'), findsOneWidget);
      final e = await tester.runAsync(
        () => db.select(db.equipamentos).getSingle(),
      );
      expect(e!.potenciaUnidade, 'W');
      final r = await tester.runAsync(
        () => db.select(db.regimesFuncionamento).getSingle(),
      );
      expect(r!.horasDia, 8);
      expect(r.diasMes, 30);
    });

    testWidgets('substituir motor guarda o antigo', (tester) async {
      final db = await abrirApp(tester);
      final clienteId = await criarCliente(tester, db, 'Maria');
      await tester.runAsync(() async {
        final adm = await db.select(db.usuarios).getSingle();
        final s = ServicoEquipamentos(db);
        await s.criar(
          adm.id,
          clienteId,
          DadosEquipamento(
            identificacao: 'Motor da cascata',
            categoriaId: idFixo('categoria-equipamento/ELETRICO/Motores'),
            potencia: 0.5,
            unidadePotencia: UnidadePotencia.cv,
          ),
          regime: const DadosRegime(horasDia: 2, diasMes: 30),
        );
      });
      await abrirListaClientes(tester);
      await tocarEsperando(tester, find.text('Maria'));
      await abrirAba(tester, 'equipamentos');
      final mais = find.byKey(
        const ValueKey('equipamento.mais.Motor da cascata'),
      );
      await tester.ensureVisible(mais);
      await tester.pumpAndSettle();
      await tester.tap(mais);
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.text('Substituir por outro'));
      expect(find.text('Substituir "Motor da cascata"'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('equipamento.motivo')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('equipamento.motivo')),
        'Queimou',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('equipamento.salvar')),
      );
      final todos = await tester.runAsync(
        () => db.select(db.equipamentos).get(),
      );
      expect(todos!.map((e) => e.situacao).toSet(), {'EM_USO', 'SUBSTITUIDO'});
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('equipamentos.foraDeUso')),
      );
      expect(find.textContaining('Substituído em'), findsOneWidget);
      expect(find.textContaining('Queimou'), findsWidgets);
    });
  });

  group('Estoque', () {
    Future<(String, String)> preparar(
      WidgetTester tester,
      AquaplinDb db, {
      String? unidade,
      double? inicial,
    }) async {
      return (await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final cliente = await ServicoClientes(db).criar(
          adm.id,
          const DadosCliente(nome: 'Maria Souza', tipo: TipoCliente.fixo),
        );
        final produto = await ServicoProdutos(db).cadastrarManual(
          adm.id,
          DadosProduto(
            marca: 'Marca Teste',
            categoria: 'Cloro',
            nome: 'Cloro Teste',
            unidade: unidade,
          ),
        );
        if (inicial != null) {
          await ServicoEstoque(db)
              .registrarEstoqueInicial(adm.id, cliente, produto, inicial);
        }
        return (cliente, produto);
      }))!;
    }

    final chave = chaveProduto('Marca Teste', 'Cloro Teste');

    Future<void> abrirFicha(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('menu.cadastro.clientes')),
      );
      await tocarEsperando(tester, find.text('Maria Souza'));
      await esperar(tester);
      await abrirAba(tester, 'estoque');
    }

    Future<void> escolherProduto(WidgetTester tester) async {
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('estoque.escolherProduto')).last,
      );
      await tester.enterText(
        find.byKey(const ValueKey('seletor.pesquisa')),
        'cloro teste',
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await esperar(tester);
      await tocarEsperando(tester, find.byKey(ValueKey('seletor.item.$chave')));
    }

    String atual(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(ValueKey('estoque.atual.$chave'))).data!;

    testWidgets('estoque inicial e compra somam: 2 kg + 10 kg = 12 kg', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await preparar(tester, db);
      await abrirFicha(tester);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('estoque.inicial')),
      );
      await escolherProduto(tester);
      // Produto ainda sem unidade: o administrador define na 1ª entrada.
      await tester.tap(find.byKey(const ValueKey('estoque.unidade')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('kg').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('lancamento.quantidade')),
        '2',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('lancamento.gravar')),
      );
      await esperar(tester);
      expect(atual(tester), '2 kg');

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('estoque.compra')),
      );
      await escolherProduto(tester);
      await tester.enterText(
        find.byKey(const ValueKey('compra.quantidade.0')),
        '10',
      );
      await tester.enterText(
        find.byKey(const ValueKey('compra.valor.0')),
        '25',
      );
      await tocarEsperando(tester, find.byKey(const ValueKey('compra.gravar')));
      await esperar(tester);
      expect(atual(tester), '12 kg');
      expect(
        find.text('Compra registrada e somada ao estoque.'),
        findsOneWidget,
      );

      await abrirAba(tester, 'compras');
      await tocarEsperando(tester, find.textContaining('Cloro Teste (10 kg)'));
      expect(find.text('Saldo anterior: 2 kg'), findsOneWidget);
      expect(find.text('Saldo após a compra: 12 kg'), findsOneWidget);
      expect(find.text('Valor total: '), findsNothing);
      expect(find.textContaining('R\$ 250,00'), findsWidgets);
    });

    testWidgets('saída maior que o saldo vira pendência e o admin resolve', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await preparar(tester, db, unidade: 'kg', inicial: 1);
      await abrirFicha(tester);
      expect(atual(tester), '1 kg');

      await tocarEsperando(tester, find.byKey(const ValueKey('estoque.saida')));
      await escolherProduto(tester);
      await esperar(tester);
      await tester.enterText(
        find.byKey(const ValueKey('lancamento.quantidade')),
        '3',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('lancamento.alertaSaldo')),
        findsOneWidget,
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('lancamento.gravar')),
      );
      await esperar(tester);
      expect(atual(tester), '0 kg');
      expect(find.byKey(const ValueKey('estoque.pendencias')), findsOneWidget);
      expect(find.text('Pendência'), findsOneWidget);

      await tocarEsperando(tester, find.text('Resolver'));
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('pendencia.gravar')),
      );
      await esperar(tester);
      expect(find.byKey(const ValueKey('estoque.pendencias')), findsNothing);
      expect(atual(tester), '0 kg');

      await tester.tap(find.byKey(const ValueKey('menu.produtos')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('menu.produtos.pendencias')),
      );
      expect(find.textContaining('Nenhuma pendência'), findsOneWidget);
      await tocarEsperando(tester, find.text('Todas'));
      await esperar(tester);
      expect(find.text('Entrada não lançada'), findsOneWidget);
    });
  });

  group('Ficha completa', () {
    Future<void> preparar(WidgetTester tester, AquaplinDb db) async {
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final cliente = await ServicoClientes(db).criar(
          adm.id,
          const DadosCliente(nome: 'Carla Lima', tipo: TipoCliente.fixo),
        );
        final produto = await ServicoProdutos(db).cadastrarManual(
          adm.id,
          const DadosProduto(
            marca: 'Marca Teste',
            categoria: 'Cloro',
            nome: 'Cloro Teste',
            unidade: 'kg',
          ),
        );
        await ServicoEstoque(db).registrarEstoqueInicial(
          adm.id,
          cliente,
          produto,
          5,
          data: DateTime.now().subtract(const Duration(days: 1)),
        );
        await ServicoEquipamentos(db).criar(
          adm.id,
          cliente,
          DadosEquipamento(
            identificacao: 'Motor da piscina',
            categoriaId: idFixo('categoria-equipamento/ELETRICO/Motores'),
          ),
        );
      });
    }

    Future<void> abrirCliente(
      WidgetTester tester, {
      String menu = 'clientes',
    }) async {
      await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(ValueKey('menu.cadastro.$menu')));
      await tocarEsperando(tester, find.text('Carla Lima'));
      await esperar(tester);
    }

    Future<void> escolherNoMenu(
      WidgetTester tester,
      String chave,
      String texto,
    ) async {
      await tester.ensureVisible(find.byKey(ValueKey(chave)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(chave)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texto).last);
      await tester.pumpAndSettle();
    }

    testWidgets('ficha tem as 11 abas', (tester) async {
      final db = await abrirApp(tester);
      await preparar(tester, db);
      await abrirCliente(tester);
      for (final aba in [
        'dados',
        'piscinas',
        'equipamentos',
        'agua',
        'estoque',
        'compras',
        'servicos',
        'extras',
        'manutencoes',
        'historico',
        'documentos',
      ]) {
        expect(find.byKey(ValueKey('ficha.aba.$aba')), findsOneWidget);
      }
    });

    testWidgets(
      'serviço com equipamento, material e produto baixa o estoque e vai ao '
      'histórico do equipamento',
      (tester) async {
        final db = await abrirApp(tester);
        await preparar(tester, db);
        await abrirCliente(tester);
        await abrirAba(tester, 'servicos');
        expect(find.text('Nenhum serviço registrado.'), findsOneWidget);

        await tocarEsperando(
          tester,
          find.byKey(const ValueKey('servicos.novo.ROTINA')),
        );
        await esperar(tester);
        await escolherNoMenu(tester, 'servico.tipo', 'Manutenção do motor');
        await tester.enterText(
          find.byKey(const ValueKey('servico.descricao')),
          'Troca do selo mecânico',
        );
        await tester.tap(
          find.byKey(const ValueKey('servico.equip.Motor da piscina')),
        );
        await tester.pumpAndSettle();
        await escolherNoMenu(tester, 'servico.tipoManutencao', 'Troca de peça');
        await tocarEsperando(
          tester,
          find.byKey(const ValueKey('servico.material.adicionar')),
        );
        await tester.enterText(
          find.byKey(const ValueKey('servico.material.0.descricao')),
          'Selo mecânico',
        );
        await tocarEsperando(
          tester,
          find.byKey(const ValueKey('servico.produto.adicionar')),
        );
        await tester.enterText(
          find.byKey(const ValueKey('seletor.pesquisa')),
          'cloro teste',
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await esperar(tester);
        await tocarEsperando(
          tester,
          find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                      'seletor.item.',
                    ),
              )
              .first,
        );
        await tester.enterText(
          find.byKey(const ValueKey('servico.produto.0.quantidade')),
          '2',
        );
        await tocarEsperando(
          tester,
          find.byKey(const ValueKey('servico.salvar')),
        );
        await esperar(tester);
        expect(find.text('Serviço registrado.'), findsOneWidget);
        expect(find.text('Manutenção do motor'), findsOneWidget);

        final apl = await tester.runAsync(
          () => db.select(db.aplicacoesProduto).get(),
        );
        expect(apl!.single.quantidade, 2);
        final manut = await tester.runAsync(
          () => db.select(db.manutencoes).get(),
        );
        expect(manut!.single.tipo, 'TROCA_PECA');

        await abrirAba(tester, 'estoque');
        expect(find.text('3 kg'), findsWidgets);

        await abrirAba(tester, 'manutencoes');
        expect(
          find.textContaining('Troca de peça · Motor da piscina'),
          findsOneWidget,
        );

        await abrirAba(tester, 'equipamentos');
        await tocarEsperando(
          tester,
          find.byKey(const ValueKey('equipamento.historico.Motor da piscina')),
        );
        expect(find.text('Histórico: Motor da piscina'), findsOneWidget);
        expect(find.text('Troca de peça'), findsOneWidget);
        // O serviço aparece como a troca de peça (sem repetir a linha).
        expect(find.text('Serviço: Manutenção do motor'), findsNothing);
        expect(find.text('Troca do selo mecânico'), findsWidgets);
        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        await abrirAba(tester, 'historico');
        expect(
          find.text('Serviço "Manutenção do motor" registrado'),
          findsOneWidget,
        );
      },
    );

    testWidgets('repetir último serviço preenche tudo, até os produtos', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await preparar(tester, db);
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final cliente = await (db.select(db.clientes)).getSingle();
        final produto = await (db.select(db.produtos)).getSingle();
        final limpeza = (await ServicoAtendimentos(db).tipos(adm.id))
            .firstWhere((t) => t.nome == 'Limpeza');
        await ServicoAtendimentos(db).registrar(
          adm.id,
          cliente.id,
          DadosServico(
            tipoId: limpeza.id,
            natureza: NaturezaServico.rotina,
            data: DateTime.now().subtract(const Duration(days: 3)),
            descricao: 'Aspiração e escovação',
            tecnicoId: adm.id,
          ),
          aplicacoes: [AplicacaoDados(produtoId: produto.id, quantidade: 1.5)],
        );
      });
      await abrirCliente(tester);
      await abrirAba(tester, 'servicos');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servicos.novo.ROTINA')),
      );
      await esperar(tester);
      expect(find.textContaining('Repetir último serviço'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.repetirUltimo')),
      );
      expect(find.text('Aspiração e escovação'), findsOneWidget);
      final qtd = tester.widget<TextField>(
        find.byKey(const ValueKey('servico.produto.0.quantidade')),
      );
      expect(qtd.controller!.text, '1,5');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.salvar')),
      );
      await esperar(tester);
      expect(find.text('Serviço registrado.'), findsOneWidget);
      final apl = await tester.runAsync(
        () => db.select(db.aplicacoesProduto).get(),
      );
      expect(apl!.map((a) => a.quantidade), [1.5, 1.5]);
    });

    testWidgets('produto com dose sugere a quantidade pelo volume', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await preparar(tester, db);
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final cliente = await (db.select(db.clientes)).getSingle();
        final produto = await (db.select(db.produtos)).getSingle();
        await ServicoProdutos(db).definirDose(adm.id, produto.id, 0.004);
        await ServicoPiscinas(db).criar(
          adm.id,
          cliente.id,
          const DadosPiscina(
            identificacao: 'Principal',
            medidas: MedidasPiscina(
              formato: FormatoPiscina.retangular,
              comprimento: 10,
              largura: 5,
              profundidadeMinima: 1.2,
              profundidadeMaxima: 1.6,
            ),
          ),
        );
      });
      await abrirCliente(tester);
      await abrirAba(tester, 'servicos');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servicos.novo.ROTINA')),
      );
      await esperar(tester);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('servico.produto.adicionar')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('seletor.pesquisa')),
        'cloro teste',
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await esperar(tester);
      await tocarEsperando(
        tester,
        find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'seletor.item.',
                  ),
            )
            .first,
      );
      final qtd = tester.widget<TextField>(
        find.byKey(const ValueKey('servico.produto.0.quantidade')),
      );
      expect(qtd.controller!.text, '0,28');
      expect(find.text('Sugerido para 70 m³'), findsOneWidget);
    });

    testWidgets('documentos e fotos: anexa e lista na ficha', (tester) async {
      final db = await abrirApp(
        tester,
        overrides: [
          escolherAnexosProvider.overrideWithValue(
            () async => [
              (nome: 'contrato.pdf', bytes: [1, 2, 3, 4]),
            ],
          ),
          abrirArquivoProvider.overrideWithValue((_) async {}),
        ],
      );
      await preparar(tester, db);
      await abrirCliente(tester);
      await abrirAba(tester, 'documentos');
      expect(find.text('Nenhuma foto ou documento.'), findsOneWidget);
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('anexos.adicionar.TODOS')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('anexo.legenda')),
        'Contrato assinado',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('anexo.confirmar')),
      );
      await esperar(tester);
      expect(find.byKey(const ValueKey('anexo.contrato.pdf')), findsOneWidget);
      expect(find.text('Contrato assinado'), findsOneWidget);
      final anexos = await tester.runAsync(() => db.select(db.anexos).get());
      expect(anexos!.single.tipo, 'DOCUMENTO');
    });

    testWidgets('menu Histórico abre a ficha direto nos serviços', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await preparar(tester, db);
      await tester.tap(find.byKey(const ValueKey('menu.cadastro')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('menu.cadastro.historico')),
      );
      expect(
        find.text('Histórico do cliente — escolha o cliente'),
        findsOneWidget,
      );
      await tocarEsperando(tester, find.text('Carla Lima'));
      await esperar(tester);
      expect(find.text('Nenhum serviço registrado.'), findsOneWidget);
    });
  });

  group('Relatórios', () {
    testWidgets('administrador vê consumo, comparativo e reposição', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final cliente = await ServicoClientes(db).criar(
          adm.id,
          const DadosCliente(nome: 'Paulo Reis', tipo: TipoCliente.fixo),
        );
        final produto = await ServicoProdutos(db).cadastrarManual(
          adm.id,
          const DadosProduto(
            marca: 'Marca Teste',
            categoria: 'Cloro',
            nome: 'Cloro Teste',
            unidade: 'kg',
          ),
        );
        final hoje = DateTime.now();
        DateTime mes(int delta, [int dia = 1]) =>
            DateTime(hoje.year, hoje.month + delta, dia);
        final estoque = ServicoEstoque(db);
        await estoque.registrarEstoqueInicial(
          adm.id,
          cliente,
          produto,
          14,
          data: mes(-4),
        );
        for (final (delta, q) in [(-3, 2.0), (-2, 4.0), (-1, 6.0)]) {
          await estoque.registrarSaida(
            adm.id,
            cliente,
            produto,
            MotivoMovimentacao.aplicacao,
            q,
            data: mes(delta, 10),
          );
        }
        await estoque.registrarSaida(
          adm.id,
          cliente,
          produto,
          MotivoMovimentacao.aplicacao,
          1,
          data: mes(0),
        );
      });
      await tester.tap(find.byKey(const ValueKey('menu.relatorios')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('menu.relatorios.consumo')),
      );
      await esperar(tester);
      expect(find.text('Relatórios de consumo de produtos'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('relatorios.produto.Cloro Teste')),
        findsOneWidget,
      );
      // Mês atual (1 kg) contra o mês anterior (6 kg): redução de 83,3%.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('comparativo.mesAtual')),
          matching: find.text('−83,3%'),
        ),
        findsOneWidget,
      );
      // 12 meses antes do início dos dados: sem comparação inventada.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('comparativo.anual')),
          matching: find.text('Dados insuficientes'),
        ),
        findsWidgets,
      );
      expect(find.textContaining('Consumo médio mensal'), findsOneWidget);
      // 14 − 13 = 1 kg, menos de um mês de consumo: precisa repor.
      expect(find.text('Paulo Reis'), findsWidgets);
    });
  });

  group('Produtos', () {
    final planilhaOficial = File(
      '../../docs/referencias/AquaPlin_Produtos_Marcas.xlsx',
    ).readAsBytesSync();

    Override arquivoFixo() => escolherPlanilhaProvider.overrideWithValue(
      () async =>
          (nome: 'AquaPlin_Produtos_Marcas.xlsx', bytes: planilhaOficial),
    );

    Future<void> importarPeloServico(WidgetTester tester, AquaplinDb db) async {
      await tester.runAsync(() async {
        final adm = await (db.select(db.usuarios)).getSingle();
        final s = ServicoProdutos(db);
        final a = await s.analisar(
          adm.id,
          planilhaOficial,
          arquivo: 'AquaPlin_Produtos_Marcas.xlsx',
        );
        await s.confirmar(adm.id, a);
      });
    }

    Future<void> abrirMenu(WidgetTester tester, String item) async {
      await tester.tap(find.byKey(const ValueKey('menu.produtos')));
      await tester.pumpAndSettle();
      await tocarEsperando(tester, find.byKey(ValueKey('menu.$item')));
    }

    String totalProdutos(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const ValueKey('produtos.total'))).data!;

    testWidgets('importa a planilha oficial com prévia e confirmação', (
      tester,
    ) async {
      final db = await abrirApp(tester, overrides: [arquivoFixo()]);
      await abrirMenu(tester, 'produtos.base');
      expect(find.text('A base de produtos ainda está vazia.'), findsOneWidget);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('produtos.importar')),
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.escolher')),
      );
      await esperar(tester, 30);
      String contador(String c) =>
          tester.widget<Text>(find.byKey(ValueKey('importacao.$c'))).data!;
      expect(contador('novos'), '196');
      expect(contador('iguais'), '0');
      expect(contador('rejeitadas'), '0');
      // Nada foi gravado ainda: é só a prévia.
      final antes = await tester.runAsync(() => db.select(db.produtos).get());
      expect(antes, isEmpty);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.confirmar')),
      );
      await esperar(tester, 30);
      expect(
        find.textContaining('Importação concluída: 196 produtos novos'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('importacao.historico')),
        findsOneWidget,
      );

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.verProdutos')),
      );
      expect(totalProdutos(tester), 'Mostrando 1–100 de 196 produtos');

      await tester.enterText(
        find.byKey(const ValueKey('produtos.pesquisa')),
        'barrilha',
      );
      await esperar(tester);
      expect(totalProdutos(tester), isNot(contains('196')));
      expect(find.textContaining('Barrilha'), findsWidgets);
    });

    testWidgets('divergência só muda a base se for marcada', (tester) async {
      final db = await abrirApp(tester, overrides: [arquivoFixo()]);
      await importarPeloServico(tester, db);
      // Simula um produto alterado na base (a planilha agora "difere").
      final alvo = (await tester.runAsync(
        () => (db.select(db.produtos)..limit(1)).getSingle(),
      ))!;
      await tester.runAsync(
        () => (db.update(db.produtos)..where((t) => t.id.equals(alvo.id)))
            .write(const ProdutosCompanion(funcao: Value('Texto antigo'))),
      );

      await abrirMenu(tester, 'produtos.importar');
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.escolher')),
      );
      await esperar(tester, 30);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('importacao.divergentes')))
            .data,
        '1',
      );
      expect(
        find.byKey(const ValueKey('importacao.jaImportado')),
        findsOneWidget,
      );
      expect(find.textContaining('Texto antigo'), findsOneWidget);

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.marcarTodas')),
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('importacao.confirmar')),
      );
      await esperar(tester, 30);
      expect(find.textContaining('1 atualizado'), findsOneWidget);
      final depois = (await tester.runAsync(
        () => (db.select(
          db.produtos,
        )..where((t) => t.id.equals(alvo.id))).getSingle(),
      ))!;
      expect(depois.funcao, alvo.funcao);
    });

    testWidgets('administrador cadastra produto, define unidade e desativa', (
      tester,
    ) async {
      final db = await abrirApp(tester);
      await importarPeloServico(tester, db);
      await abrirMenu(tester, 'produtos.base');

      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('produtos.cadastrar')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('produto.marca')),
        'Marca Teste',
      );
      await tester.enterText(
        find.byKey(const ValueKey('produto.categoria')),
        'Algicida',
      );
      await tester.enterText(
        find.byKey(const ValueKey('produto.nome')),
        'Produto Zeta',
      );
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('produto.gravar')),
      );
      await esperar(tester);
      expect(find.text('Produto cadastrado na base.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('produtos.pesquisa')),
        'zeta',
      );
      await esperar(tester);
      expect(totalProdutos(tester), '1 produto');
      expect(find.text('manual'), findsOneWidget);

      final chave = chaveProduto('Marca Teste', 'Produto Zeta');
      await tester.tap(find.byKey(ValueKey('produtos.unidade.$chave')));
      await tester.pumpAndSettle();
      await tocarEsperando(
        tester,
        find.byKey(const ValueKey('produtos.unidade.opcao.kg')),
      );
      await esperar(tester);
      final p = (await tester.runAsync(
        () => (db.select(
          db.produtos,
        )..where((t) => t.chave.equals(chave))).getSingle(),
      ))!;
      expect(p.unidadeMedida, 'kg');

      await tocarEsperando(
        tester,
        find.byKey(ValueKey('produtos.ativo.$chave')),
      );
      await tocarEsperando(tester, find.text('Desativar').last);
      await esperar(tester);
      expect(
        find.text('Nenhum produto encontrado para esta pesquisa.'),
        findsOneWidget,
      );
    });
  });
}
