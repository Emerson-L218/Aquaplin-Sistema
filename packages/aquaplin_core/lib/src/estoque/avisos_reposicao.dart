import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'servico_estoque.dart';

/// Aviso em aberto, com os nomes para mostrar.
class AvisoReposicaoDetalhe {
  AvisoReposicaoDetalhe({
    required this.aviso,
    required this.clienteNome,
    required this.produtoNome,
    required this.unidade,
    this.tecnicoNome,
  });

  final AvisoReposicaoRow aviso;
  final String clienteNome;
  final String produtoNome;
  final String? unidade;
  final String? tecnicoNome;
}

/// Situações do estoque em que o produto está "acabando" (ideia E).
const situacoesAcabando = {
  SituacaoEstoque.semEstoque,
  SituacaoEstoque.abaixoMinimo,
  SituacaoEstoque.repor,
};

/// O técnico avisa o escritório que um produto está acabando na casa do
/// cliente (T2); o escritório marca como resolvido depois de repor.
class ServicoAvisosReposicao {
  ServicoAvisosReposicao(
    this._db, {
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);
  late final _estoque = ServicoEstoque(
    _db,
    relogio: _agora,
    dispositivoId: dispositivoId,
  );

  static const _tabela = 'avisos_reposicao';

  /// Cria o aviso. Se já há um aviso em aberto do mesmo produto e cliente,
  /// devolve esse (não repete). Reenviar com o mesmo [id] não duplica.
  Future<String> avisar(
    String executorId,
    String clienteId,
    String produtoId, {
    String? observacoes,
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueAplicar);
    return _db.transaction(() async {
      if (id != null &&
          await (_db.select(
                _db.avisosReposicao,
              )..where((a) => a.id.equals(id))).getSingleOrNull() !=
              null) {
        return id;
      }
      final aberto = await _aberto(clienteId, produtoId);
      if (aberto != null) return aberto.id;
      final c = await (_db.select(
        _db.clientes,
      )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
      if (c == null || c.excluidoEm != null) {
        throw ErroRegra('Cliente não encontrado.');
      }
      final saldo = await _estoque.saldo(executorId, clienteId, produtoId);
      final novo = id ?? novoId();
      final agora = _agora();
      await _db
          .into(_db.avisosReposicao)
          .insert(
            AvisosReposicaoCompanion.insert(
              id: novo,
              criadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoEm: agora,
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: clienteId,
              produtoId: produtoId,
              saldo: saldo,
              observacoes: Value(textoOuNulo(observacoes)),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: novo,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      return novo;
    });
  }

  /// O escritório já providenciou a reposição.
  Future<void> resolver(String executorId, String avisoId) async {
    await _permissoes.exigir(executorId, P.estoqueComprar);
    await _db.transaction(() async {
      final a = await (_db.select(
        _db.avisosReposicao,
      )..where((t) => t.id.equals(avisoId))).getSingleOrNull();
      if (a == null || a.resolvidoEm != null) return;
      final agora = _agora();
      await (_db.update(
        _db.avisosReposicao,
      )..where((t) => t.id.equals(avisoId))).write(
        AvisosReposicaoCompanion(
          resolvidoEm: Value(agora),
          resolvidoPor: Value(executorId),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(a.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: avisoId,
        antes: {'resolvido': false},
        depois: {'resolvido': true},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Avisos em aberto (de um cliente ou de todos), do mais novo ao mais
  /// antigo.
  Future<List<AvisoReposicaoDetalhe>> abertos(
    String executorId, {
    String? clienteId,
  }) async {
    await _permissoes.exigir(executorId, P.estoqueVer);
    final lista =
        await (_db.select(_db.avisosReposicao)
              ..where(
                (a) =>
                    a.resolvidoEm.isNull() &
                    a.excluidoEm.isNull() &
                    (clienteId == null
                        ? const Constant(true)
                        : a.clienteId.equals(clienteId)),
              )
              ..orderBy([(a) => OrderingTerm.desc(a.criadoEm)]))
            .get();
    if (lista.isEmpty) return const [];
    final clientes = {
      for (final c in await (_db.select(
        _db.clientes,
      )..where((c) => c.id.isIn(lista.map((a) => a.clienteId)))).get())
        c.id: c.nome,
    };
    final produtos = {
      for (final p in await (_db.select(
        _db.produtos,
      )..where((p) => p.id.isIn(lista.map((a) => a.produtoId)))).get())
        p.id: p,
    };
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    return [
      for (final a in lista)
        AvisoReposicaoDetalhe(
          aviso: a,
          clienteNome: clientes[a.clienteId] ?? '—',
          produtoNome: switch (produtos[a.produtoId]) {
            final p? => '${p.nome} – ${p.marca}',
            null => '—',
          },
          unidade: produtos[a.produtoId]?.unidadeMedida,
          tecnicoNome: usuarios[a.criadoPor],
        ),
    ];
  }

  Future<AvisoReposicaoRow?> _aberto(String clienteId, String produtoId) =>
      (_db.select(_db.avisosReposicao)
            ..where(
              (a) =>
                  a.clienteId.equals(clienteId) &
                  a.produtoId.equals(produtoId) &
                  a.resolvidoEm.isNull() &
                  a.excluidoEm.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();
}
