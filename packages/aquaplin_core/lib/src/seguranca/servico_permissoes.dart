import 'package:drift/drift.dart';

import '../banco/banco.dart';
import 'permissoes.dart';

/// Verifica permissões no núcleo. Toda operação de dados protegida chama
/// [exigir] antes de executar — a interface apenas reflete o resultado.
class ServicoPermissoes {
  ServicoPermissoes(this._db);

  final AquaplinDb _db;

  /// Conjunto efetivo de permissões do usuário: as do perfil, mais as
  /// concessões individuais, menos as negações individuais.
  Future<Set<String>> permissoesDoUsuario(String usuarioId) async {
    final usuario = await (_db.select(
      _db.usuarios,
    )..where((u) => u.id.equals(usuarioId))).getSingleOrNull();
    if (usuario == null ||
        !usuario.ativo ||
        usuario.arquivadoEm != null ||
        usuario.excluidoEm != null) {
      return {};
    }

    final doPerfil =
        await (_db.select(_db.perfilPermissoes)
              ..where((pp) => pp.perfil.equals(usuario.perfil)))
            .map((pp) => pp.permissao)
            .get();

    final individuais = await (_db.select(
      _db.usuarioPermissoes,
    )..where((up) => up.usuarioId.equals(usuarioId))).get();

    final efetivas = doPerfil.toSet();
    for (final up in individuais) {
      if (up.concedida) {
        efetivas.add(up.permissao);
      } else {
        efetivas.remove(up.permissao);
      }
    }
    return efetivas;
  }

  Future<bool> temPermissao(String usuarioId, String codigo) async =>
      (await permissoesDoUsuario(usuarioId)).contains(codigo);

  /// Lança [AcessoNegado] se o usuário não tiver a permissão.
  Future<void> exigir(String usuarioId, String codigo) async {
    if (!await temPermissao(usuarioId, codigo)) {
      throw AcessoNegado(codigo);
    }
  }

  /// Concede ou nega individualmente uma permissão. Exige
  /// [P.permissoesGerenciar] de quem executa.
  Future<void> definirIndividual({
    required String executorId,
    required String usuarioId,
    required String codigo,
    required bool concedida,
  }) async {
    await exigir(executorId, P.permissoesGerenciar);
    await _db
        .into(_db.usuarioPermissoes)
        .insertOnConflictUpdate(
          UsuarioPermissoesCompanion.insert(
            usuarioId: usuarioId,
            permissao: codigo,
            concedida: concedida,
            definidaEm: DateTime.now(),
            definidaPor: Value(executorId),
          ),
        );
  }
}
