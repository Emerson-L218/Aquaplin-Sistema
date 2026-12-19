import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../estoque/servico_estoque.dart';
import '../ids.dart';
import '../produtos/servico_produtos.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import '../sincronizacao/conflito.dart';
import 'parametros_agua.dart';

/// Valores de uma medição da água.
class DadosMedicao {
  const DadosMedicao({
    required this.data,
    this.piscinaId,
    this.servicoId,
    this.tecnicoId,
    this.ph,
    this.alcalinidade,
    this.cloroLivre,
    this.cloroTotal,
    this.aspecto,
    this.observacoes,
  });

  final DateTime data;
  final String? piscinaId;
  final String? servicoId;
  final String? tecnicoId;
  final double? ph;
  final double? alcalinidade;
  final double? cloroLivre;
  final double? cloroTotal;
  final AspectoAgua? aspecto;
  final String? observacoes;

  double? valor(ParametroAgua p) => switch (p) {
    ParametroAgua.ph => ph,
    ParametroAgua.alcalinidade => alcalinidade,
    ParametroAgua.cloroLivre => cloroLivre,
    ParametroAgua.cloroTotal => cloroTotal,
  };

  List<String> problemas() => [
    for (final p in ParametroAgua.values)
      if (p.obrigatorio && valor(p) == null) 'Informe o ${p.nome}.',
    for (final p in ParametroAgua.values)
      if (valor(p) case final v? when v < 0 || v > p.limite || v.isNaN)
        '${p.nome}: valor fora do possível (0 a ${_numero(p.limite)}).',
  ];

  Map<String, Object?> paraJson() => {
    'data': data.toIso8601String(),
    'piscinaId': piscinaId,
    'servicoId': servicoId,
    'tecnicoId': tecnicoId,
    'ph': ph,
    'alcalinidade': alcalinidade,
    'cloroLivre': cloroLivre,
    'cloroTotal': cloroTotal,
    'aspecto': aspecto?.codigo,
    'observacoes': observacoes,
  };

  factory DadosMedicao.deJson(Map<String, Object?> j) => DadosMedicao(
    data: DateTime.parse(j['data']! as String),
    piscinaId: j['piscinaId'] as String?,
    servicoId: j['servicoId'] as String?,
    tecnicoId: j['tecnicoId'] as String?,
    ph: (j['ph'] as num?)?.toDouble(),
    alcalinidade: (j['alcalinidade'] as num?)?.toDouble(),
    cloroLivre: (j['cloroLivre'] as num?)?.toDouble(),
    cloroTotal: (j['cloroTotal'] as num?)?.toDouble(),
    aspecto: AspectoAgua.doCodigo(j['aspecto'] as String?),
    observacoes: j['observacoes'] as String?,
  );

  /// Valores de uma medição gravada (para "repetir a última").
  factory DadosMedicao.daLinha(MedicaoAguaRow m) => DadosMedicao(
    data: m.data,
    piscinaId: m.piscinaId,
    servicoId: m.servicoId,
    tecnicoId: m.tecnicoId,
    ph: m.ph,
    alcalinidade: m.alcalinidade,
    cloroLivre: m.cloroLivre,
    cloroTotal: m.cloroTotal,
    aspecto: AspectoAgua.doCodigo(m.aspecto),
    observacoes: m.observacoes,
  );
}

String _numero(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Medição com o nome do técnico e da piscina.
class MedicaoDetalhe {
  MedicaoDetalhe(this.medicao, {this.tecnicoNome, this.piscinaNome});

  final MedicaoAguaRow medicao;
  final String? tecnicoNome;
  final String? piscinaNome;

  DadosMedicao get dados => DadosMedicao.daLinha(medicao);
}

/// Sugestão de produto para corrigir um parâmetro.
class SugestaoCorrecao {
  SugestaoCorrecao({
    required this.parametro,
    required this.produto,
    required this.quantidade,
    required this.saldoNoCliente,
    required this.alvo,
  });

  final ParametroAgua parametro;
  final ProdutoComCategoria produto;

  /// Na unidade do produto.
  final double quantidade;

  /// Quanto o cliente tem em casa (`null` = não tem esse produto).
  final double? saldoNoCliente;

  /// Valor que a dose busca alcançar (meio da faixa ideal).
  final double alvo;

  bool get sobe => (produto.produto.correcaoEfeito ?? 0) > 0;
  String? get unidade => produto.produto.unidadeMedida;
  bool get temNoCliente => (saldoNoCliente ?? 0) > 0;
}

/// Parâmetros da água: faixas, medições e sugestões de correção.
class ServicoAgua {
  ServicoAgua(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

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

  static const _tabela = 'medicoes_agua';
  static const _tabelaFaixas = 'faixas_agua';

  // -------------------------------------------------------------------------
  // Faixas
  // -------------------------------------------------------------------------

  /// Faixas atuais (as que faltarem usam o padrão).
  Future<Map<ParametroAgua, FaixaAgua>> faixas() async {
    final linhas = await _db.select(_db.faixasAgua).get();
    final porCodigo = {for (final l in linhas) l.parametro: l};
    return {
      for (final p in ParametroAgua.values)
        p: switch (porCodigo[p.codigo]) {
          final l? => FaixaAgua(
            minIdeal: l.minIdeal,
            maxIdeal: l.maxIdeal,
            minAceitavel: l.minAceitavel,
            maxAceitavel: l.maxAceitavel,
          ),
          null => p.faixaPadrao,
        },
    };
  }

  /// Muda a faixa de um parâmetro (administrador).
  Future<void> definirFaixa(
    String executorId,
    ParametroAgua parametro,
    FaixaAgua faixa,
  ) async {
    await _permissoes.exigir(executorId, P.configuracoesGerais);
    final problemas = faixa.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.first);
    await _db.transaction(() async {
      final antes = (await faixas())[parametro]!;
      await _db
          .into(_db.faixasAgua)
          .insertOnConflictUpdate(
            FaixasAguaCompanion.insert(
              parametro: parametro.codigo,
              minIdeal: faixa.minIdeal,
              maxIdeal: faixa.maxIdeal,
              minAceitavel: faixa.minAceitavel,
              maxAceitavel: faixa.maxAceitavel,
              atualizadoEm: _agora(),
              atualizadoPor: Value(executorId),
            ),
          );
      await _auditoria.registrarAlteracoes(
        tabela: _tabelaFaixas,
        registroId: parametro.codigo,
        antes: _faixaJson(antes),
        depois: _faixaJson(faixa),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Map<String, Object?> _faixaJson(FaixaAgua f) => {
    'min_ideal': f.minIdeal,
    'max_ideal': f.maxIdeal,
    'min_aceitavel': f.minAceitavel,
    'max_aceitavel': f.maxAceitavel,
  };

  // -------------------------------------------------------------------------
  // Medições
  // -------------------------------------------------------------------------

  /// Grava uma medição. Reenviar com o mesmo [id] não duplica.
  Future<String> registrar(
    String executorId,
    String clienteId,
    DadosMedicao d, {
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    final problemas = d.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.first);
    return _db.transaction(() async {
      if (id != null &&
          await (_db.select(
                _db.medicoesAgua,
              )..where((m) => m.id.equals(id))).getSingleOrNull() !=
              null) {
        return id;
      }
      final c = await (_db.select(
        _db.clientes,
      )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
      if (c == null || c.excluidoEm != null) {
        throw ErroRegra('Cliente não encontrado.');
      }
      if (c.arquivadoEm != null) {
        throw ErroRegra('O cliente está arquivado.');
      }
      if (d.piscinaId case final pid?) {
        final p = await (_db.select(
          _db.piscinas,
        )..where((t) => t.id.equals(pid))).getSingleOrNull();
        if (p == null || p.clienteId != clienteId) {
          throw ErroRegra('A piscina não é deste cliente.');
        }
      }
      if (d.servicoId case final sid?) {
        final s = await (_db.select(
          _db.servicos,
        )..where((t) => t.id.equals(sid))).getSingleOrNull();
        if (s == null || s.clienteId != clienteId) {
          throw ErroRegra('O serviço não é deste cliente.');
        }
      }
      final novo = id ?? novoId();
      final agora = _agora();
      await _db
          .into(_db.medicoesAgua)
          .insert(
            MedicoesAguaCompanion.insert(
              id: novo,
              criadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoEm: agora,
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: clienteId,
              piscinaId: Value(d.piscinaId),
              servicoId: Value(d.servicoId),
              data: d.data,
              tecnicoId: Value(d.tecnicoId ?? executorId),
              ph: Value(d.ph),
              alcalinidade: Value(d.alcalinidade),
              cloroLivre: Value(d.cloroLivre),
              cloroTotal: Value(d.cloroTotal),
              aspecto: Value(d.aspecto?.codigo),
              observacoes: Value(textoOuNulo(d.observacoes)),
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

  /// Corrige uma medição já salva (valores, aspecto, piscina, data e
  /// observações). Fica no histórico de alterações. [versaoBase]: a versão
  /// que o celular leu (se o escritório mudou ou excluiu depois, é
  /// recusada).
  Future<void> alterar(
    String executorId,
    String medicaoId,
    DadosMedicao d, {
    int? versaoBase,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    final problemas = d.problemas();
    if (problemas.isNotEmpty) throw ErroRegra(problemas.first);
    await _db.transaction(() async {
      final m = await (_db.select(
        _db.medicoesAgua,
      )..where((t) => t.id.equals(medicaoId))).getSingleOrNull();
      if (m == null) throw ErroRegra('Medição não encontrada.');
      conferirVersao(m.versao, versaoBase, excluido: m.excluidoEm != null);
      if (m.excluidoEm != null) throw ErroRegra('Medição excluída.');
      if (d.piscinaId case final pid?) {
        final p = await (_db.select(
          _db.piscinas,
        )..where((t) => t.id.equals(pid))).getSingleOrNull();
        if (p == null || p.clienteId != m.clienteId) {
          throw ErroRegra('A piscina não é deste cliente.');
        }
      }
      final antes = _resumo(m);
      final novo = MedicoesAguaCompanion(
        piscinaId: Value(d.piscinaId),
        data: Value(d.data),
        ph: Value(d.ph),
        alcalinidade: Value(d.alcalinidade),
        cloroLivre: Value(d.cloroLivre),
        cloroTotal: Value(d.cloroTotal),
        aspecto: Value(d.aspecto?.codigo),
        observacoes: Value(textoOuNulo(d.observacoes)),
      );
      await (_db.update(
        _db.medicoesAgua,
      )..where((t) => t.id.equals(medicaoId))).write(
        novo.copyWith(
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(m.versao + 1),
        ),
      );
      final depois = _resumo(
        (await (_db.select(
          _db.medicoesAgua,
        )..where((t) => t.id.equals(medicaoId))).getSingle()),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: medicaoId,
        antes: antes,
        depois: depois,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  static Map<String, Object?> _resumo(MedicaoAguaRow m) => {
    'data': m.data.toIso8601String(),
    'piscina_id': m.piscinaId,
    'ph': m.ph,
    'alcalinidade': m.alcalinidade,
    'cloro_livre': m.cloroLivre,
    'cloro_total': m.cloroTotal,
    'aspecto': m.aspecto,
    'observacoes': m.observacoes,
  };

  /// Exclui (lápide) uma medição digitada errada. Só no escritório.
  Future<void> excluir(String executorId, String medicaoId) async {
    await _permissoes.exigir(executorId, P.clientesEditar);
    await _db.transaction(() async {
      final m = await (_db.select(
        _db.medicoesAgua,
      )..where((t) => t.id.equals(medicaoId))).getSingleOrNull();
      if (m == null || m.excluidoEm != null) return;
      final agora = _agora();
      await (_db.update(
        _db.medicoesAgua,
      )..where((t) => t.id.equals(medicaoId))).write(
        MedicoesAguaCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(m.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: medicaoId,
        operacao: OperacaoAuditoria.exclusao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Medições do cliente, da mais recente para a mais antiga.
  Future<List<MedicaoDetalhe>> listar(
    String executorId,
    String clienteId, {
    String? piscinaId,
    int? limite,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final q = _db.select(_db.medicoesAgua)
      ..where(
        (m) =>
            m.clienteId.equals(clienteId) &
            m.excluidoEm.isNull() &
            (piscinaId == null
                ? const Constant(true)
                : m.piscinaId.equals(piscinaId)),
      )
      ..orderBy([
        (m) => OrderingTerm.desc(m.data),
        (m) => OrderingTerm.desc(m.id),
      ]);
    if (limite != null) q.limit(limite);
    final lista = await q.get();
    if (lista.isEmpty) return const [];
    final nomes = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final piscinas = {
      for (final p in await (_db.select(
        _db.piscinas,
      )..where((p) => p.clienteId.equals(clienteId))).get())
        p.id: p.identificacao,
    };
    return [
      for (final m in lista)
        MedicaoDetalhe(
          m,
          tecnicoNome: nomes[m.tecnicoId],
          piscinaNome: piscinas[m.piscinaId],
        ),
    ];
  }

  /// Última medição do cliente (da piscina, se informada).
  Future<MedicaoDetalhe?> ultima(
    String executorId,
    String clienteId, {
    String? piscinaId,
  }) async => (await listar(
    executorId,
    clienteId,
    piscinaId: piscinaId,
    limite: 1,
  )).firstOrNull;

  // -------------------------------------------------------------------------
  // Sugestão de correção (ideia C)
  // -------------------------------------------------------------------------

  /// Produtos e quantidades para levar cada parâmetro fora do ideal ao meio
  /// da faixa ideal, pelo volume da piscina. Só produtos com a "correção"
  /// definida pelo administrador. Os que o cliente tem em casa vêm primeiro;
  /// no máximo 2 por parâmetro.
  Future<List<SugestaoCorrecao>> sugerir(
    String executorId,
    String clienteId,
    DadosMedicao d,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final volume = await _volume(clienteId, d.piscinaId);
    if (volume == null) return const [];
    final faixas = await this.faixas();
    final produtos = await _produtosComCorrecao();
    if (produtos.isEmpty) return const [];
    final saldos = <String, double>{};
    if (await _permissoes.temPermissao(executorId, P.estoqueVer)) {
      for (final l in await _estoque.estoqueDoCliente(executorId, clienteId)) {
        saldos[l.produto.id] = l.atual;
      }
    }
    final sugestoes = <SugestaoCorrecao>[];
    for (final p in ParametroAgua.values.where((p) => p.corrigivel)) {
      final atual = d.valor(p);
      final faixa = faixas[p]!;
      if (atual == null || faixa.avaliar(atual) == SituacaoAgua.ideal) {
        continue;
      }
      final candidatos = <SugestaoCorrecao>[];
      for (final prod in produtos) {
        final pr = prod.produto;
        if (pr.correcaoParametro != p.codigo) continue;
        final q = quantidadeParaCorrigir(
          atual: atual,
          alvo: faixa.alvo,
          volumeM3: volume,
          dosePorM3: pr.correcaoDosePorM3!,
          efeito: pr.correcaoEfeito!,
        );
        if (q == null) continue;
        candidatos.add(
          SugestaoCorrecao(
            parametro: p,
            produto: prod,
            quantidade: _arredondar(q),
            saldoNoCliente: saldos[prod.id],
            alvo: faixa.alvo,
          ),
        );
      }
      candidatos.sort((a, b) {
        if (a.temNoCliente != b.temNoCliente) return a.temNoCliente ? -1 : 1;
        return a.produto.descricao.compareTo(b.produto.descricao);
      });
      sugestoes.addAll(candidatos.take(2));
    }
    return sugestoes;
  }

  /// Volume da piscina escolhida; sem piscina, o da única piscina ativa.
  Future<double?> _volume(String clienteId, String? piscinaId) async {
    final ps =
        await (_db.select(_db.piscinas)..where(
              (p) =>
                  p.clienteId.equals(clienteId) &
                  p.excluidoEm.isNull() &
                  p.arquivadoEm.isNull(),
            ))
            .get();
    final p = piscinaId == null
        ? (ps.length == 1 ? ps.single : null)
        : ps.where((p) => p.id == piscinaId).firstOrNull;
    final v = p?.volumeM3;
    return v == null || v <= 0 ? null : v;
  }

  Future<List<ProdutoComCategoria>> _produtosComCorrecao() async {
    final linhas =
        await (_db.select(_db.produtos).join([
              innerJoin(
                _db.categoriasProduto,
                _db.categoriasProduto.id.equalsExp(_db.produtos.categoriaId),
              ),
            ])..where(
              _db.produtos.excluidoEm.isNull() &
                  _db.produtos.arquivadoEm.isNull() &
                  _db.produtos.correcaoParametro.isNotNull() &
                  _db.produtos.correcaoDosePorM3.isNotNull() &
                  _db.produtos.correcaoEfeito.isNotNull(),
            ))
            .get();
    return [
      for (final l in linhas)
        ProdutoComCategoria(
          l.readTable(_db.produtos),
          l.readTable(_db.categoriasProduto),
        ),
    ];
  }

  /// Arredonda para algo que dá para medir (3 algarismos significativos).
  static double _arredondar(double q) {
    if (q <= 0) return q;
    var fator = 1.0;
    while (q * fator < 100) {
      fator *= 10;
    }
    while (q * fator >= 1000) {
      fator /= 10;
    }
    return (q * fator).roundToDouble() / fator;
  }
}
