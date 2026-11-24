import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../ids.dart';
import 'permissoes.dart';
import 'senhas.dart';
import 'servico_autenticacao.dart';
import 'servico_permissoes.dart';

/// Situação de uma permissão para um usuário, para exibição e edição.
enum OrigemPermissao {
  /// Vem do perfil do usuário.
  perfil,

  /// Concedida individualmente (não faz parte do perfil).
  concedida,

  /// Negada individualmente (o perfil concederia).
  negada,

  /// Não faz parte do perfil e não foi concedida.
  ausente,
}

class PermissaoDoUsuario {
  PermissaoDoUsuario(this.definicao, this.origem);

  final DefinicaoPermissao definicao;
  final OrigemPermissao origem;

  bool get efetiva =>
      origem == OrigemPermissao.perfil || origem == OrigemPermissao.concedida;
}

/// Cadastro e manutenção de usuários. Todas as operações exigem
/// [P.usuariosGerenciar] (ou [P.permissoesGerenciar]) de quem executa.
class ServicoUsuarios {
  ServicoUsuarios(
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

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  Future<List<UsuarioRow>> listar(String executorId) async {
    await _permissoes.exigir(executorId, P.usuariosGerenciar);
    return (_db.select(_db.usuarios)
          ..where((u) => u.excluidoEm.isNull())
          ..orderBy([(u) => OrderingTerm.asc(u.nome)]))
        .get();
  }

  /// Cria um usuário com senha provisória; ele troca no primeiro acesso.
  Future<String> criar({
    required String executorId,
    required String nome,
    required String login,
    required Perfil perfil,
    required String senhaProvisoria,
  }) async {
    await _permissoes.exigir(executorId, P.usuariosGerenciar);
    if (nome.trim().isEmpty) throw ErroRegra('Informe o nome.');
    final loginN = normalizarLogin(login);
    validarLogin(loginN);
    final problema = validarPoliticaSenha(senhaProvisoria);
    if (problema != null) throw ErroRegra(problema);
    final existente = await (_db.select(
      _db.usuarios,
    )..where((u) => u.login.equals(loginN))).getSingleOrNull();
    if (existente != null) {
      throw ErroRegra('Já existe um usuário com o login "$loginN".');
    }
    final hash = await _hasher.gerarHash(senhaProvisoria);
    final id = novoId();
    final agora = _agora();
    await _db.transaction(() async {
      await _db
          .into(_db.usuarios)
          .insert(
            UsuariosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              nome: nome.trim(),
              login: loginN,
              hashSenha: hash,
              perfil: perfil.codigo,
              trocarSenha: const Value(true),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'usuarios',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return id;
  }

  /// Altera nome, perfil e situação (ativo) de um usuário.
  Future<void> alterar({
    required String executorId,
    required String usuarioId,
    String? nome,
    Perfil? perfil,
    bool? ativo,
  }) async {
    await _permissoes.exigir(executorId, P.usuariosGerenciar);
    await _db.transaction(() async {
      final atual = await _buscar(usuarioId);
      final novoNome = nome?.trim() ?? atual.nome;
      final novoPerfil = perfil?.codigo ?? atual.perfil;
      final novoAtivo = ativo ?? atual.ativo;
      if (novoNome.isEmpty) throw ErroRegra('Informe o nome.');

      final deixaDeSerAdmAtivo =
          atual.perfil == Perfil.administrador.codigo &&
          atual.ativo &&
          (novoPerfil != Perfil.administrador.codigo || !novoAtivo);
      if (deixaDeSerAdmAtivo && await _administradoresAtivos() <= 1) {
        throw ErroRegra(
          'Este é o único administrador ativo. Cadastre outro administrador '
          'antes de alterar o perfil ou desativar este usuário.',
        );
      }

      await (_db.update(
        _db.usuarios,
      )..where((u) => u.id.equals(usuarioId))).write(
        UsuariosCompanion(
          nome: Value(novoNome),
          perfil: Value(novoPerfil),
          ativo: Value(novoAtivo),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(atual.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'usuarios',
        registroId: usuarioId,
        antes: {
          'nome': atual.nome,
          'perfil': atual.perfil,
          'ativo': atual.ativo,
        },
        depois: {'nome': novoNome, 'perfil': novoPerfil, 'ativo': novoAtivo},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      if (!novoAtivo) {
        // Encerra as sessões abertas do usuário desativado.
        await (_db.update(_db.sessoes)..where(
              (s) => s.usuarioId.equals(usuarioId) & s.encerradaEm.isNull(),
            ))
            .write(SessoesCompanion(encerradaEm: Value(_agora())));
      }
    });
  }

  /// O administrador define uma senha provisória (ex.: usuário esqueceu).
  Future<void> redefinirSenha({
    required String executorId,
    required String usuarioId,
    required String senhaProvisoria,
  }) async {
    await _permissoes.exigir(executorId, P.usuariosGerenciar);
    final problema = validarPoliticaSenha(senhaProvisoria);
    if (problema != null) throw ErroRegra(problema);
    final atual = await _buscar(usuarioId);
    await (_db.update(
      _db.usuarios,
    )..where((u) => u.id.equals(usuarioId))).write(
      UsuariosCompanion(
        hashSenha: Value(await _hasher.gerarHash(senhaProvisoria)),
        trocarSenha: const Value(true),
        tentativasFalhas: const Value(0),
        bloqueadoAte: const Value(null),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(atual.versao + 1),
      ),
    );
    await _auditoria.registrarOperacao(
      tabela: 'usuarios',
      registroId: usuarioId,
      operacao: OperacaoAuditoria.senhaRedefinida,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Permissões do catálogo com a origem de cada uma para o usuário.
  Future<List<PermissaoDoUsuario>> permissoesDetalhadas(
    String executorId,
    String usuarioId,
  ) async {
    await _permissoes.exigir(executorId, P.permissoesGerenciar);
    final usuario = await _buscar(usuarioId);
    final doPerfil =
        (await (_db.select(_db.perfilPermissoes)
                  ..where((pp) => pp.perfil.equals(usuario.perfil)))
                .map((pp) => pp.permissao)
                .get())
            .toSet();
    final individuais = {
      for (final up in await (_db.select(
        _db.usuarioPermissoes,
      )..where((up) => up.usuarioId.equals(usuarioId))).get())
        up.permissao: up.concedida,
    };
    return [
      for (final def in catalogoPermissoes)
        PermissaoDoUsuario(def, switch ((
          doPerfil.contains(def.codigo),
          individuais[def.codigo],
        )) {
          (true, false) => OrigemPermissao.negada,
          (true, _) => OrigemPermissao.perfil,
          (false, true) => OrigemPermissao.concedida,
          (false, _) => OrigemPermissao.ausente,
        }),
    ];
  }

  /// Define uma permissão individual: `true` concede, `false` nega e
  /// `null` volta ao padrão do perfil.
  Future<void> definirPermissao({
    required String executorId,
    required String usuarioId,
    required String codigo,
    required bool? concedida,
  }) async {
    await _permissoes.exigir(executorId, P.permissoesGerenciar);
    final usuario = await _buscar(usuarioId);
    if (usuarioId == executorId &&
        concedida == false &&
        (codigo == P.permissoesGerenciar || codigo == P.usuariosGerenciar)) {
      throw ErroRegra(
        'Você não pode retirar de si mesmo o acesso à '
        'administração de usuários e permissões.',
      );
    }
    final anterior =
        await (_db.select(_db.usuarioPermissoes)..where(
              (up) =>
                  up.usuarioId.equals(usuarioId) & up.permissao.equals(codigo),
            ))
            .getSingleOrNull();
    if (concedida == null) {
      await (_db.delete(_db.usuarioPermissoes)..where(
            (up) =>
                up.usuarioId.equals(usuarioId) & up.permissao.equals(codigo),
          ))
          .go();
    } else {
      await _permissoes.definirIndividual(
        executorId: executorId,
        usuarioId: usuarioId,
        codigo: codigo,
        concedida: concedida,
      );
    }
    String desc(bool? v) => switch (v) {
      true => 'concedida',
      false => 'negada',
      null => 'padrão do perfil ${usuario.perfil}',
    };
    await _auditoria.registrarAlteracoes(
      tabela: 'usuarios',
      registroId: usuarioId,
      antes: {'permissao:$codigo': desc(anterior?.concedida)},
      depois: {'permissao:$codigo': desc(concedida)},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<UsuarioRow> _buscar(String id) async {
    final u = await (_db.select(
      _db.usuarios,
    )..where((u) => u.id.equals(id))).getSingleOrNull();
    if (u == null || u.excluidoEm != null) {
      throw ErroRegra('Usuário não encontrado.');
    }
    return u;
  }

  Future<int> _administradoresAtivos() => _db.usuarios
      .count(
        where: (u) =>
            u.perfil.equals(Perfil.administrador.codigo) &
            u.ativo.equals(true) &
            u.excluidoEm.isNull(),
      )
      .getSingle();
}
