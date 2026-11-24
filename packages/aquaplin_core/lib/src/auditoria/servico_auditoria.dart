import 'package:drift/drift.dart';

import '../banco/banco.dart';

/// Tipos de operação registrados na auditoria.
abstract final class OperacaoAuditoria {
  static const criacao = 'CRIACAO';
  static const alteracao = 'ALTERACAO';
  static const arquivamento = 'ARQUIVAMENTO';
  static const restauracao = 'RESTAURACAO';
  static const exclusao = 'EXCLUSAO';
  static const login = 'LOGIN';
  static const loginRecusado = 'LOGIN_RECUSADO';
  static const senhaAlterada = 'SENHA_ALTERADA';
  static const senhaRedefinida = 'SENHA_REDEFINIDA';
  static const backup = 'BACKUP';
  static const restauracaoBackup = 'RESTAURACAO_BACKUP';
}

/// Registra o histórico de alterações. Os registros são somente inclusão:
/// não há método para alterar ou apagar auditoria.
class ServicoAuditoria {
  ServicoAuditoria(this._db);

  final AquaplinDb _db;

  /// Registra uma operação sem detalhe de campo (criação, arquivamento…).
  Future<void> registrarOperacao({
    required String tabela,
    required String registroId,
    required String operacao,
    String? usuarioId,
    String? dispositivoId,
  }) => _db
      .into(_db.auditoria)
      .insert(
        AuditoriaCompanion.insert(
          tabela: tabela,
          registroId: registroId,
          operacao: operacao,
          usuarioId: Value(usuarioId),
          dispositivoId: Value(dispositivoId),
          registradoEm: DateTime.now(),
        ),
      );

  /// Compara [antes] e [depois] e grava uma linha por campo alterado.
  /// Retorna a quantidade de campos alterados.
  ///
  /// Campos em [ignorar] (ex.: colunas de controle) não são auditados.
  Future<int> registrarAlteracoes({
    required String tabela,
    required String registroId,
    required Map<String, Object?> antes,
    required Map<String, Object?> depois,
    String? usuarioId,
    String? dispositivoId,
    Set<String> ignorar = camposDeControle,
  }) async {
    final campos = {...antes.keys, ...depois.keys}..removeAll(ignorar);
    final agora = DateTime.now();
    var alterados = 0;
    await _db.batch((b) {
      for (final campo in campos.toList()..sort()) {
        final anterior = _texto(antes[campo]);
        final novo = _texto(depois[campo]);
        if (anterior == novo) continue;
        alterados++;
        b.insert(
          _db.auditoria,
          AuditoriaCompanion.insert(
            tabela: tabela,
            registroId: registroId,
            operacao: OperacaoAuditoria.alteracao,
            campo: Value(campo),
            valorAnterior: Value(anterior),
            valorNovo: Value(novo),
            usuarioId: Value(usuarioId),
            dispositivoId: Value(dispositivoId),
            registradoEm: agora,
          ),
        );
      }
    });
    return alterados;
  }

  /// Histórico de um registro, do mais recente para o mais antigo.
  Future<List<AuditoriaRow>> historico(String tabela, String registroId) =>
      (_db.select(_db.auditoria)
            ..where(
              (a) => a.tabela.equals(tabela) & a.registroId.equals(registroId),
            )
            ..orderBy([(a) => OrderingTerm.desc(a.seq)]))
          .get();

  static String? _texto(Object? valor) => switch (valor) {
    null => null,
    DateTime d => d.toUtc().toIso8601String(),
    _ => valor.toString(),
  };

  /// Colunas de controle que não interessam ao histórico do usuário.
  static const camposDeControle = {
    'id',
    'criadoEm',
    'criado_em',
    'criadoPor',
    'criado_por',
    'atualizadoEm',
    'atualizado_em',
    'atualizadoPor',
    'atualizado_por',
    'versao',
    'dispositivoOrigem',
    'dispositivo_origem',
    'seqServidor',
    'seq_servidor',
  };
}
