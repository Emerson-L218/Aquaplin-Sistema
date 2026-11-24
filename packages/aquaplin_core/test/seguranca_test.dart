import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

final hasher = HasherSenha(parametros: ParametrosArgon2.testes);

void main() {
  group('Senhas (Argon2id)', () {
    test('gera hash no formato PHC e confere a senha correta', () async {
      final h = await hasher.gerarHash('Piscina2026');
      expect(h, startsWith(r'$argon2id$v=19$m=64,t=1,p=1$'));
      expect(h, isNot(contains('Piscina2026')));
      expect(await hasher.conferir('Piscina2026', h), isTrue);
      expect(await hasher.conferir('piscina2026', h), isFalse);
    });

    test('mesma senha gera hashes diferentes (sal aleatório)', () async {
      expect(
        await hasher.gerarHash('Senha123'),
        isNot(await hasher.gerarHash('Senha123')),
      );
    });

    test('hash com parâmetros padrão (OWASP) também confere', () async {
      final forte = HasherSenha();
      final h = await forte.gerarHash('Senha123');
      expect(h, contains('m=19456,t=2,p=1'));
      expect(
        await hasher.conferir('Senha123', h),
        isTrue,
        reason: 'parâmetros são lidos do próprio hash',
      );
    });

    test('hash malformado nunca confere', () async {
      for (final ruim in [
        '',
        'abc',
        r'$argon2i$v=19$m=1,t=1,p=1$a$b',
        r'$argon2id$v=19$m=x,t=1,p=1$a$b',
      ]) {
        expect(await hasher.conferir('x', ruim), isFalse, reason: ruim);
      }
    });

    test('política de senha', () {
      expect(validarPoliticaSenha('curta1'), isNotNull);
      expect(validarPoliticaSenha('semnumeros'), isNotNull);
      expect(validarPoliticaSenha('12345678'), isNotNull);
      expect(validarPoliticaSenha('Aquaplin1'), isNull);
    });
  });

  group('Autenticação', () {
    late AquaplinDb db;
    late DateTime agora;
    late ServicoAutenticacao auth;

    setUp(() {
      db = AquaplinDb(NativeDatabase.memory());
      agora = DateTime(2026, 11, 24, 10);
      auth = ServicoAutenticacao(db, hasher: hasher, relogio: () => agora);
    });
    tearDown(() => db.close());

    test('banco novo pede a criação do administrador', () async {
      expect(await auth.precisaConfiguracaoInicial(), isTrue);
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: ' Emerson ',
        senha: 'Aquaplin1',
      );
      expect(await auth.precisaConfiguracaoInicial(), isFalse);
    });

    test('administrador inicial só pode ser criado uma vez', () async {
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      expect(
        () => auth.criarAdministradorInicial(
          nome: 'Outro',
          login: 'outro',
          senha: 'Aquaplin1',
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('administrador inicial exige senha forte', () {
      expect(
        () => auth.criarAdministradorInicial(
          nome: 'Emerson',
          login: 'emerson',
          senha: '123',
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('login com senha correta abre sessão com permissões', () async {
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      final s = await auth.entrar('EMERSON', 'Aquaplin1');
      expect(s.nome, 'Emerson');
      expect(s.perfil, Perfil.administrador);
      expect(s.pode(P.relatoriosConsumo), isTrue);
      expect(s.trocarSenha, isFalse);
      expect(await auth.sessaoValida(s.sessaoId), isNotNull);
    });

    test('senha errada e login inexistente são recusados igualmente', () async {
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      await expectLater(
        auth.entrar('emerson', 'errada123'),
        throwsA(
          isA<LoginRecusado>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRecusa.credenciaisInvalidas,
          ),
        ),
      );
      await expectLater(
        auth.entrar('ninguem', 'errada123'),
        throwsA(
          isA<LoginRecusado>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRecusa.credenciaisInvalidas,
          ),
        ),
      );
    });

    test('5 tentativas erradas bloqueiam por 5 minutos', () async {
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      for (var i = 0; i < 4; i++) {
        await expectLater(
          auth.entrar('emerson', 'errada123'),
          throwsA(isA<LoginRecusado>()),
        );
      }
      await expectLater(
        auth.entrar('emerson', 'errada123'),
        throwsA(
          isA<LoginRecusado>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRecusa.bloqueado,
          ),
        ),
      );
      // Mesmo com a senha certa, continua bloqueado.
      await expectLater(
        auth.entrar('emerson', 'Aquaplin1'),
        throwsA(
          isA<LoginRecusado>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRecusa.bloqueado,
          ),
        ),
      );
      agora = agora.add(const Duration(minutes: 6));
      expect((await auth.entrar('emerson', 'Aquaplin1')).nome, 'Emerson');
    });

    test('sessão expira após 12 horas sem uso e pode ser encerrada', () async {
      await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      final s = await auth.entrar('emerson', 'Aquaplin1');
      agora = agora.add(const Duration(hours: 11));
      expect(await auth.sessaoValida(s.sessaoId), isNotNull, reason: 'renova');
      agora = agora.add(const Duration(hours: 11));
      expect(await auth.sessaoValida(s.sessaoId), isNotNull);
      agora = agora.add(const Duration(hours: 13));
      expect(await auth.sessaoValida(s.sessaoId), isNull);

      final s2 = await auth.entrar('emerson', 'Aquaplin1');
      await auth.encerrar(s2.sessaoId);
      expect(await auth.sessaoValida(s2.sessaoId), isNull);
    });

    test('troca de senha exige a senha atual', () async {
      final id = await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      await expectLater(
        auth.trocarSenha(
          usuarioId: id,
          senhaAtual: 'errada123',
          novaSenha: 'Nova2026x',
        ),
        throwsA(isA<ErroRegra>()),
      );
      await auth.trocarSenha(
        usuarioId: id,
        senhaAtual: 'Aquaplin1',
        novaSenha: 'Nova2026x',
      );
      await expectLater(
        auth.entrar('emerson', 'Aquaplin1'),
        throwsA(isA<LoginRecusado>()),
      );
      expect((await auth.entrar('emerson', 'Nova2026x')).usuarioId, id);
    });

    test('logins e tentativas ficam na auditoria', () async {
      final id = await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
      await expectLater(auth.entrar('emerson', 'errada123'), throwsA(anything));
      await auth.entrar('emerson', 'Aquaplin1');
      final ops = (await ServicoAuditoria(
        db,
      ).historico('usuarios', id)).map((a) => a.operacao).toList();
      expect(ops, [
        OperacaoAuditoria.login,
        OperacaoAuditoria.loginRecusado,
        OperacaoAuditoria.criacao,
      ]);
    });
  });

  group('Usuários', () {
    late AquaplinDb db;
    late ServicoAutenticacao auth;
    late ServicoUsuarios usuarios;
    late String adm;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      auth = ServicoAutenticacao(db, hasher: hasher);
      usuarios = ServicoUsuarios(db, hasher: hasher);
      adm = await auth.criarAdministradorInicial(
        nome: 'Emerson',
        login: 'emerson',
        senha: 'Aquaplin1',
      );
    });
    tearDown(() => db.close());

    test('administrador cria gestor que troca a senha no 1º acesso', () async {
      await usuarios.criar(
        executorId: adm,
        nome: 'Maria Gestora',
        login: 'maria',
        perfil: Perfil.gestor,
        senhaProvisoria: 'Provisoria1',
      );
      final s = await auth.entrar('maria', 'Provisoria1');
      expect(s.perfil, Perfil.gestor);
      expect(s.trocarSenha, isTrue);
      expect(s.pode(P.relatoriosConsumo), isFalse);
      expect(s.pode(P.clientesEditar), isTrue);
    });

    test('login duplicado é recusado', () async {
      expect(
        () => usuarios.criar(
          executorId: adm,
          nome: 'Outro Emerson',
          login: 'Emerson',
          perfil: Perfil.gestor,
          senhaProvisoria: 'Provisoria1',
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('gestor não pode cadastrar usuários (bloqueio no núcleo)', () async {
      final gestor = await usuarios.criar(
        executorId: adm,
        nome: 'Maria',
        login: 'maria',
        perfil: Perfil.gestor,
        senhaProvisoria: 'Provisoria1',
      );
      expect(
        () => usuarios.criar(
          executorId: gestor,
          nome: 'Intruso',
          login: 'intruso',
          perfil: Perfil.administrador,
          senhaProvisoria: 'Provisoria1',
        ),
        throwsA(isA<AcessoNegado>()),
      );
      expect(() => usuarios.listar(gestor), throwsA(isA<AcessoNegado>()));
    });

    test('não permite desativar ou rebaixar o único administrador', () async {
      expect(
        () => usuarios.alterar(executorId: adm, usuarioId: adm, ativo: false),
        throwsA(isA<ErroRegra>()),
      );
      expect(
        () => usuarios.alterar(
          executorId: adm,
          usuarioId: adm,
          perfil: Perfil.gestor,
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('desativar usuário encerra suas sessões e impede o login', () async {
      final tec = await usuarios.criar(
        executorId: adm,
        nome: 'João Técnico',
        login: 'joao',
        perfil: Perfil.tecnico,
        senhaProvisoria: 'Provisoria1',
      );
      final s = await auth.entrar('joao', 'Provisoria1');
      await usuarios.alterar(executorId: adm, usuarioId: tec, ativo: false);
      expect(await auth.sessaoValida(s.sessaoId), isNull);
      await expectLater(
        auth.entrar('joao', 'Provisoria1'),
        throwsA(
          isA<LoginRecusado>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRecusa.inativo,
          ),
        ),
      );
    });

    test('alterações de usuário ficam no histórico', () async {
      final g = await usuarios.criar(
        executorId: adm,
        nome: 'Maria',
        login: 'maria',
        perfil: Perfil.gestor,
        senhaProvisoria: 'Provisoria1',
      );
      await usuarios.alterar(
        executorId: adm,
        usuarioId: g,
        nome: 'Maria Souza',
      );
      final hist = await ServicoAuditoria(db).historico('usuarios', g);
      expect(hist.first.campo, 'nome');
      expect(hist.first.valorAnterior, 'Maria');
      expect(hist.first.valorNovo, 'Maria Souza');
    });

    test('redefinir senha desbloqueia e obriga troca', () async {
      final g = await usuarios.criar(
        executorId: adm,
        nome: 'Maria',
        login: 'maria',
        perfil: Perfil.gestor,
        senhaProvisoria: 'Provisoria1',
      );
      await usuarios.redefinirSenha(
        executorId: adm,
        usuarioId: g,
        senhaProvisoria: 'Temporaria9',
      );
      final s = await auth.entrar('maria', 'Temporaria9');
      expect(s.trocarSenha, isTrue);
    });

    test(
      'permissões individuais: conceder, negar e voltar ao padrão',
      () async {
        final g = await usuarios.criar(
          executorId: adm,
          nome: 'Maria',
          login: 'maria',
          perfil: Perfil.gestor,
          senhaProvisoria: 'Provisoria1',
        );
        OrigemPermissao origem(List<PermissaoDoUsuario> l, String c) =>
            l.firstWhere((p) => p.definicao.codigo == c).origem;

        var lista = await usuarios.permissoesDetalhadas(adm, g);
        expect(origem(lista, P.relatoriosConsumo), OrigemPermissao.ausente);
        expect(origem(lista, P.clientesEditar), OrigemPermissao.perfil);

        await usuarios.definirPermissao(
          executorId: adm,
          usuarioId: g,
          codigo: P.relatoriosConsumo,
          concedida: true,
        );
        await usuarios.definirPermissao(
          executorId: adm,
          usuarioId: g,
          codigo: P.clientesEditar,
          concedida: false,
        );
        lista = await usuarios.permissoesDetalhadas(adm, g);
        expect(origem(lista, P.relatoriosConsumo), OrigemPermissao.concedida);
        expect(origem(lista, P.clientesEditar), OrigemPermissao.negada);
        final s = await auth.entrar('maria', 'Provisoria1');
        expect(s.pode(P.relatoriosConsumo), isTrue);
        expect(s.pode(P.clientesEditar), isFalse);

        await usuarios.definirPermissao(
          executorId: adm,
          usuarioId: g,
          codigo: P.relatoriosConsumo,
          concedida: null,
        );
        lista = await usuarios.permissoesDetalhadas(adm, g);
        expect(origem(lista, P.relatoriosConsumo), OrigemPermissao.ausente);
      },
    );

    test('administrador não retira de si o acesso a permissões', () {
      expect(
        () => usuarios.definirPermissao(
          executorId: adm,
          usuarioId: adm,
          codigo: P.permissoesGerenciar,
          concedida: false,
        ),
        throwsA(isA<ErroRegra>()),
      );
    });
  });
}
