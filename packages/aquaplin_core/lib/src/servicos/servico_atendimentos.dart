import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart';
import '../clientes/validacoes.dart';
import '../estoque/servico_estoque.dart';
import '../ids.dart';
import '../produtos/servico_produtos.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import '../sincronizacao/conflito.dart';
import 'tipos_servico.dart';

/// Material usado no serviço (texto livre: peças, areia, conexões…).
class MaterialServico {
  const MaterialServico(this.descricao, [this.quantidade]);

  final String descricao;
  final String? quantidade;
}

/// Produto aplicado no serviço (gera saída no estoque do cliente).
class AplicacaoDados {
  const AplicacaoDados({required this.produtoId, required this.quantidade});

  final String produtoId;
  final double quantidade;
}

class DadosServico {
  const DadosServico({
    required this.tipoId,
    required this.natureza,
    required this.data,
    this.situacao = SituacaoServico.concluido,
    this.descricao,
    this.piscinaId,
    this.tecnicoId,
    this.observacoes,
    this.equipamentoIds = const [],
    this.materiais = const [],
    this.tipoManutencao,
    this.tarefas = const [],
  });

  final String tipoId;
  final NaturezaServico natureza;
  final DateTime data;
  final SituacaoServico situacao;
  final String? descricao;
  final String? piscinaId;
  final String? tecnicoId;
  final String? observacoes;
  final List<String> equipamentoIds;
  final List<MaterialServico> materiais;

  /// Se informado, registra também uma manutenção deste tipo em cada
  /// equipamento envolvido (fica no histórico próprio do equipamento).
  final TipoManutencao? tipoManutencao;

  /// Tarefas do tipo marcadas como feitas (T2).
  final List<String> tarefas;

  List<String> problemas() => [
    if (tipoManutencao != null && equipamentoIds.isEmpty)
      'Escolha o equipamento que recebeu a manutenção.',
    for (final m in materiais)
      if (m.descricao.trim().isEmpty) 'Descreva todos os materiais.',
  ];
}

class DadosManutencao {
  const DadosManutencao({
    required this.data,
    required this.tipo,
    required this.descricao,
    this.observacoes,
  });

  final DateTime data;
  final TipoManutencao tipo;
  final String descricao;
  final String? observacoes;
}

class AplicacaoDetalhe {
  AplicacaoDetalhe({
    required this.aplicacao,
    required this.produto,
    required this.estornada,
  });

  final AplicacaoProdutoRow aplicacao;
  final ProdutoComCategoria produto;

  /// A saída de estoque desta aplicação foi estornada (correção).
  final bool estornada;
}

/// Serviço com tudo o que foi ligado a ele.
class ServicoDetalhe {
  ServicoDetalhe({
    required this.servico,
    required this.tipo,
    required this.piscinaNome,
    required this.tecnicoNome,
    required this.equipamentos,
    required this.materiais,
    required this.aplicacoes,
    required this.anexos,
  });

  final ServicoRow servico;
  final TipoServicoRow tipo;
  final String? piscinaNome;
  final String? tecnicoNome;
  final List<EquipamentoRow> equipamentos;
  final List<ServicoMaterialRow> materiais;
  final List<AplicacaoDetalhe> aplicacoes;
  final int anexos;

  String get id => servico.id;
  NaturezaServico get natureza => NaturezaServico.doCodigo(servico.natureza);
  SituacaoServico get situacao => SituacaoServico.doCodigo(servico.situacao);
}

/// Tarefas guardadas no banco (uma por linha) → lista.
List<String> listaTarefas(String? texto) {
  final vistas = <String>{};
  return [
    for (final l in (texto ?? '').split('\n'))
      if (l.trim().replaceAll(RegExp(r'\s+'), ' ') case final t
          when t.isNotEmpty && vistas.add(t.toLowerCase()))
        t,
  ];
}

/// Lista de tarefas → texto (uma por linha); vazia → `null`.
String? textoTarefas(List<String> tarefas) {
  final l = listaTarefas(tarefas.join('\n'));
  return l.isEmpty ? null : l.join('\n');
}

class ResultadoServico {
  ResultadoServico(this.servicoId, this.pendencias);

  final String servicoId;

  /// Aplicações que passaram do saldo (viraram pendência de estoque).
  final int pendencias;
}

/// Evento no histórico próprio de um equipamento.
class EventoEquipamento {
  EventoEquipamento({
    required this.data,
    required this.titulo,
    this.descricao,
    this.observacoes,
    this.manutencao,
    this.servicoId,
  });

  final DateTime data;
  final String titulo;
  final String? descricao;
  final String? observacoes;
  final ManutencaoRow? manutencao;
  final String? servicoId;
}

class ManutencaoDetalhe {
  ManutencaoDetalhe(this.manutencao, this.equipamento);

  final ManutencaoRow manutencao;
  final EquipamentoRow equipamento;

  TipoManutencao get tipo => TipoManutencao.doCodigo(manutencao.tipo);
}

/// Serviços realizados e extras, materiais, produtos aplicados e
/// manutenções de equipamentos.
/// Número legível da Ordem de Serviço, ex.: OS 00125.
String formatarNumeroOs(int? numero) => numero == null
    ? 'OS (a definir)'
    : 'OS ${numero.toString().padLeft(5, '0')}';

class ServicoAtendimentos {
  ServicoAtendimentos(
    this._db, {
    DateTime Function()? relogio,
    this.dispositivoId,
    this.numerarOs = true,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  /// Dá número de OS aos serviços novos. Só o PC numera: no celular o
  /// número chega na sincronização (sem repetir números).
  final bool numerarOs;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);
  late final _estoque = ServicoEstoque(
    _db,
    relogio: _agora,
    dispositivoId: dispositivoId,
  );

  static const _tabela = 'servicos';
  static const _tabelaManutencoes = 'manutencoes';

  // -------------------------------------------------------------------------
  // Tipos de serviço e técnicos
  // -------------------------------------------------------------------------

  Future<List<TipoServicoRow>> tipos(String executorId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final lista = await (_db.select(
      _db.tiposServico,
    )..where((t) => t.excluidoEm.isNull())).get();
    lista.sort((a, b) {
      if (a.padrao != b.padrao) return a.padrao ? -1 : 1;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
    return lista;
  }

  /// Cria um tipo de serviço (ex.: "Aspiração"). Não aceita repetido.
  /// Define a lista de tarefas de um tipo de serviço (uma por item;
  /// vazias e repetidas são ignoradas). Lista vazia apaga.
  Future<void> definirTarefas(
    String executorId,
    String tipoId,
    List<String> tarefas,
  ) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    final limpas = listaTarefas(textoTarefas(tarefas));
    if (limpas.any((t) => t.length > 80)) {
      throw ErroRegra('Use até 80 letras em cada tarefa.');
    }
    await _db.transaction(() async {
      final t = await (_db.select(
        _db.tiposServico,
      )..where((x) => x.id.equals(tipoId))).getSingleOrNull();
      if (t == null) throw ErroRegra('Tipo de serviço não encontrado.');
      final novo = limpas.isEmpty ? '' : limpas.join('\n');
      if ((t.tarefas ?? '') == novo) return;
      await (_db.update(
        _db.tiposServico,
      )..where((x) => x.id.equals(tipoId))).write(
        TiposServicoCompanion(
          tarefas: Value(novo),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(t.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'tipos_servico',
        registroId: tipoId,
        antes: {'tarefas': t.tarefas},
        depois: {'tarefas': novo},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  Future<String> criarTipo(String executorId, String nome) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    final limpo = nome.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpo.isEmpty) throw ErroRegra('Informe o nome do tipo de serviço.');
    if (limpo.length > 80) throw ErroRegra('Use até 80 letras.');
    final chave = chaveTipoServico(limpo);
    final existente = await (_db.select(
      _db.tiposServico,
    )..where((t) => t.chave.equals(chave))).getSingleOrNull();
    if (existente != null) {
      throw ErroRegra('Já existe o tipo de serviço "${existente.nome}".');
    }
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.tiposServico)
        .insert(
          TiposServicoCompanion.insert(
            id: id,
            criadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoEm: agora,
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            nome: limpo,
            chave: chave,
          ),
        );
    await _auditoria.registrarOperacao(
      tabela: 'tipos_servico',
      registroId: id,
      operacao: OperacaoAuditoria.criacao,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
    return id;
  }

  /// Usuários ativos que podem ser escolhidos como responsáveis.
  Future<List<UsuarioRow>> responsaveis(String executorId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return (_db.select(_db.usuarios)
          ..where((u) => u.ativo.equals(true))
          ..orderBy([(u) => OrderingTerm.asc(u.nome)]))
        .get();
  }

  // -------------------------------------------------------------------------
  // Serviços
  // -------------------------------------------------------------------------

  /// Serviços do cliente, do mais recente ao mais antigo.
  Future<List<ServicoDetalhe>> listar(
    String executorId,
    String clienteId, {
    NaturezaServico? natureza,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final q = _db.select(_db.servicos)
      ..where(
        (s) =>
            s.clienteId.equals(clienteId) &
            s.excluidoEm.isNull() &
            (natureza == null
                ? const Constant(true)
                : s.natureza.equals(natureza.codigo)),
      )
      ..orderBy([
        (s) => OrderingTerm.desc(s.data),
        (s) => OrderingTerm.desc(s.id),
      ]);
    return [for (final s in await q.get()) await _detalhe(s)];
  }

  /// Último serviço (não cancelado) do cliente, base para "repetir o
  /// último serviço". `null` se o cliente ainda não teve nenhum.
  Future<ServicoDetalhe?> ultimoServico(
    String executorId,
    String clienteId, {
    NaturezaServico natureza = NaturezaServico.rotina,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final s =
        await (_db.select(_db.servicos)
              ..where(
                (s) =>
                    s.clienteId.equals(clienteId) &
                    s.excluidoEm.isNull() &
                    s.natureza.equals(natureza.codigo) &
                    s.situacao.equals(SituacaoServico.cancelado.codigo).not(),
              )
              ..orderBy([
                (s) => OrderingTerm.desc(s.data),
                (s) => OrderingTerm.desc(s.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    return s == null ? null : _detalhe(s);
  }

  /// Clientes que já têm serviço (não cancelado) no dia de [dia]: a rota
  /// do dia do técnico mostra esses como "atendidos".
  Future<Set<String>> atendidosNoDia(String executorId, DateTime dia) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final inicio = DateTime(dia.year, dia.month, dia.day);
    final fim = inicio.add(const Duration(days: 1));
    final linhas =
        await (_db.selectOnly(_db.servicos, distinct: true)
              ..addColumns([_db.servicos.clienteId])
              ..where(
                _db.servicos.excluidoEm.isNull() &
                    _db.servicos.data.isBiggerOrEqualValue(inicio) &
                    _db.servicos.data.isSmallerThanValue(fim) &
                    _db.servicos.situacao.isNotIn([
                      SituacaoServico.cancelado.codigo,
                      SituacaoServico.agendado.codigo,
                      SituacaoServico.emAndamento.codigo,
                    ]),
              ))
            .get();
    return {for (final l in linhas) l.read(_db.servicos.clienteId)!};
  }

  Future<ServicoDetalhe> servico(String executorId, String servicoId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _detalhe(await _servicoRow(servicoId));
  }

  /// Registra um serviço com equipamentos, materiais e produtos aplicados.
  /// Cada produto aplicado gera uma saída no estoque do cliente; se passar
  /// do saldo, vira pendência (o serviço é gravado normalmente).
  Future<ResultadoServico> registrar(
    String executorId,
    String clienteId,
    DadosServico dados, {
    List<AplicacaoDados> aplicacoes = const [],
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    if (aplicacoes.isNotEmpty) {
      await _permissoes.exigir(executorId, P.estoqueAplicar);
    }
    _validar(dados);
    for (final a in aplicacoes) {
      if (!(a.quantidade > 0)) {
        throw ErroRegra('Informe a quantidade de cada produto aplicado.');
      }
    }
    final servicoId = id ?? novoId();
    final ja = await (_db.select(
      _db.servicos,
    )..where((s) => s.id.equals(servicoId))).getSingleOrNull();
    if (ja != null) return ResultadoServico(servicoId, 0);
    var pendencias = 0;
    await _db.transaction(() async {
      await _clienteAtivo(clienteId);
      await _validarVinculos(clienteId, dados);
      final agora = _agora();
      await _db
          .into(_db.servicos)
          .insert(
            _companion(dados).copyWith(
              id: Value(servicoId),
              numeroOs: numerarOs
                  ? Value(await _db.proximoValor('os'))
                  : const Value.absent(),
              clienteId: Value(clienteId),
              criadoEm: Value(agora),
              criadoPor: Value(executorId),
              atualizadoEm: Value(agora),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
            ),
          );
      await _gravarEquipamentos(servicoId, dados.equipamentoIds);
      await _gravarMateriais(servicoId, dados.materiais);
      final tipoManutencao = dados.tipoManutencao;
      if (tipoManutencao != null) {
        final tipo = await _tipo(dados.tipoId);
        for (final e in dados.equipamentoIds) {
          await _inserirManutencao(
            executorId,
            e,
            DadosManutencao(
              data: dados.data,
              tipo: tipoManutencao,
              descricao: textoOuNulo(dados.descricao) ?? tipo.nome,
              observacoes: dados.observacoes,
            ),
            servicoId: servicoId,
          );
        }
      }
      pendencias = await _aplicar(
        executorId,
        clienteId,
        servicoId,
        dados,
        aplicacoes,
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: servicoId,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return ResultadoServico(servicoId, pendencias);
  }

  Future<int> _aplicar(
    String executorId,
    String clienteId,
    String servicoId,
    DadosServico dados,
    List<AplicacaoDados> aplicacoes,
  ) async {
    var pendencias = 0;
    final agora = _agora();
    // IDs fixos pela ordem no serviço: o celular e o PC chegam ao mesmo ID,
    // e a correção feita no celular encontra a aplicação no PC.
    final jaTem = await _db.aplicacoesProduto
        .count(where: (a) => a.servicoId.equals(servicoId))
        .getSingle();
    for (final (i, a) in aplicacoes.indexed) {
      final aplId = idFixo('aplicacao/$servicoId/${jaTem + i}');
      final r = await _estoque.registrarSaida(
        executorId,
        clienteId,
        a.produtoId,
        MotivoMovimentacao.aplicacao,
        a.quantidade,
        data: dados.data,
        origemTipo: 'SERVICO',
        origemId: servicoId,
        id: aplId,
      );
      if (r.gerouPendencia) pendencias++;
      await _db
          .into(_db.aplicacoesProduto)
          .insert(
            AplicacoesProdutoCompanion.insert(
              id: aplId,
              criadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoEm: agora,
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              servicoId: servicoId,
              clienteId: clienteId,
              produtoId: a.produtoId,
              quantidade: a.quantidade,
              data: dados.data,
              tecnicoId: Value(dados.tecnicoId),
              movimentacaoId: aplId,
            ),
          );
    }
    return pendencias;
  }

  /// Conclui um serviço agendado (Agenda, F4): grava os dados do serviço
  /// feito no mesmo registro e aplica os produtos. Use pela `ServicoAgenda`.
  Future<int> concluirAgendado(
    String executorId,
    String servicoId,
    DadosServico dados,
    List<AplicacaoDados> aplicacoes,
  ) async {
    if (aplicacoes.isNotEmpty) {
      await _permissoes.exigir(executorId, P.estoqueAplicar);
    }
    for (final a in aplicacoes) {
      if (!(a.quantidade > 0)) {
        throw ErroRegra('Informe a quantidade de cada produto aplicado.');
      }
    }
    final s = await _servicoRow(servicoId);
    await alterar(executorId, servicoId, dados);
    return _db.transaction(
      () => _aplicar(executorId, s.clienteId, servicoId, dados, aplicacoes),
    );
  }

  /// Altera os dados do serviço (tipo, data, descrição, situação,
  /// equipamentos e materiais). Os produtos aplicados não mudam por aqui:
  /// correções de estoque são feitas no estoque (estorno).
  ///
  /// [versaoBase]: a versão que o celular leu; se o escritório mudou o
  /// serviço depois disso, a correção é recusada ([ErroConflito]).
  Future<void> alterar(
    String executorId,
    String servicoId,
    DadosServico dados, {
    int? versaoBase,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    _validar(dados);
    await _db.transaction(() async {
      final atual = await _servicoRow(servicoId);
      conferirVersao(
        atual.versao,
        versaoBase,
        excluido: atual.excluidoEm != null,
      );
      await _clienteAtivo(atual.clienteId);
      await _validarVinculos(atual.clienteId, dados);
      final antes = await _detalhe(atual);
      await (_db.update(
        _db.servicos,
      )..where((s) => s.id.equals(servicoId))).write(
        _companion(dados).copyWith(
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(atual.versao + 1),
        ),
      );
      final idsAntes = antes.equipamentos.map((e) => e.id).toSet();
      final idsDepois = dados.equipamentoIds.toSet();
      if (idsAntes.length != idsDepois.length ||
          !idsAntes.containsAll(idsDepois)) {
        await (_db.update(_db.equipamentosServico)..where(
              (v) => v.servicoId.equals(servicoId) & v.excluidoEm.isNull(),
            ))
            .write(EquipamentosServicoCompanion(excluidoEm: Value(_agora())));
        await _gravarEquipamentos(servicoId, dados.equipamentoIds);
      }
      final matAntes = antes.materiais
          .map((m) => '${m.descricao}|${m.quantidade ?? ''}')
          .join(';');
      final matDepois = dados.materiais
          .map(
            (m) => '${m.descricao.trim()}|${textoOuNulo(m.quantidade) ?? ''}',
          )
          .join(';');
      if (matAntes != matDepois) {
        await (_db.update(_db.servicoMateriais)..where(
              (v) => v.servicoId.equals(servicoId) & v.excluidoEm.isNull(),
            ))
            .write(ServicoMateriaisCompanion(excluidoEm: Value(_agora())));
        await _gravarMateriais(servicoId, dados.materiais);
      }
      final depois = await _detalhe(await _servicoRow(servicoId));
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: servicoId,
        antes: _resumo(antes),
        depois: _resumo(depois),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Muda só a situação (ex.: agendado → concluído).
  Future<void> alterarSituacao(
    String executorId,
    String servicoId,
    SituacaoServico situacao,
  ) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    await _db.transaction(() async {
      final s = await _servicoRow(servicoId);
      await _clienteAtivo(s.clienteId);
      if (s.situacao == situacao.codigo) return;
      await (_db.update(
        _db.servicos,
      )..where((t) => t.id.equals(servicoId))).write(
        ServicosCompanion(
          situacao: Value(situacao.codigo),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(s.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: servicoId,
        antes: {'situacao': SituacaoServico.doCodigo(s.situacao).nome},
        depois: {'situacao': situacao.nome},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Corrige a quantidade de um produto aplicado no serviço: a saída de
  /// estoque é estornada e lançada de novo com a quantidade certa, e a
  /// aplicação passa a apontar para a nova saída. O técnico só corrige o
  /// que ele mesmo lançou. [novaSaidaId] vem do celular (reenviar não
  /// duplica); [versaoBase] é a versão da aplicação que o celular leu.
  Future<void> corrigirAplicacao(
    String executorId,
    String aplicacaoId,
    double novaQuantidade, {
    String? novaSaidaId,
    int? versaoBase,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    if (!(novaQuantidade > 0)) {
      throw ErroRegra('Informe a quantidade aplicada.');
    }
    final saidaId = novaSaidaId ?? novoId();
    await _db.transaction(() async {
      final a = await (_db.select(
        _db.aplicacoesProduto,
      )..where((t) => t.id.equals(aplicacaoId))).getSingleOrNull();
      if (a == null) throw ErroRegra('Aplicação não encontrada.');
      if (a.movimentacaoId == saidaId) return; // reenvio
      conferirVersao(a.versao, versaoBase, excluido: a.excluidoEm != null);
      await _clienteAtivo(a.clienteId);
      if (a.quantidade == novaQuantidade) return;
      await _estoque.corrigirSaida(
        executorId,
        a.movimentacaoId,
        novaQuantidade,
        id: saidaId,
      );
      await (_db.update(
        _db.aplicacoesProduto,
      )..where((t) => t.id.equals(aplicacaoId))).write(
        AplicacoesProdutoCompanion(
          quantidade: Value(novaQuantidade),
          movimentacaoId: Value(saidaId),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(a.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: 'aplicacoes_produto',
        registroId: aplicacaoId,
        antes: {'quantidade': a.quantidade},
        depois: {'quantidade': novaQuantidade},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Manutenções de equipamentos
  // -------------------------------------------------------------------------

  /// Registra uma manutenção avulsa. Vale também para equipamentos já
  /// retirados ou substituídos (o histórico continua com eles).
  Future<String> registrarManutencao(
    String executorId,
    String equipamentoId,
    DadosManutencao dados, {
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    if (dados.descricao.trim().isEmpty) {
      throw ErroRegra('Descreva o que foi feito.');
    }
    return _db.transaction(() async {
      if (id != null &&
          await (_db.select(
                _db.manutencoes,
              )..where((m) => m.id.equals(id))).getSingleOrNull() !=
              null) {
        return id;
      }
      final e = await _equipamento(equipamentoId);
      await _clienteAtivo(e.clienteId);
      return _inserirManutencao(executorId, equipamentoId, dados, id: id);
    });
  }

  /// Corrige uma manutenção já registrada (data, tipo, descrição e
  /// observações). Fica no histórico de alterações. [versaoBase]: a
  /// versão que o celular leu (se o escritório mudou depois, é recusada).
  Future<void> alterarManutencao(
    String executorId,
    String manutencaoId,
    DadosManutencao dados, {
    int? versaoBase,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    if (dados.descricao.trim().isEmpty) {
      throw ErroRegra('Descreva o que foi feito.');
    }
    await _db.transaction(() async {
      final m = await (_db.select(
        _db.manutencoes,
      )..where((t) => t.id.equals(manutencaoId))).getSingleOrNull();
      if (m == null) throw ErroRegra('Manutenção não encontrada.');
      conferirVersao(m.versao, versaoBase, excluido: m.excluidoEm != null);
      final e = await _equipamento(m.equipamentoId);
      await _clienteAtivo(e.clienteId);
      final antes = {
        'data': m.data.toIso8601String(),
        'tipo': m.tipo,
        'descricao': m.descricao,
        'observacoes': m.observacoes,
      };
      final depois = {
        'data': dados.data.toIso8601String(),
        'tipo': dados.tipo.codigo,
        'descricao': dados.descricao.trim(),
        'observacoes': textoOuNulo(dados.observacoes),
      };
      if (antes.toString() == depois.toString()) return;
      await (_db.update(
        _db.manutencoes,
      )..where((t) => t.id.equals(manutencaoId))).write(
        ManutencoesCompanion(
          data: Value(dados.data),
          tipo: Value(dados.tipo.codigo),
          descricao: Value(dados.descricao.trim()),
          observacoes: Value(textoOuNulo(dados.observacoes)),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(m.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabelaManutencoes,
        registroId: manutencaoId,
        antes: antes,
        depois: depois,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// As descrições de manutenção mais usadas (para tocar em vez de digitar).
  Future<List<String>> descricoesManutencaoFrequentes(
    String executorId, {
    int limite = 6,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final linhas = await _db
        .customSelect(
          'SELECT descricao, COUNT(*) AS n, MAX(data) AS ultima '
          'FROM manutencoes WHERE excluido_em IS NULL '
          'GROUP BY lower(trim(descricao)) ORDER BY n DESC, ultima DESC '
          'LIMIT ?',
          variables: [Variable.withInt(limite)],
          readsFrom: {_db.manutencoes},
        )
        .get();
    return [for (final l in linhas) l.read<String>('descricao').trim()];
  }

  /// Manutenções de todos os equipamentos do cliente (inclusive retirados).
  Future<List<ManutencaoDetalhe>> manutencoesDoCliente(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final equipamentos = {
      for (final e in await (_db.select(
        _db.equipamentos,
      )..where((e) => e.clienteId.equals(clienteId))).get())
        e.id: e,
    };
    if (equipamentos.isEmpty) return const [];
    final lista =
        await (_db.select(_db.manutencoes)
              ..where(
                (m) =>
                    m.equipamentoId.isIn(equipamentos.keys) &
                    m.excluidoEm.isNull(),
              )
              ..orderBy([
                (m) => OrderingTerm.desc(m.data),
                (m) => OrderingTerm.desc(m.id),
              ]))
            .get();
    return [
      for (final m in lista)
        ManutencaoDetalhe(m, equipamentos[m.equipamentoId]!),
    ];
  }

  /// Histórico próprio do equipamento: instalação, manutenções, serviços em
  /// que participou, substituição/retirada. Mais recente primeiro.
  Future<List<EventoEquipamento>> historicoEquipamento(
    String executorId,
    String equipamentoId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final e = await _equipamento(equipamentoId);
    final eventos = <EventoEquipamento>[];
    final instalacao = e.dataInstalacao;
    if (instalacao != null) {
      eventos.add(EventoEquipamento(data: instalacao, titulo: 'Instalação'));
    }
    final anterior = await (_db.select(
      _db.equipamentos,
    )..where((x) => x.substituidoPorId.equals(e.id))).getSingleOrNull();
    if (anterior != null) {
      eventos.add(
        EventoEquipamento(
          data: anterior.retiradoEm ?? e.criadoEm,
          titulo: 'Entrou no lugar de "${anterior.identificacao}"',
          descricao: anterior.motivoRetirada,
        ),
      );
    }
    final manutencoes =
        await (_db.select(_db.manutencoes)..where(
              (m) => m.equipamentoId.equals(e.id) & m.excluidoEm.isNull(),
            ))
            .get();
    for (final m in manutencoes) {
      eventos.add(
        EventoEquipamento(
          data: m.data,
          titulo: TipoManutencao.doCodigo(m.tipo).nome,
          descricao: m.descricao,
          observacoes: m.observacoes,
          manutencao: m,
          servicoId: m.servicoId,
        ),
      );
    }
    final comManutencao = {for (final m in manutencoes) ?m.servicoId};
    final vinculos =
        await (_db.select(_db.equipamentosServico)..where(
              (v) => v.equipamentoId.equals(e.id) & v.excluidoEm.isNull(),
            ))
            .get();
    for (final v in vinculos) {
      if (comManutencao.contains(v.servicoId)) continue;
      final s = await _servicoRow(v.servicoId);
      if (s.excluidoEm != null) continue;
      final tipo = await _tipo(s.tipoId);
      eventos.add(
        EventoEquipamento(
          data: s.data,
          titulo: 'Serviço: ${tipo.nome}',
          descricao: s.descricao,
          observacoes: s.observacoes,
          servicoId: s.id,
        ),
      );
    }
    final retirada = e.retiradoEm;
    if (retirada != null) {
      String titulo = 'Retirado de funcionamento';
      final novo = e.substituidoPorId;
      if (novo != null) {
        final n = await _equipamento(novo);
        titulo = 'Substituído por "${n.identificacao}"';
      }
      eventos.add(
        EventoEquipamento(
          data: retirada,
          titulo: titulo,
          descricao: e.motivoRetirada,
        ),
      );
    }
    eventos.sort((a, b) => b.data.compareTo(a.data));
    return eventos;
  }

  /// Alterações de serviços e manutenções do cliente (para o histórico da
  /// ficha).
  Future<List<ItemHistorico>> historicoDoCliente(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final servicos = await (_db.select(
      _db.servicos,
    )..where((s) => s.clienteId.equals(clienteId))).get();
    final tipos = {
      for (final t in await _db.select(_db.tiposServico).get()) t.id: t.nome,
    };
    final nomes = {for (final s in servicos) s.id: tipos[s.tipoId] ?? ''};
    final manut = await manutencoesDoCliente(executorId, clienteId);
    final nomesManut = {
      for (final m in manut)
        m.manutencao.id: '${m.tipo.nome} em "${m.equipamento.identificacao}"',
    };
    if (nomes.isEmpty && nomesManut.isEmpty) return const [];
    final registros =
        await (_db.select(_db.auditoria)
              ..where(
                (a) =>
                    (a.tabela.equals(_tabela) & a.registroId.isIn(nomes.keys)) |
                    (a.tabela.equals(_tabelaManutencoes) &
                        a.registroId.isIn(nomesManut.keys)),
              )
              ..orderBy([(a) => OrderingTerm.desc(a.seq)]))
            .get();
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    return [
      for (final r in registros)
        ItemHistorico(
          r,
          usuarios[r.usuarioId],
          contexto: r.tabela == _tabela
              ? 'Serviço "${nomes[r.registroId]}"'
              : 'Manutenção: ${nomesManut[r.registroId]}',
        ),
    ];
  }

  // -------------------------------------------------------------------------
  // Internos
  // -------------------------------------------------------------------------

  void _validar(DadosServico d) {
    final p = d.problemas();
    if (p.isNotEmpty) throw ErroRegra(p.join('\n'));
  }

  ServicosCompanion _companion(DadosServico d) => ServicosCompanion(
    tipoId: Value(d.tipoId),
    natureza: Value(d.natureza.codigo),
    data: Value(d.data),
    situacao: Value(d.situacao.codigo),
    descricao: Value(textoOuNulo(d.descricao)),
    piscinaId: Value(d.piscinaId),
    tecnicoId: Value(d.tecnicoId),
    observacoes: Value(textoOuNulo(d.observacoes)),
    tarefas: Value(textoTarefas(d.tarefas)),
  );

  Map<String, Object?> _resumo(ServicoDetalhe s) => {
    'tipo': s.tipo.nome,
    'natureza': s.natureza.nome,
    'data': s.servico.data.toIso8601String().substring(0, 10),
    'situacao': s.situacao.nome,
    'descricao': s.servico.descricao,
    'piscina': s.piscinaNome,
    'responsavel': s.tecnicoNome,
    'observacoes': s.servico.observacoes,
    'tarefas': s.servico.tarefas?.replaceAll('\n', ', '),
    'equipamentos': s.equipamentos.map((e) => e.identificacao).join(', '),
    'materiais': s.materiais
        .map(
          (m) => m.quantidade == null
              ? m.descricao
              : '${m.descricao} (${m.quantidade})',
        )
        .join(', '),
  };

  Future<void> _gravarEquipamentos(String servicoId, List<String> ids) async {
    final agora = _agora();
    for (final e in ids.toSet()) {
      await _db
          .into(_db.equipamentosServico)
          .insert(
            EquipamentosServicoCompanion.insert(
              id: novoId(),
              criadoEm: agora,
              atualizadoEm: agora,
              dispositivoOrigem: Value(dispositivoId),
              servicoId: servicoId,
              equipamentoId: e,
            ),
          );
    }
  }

  Future<void> _gravarMateriais(
    String servicoId,
    List<MaterialServico> materiais,
  ) async {
    final agora = _agora();
    for (final m in materiais) {
      await _db
          .into(_db.servicoMateriais)
          .insert(
            ServicoMateriaisCompanion.insert(
              id: novoId(),
              criadoEm: agora,
              atualizadoEm: agora,
              dispositivoOrigem: Value(dispositivoId),
              servicoId: servicoId,
              descricao: m.descricao.trim(),
              quantidade: Value(textoOuNulo(m.quantidade)),
            ),
          );
    }
  }

  Future<String> _inserirManutencao(
    String executorId,
    String equipamentoId,
    DadosManutencao d, {
    String? servicoId,
    String? id,
  }) async {
    final novo = id ?? novoId();
    final agora = _agora();
    await _db
        .into(_db.manutencoes)
        .insert(
          ManutencoesCompanion.insert(
            id: novo,
            criadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoEm: agora,
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            equipamentoId: equipamentoId,
            servicoId: Value(servicoId),
            data: d.data,
            tipo: d.tipo.codigo,
            descricao: d.descricao.trim(),
            observacoes: Value(textoOuNulo(d.observacoes)),
          ),
        );
    await _auditoria.registrarOperacao(
      tabela: _tabelaManutencoes,
      registroId: novo,
      operacao: OperacaoAuditoria.criacao,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
    return novo;
  }

  Future<void> _clienteAtivo(String clienteId) async {
    final c = await (_db.select(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    if (c.arquivadoEm != null) {
      throw ErroRegra(
        'O cliente está arquivado. Reative o cliente para registrar '
        'serviços.',
      );
    }
  }

  Future<void> _validarVinculos(String clienteId, DadosServico d) async {
    await _tipo(d.tipoId);
    final piscina = d.piscinaId;
    if (piscina != null) {
      final p = await (_db.select(
        _db.piscinas,
      )..where((t) => t.id.equals(piscina))).getSingleOrNull();
      if (p == null || p.clienteId != clienteId || p.excluidoEm != null) {
        throw ErroRegra('A piscina escolhida não é deste cliente.');
      }
    }
    for (final id in d.equipamentoIds) {
      final e = await _equipamento(id);
      if (e.clienteId != clienteId) {
        throw ErroRegra('O equipamento escolhido não é deste cliente.');
      }
    }
  }

  Future<ServicoRow> _servicoRow(String id) async {
    final s = await (_db.select(
      _db.servicos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (s == null) throw ErroRegra('Serviço não encontrado.');
    return s;
  }

  Future<TipoServicoRow> _tipo(String id) async {
    final t = await (_db.select(
      _db.tiposServico,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (t == null) throw ErroRegra('Tipo de serviço não encontrado.');
    return t;
  }

  Future<EquipamentoRow> _equipamento(String id) async {
    final e = await (_db.select(
      _db.equipamentos,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (e == null || e.excluidoEm != null) {
      throw ErroRegra('Equipamento não encontrado.');
    }
    return e;
  }

  Future<ServicoDetalhe> _detalhe(ServicoRow s) async {
    final tipo = await _tipo(s.tipoId);
    String? piscinaNome;
    final pid = s.piscinaId;
    if (pid != null) {
      piscinaNome = (await (_db.select(
        _db.piscinas,
      )..where((p) => p.id.equals(pid))).getSingleOrNull())?.identificacao;
    }
    String? tecnicoNome;
    final tid = s.tecnicoId;
    if (tid != null) {
      tecnicoNome = (await (_db.select(
        _db.usuarios,
      )..where((u) => u.id.equals(tid))).getSingleOrNull())?.nome;
    }
    final vinculos = await (_db.select(
      _db.equipamentosServico,
    )..where((v) => v.servicoId.equals(s.id) & v.excluidoEm.isNull())).get();
    final equipamentos = [
      for (final v in vinculos)
        await (_db.select(
          _db.equipamentos,
        )..where((e) => e.id.equals(v.equipamentoId))).getSingle(),
    ];
    final materiais =
        await (_db.select(_db.servicoMateriais)
              ..where((m) => m.servicoId.equals(s.id) & m.excluidoEm.isNull())
              ..orderBy([(m) => OrderingTerm.asc(m.criadoEm)]))
            .get();
    final aplicacoes = <AplicacaoDetalhe>[];
    for (final a in await (_db.select(
      _db.aplicacoesProduto,
    )..where((a) => a.servicoId.equals(s.id))).get()) {
      final p = await (_db.select(
        _db.produtos,
      )..where((x) => x.id.equals(a.produtoId))).getSingle();
      final c = await (_db.select(
        _db.categoriasProduto,
      )..where((x) => x.id.equals(p.categoriaId))).getSingle();
      final mov = await (_db.select(
        _db.movimentacoesEstoque,
      )..where((m) => m.id.equals(a.movimentacaoId))).getSingleOrNull();
      aplicacoes.add(
        AplicacaoDetalhe(
          aplicacao: a,
          produto: ProdutoComCategoria(p, c),
          estornada: mov?.situacao == 'ESTORNADA',
        ),
      );
    }
    final n = _db.anexos.id.count();
    final anexos =
        await (_db.selectOnly(_db.anexos)
              ..addColumns([n])
              ..where(
                _db.anexos.entidade.equals('SERVICO') &
                    _db.anexos.entidadeId.equals(s.id) &
                    _db.anexos.excluidoEm.isNull(),
              ))
            .getSingle();
    return ServicoDetalhe(
      servico: s,
      tipo: tipo,
      piscinaNome: piscinaNome,
      tecnicoNome: tecnicoNome,
      equipamentos: equipamentos,
      materiais: materiais,
      aplicacoes: aplicacoes,
      anexos: anexos.read(n) ?? 0,
    );
  }
}
