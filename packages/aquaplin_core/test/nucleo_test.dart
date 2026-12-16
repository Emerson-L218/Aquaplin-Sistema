import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

AquaplinDb bancoEmMemoria() => AquaplinDb(NativeDatabase.memory());

Future<String> criarUsuario(
  AquaplinDb db,
  Perfil perfil, {
  String? login,
  bool ativo = true,
}) async {
  final id = novoId();
  final agora = DateTime.now();
  await db
      .into(db.usuarios)
      .insert(
        UsuariosCompanion.insert(
          id: id,
          criadoEm: agora,
          atualizadoEm: agora,
          nome: 'Usuário ${perfil.nome}',
          login: login ?? 'u_${id.substring(30)}',
          hashSenha: r'$argon2id$teste',
          perfil: perfil.codigo,
          ativo: Value(ativo),
        ),
      );
  return id;
}

void main() {
  group('Identificadores', () {
    test('gera UUID v7 válido e único', () {
      final ids = List.generate(1000, (_) => novoId());
      expect(ids.toSet().length, 1000);
      for (final id in ids.take(20)) {
        expect(idValido(id), isTrue);
        expect(id[14], '7', reason: 'versão 7 do UUID');
      }
    });

    test('IDs gerados em sequência são ordenáveis pelo tempo', () async {
      final primeiro = novoId();
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final segundo = novoId();
      expect(primeiro.compareTo(segundo), lessThan(0));
    });
  });

  group('Banco de dados', () {
    late AquaplinDb db;
    setUp(() => db = bancoEmMemoria());
    tearDown(() => db.close());

    test('cria perfis, permissões e módulos na primeira abertura', () async {
      expect(await db.select(db.perfis).get(), hasLength(3));
      expect(
        await db.select(db.permissoes).get(),
        hasLength(catalogoPermissoes.length),
      );
      expect(
        await db.select(db.modulos).get(),
        hasLength(modulosRegistrados.length),
      );
      expect(await db.lerConfiguracao(ChavesConfig.idInstalacao), isNotNull);
    });

    test('catálogo é idempotente', () async {
      await db.sincronizarCatalogo();
      await db.sincronizarCatalogo();
      expect(
        await db.select(db.permissoes).get(),
        hasLength(catalogoPermissoes.length),
      );
      expect(
        await db.select(db.modulos).get(),
        hasLength(modulosRegistrados.length),
      );
      final id1 = await db.lerConfiguracao(ChavesConfig.idInstalacao);
      await db.sincronizarCatalogo();
      expect(
        await db.lerConfiguracao(ChavesConfig.idInstalacao),
        id1,
        reason: 'o ID da instalação nunca muda',
      );
    });

    test(
      'não devolve ao perfil uma permissão retirada pelo administrador',
      () async {
        await (db.delete(db.perfilPermissoes)..where(
              (pp) =>
                  pp.perfil.equals(Perfil.gestor.codigo) &
                  pp.permissao.equals(P.clientesEditar),
            ))
            .go();
        await db.sincronizarCatalogo();
        final linhas =
            await (db.select(db.perfilPermissoes)..where(
                  (pp) =>
                      pp.perfil.equals(Perfil.gestor.codigo) &
                      pp.permissao.equals(P.clientesEditar),
                ))
                .get();
        expect(linhas, isEmpty);
      },
    );

    test('chaves estrangeiras estão ativas', () async {
      expect(
        () => db
            .into(db.usuarioPermissoes)
            .insert(
              UsuarioPermissoesCompanion.insert(
                usuarioId: novoId(),
                permissao: P.clientesVer,
                concedida: true,
                definidaEm: DateTime.now(),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('login de usuário é único', () async {
      await criarUsuario(db, Perfil.gestor, login: 'emerson');
      expect(
        () => criarUsuario(db, Perfil.tecnico, login: 'emerson'),
        throwsA(isA<SqliteException>()),
      );
    });

    test('sequência de códigos é incremental', () async {
      expect(await db.proximoValor('clientes'), 1);
      expect(await db.proximoValor('clientes'), 2);
      expect(await db.proximoValor('outra'), 1);
      expect(await db.proximoValor('clientes'), 3);
    });
  });

  group('Permissões', () {
    late AquaplinDb db;
    late ServicoPermissoes servico;
    setUp(() {
      db = bancoEmMemoria();
      servico = ServicoPermissoes(db);
    });
    tearDown(() => db.close());

    test('administrador tem todas as permissões do catálogo', () async {
      final adm = await criarUsuario(db, Perfil.administrador);
      expect(
        await servico.permissoesDoUsuario(adm),
        catalogoPermissoes.map((p) => p.codigo).toSet(),
      );
    });

    test('relatórios de consumo são exclusivos do administrador', () async {
      final adm = await criarUsuario(db, Perfil.administrador);
      final gestor = await criarUsuario(db, Perfil.gestor);
      final tecnico = await criarUsuario(db, Perfil.tecnico);
      expect(await servico.temPermissao(adm, P.relatoriosConsumo), isTrue);
      expect(await servico.temPermissao(gestor, P.relatoriosConsumo), isFalse);
      expect(await servico.temPermissao(tecnico, P.relatoriosConsumo), isFalse);
      expect(
        () => servico.exigir(gestor, P.relatoriosConsumo),
        throwsA(isA<AcessoNegado>()),
      );
    });

    test('técnico registra aplicações mas não edita clientes', () async {
      final tecnico = await criarUsuario(db, Perfil.tecnico);
      expect(await servico.temPermissao(tecnico, P.estoqueAplicar), isTrue);
      expect(await servico.temPermissao(tecnico, P.clientesEditar), isFalse);
      expect(await servico.temPermissao(tecnico, P.produtosImportar), isFalse);
    });

    test('concessão individual libera relatório para o gestor', () async {
      final adm = await criarUsuario(db, Perfil.administrador);
      final gestor = await criarUsuario(db, Perfil.gestor);
      await servico.definirIndividual(
        executorId: adm,
        usuarioId: gestor,
        codigo: P.relatoriosConsumo,
        concedida: true,
      );
      expect(await servico.temPermissao(gestor, P.relatoriosConsumo), isTrue);
    });

    test('negação individual sobrepõe o perfil', () async {
      final adm = await criarUsuario(db, Perfil.administrador);
      final gestor = await criarUsuario(db, Perfil.gestor);
      await servico.definirIndividual(
        executorId: adm,
        usuarioId: gestor,
        codigo: P.clientesEditar,
        concedida: false,
      );
      expect(await servico.temPermissao(gestor, P.clientesEditar), isFalse);
      expect(await servico.temPermissao(gestor, P.clientesVer), isTrue);
    });

    test('somente quem gerencia permissões pode alterá-las', () async {
      final gestor = await criarUsuario(db, Perfil.gestor);
      final tecnico = await criarUsuario(db, Perfil.tecnico);
      expect(
        () => servico.definirIndividual(
          executorId: gestor,
          usuarioId: tecnico,
          codigo: P.relatoriosConsumo,
          concedida: true,
        ),
        throwsA(isA<AcessoNegado>()),
      );
      expect(await servico.temPermissao(tecnico, P.relatoriosConsumo), isFalse);
    });

    test('usuário inativo ou inexistente não tem permissões', () async {
      final inativo = await criarUsuario(
        db,
        Perfil.administrador,
        ativo: false,
      );
      expect(await servico.permissoesDoUsuario(inativo), isEmpty);
      expect(await servico.permissoesDoUsuario(novoId()), isEmpty);
    });
  });

  group('Auditoria', () {
    late AquaplinDb db;
    late ServicoAuditoria auditoria;
    setUp(() {
      db = bancoEmMemoria();
      auditoria = ServicoAuditoria(db);
    });
    tearDown(() => db.close());

    test(
      'grava apenas os campos alterados, com valor anterior e novo',
      () async {
        final id = novoId();
        final n = await auditoria.registrarAlteracoes(
          tabela: 'clientes',
          registroId: id,
          antes: {'nome': 'João', 'telefone': '4899', 'versao': 1},
          depois: {'nome': 'João da Silva', 'telefone': '4899', 'versao': 2},
          usuarioId: 'u1',
        );
        expect(n, 1);
        final hist = await auditoria.historico('clientes', id);
        expect(hist, hasLength(1));
        expect(hist.single.campo, 'nome');
        expect(hist.single.valorAnterior, 'João');
        expect(hist.single.valorNovo, 'João da Silva');
        expect(hist.single.usuarioId, 'u1');
      },
    );

    test('alterações sucessivas preservam o histórico anterior', () async {
      final id = novoId();
      await auditoria.registrarOperacao(
        tabela: 'clientes',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
      );
      await auditoria.registrarAlteracoes(
        tabela: 'clientes',
        registroId: id,
        antes: {'cidade': 'Palhoça'},
        depois: {'cidade': 'Florianópolis'},
      );
      await auditoria.registrarAlteracoes(
        tabela: 'clientes',
        registroId: id,
        antes: {'cidade': 'Florianópolis'},
        depois: {'cidade': 'São José'},
      );
      final hist = await auditoria.historico('clientes', id);
      expect(hist.map((h) => h.valorNovo), ['São José', 'Florianópolis', null]);
      expect(hist.last.operacao, OperacaoAuditoria.criacao);
    });
  });

  group('Registro de módulos', () {
    test('módulos futuros não aparecem no menu', () {
      final menu = modulosDoMenu.map((m) => m.codigo).toList();
      expect(menu, [
        'cadastro',
        'agenda',
        'produtos',
        'financeiro',
        'relatorios',
        'configuracoes',
      ]);
      expect(menu, isNot(contains('orcamentos')));
    });

    test('menu Cadastro tem exatamente Clientes e Histórico', () {
      final cadastro = modulosRegistrados.firstWhere(
        (m) => m.codigo == 'cadastro',
      );
      expect(cadastro.itens.map((i) => i.rotulo), ['Clientes', 'Histórico']);
    });

    test('toda permissão usada no menu existe no catálogo', () {
      final catalogo = catalogoPermissoes.map((p) => p.codigo).toSet();
      for (final m in modulosRegistrados) {
        for (final item in m.itens) {
          expect(
            catalogo,
            contains(item.permissao),
            reason: '${item.codigo} usa ${item.permissao}',
          );
        }
      }
    });

    test('códigos de permissão são únicos', () {
      final codigos = catalogoPermissoes.map((p) => p.codigo).toList();
      expect(codigos.toSet().length, codigos.length);
    });
  });
}
