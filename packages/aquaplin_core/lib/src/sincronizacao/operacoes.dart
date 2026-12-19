import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:drift/drift.dart';

import '../agenda/servico_agenda.dart';
import '../agua/servico_agua.dart';
import '../banco/banco.dart';
import '../estoque/avisos_reposicao.dart';
import '../estoque/servico_estoque.dart';
import '../financeiro/catalogo_financeiro.dart';
import '../financeiro/servico_financeiro.dart';
import '../ids.dart';
import '../seguranca/servico_autenticacao.dart' show ErroRegra;
import '../servicos/servico_anexos.dart';
import '../servicos/servico_atendimentos.dart';
import '../servicos/tipos_servico.dart';

/// Tipos de operação que o celular envia ao PC. Todas levam o ID do registro
/// criado: o PC aplica com o mesmo ID, e reenviar não duplica nada.
abstract final class TipoOperacao {
  static const registrarServico = 'servico.registrar';
  static const situacaoServico = 'servico.situacao';
  static const registrarManutencao = 'manutencao.registrar';
  static const saidaEstoque = 'estoque.saida';
  static const adicionarAnexo = 'anexo.adicionar';
  static const registrarDespesa = 'despesa.registrar';
  static const agendaCheckin = 'agenda.checkin';
  static const agendaCheckout = 'agenda.checkout';
  static const agendaConcluir = 'agenda.concluir';
  static const registrarMedicao = 'agua.medicao';
  static const avisoReposicao = 'estoque.aviso';

  // Correções de registros já salvos (T3). Levam a versão que o celular
  // leu: se o escritório mudou o registro depois, o PC recusa.
  static const alterarServico = 'servico.alterar';
  static const corrigirAplicacao = 'servico.corrigirAplicacao';
  static const alterarManutencao = 'manutencao.alterar';
  static const corrigirSaida = 'estoque.corrigir';
  static const alterarMedicao = 'agua.alterar';
  static const corrigirDespesa = 'despesa.corrigir';
}

/// Uma operação na fila (ou recebida pelo PC).
class OperacaoSync {
  OperacaoSync({
    required this.opId,
    required this.tipo,
    required this.usuarioId,
    required this.dados,
  });

  factory OperacaoSync.deJson(Map<String, Object?> j) => OperacaoSync(
    opId: j['opId']! as String,
    tipo: j['tipo']! as String,
    usuarioId: j['usuarioId']! as String,
    dados: (j['dados']! as Map).cast<String, Object?>(),
  );

  final String opId;
  final String tipo;
  final String usuarioId;
  final Map<String, Object?> dados;

  Map<String, Object?> paraJson() => {
    'opId': opId,
    'tipo': tipo,
    'usuarioId': usuarioId,
    'dados': dados,
  };
}

// ---------------------------------------------------------------------------
// JSON dos dados das operações
// ---------------------------------------------------------------------------

String? _data(DateTime? d) => d?.toIso8601String();
DateTime? _lerData(Object? v) => v == null ? null : DateTime.parse(v as String);

Map<String, Object?> dadosServicoParaJson(DadosServico d) => {
  'tipoId': d.tipoId,
  'natureza': d.natureza.codigo,
  'data': _data(d.data),
  'situacao': d.situacao.codigo,
  'descricao': d.descricao,
  'piscinaId': d.piscinaId,
  'tecnicoId': d.tecnicoId,
  'observacoes': d.observacoes,
  'equipamentoIds': d.equipamentoIds,
  'materiais': [
    for (final m in d.materiais)
      {'descricao': m.descricao, 'quantidade': m.quantidade},
  ],
  'tipoManutencao': d.tipoManutencao?.codigo,
  'tarefas': d.tarefas,
};

DadosServico dadosServicoDeJson(Map<String, Object?> j) => DadosServico(
  tipoId: j['tipoId']! as String,
  natureza: NaturezaServico.doCodigo(j['natureza']! as String),
  data: _lerData(j['data'])!,
  situacao: SituacaoServico.doCodigo(j['situacao']! as String),
  descricao: j['descricao'] as String?,
  piscinaId: j['piscinaId'] as String?,
  tecnicoId: j['tecnicoId'] as String?,
  observacoes: j['observacoes'] as String?,
  equipamentoIds: (j['equipamentoIds']! as List).cast<String>(),
  materiais: [
    for (final m in (j['materiais']! as List).cast<Map>())
      MaterialServico(m['descricao'] as String, m['quantidade'] as String?),
  ],
  tipoManutencao: j['tipoManutencao'] == null
      ? null
      : TipoManutencao.doCodigo(j['tipoManutencao']! as String),
  tarefas: (j['tarefas'] as List?)?.cast<String>() ?? const [],
);

Map<String, Object?> dadosManutencaoParaJson(DadosManutencao d) => {
  'data': _data(d.data),
  'tipo': d.tipo.codigo,
  'descricao': d.descricao,
  'observacoes': d.observacoes,
};

DadosManutencao dadosManutencaoDeJson(Map<String, Object?> j) =>
    DadosManutencao(
      data: _lerData(j['data'])!,
      tipo: TipoManutencao.doCodigo(j['tipo']! as String),
      descricao: j['descricao']! as String,
      observacoes: j['observacoes'] as String?,
    );

/// Dados de uma despesa do técnico, sem o arquivo do comprovante (que vai
/// à parte, pelo hash, como as fotos).
Map<String, Object?> dadosDespesaParaJson(
  DadosDespesaTecnico d, {
  Map<String, Object?>? comprovante,
}) => {
  'descricao': d.descricao,
  'valor': d.valor,
  'categoriaId': d.categoriaId,
  'subcategoriaId': d.subcategoriaId,
  'data': _data(d.data),
  'forma': d.forma?.codigo,
  'parcelas': d.parcelas,
  'servicoId': d.servicoId,
  'finalidade': d.finalidade,
  'observacoes': d.observacoes,
  'comprovante': comprovante,
};

DadosDespesaTecnico dadosDespesaDeJson(
  Map<String, Object?> j, {
  DadosComprovante? comprovante,
}) => DadosDespesaTecnico(
  descricao: j['descricao']! as String,
  valor: (j['valor']! as num).toInt(),
  categoriaId: j['categoriaId']! as String,
  subcategoriaId: j['subcategoriaId'] as String?,
  data: _lerData(j['data'])!,
  forma: j['forma'] == null
      ? null
      : TipoFormaPagamento.doCodigo(j['forma']! as String),
  parcelas: (j['parcelas'] as num?)?.toInt() ?? 1,
  servicoId: j['servicoId'] as String?,
  finalidade: j['finalidade'] as String?,
  observacoes: j['observacoes'] as String?,
  comprovante: comprovante,
);

/// Arquivo que a operação precisa que chegue antes dela ao PC (foto de
/// anexo ou comprovante de despesa): `(hash, extensão)`.
(String, String)? arquivoDaOperacao(String tipo, Map<String, Object?> d) {
  if (tipo == TipoOperacao.adicionarAnexo) {
    return (d['hash']! as String, d['extensao']! as String);
  }
  if (tipo == TipoOperacao.registrarDespesa) {
    final c = d['comprovante'] as Map?;
    if (c != null) return (c['hash']! as String, c['extensao']! as String);
  }
  return null;
}

// ---------------------------------------------------------------------------
// Aplicação das operações (no PC, ao receber; no celular, ao refazer)
// ---------------------------------------------------------------------------

/// Executa uma operação com os serviços do núcleo, como o usuário que a
/// fez no celular (as permissões são conferidas de novo).
class ExecutorOperacoes {
  ExecutorOperacoes(
    AquaplinDb db, {
    required String pastaAnexos,
    DateTime Function()? relogio,
    String? dispositivoId,
    bool noCelular = false,
  }) : _atendimentos = ServicoAtendimentos(
         db,
         relogio: relogio,
         dispositivoId: dispositivoId,
         numerarOs: !noCelular,
       ),
       _financeiro = ServicoFinanceiro(
         db,
         pastaAnexos: pastaAnexos,
         relogio: relogio,
         dispositivoId: dispositivoId,
         numerar: !noCelular,
       ),
       _estoque = ServicoEstoque(
         db,
         relogio: relogio,
         dispositivoId: dispositivoId,
       ),
       _agenda = ServicoAgenda(
         db,
         relogio: relogio,
         dispositivoId: dispositivoId,
       ),
       _anexos = ServicoAnexos(
         db,
         pasta: pastaAnexos,
         relogio: relogio,
         dispositivoId: dispositivoId,
       ),
       _agua = ServicoAgua(db, relogio: relogio, dispositivoId: dispositivoId),
       _avisos = ServicoAvisosReposicao(
         db,
         relogio: relogio,
         dispositivoId: dispositivoId,
       );

  final ServicoAtendimentos _atendimentos;
  final ServicoFinanceiro _financeiro;
  final ServicoEstoque _estoque;
  final ServicoAgenda _agenda;
  final ServicoAnexos _anexos;
  final ServicoAgua _agua;
  final ServicoAvisosReposicao _avisos;

  ServicoAnexos get anexos => _anexos;

  Future<void> executar(OperacaoSync op) async {
    final d = op.dados;
    final u = op.usuarioId;
    switch (op.tipo) {
      case TipoOperacao.registrarServico:
        await _atendimentos.registrar(
          u,
          d['clienteId']! as String,
          dadosServicoDeJson((d['dados']! as Map).cast()),
          aplicacoes: [
            for (final a in (d['aplicacoes']! as List).cast<Map>())
              AplicacaoDados(
                produtoId: a['produtoId'] as String,
                quantidade: (a['quantidade'] as num).toDouble(),
              ),
          ],
          id: d['id']! as String,
        );
      case TipoOperacao.situacaoServico:
        await _atendimentos.alterarSituacao(
          u,
          d['servicoId']! as String,
          SituacaoServico.doCodigo(d['situacao']! as String),
        );
      case TipoOperacao.registrarManutencao:
        await _atendimentos.registrarManutencao(
          u,
          d['equipamentoId']! as String,
          dadosManutencaoDeJson((d['dados']! as Map).cast()),
          id: d['id']! as String,
        );
      case TipoOperacao.saidaEstoque:
        await _estoque.registrarSaida(
          u,
          d['clienteId']! as String,
          d['produtoId']! as String,
          MotivoMovimentacao.doCodigo(d['motivo']! as String),
          (d['quantidade']! as num).toDouble(),
          data: _lerData(d['data']),
          loteId: d['loteId'] as String?,
          observacoes: d['observacoes'] as String?,
          id: d['id']! as String,
        );
      case TipoOperacao.adicionarAnexo:
        final hash = d['hash']! as String;
        final extensao = d['extensao']! as String;
        if (!await _anexos.temArquivo(hash, extensao)) {
          throw ArquivoFaltando(hash);
        }
        await _anexos.adicionar(
          u,
          clienteId: d['clienteId']! as String,
          entidade: EntidadeAnexo.doCodigo(d['entidade']! as String),
          entidadeId: d['entidadeId']! as String,
          nomeArquivo: d['nomeArquivo']! as String,
          bytes: await _anexos.lerArquivo(hash, extensao),
          legenda: d['legenda'] as String?,
          id: d['id']! as String,
        );
      case TipoOperacao.registrarDespesa:
        final c = (d['comprovante'] as Map?)?.cast<String, Object?>();
        DadosComprovante? comprovante;
        if (c != null) {
          final hash = c['hash']! as String;
          final extensao = c['extensao']! as String;
          if (!await _anexos.temArquivo(hash, extensao)) {
            throw ArquivoFaltando(hash);
          }
          comprovante = DadosComprovante(
            nomeArquivo: c['nomeArquivo']! as String,
            bytes: await _anexos.lerArquivo(hash, extensao),
            tipo: TipoComprovante.doCodigo(c['tipo']! as String),
          );
        }
        await _financeiro.registrarDespesaTecnico(
          u,
          dadosDespesaDeJson(d, comprovante: comprovante),
          id: d['id']! as String,
        );
      case TipoOperacao.agendaCheckin:
        await _agenda.checkin(
          u,
          d['servicoId']! as String,
          em: DateTime.parse(d['em']! as String),
        );
      case TipoOperacao.agendaCheckout:
        await _agenda.checkout(
          u,
          d['servicoId']! as String,
          em: DateTime.parse(d['em']! as String),
        );
      case TipoOperacao.agendaConcluir:
        await _agenda.concluir(
          u,
          d['servicoId']! as String,
          dadosServicoDeJson((d['dados']! as Map).cast()),
          aplicacoes: [
            for (final a in (d['aplicacoes']! as List).cast<Map>())
              AplicacaoDados(
                produtoId: a['produtoId'] as String,
                quantidade: (a['quantidade'] as num).toDouble(),
              ),
          ],
          em: DateTime.parse(d['em']! as String),
        );
      case TipoOperacao.registrarMedicao:
        await _agua.registrar(
          u,
          d['clienteId']! as String,
          DadosMedicao.deJson((d['dados']! as Map).cast()),
          id: d['id']! as String,
        );
      case TipoOperacao.avisoReposicao:
        await _avisos.avisar(
          u,
          d['clienteId']! as String,
          d['produtoId']! as String,
          observacoes: d['observacoes'] as String?,
          id: d['id']! as String,
        );
      case TipoOperacao.alterarServico:
        await _atendimentos.alterar(
          u,
          d['servicoId']! as String,
          dadosServicoDeJson((d['dados']! as Map).cast()),
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      case TipoOperacao.corrigirAplicacao:
        await _atendimentos.corrigirAplicacao(
          u,
          d['aplicacaoId']! as String,
          (d['quantidade']! as num).toDouble(),
          novaSaidaId: d['novaSaidaId']! as String,
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      case TipoOperacao.alterarManutencao:
        await _atendimentos.alterarManutencao(
          u,
          d['manutencaoId']! as String,
          dadosManutencaoDeJson((d['dados']! as Map).cast()),
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      case TipoOperacao.corrigirSaida:
        await _estoque.corrigirSaida(
          u,
          d['movimentacaoId']! as String,
          (d['quantidade']! as num).toDouble(),
          observacao: d['observacao'] as String?,
          id: d['id']! as String,
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      case TipoOperacao.alterarMedicao:
        await _agua.alterar(
          u,
          d['medicaoId']! as String,
          DadosMedicao.deJson((d['dados']! as Map).cast()),
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      case TipoOperacao.corrigirDespesa:
        await _financeiro.corrigirDespesaTecnico(
          u,
          d['id']! as String,
          dadosDespesaDeJson(d),
          versaoBase: (d['versaoBase']! as num).toInt(),
        );
      default:
        throw ArgumentError('Operação desconhecida: ${op.tipo}');
    }
  }
}

/// O arquivo da foto ainda não chegou ao PC (será reenviado).
class ArquivoFaltando implements Exception {
  ArquivoFaltando(this.hash);
  final String hash;

  @override
  String toString() => 'Arquivo $hash ainda não recebido.';
}

// ---------------------------------------------------------------------------
// Fila do celular
// ---------------------------------------------------------------------------

/// Versão do registro no celular agora (a que o técnico está corrigindo).
/// Vai na operação: o PC confere se ainda é a mesma.
Future<int> versaoNoCelular<T extends HasResultSet, R>(
  AquaplinDb db,
  ResultSetImplementation<T, R> tabela,
  String id,
) async {
  final r = await db
      .customSelect(
        'SELECT versao FROM ${tabela.entityName} WHERE id = ?',
        variables: [Variable.withString(id)],
      )
      .getSingleOrNull();
  if (r == null) throw ErroRegra('Registro não encontrado.');
  return r.read<int>('versao');
}

/// Situação de uma operação na fila do celular.
abstract final class SituacaoOperacao {
  static const pendente = 'PENDENTE';
  static const confirmada = 'CONFIRMADA';
  static const rejeitada = 'REJEITADA';
}

class FilaOperacoes {
  FilaOperacoes(this._db, {DateTime Function()? relogio})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;

  Future<void> enfileirar(
    String tipo,
    String usuarioId,
    Map<String, Object?> dados, {
    String? opId,
  }) => _db
      .into(_db.filaSincronizacao)
      .insert(
        FilaSincronizacaoCompanion.insert(
          opId: opId ?? novoId(),
          tipo: tipo,
          usuarioId: usuarioId,
          dados: jsonEncode(dados),
          criadaEm: _agora(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<List<OperacaoFilaRow>> pendentes() =>
      (_db.select(_db.filaSincronizacao)
            ..where((f) => f.situacao.equals(SituacaoOperacao.pendente))
            ..orderBy([(f) => OrderingTerm.asc(f.criadaEm)]))
          .get();

  Future<int> contarPendentes() => _db.filaSincronizacao
      .count(where: (f) => f.situacao.equals(SituacaoOperacao.pendente))
      .getSingle();

  Future<List<OperacaoFilaRow>> rejeitadas() =>
      (_db.select(_db.filaSincronizacao)
            ..where((f) => f.situacao.equals(SituacaoOperacao.rejeitada))
            ..orderBy([(f) => OrderingTerm.desc(f.criadaEm)]))
          .get();

  static OperacaoSync paraOperacao(OperacaoFilaRow f) => OperacaoSync(
    opId: f.opId,
    tipo: f.tipo,
    usuarioId: f.usuarioId,
    dados: (jsonDecode(f.dados) as Map).cast(),
  );
}

// ---------------------------------------------------------------------------
// Serviços do celular: fazem a ação no banco local e põem na fila
// ---------------------------------------------------------------------------

class ServicoAtendimentosComFila extends ServicoAtendimentos {
  ServicoAtendimentosComFila(this._banco, {super.relogio, super.dispositivoId})
    : _fila = FilaOperacoes(_banco, relogio: relogio),
      super(_banco, numerarOs: false);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<ResultadoServico> registrar(
    String executorId,
    String clienteId,
    DadosServico dados, {
    List<AplicacaoDados> aplicacoes = const [],
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      final r = await super.registrar(
        executorId,
        clienteId,
        dados,
        aplicacoes: aplicacoes,
        id: novo,
      );
      await _fila.enfileirar(TipoOperacao.registrarServico, executorId, {
        'id': novo,
        'clienteId': clienteId,
        'dados': dadosServicoParaJson(dados),
        'aplicacoes': [
          for (final a in aplicacoes)
            {'produtoId': a.produtoId, 'quantidade': a.quantidade},
        ],
      }, opId: novo);
      return r;
    });
  }

  @override
  Future<void> alterarSituacao(
    String executorId,
    String servicoId,
    SituacaoServico situacao,
  ) => _banco.transaction(() async {
    await super.alterarSituacao(executorId, servicoId, situacao);
    await _fila.enfileirar(TipoOperacao.situacaoServico, executorId, {
      'servicoId': servicoId,
      'situacao': situacao.codigo,
    });
  });

  @override
  Future<String> registrarManutencao(
    String executorId,
    String equipamentoId,
    DadosManutencao dados, {
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      await super.registrarManutencao(
        executorId,
        equipamentoId,
        dados,
        id: novo,
      );
      await _fila.enfileirar(TipoOperacao.registrarManutencao, executorId, {
        'id': novo,
        'equipamentoId': equipamentoId,
        'dados': dadosManutencaoParaJson(dados),
      }, opId: novo);
      return novo;
    });
  }

  @override
  Future<void> alterar(
    String executorId,
    String servicoId,
    DadosServico dados, {
    int? versaoBase,
  }) => _banco.transaction(() async {
    final base = await _versao(_banco.servicos, servicoId);
    await super.alterar(executorId, servicoId, dados, versaoBase: versaoBase);
    await _fila.enfileirar(TipoOperacao.alterarServico, executorId, {
      'servicoId': servicoId,
      'versaoBase': base,
      'dados': dadosServicoParaJson(dados),
    });
  });

  @override
  Future<void> corrigirAplicacao(
    String executorId,
    String aplicacaoId,
    double novaQuantidade, {
    String? novaSaidaId,
    int? versaoBase,
  }) => _banco.transaction(() async {
    final base = await _versao(_banco.aplicacoesProduto, aplicacaoId);
    final saida = novaSaidaId ?? novoId();
    await super.corrigirAplicacao(
      executorId,
      aplicacaoId,
      novaQuantidade,
      novaSaidaId: saida,
      versaoBase: versaoBase,
    );
    await _fila.enfileirar(TipoOperacao.corrigirAplicacao, executorId, {
      'aplicacaoId': aplicacaoId,
      'quantidade': novaQuantidade,
      'novaSaidaId': saida,
      'versaoBase': base,
    });
  });

  @override
  Future<void> alterarManutencao(
    String executorId,
    String manutencaoId,
    DadosManutencao dados, {
    int? versaoBase,
  }) => _banco.transaction(() async {
    final base = await _versao(_banco.manutencoes, manutencaoId);
    await super.alterarManutencao(
      executorId,
      manutencaoId,
      dados,
      versaoBase: versaoBase,
    );
    await _fila.enfileirar(TipoOperacao.alterarManutencao, executorId, {
      'manutencaoId': manutencaoId,
      'versaoBase': base,
      'dados': dadosManutencaoParaJson(dados),
    });
  });

  Future<int> _versao<T extends HasResultSet, R>(
    ResultSetImplementation<T, R> tabela,
    String id,
  ) => versaoNoCelular(_banco, tabela, id);
}

class ServicoEstoqueComFila extends ServicoEstoque {
  ServicoEstoqueComFila(this._banco, {super.relogio, super.dispositivoId})
    : _fila = FilaOperacoes(_banco, relogio: relogio),
      super(_banco);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<ResultadoSaida> registrarSaida(
    String executorId,
    String clienteId,
    String produtoId,
    MotivoMovimentacao motivo,
    double quantidade, {
    DateTime? data,
    String? loteId,
    String? origemTipo,
    String? origemId,
    String? observacoes,
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      final r = await super.registrarSaida(
        executorId,
        clienteId,
        produtoId,
        motivo,
        quantidade,
        data: data,
        loteId: loteId,
        origemTipo: origemTipo,
        origemId: origemId,
        observacoes: observacoes,
        id: novo,
      );
      await _fila.enfileirar(TipoOperacao.saidaEstoque, executorId, {
        'id': novo,
        'clienteId': clienteId,
        'produtoId': produtoId,
        'motivo': motivo.codigo,
        'quantidade': quantidade,
        'data': _data(data),
        'loteId': loteId,
        'observacoes': observacoes,
      }, opId: novo);
      return r;
    });
  }

  @override
  Future<ResultadoSaida> corrigirSaida(
    String executorId,
    String movimentacaoId,
    double novaQuantidade, {
    String? observacao,
    String? id,
    int? versaoBase,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      final base = await versaoNoCelular(
        _banco,
        _banco.movimentacoesEstoque,
        movimentacaoId,
      );
      final r = await super.corrigirSaida(
        executorId,
        movimentacaoId,
        novaQuantidade,
        observacao: observacao,
        id: novo,
        versaoBase: versaoBase,
      );
      await _fila.enfileirar(TipoOperacao.corrigirSaida, executorId, {
        'id': novo,
        'movimentacaoId': movimentacaoId,
        'quantidade': novaQuantidade,
        'observacao': observacao,
        'versaoBase': base,
      }, opId: novo);
      return r;
    });
  }
}

class ServicoAnexosComFila extends ServicoAnexos {
  ServicoAnexosComFila(
    this._banco, {
    required super.pasta,
    super.relogio,
    super.dispositivoId,
  }) : _fila = FilaOperacoes(_banco, relogio: relogio),
       super(_banco);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<String> adicionar(
    String executorId, {
    required String clienteId,
    required EntidadeAnexo entidade,
    required String entidadeId,
    required String nomeArquivo,
    required List<int> bytes,
    String? legenda,
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      await super.adicionar(
        executorId,
        clienteId: clienteId,
        entidade: entidade,
        entidadeId: entidadeId,
        nomeArquivo: nomeArquivo,
        bytes: bytes,
        legenda: legenda,
        id: novo,
      );
      final a = await (_banco.select(
        _banco.anexos,
      )..where((x) => x.id.equals(novo))).getSingle();
      await _fila.enfileirar(TipoOperacao.adicionarAnexo, executorId, {
        'id': novo,
        'clienteId': clienteId,
        'entidade': entidade.codigo,
        'entidadeId': entidadeId,
        'nomeArquivo': a.nomeOriginal,
        'hash': a.hash,
        'extensao': a.extensao,
        'legenda': legenda,
      }, opId: novo);
      return novo;
    });
  }
}

/// Despesas do técnico no celular: grava no banco local (com a foto do
/// comprovante) e põe na fila para o PC.
class DespesasTecnicoComFila {
  DespesasTecnicoComFila(
    this._banco, {
    required String pastaAnexos,
    DateTime Function()? relogio,
    String? dispositivoId,
  }) : _fila = FilaOperacoes(_banco, relogio: relogio),
       financeiro = ServicoFinanceiro(
         _banco,
         pastaAnexos: pastaAnexos,
         relogio: relogio,
         dispositivoId: dispositivoId,
         numerar: false,
       );

  final AquaplinDb _banco;
  final FilaOperacoes _fila;
  final ServicoFinanceiro financeiro;

  Future<String> registrar(String executorId, DadosDespesaTecnico d) {
    final novo = novoId();
    return _banco.transaction(() async {
      await financeiro.registrarDespesaTecnico(executorId, d, id: novo);
      final c = d.comprovante;
      Map<String, Object?>? comprovante;
      if (c != null) {
        final nome = c.nomeArquivo.split(RegExp(r'[\\/]')).last;
        final ponto = nome.lastIndexOf('.');
        comprovante = {
          'hash': sha256.convert(c.bytes).toString(),
          'extensao': ponto < 0
              ? ''
              : nome
                    .substring(ponto + 1)
                    .toLowerCase()
                    .replaceAll(RegExp('[^a-z0-9]'), ''),
          'nomeArquivo': nome,
          'tipo': c.tipo.codigo,
        };
      }
      await _fila.enfileirar(TipoOperacao.registrarDespesa, executorId, {
        'id': novo,
        ...dadosDespesaParaJson(d, comprovante: comprovante),
      }, opId: novo);
      return novo;
    });
  }

  /// Corrige a despesa (enquanto aguarda aprovação) e põe na fila.
  Future<void> corrigir(String executorId, String id, DadosDespesaTecnico d) =>
      _banco.transaction(() async {
        final base = await versaoNoCelular(_banco, _banco.lancamentos, id);
        await financeiro.corrigirDespesaTecnico(executorId, id, d);
        await _fila.enfileirar(TipoOperacao.corrigirDespesa, executorId, {
          'id': id,
          'versaoBase': base,
          ...dadosDespesaParaJson(d),
        });
      });
}

/// Agenda no celular: check-in, check-out e conclusão gravam no aparelho
/// e vão para a fila de envio ao PC (com o horário do aparelho).
class ServicoAgendaComFila extends ServicoAgenda {
  ServicoAgendaComFila(this._banco, {super.relogio, super.dispositivoId})
    : _fila = FilaOperacoes(_banco, relogio: relogio),
      super(_banco);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<void> checkin(String executorId, String servicoId, {DateTime? em}) {
    final quando = em ?? agora();
    return _banco.transaction(() async {
      await super.checkin(executorId, servicoId, em: quando);
      await _fila.enfileirar(TipoOperacao.agendaCheckin, executorId, {
        'servicoId': servicoId,
        'em': quando.toIso8601String(),
      });
    });
  }

  @override
  Future<void> checkout(String executorId, String servicoId, {DateTime? em}) {
    final quando = em ?? agora();
    return _banco.transaction(() async {
      await super.checkout(executorId, servicoId, em: quando);
      await _fila.enfileirar(TipoOperacao.agendaCheckout, executorId, {
        'servicoId': servicoId,
        'em': quando.toIso8601String(),
      });
    });
  }

  @override
  Future<int> concluir(
    String executorId,
    String servicoId,
    DadosServico dados, {
    List<AplicacaoDados> aplicacoes = const [],
    DateTime? em,
  }) {
    final quando = em ?? agora();
    return _banco.transaction(() async {
      final r = await super.concluir(
        executorId,
        servicoId,
        dados,
        aplicacoes: aplicacoes,
        em: quando,
      );
      await _fila.enfileirar(TipoOperacao.agendaConcluir, executorId, {
        'servicoId': servicoId,
        'dados': dadosServicoParaJson(dados),
        'aplicacoes': [
          for (final a in aplicacoes)
            {'produtoId': a.produtoId, 'quantidade': a.quantidade},
        ],
        'em': quando.toIso8601String(),
      });
      return r;
    });
  }
}

/// Medições da água no celular: grava no aparelho e põe na fila para o PC.
class ServicoAguaComFila extends ServicoAgua {
  ServicoAguaComFila(this._banco, {super.relogio, super.dispositivoId})
    : _fila = FilaOperacoes(_banco, relogio: relogio),
      super(_banco);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<String> registrar(
    String executorId,
    String clienteId,
    DadosMedicao d, {
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      await super.registrar(executorId, clienteId, d, id: novo);
      await _fila.enfileirar(TipoOperacao.registrarMedicao, executorId, {
        'id': novo,
        'clienteId': clienteId,
        'dados': d.paraJson(),
      }, opId: novo);
      return novo;
    });
  }

  @override
  Future<void> alterar(
    String executorId,
    String medicaoId,
    DadosMedicao d, {
    int? versaoBase,
  }) => _banco.transaction(() async {
    final base = await versaoNoCelular(_banco, _banco.medicoesAgua, medicaoId);
    await super.alterar(executorId, medicaoId, d, versaoBase: versaoBase);
    await _fila.enfileirar(TipoOperacao.alterarMedicao, executorId, {
      'medicaoId': medicaoId,
      'versaoBase': base,
      'dados': d.paraJson(),
    });
  });
}

/// Aviso de reposição no celular: grava no aparelho e põe na fila.
class ServicoAvisosReposicaoComFila extends ServicoAvisosReposicao {
  ServicoAvisosReposicaoComFila(
    this._banco, {
    super.relogio,
    super.dispositivoId,
  }) : _fila = FilaOperacoes(_banco, relogio: relogio),
       super(_banco);

  final AquaplinDb _banco;
  final FilaOperacoes _fila;

  @override
  Future<String> avisar(
    String executorId,
    String clienteId,
    String produtoId, {
    String? observacoes,
    String? id,
  }) {
    final novo = id ?? novoId();
    return _banco.transaction(() async {
      final r = await super.avisar(
        executorId,
        clienteId,
        produtoId,
        observacoes: observacoes,
        id: novo,
      );
      if (r == novo) {
        await _fila.enfileirar(TipoOperacao.avisoReposicao, executorId, {
          'id': novo,
          'clienteId': clienteId,
          'produtoId': produtoId,
          'observacoes': observacoes,
        }, opId: novo);
      }
      return r;
    });
  }
}
