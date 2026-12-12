import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';

/// Código legível do fornecedor, ex.: FOR-000012.
String formatarCodigoFornecedor(int codigo) =>
    'FOR-${codigo.toString().padLeft(6, '0')}';

/// Dados editáveis do fornecedor.
class DadosFornecedor {
  const DadosFornecedor({
    required this.nome,
    this.documento,
    this.telefone,
    this.email,
    this.contato,
    this.observacoes,
  });

  final String nome;
  final String? documento;
  final String? telefone;
  final String? email;
  final String? contato;
  final String? observacoes;
}

/// Cadastro de fornecedores (lojas, distribuidoras, prestadores).
/// Nada é apagado: o fornecedor pode ser arquivado e reativado.
class ServicoFornecedores {
  ServicoFornecedores(
    this._db, {
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'fornecedores';

  /// Fornecedores ativos (e arquivados, com [incluirArquivados]) que
  /// combinam com [texto] (nome, documento, telefone ou código).
  Future<List<FornecedorRow>> pesquisar(
    String executorId, {
    String texto = '',
    bool incluirArquivados = false,
  }) async {
    await _exigirConsulta(executorId);
    final termo = normalizarTexto(texto);
    final q = _db.select(_db.fornecedores)
      ..where((f) {
        Expression<bool> e = f.excluidoEm.isNull();
        if (!incluirArquivados) e = e & f.arquivadoEm.isNull();
        if (termo.isNotEmpty) e = e & f.indiceBusca.like('%$termo%');
        return e;
      })
      ..orderBy([(f) => OrderingTerm.asc(f.indiceBusca)]);
    return q.get();
  }

  Future<FornecedorRow> fornecedor(String executorId, String id) async {
    await _exigirConsulta(executorId);
    return _fornecedor(id);
  }

  Future<String> criar(String executorId, DadosFornecedor dados) async {
    await _permissoes.exigir(executorId, P.fornecedoresEditar);
    final d = _validar(dados);
    final id = novoId();
    await _db.transaction(() async {
      await _garantirDocumentoLivre(d.documento, null);
      final codigo = await _db.proximoValor(_tabela);
      final agora = _agora();
      await _db
          .into(_db.fornecedores)
          .insert(
            FornecedoresCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              codigo: codigo,
              nome: d.nome,
              documento: Value(d.documento),
              telefone: Value(d.telefone),
              email: Value(d.email),
              contato: Value(d.contato),
              observacoes: Value(d.observacoes),
              indiceBusca: _indice(d, codigo),
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return id;
  }

  Future<void> alterar(
    String executorId,
    String id,
    DadosFornecedor dados,
  ) async {
    await _permissoes.exigir(executorId, P.fornecedoresEditar);
    final d = _validar(dados);
    await _db.transaction(() async {
      final antes = await _fornecedor(id);
      await _garantirDocumentoLivre(d.documento, id);
      await (_db.update(_db.fornecedores)..where((f) => f.id.equals(id))).write(
        FornecedoresCompanion(
          nome: Value(d.nome),
          documento: Value(d.documento),
          telefone: Value(d.telefone),
          email: Value(d.email),
          contato: Value(d.contato),
          observacoes: Value(d.observacoes),
          indiceBusca: Value(_indice(d, antes.codigo)),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      final depois = await _fornecedor(id);
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: id,
        antes: antes.toJson(),
        depois: depois.toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
        ignorar: {...ServicoAuditoria.camposDeControle, 'indiceBusca'},
      );
    });
  }

  /// Arquiva (some das listas de escolha) ou reativa o fornecedor.
  Future<void> arquivar(String executorId, String id, bool arquivar) async {
    await _permissoes.exigir(executorId, P.fornecedoresEditar);
    await _db.transaction(() async {
      final f = await _fornecedor(id);
      await (_db.update(_db.fornecedores)..where((t) => t.id.equals(id))).write(
        FornecedoresCompanion(
          arquivadoEm: Value(arquivar ? _agora() : null),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(f.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: id,
        operacao: arquivar
            ? OperacaoAuditoria.arquivamento
            : OperacaoAuditoria.restauracao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Future<void> _exigirConsulta(String executorId) async {
    if (await _permissoes.temPermissao(executorId, P.fornecedoresEditar) ||
        await _permissoes.temPermissao(executorId, P.financeiroVer)) {
      return;
    }
    await _permissoes.exigir(executorId, P.fornecedoresEditar);
  }

  DadosFornecedor _validar(DadosFornecedor d) {
    final nome = d.nome.trim();
    if (nome.isEmpty) throw ErroRegra('Informe o nome do fornecedor.');
    final erroDoc = validarDocumento(d.documento);
    if (erroDoc != null) throw ErroRegra(erroDoc);
    final erroEmail = validarEmail(d.email);
    if (erroEmail != null) throw ErroRegra(erroEmail);
    final erroTel = validarTelefone(d.telefone);
    if (erroTel != null) throw ErroRegra(erroTel);
    final doc = somenteDigitos(d.documento);
    final tel = somenteDigitos(d.telefone);
    return DadosFornecedor(
      nome: nome,
      documento: doc.isEmpty ? null : doc,
      telefone: tel.isEmpty ? null : tel,
      email: textoOuNulo(d.email)?.toLowerCase(),
      contato: textoOuNulo(d.contato),
      observacoes: textoOuNulo(d.observacoes),
    );
  }

  String _indice(DadosFornecedor d, int codigo) => normalizarTexto(
    [
      d.nome,
      d.documento ?? '',
      d.telefone ?? '',
      d.contato ?? '',
      formatarCodigoFornecedor(codigo),
    ].join(' '),
  );

  Future<void> _garantirDocumentoLivre(String? doc, String? ignorarId) async {
    if (doc == null) return;
    final outro = await (_db.select(
      _db.fornecedores,
    )..where((f) => f.documento.equals(doc))).getSingleOrNull();
    if (outro != null && outro.id != ignorarId) {
      throw ErroRegra(
        'Já existe um fornecedor com este documento: ${outro.nome} '
        '(${formatarCodigoFornecedor(outro.codigo)}).',
      );
    }
  }

  Future<FornecedorRow> _fornecedor(String id) async {
    final f = await (_db.select(
      _db.fornecedores,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null || f.excluidoEm != null) {
      throw ErroRegra('Fornecedor não encontrado.');
    }
    return f;
  }
}
