import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../ids.dart';
import 'permissoes.dart';
import 'senhas.dart';
import 'servico_permissoes.dart';

/// Motivo de recusa do login.
enum MotivoRecusa {
  credenciaisInvalidas('Usuário ou senha incorretos.'),
  bloqueado('Usuário bloqueado temporariamente por tentativas erradas.'),
  inativo('Usuário desativado. Procure o administrador.');

  const MotivoRecusa(this.mensagem);
  final String mensagem;
}

class LoginRecusado implements Exception {
  LoginRecusado(this.motivo, {this.bloqueadoAte});

  final MotivoRecusa motivo;
  final DateTime? bloqueadoAte;

  @override
  String toString() => motivo.mensagem;
}

/// Erro de regra de negócio com mensagem pronta para o usuário.
class ErroRegra implements Exception {
  ErroRegra(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Usuário autenticado e sua sessão.
@immutable
class SessaoAtiva {
  const SessaoAtiva({
    required this.sessaoId,
    required this.usuarioId,
    required this.nome,
    required this.login,
    required this.perfil,
    required this.permissoes,
    required this.trocarSenha,
  });

  final String sessaoId;
  final String usuarioId;
  final String nome;
  final String login;
  final Perfil perfil;
  final Set<String> permissoes;

  /// O usuário precisa definir uma nova senha antes de continuar.
  final bool trocarSenha;

  bool pode(String permissao) => permissoes.contains(permissao);
}

/// Login individual, sessões e troca de senha.
class ServicoAutenticacao {
  ServicoAutenticacao(
    this._db, {
    HasherSenha? hasher,
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _hasher = hasher ?? HasherSenha(),
       _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final HasherSenha _hasher;
  final DateTime Function() _agora;
  final String? dispositivoId;

  /// Tentativas erradas seguidas antes do bloqueio.
  static const maxTentativas = 5;
  static const duracaoBloqueio = Duration(minutes: 5);

  /// Sessão expira após este tempo sem uso.
  static const duracaoSessao = Duration(hours: 12);

  late final _auditoria = ServicoAuditoria(_db);
  late final _permissoes = ServicoPermissoes(_db);

  /// Verdadeiro quando o banco ainda não tem nenhum usuário — o programa
  /// deve pedir a criação do administrador.
  Future<bool> precisaConfiguracaoInicial() async =>
      await _db.usuarios.count().getSingle() == 0;

  /// Cria o primeiro administrador. Só funciona com o banco sem usuários.
  Future<String> criarAdministradorInicial({
    required String nome,
    required String login,
    required String senha,
  }) async {
    final problema = validarPoliticaSenha(senha);
    if (problema != null) throw ErroRegra(problema);
    final loginNormalizado = normalizarLogin(login);
    validarLogin(loginNormalizado);
    if (nome.trim().isEmpty) throw ErroRegra('Informe o nome.');
    final hash = await _hasher.gerarHash(senha);
    return _db.transaction(() async {
      if (!await precisaConfiguracaoInicial()) {
        throw ErroRegra('O administrador inicial já foi criado.');
      }
      final id = novoId();
      final agora = _agora();
      await _db
          .into(_db.usuarios)
          .insert(
            UsuariosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(id),
              atualizadoPor: Value(id),
              dispositivoOrigem: Value(dispositivoId),
              nome: nome.trim(),
              login: loginNormalizado,
              hashSenha: hash,
              perfil: Perfil.administrador.codigo,
              trocarSenha: const Value(false),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'usuarios',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: id,
        dispositivoId: dispositivoId,
      );
      return id;
    });
  }

  /// Autentica e abre uma sessão. Lança [LoginRecusado].
  Future<SessaoAtiva> entrar(String login, String senha) async {
    final agora = _agora();
    final usuario =
        await (_db.select(_db.usuarios)..where(
              (u) =>
                  u.login.equals(normalizarLogin(login)) &
                  u.excluidoEm.isNull(),
            ))
            .getSingleOrNull();

    if (usuario == null) {
      // Gasta o mesmo tempo de uma conferência real, para não revelar
      // quais logins existem.
      await _hasher.conferir(
        senha,
        _hashFicticio ??= await _hasher.gerarHash('x'),
      );
      throw LoginRecusado(MotivoRecusa.credenciaisInvalidas);
    }
    if (usuario.bloqueadoAte != null && usuario.bloqueadoAte!.isAfter(agora)) {
      throw LoginRecusado(
        MotivoRecusa.bloqueado,
        bloqueadoAte: usuario.bloqueadoAte,
      );
    }

    final confere = await _hasher.conferir(senha, usuario.hashSenha);
    if (!confere) {
      final tentativas = usuario.tentativasFalhas + 1;
      final bloquear = tentativas >= maxTentativas;
      await (_db.update(
        _db.usuarios,
      )..where((u) => u.id.equals(usuario.id))).write(
        UsuariosCompanion(
          tentativasFalhas: Value(bloquear ? 0 : tentativas),
          bloqueadoAte: Value(
            bloquear ? agora.add(duracaoBloqueio) : usuario.bloqueadoAte,
          ),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: 'usuarios',
        registroId: usuario.id,
        operacao: OperacaoAuditoria.loginRecusado,
        dispositivoId: dispositivoId,
      );
      if (bloquear) {
        throw LoginRecusado(
          MotivoRecusa.bloqueado,
          bloqueadoAte: agora.add(duracaoBloqueio),
        );
      }
      throw LoginRecusado(MotivoRecusa.credenciaisInvalidas);
    }

    if (!usuario.ativo || usuario.arquivadoEm != null) {
      throw LoginRecusado(MotivoRecusa.inativo);
    }

    final sessaoId = novoId();
    await _db.transaction(() async {
      await (_db.update(
        _db.usuarios,
      )..where((u) => u.id.equals(usuario.id))).write(
        UsuariosCompanion(
          tentativasFalhas: const Value(0),
          bloqueadoAte: const Value(null),
          ultimoAcesso: Value(agora),
        ),
      );
      await _db
          .into(_db.sessoes)
          .insert(
            SessoesCompanion.insert(
              id: sessaoId,
              usuarioId: usuario.id,
              dispositivoId: Value(dispositivoId),
              iniciadaEm: agora,
              expiraEm: agora.add(duracaoSessao),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'usuarios',
        registroId: usuario.id,
        operacao: OperacaoAuditoria.login,
        usuarioId: usuario.id,
        dispositivoId: dispositivoId,
      );
    });
    return (await sessaoValida(sessaoId))!;
  }

  static String? _hashFicticio;

  /// Retorna a sessão se ainda estiver válida (e renova a expiração), ou
  /// `null` se expirou, foi encerrada ou o usuário foi desativado.
  Future<SessaoAtiva?> sessaoValida(String sessaoId) async {
    final agora = _agora();
    final sessao = await (_db.select(
      _db.sessoes,
    )..where((s) => s.id.equals(sessaoId))).getSingleOrNull();
    if (sessao == null ||
        sessao.encerradaEm != null ||
        !sessao.expiraEm.isAfter(agora)) {
      return null;
    }
    final usuario = await (_db.select(
      _db.usuarios,
    )..where((u) => u.id.equals(sessao.usuarioId))).getSingle();
    if (!usuario.ativo ||
        usuario.arquivadoEm != null ||
        usuario.excluidoEm != null) {
      await encerrar(sessaoId);
      return null;
    }
    await (_db.update(_db.sessoes)..where((s) => s.id.equals(sessaoId))).write(
      SessoesCompanion(expiraEm: Value(agora.add(duracaoSessao))),
    );
    final permissoes = await _permissoes.permissoesDoUsuario(usuario.id);
    return SessaoAtiva(
      sessaoId: sessaoId,
      usuarioId: usuario.id,
      nome: usuario.nome,
      login: usuario.login,
      perfil: Perfil.porCodigo(usuario.perfil),
      permissoes: permissoes,
      trocarSenha: usuario.trocarSenha,
    );
  }

  Future<void> encerrar(String sessaoId) =>
      (_db.update(_db.sessoes)
            ..where((s) => s.id.equals(sessaoId) & s.encerradaEm.isNull()))
          .write(SessoesCompanion(encerradaEm: Value(_agora())));

  /// O próprio usuário troca a senha, informando a atual.
  Future<void> trocarSenha({
    required String usuarioId,
    required String senhaAtual,
    required String novaSenha,
  }) async {
    final usuario = await (_db.select(
      _db.usuarios,
    )..where((u) => u.id.equals(usuarioId))).getSingle();
    if (!await _hasher.conferir(senhaAtual, usuario.hashSenha)) {
      throw ErroRegra('A senha atual está incorreta.');
    }
    if (senhaAtual == novaSenha) {
      throw ErroRegra('A nova senha deve ser diferente da atual.');
    }
    final problema = validarPoliticaSenha(novaSenha);
    if (problema != null) throw ErroRegra(problema);
    await (_db.update(
      _db.usuarios,
    )..where((u) => u.id.equals(usuarioId))).write(
      UsuariosCompanion(
        hashSenha: Value(await _hasher.gerarHash(novaSenha)),
        trocarSenha: const Value(false),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(usuarioId),
        versao: Value(usuario.versao + 1),
      ),
    );
    await _auditoria.registrarOperacao(
      tabela: 'usuarios',
      registroId: usuarioId,
      operacao: OperacaoAuditoria.senhaAlterada,
      usuarioId: usuarioId,
      dispositivoId: dispositivoId,
    );
  }
}

/// Logins são guardados sem espaços nas pontas e em minúsculas.
String normalizarLogin(String login) => login.trim().toLowerCase();

void validarLogin(String login) {
  if (!RegExp(r'^[a-z0-9._-]{3,40}$').hasMatch(login)) {
    throw ErroRegra(
      'O login deve ter de 3 a 40 caracteres: letras sem '
      'acento, números, ponto, hífen ou sublinhado.',
    );
  }
}
