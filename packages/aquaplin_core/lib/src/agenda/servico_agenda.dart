import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_permissoes.dart';
import '../servicos/servico_atendimentos.dart';
import '../servicos/tipos_servico.dart';

/// Uma visita/serviço na agenda.
class ItemAgenda {
  ItemAgenda({
    required this.servico,
    required this.cliente,
    required this.tipo,
    this.tecnico,
    this.piscina,
  });

  final ServicoRow servico;
  final ClienteRow cliente;
  final String tipo;
  final String? tecnico;
  final String? piscina;

  SituacaoServico get situacao => SituacaoServico.doCodigo(servico.situacao);
  NaturezaServico get natureza => NaturezaServico.doCodigo(servico.natureza);

  /// Hora marcada (00:00 = sem hora).
  bool get temHora => servico.data.hour != 0 || servico.data.minute != 0;
}

/// Dados para agendar uma visita.
class DadosAgendamento {
  const DadosAgendamento({
    required this.tipoId,
    required this.dataHora,
    this.natureza = NaturezaServico.rotina,
    this.tecnicoId,
    this.piscinaId,
    this.duracaoMin,
    this.descricao,
    this.observacoes,
  });

  final String tipoId;
  final DateTime dataHora;
  final NaturezaServico natureza;
  final String? tecnicoId;
  final String? piscinaId;
  final int? duracaoMin;
  final String? descricao;
  final String? observacoes;
}

/// Uma visita da rotina do mês, antes de gerar.
class VisitaPrevista {
  VisitaPrevista(this.cliente, this.data);
  final ClienteRow cliente;
  final DateTime data;
}

/// Agenda de serviços (Entrega F4): as visitas são serviços com situação
/// "Agendado". Concluir a visita transforma o mesmo registro (mesmo número
/// de OS) em serviço realizado — nada é lançado duas vezes.
class ServicoAgenda {
  ServicoAgenda(this._db, {DateTime Function()? relogio, this.dispositivoId})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);
  late final atendimentos = ServicoAtendimentos(
    _db,
    relogio: _agora,
    dispositivoId: dispositivoId,
  );

  static const _tabela = 'servicos';

  /// Hora atual pelo relógio do serviço.
  DateTime agora() => _agora();

  /// Hora padrão das visitas geradas pela rotina.
  static const horaPadrao = 8;

  // -------------------------------------------------------------------------
  // Consultar
  // -------------------------------------------------------------------------

  /// Serviços de [inicio] (inclusive) a [fim] (exclusive), em ordem de data
  /// e hora. Filtros opcionais por técnico (`''` = sem técnico) e situação.
  Future<List<ItemAgenda>> periodo(
    String executorId,
    DateTime inicio,
    DateTime fim, {
    String? tecnicoId,
    Set<SituacaoServico>? situacoes,
    String? clienteId,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final s = _db.servicos;
    final c = _db.clientes;
    final t = _db.tiposServico;
    final u = _db.usuarios;
    final p = _db.piscinas;
    final q = _db.select(s).join([
      innerJoin(c, c.id.equalsExp(s.clienteId)),
      innerJoin(t, t.id.equalsExp(s.tipoId)),
      leftOuterJoin(u, u.id.equalsExp(s.tecnicoId)),
      leftOuterJoin(p, p.id.equalsExp(s.piscinaId)),
    ]);
    Expression<bool> w =
        s.excluidoEm.isNull() &
        s.data.isBiggerOrEqualValue(inicio) &
        s.data.isSmallerThanValue(fim);
    if (tecnicoId != null) {
      w =
          w &
          (tecnicoId.isEmpty
              ? s.tecnicoId.isNull()
              : s.tecnicoId.equals(tecnicoId));
    }
    if (situacoes != null) {
      w = w & s.situacao.isIn(situacoes.map((x) => x.codigo));
    }
    if (clienteId != null) w = w & s.clienteId.equals(clienteId);
    q
      ..where(w)
      ..orderBy([OrderingTerm.asc(s.data), OrderingTerm.asc(c.nome)]);
    return [
      for (final r in await q.get())
        ItemAgenda(
          servico: r.readTable(s),
          cliente: r.readTable(c),
          tipo: r.readTable(t).nome,
          tecnico: r.readTableOrNull(u)?.nome,
          piscina: r.readTableOrNull(p)?.identificacao,
        ),
    ];
  }

  /// Agenda do dia do técnico: as visitas dele (e as sem técnico) ainda
  /// não concluídas, da mais cedo para a mais tarde.
  Future<List<ItemAgenda>> doDia(String executorId, DateTime dia) async {
    final ini = DateTime(dia.year, dia.month, dia.day);
    final lista = await periodo(
      executorId,
      ini,
      ini.add(const Duration(days: 1)),
      situacoes: {SituacaoServico.agendado, SituacaoServico.emAndamento},
    );
    return [
      for (final i in lista)
        if (i.servico.tecnicoId == null || i.servico.tecnicoId == executorId) i,
    ];
  }

  /// Visitas de dias anteriores (até [dias] dias) que ficaram sem concluir:
  /// as do próprio técnico e as sem técnico em que ele marcou "Cheguei".
  /// Servem para avisar no celular quem esqueceu de tocar em "Concluir".
  Future<List<ItemAgenda>> pendentesDeConcluir(
    String executorId,
    DateTime hoje, {
    int dias = 30,
  }) async {
    final ini = DateTime(hoje.year, hoje.month, hoje.day);
    final lista = await periodo(
      executorId,
      ini.subtract(Duration(days: dias)),
      ini,
      situacoes: {SituacaoServico.agendado, SituacaoServico.emAndamento},
    );
    return [
      for (final i in lista)
        if (i.servico.tecnicoId == executorId ||
            (i.servico.tecnicoId == null && i.servico.checkinEm != null))
          i,
    ];
  }

  /// Visita agendada (ou em andamento) do cliente no dia, se houver: o
  /// registro do serviço deve concluir essa visita em vez de criar outra.
  Future<ItemAgenda?> agendadaDoCliente(
    String executorId,
    String clienteId,
    DateTime dia,
  ) async {
    final ini = DateTime(dia.year, dia.month, dia.day);
    final lista = await periodo(
      executorId,
      ini,
      ini.add(const Duration(days: 1)),
      clienteId: clienteId,
      situacoes: {SituacaoServico.agendado, SituacaoServico.emAndamento},
    );
    return lista.firstOrNull;
  }

  // -------------------------------------------------------------------------
  // Agendar, reagendar, cancelar
  // -------------------------------------------------------------------------

  Future<String> agendar(
    String executorId,
    String clienteId,
    DadosAgendamento d,
  ) async {
    await _permissoes.exigir(executorId, P.agendaGerenciar);
    if (d.duracaoMin != null && d.duracaoMin! <= 0) {
      throw ErroRegra('A duração deve ser maior que zero.');
    }
    return _db.transaction(() async {
      final r = await atendimentos.registrar(
        executorId,
        clienteId,
        DadosServico(
          tipoId: d.tipoId,
          natureza: d.natureza,
          data: d.dataHora,
          situacao: SituacaoServico.agendado,
          tecnicoId: d.tecnicoId,
          piscinaId: d.piscinaId,
          descricao: d.descricao,
          observacoes: d.observacoes,
        ),
      );
      if (d.duracaoMin != null) {
        await (_db.update(_db.servicos)..where((s) => s.id.equals(r.servicoId)))
            .write(ServicosCompanion(duracaoMin: Value(d.duracaoMin)));
      }
      return r.servicoId;
    });
  }

  /// Muda a data/hora e, se informado, o técnico de uma visita ainda não
  /// realizada. Fica no histórico.
  Future<void> reagendar(
    String executorId,
    String servicoId,
    DateTime novaDataHora, {
    String? tecnicoId,
    bool mudarTecnico = false,
  }) async {
    await _permissoes.exigir(executorId, P.agendaGerenciar);
    await _db.transaction(() async {
      final s = await _servico(servicoId);
      if (s.situacao != SituacaoServico.agendado.codigo) {
        throw ErroRegra('Só visitas ainda agendadas podem ser reagendadas.');
      }
      Future<String?> nomeTec(String? id) async => id == null
          ? null
          : (await (_db.select(
              _db.usuarios,
            )..where((u) => u.id.equals(id))).getSingleOrNull())?.nome;
      await (_db.update(
        _db.servicos,
      )..where((t) => t.id.equals(servicoId))).write(
        ServicosCompanion(
          data: Value(novaDataHora),
          tecnicoId: mudarTecnico ? Value(tecnicoId) : const Value.absent(),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(s.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: servicoId,
        antes: {
          'data': _texto(s.data),
          if (mudarTecnico) 'tecnico': await nomeTec(s.tecnicoId),
        },
        depois: {
          'data': _texto(novaDataHora),
          if (mudarTecnico) 'tecnico': await nomeTec(tecnicoId),
        },
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Cancela uma visita não realizada (guarda o motivo nas observações e
  /// no histórico; nada é apagado).
  Future<void> cancelar(
    String executorId,
    String servicoId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.agendaGerenciar);
    if (motivo.trim().isEmpty) throw ErroRegra('Informe o motivo.');
    await _db.transaction(() async {
      final s = await _servico(servicoId);
      if (s.situacao != SituacaoServico.agendado.codigo &&
          s.situacao != SituacaoServico.emAndamento.codigo) {
        throw ErroRegra('Só visitas não realizadas podem ser canceladas.');
      }
      final obs = [?s.observacoes, 'Cancelada: ${motivo.trim()}'].join('\n');
      await (_db.update(
        _db.servicos,
      )..where((t) => t.id.equals(servicoId))).write(
        ServicosCompanion(
          situacao: Value(SituacaoServico.cancelado.codigo),
          observacoes: Value(obs),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(s.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: servicoId,
        antes: {'situacao': SituacaoServico.doCodigo(s.situacao).nome},
        depois: {'situacao': 'Cancelado', 'motivo': motivo.trim()},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Inverno
  // -------------------------------------------------------------------------

  /// Meses do inverno (padrão: de abril a setembro).
  Future<PeriodoInverno> periodoInverno() => lerPeriodoInverno(_db);

  /// Grava os meses do inverno. Vale para as próximas visitas geradas e
  /// para as mensalidades de inverno. Fica no histórico.
  Future<void> definirPeriodoInverno(
    String executorId,
    PeriodoInverno periodo,
  ) async {
    await _permissoes.exigir(executorId, P.agendaGerenciar);
    if (periodo.inicio < 1 ||
        periodo.inicio > 12 ||
        periodo.fim < 1 ||
        periodo.fim > 12) {
      throw ErroRegra('Escolha meses de 1 a 12.');
    }
    final antes = await lerPeriodoInverno(_db);
    if (antes == periodo) return;
    await _db.transaction(() async {
      for (final (chave, valor) in [
        (ChavesConfig.invernoMesInicio, periodo.inicio),
        (ChavesConfig.invernoMesFim, periodo.fim),
      ]) {
        await _db
            .into(_db.configuracoes)
            .insertOnConflictUpdate(
              ConfiguracoesCompanion.insert(
                chave: chave,
                valor: '$valor',
                atualizadoEm: _agora(),
              ),
            );
      }
      await _auditoria.registrarAlteracoes(
        tabela: 'configuracoes',
        registroId: 'agenda.inverno',
        antes: {'inverno': antes.texto},
        depois: {'inverno': periodo.texto},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Rotina do mês pelos dias de atendimento
  // -------------------------------------------------------------------------

  /// Visitas que a rotina do mês criaria: clientes fixos e temporários
  /// ativos com dias de atendimento, em cada dia do mês que bate. Ficam de
  /// fora os dias em que o cliente já tem serviço (qualquer situação menos
  /// cancelado) e os dias que já passaram.
  Future<List<VisitaPrevista>> previaRotina(
    String executorId,
    DateTime mes,
  ) async {
    await _permissoes.exigir(executorId, P.agendaGerenciar);
    final ini = DateTime(mes.year, mes.month);
    final fim = DateTime(mes.year, mes.month + 1);
    final hoje = DateTime(_agora().year, _agora().month, _agora().day);
    final clientes =
        await (_db.select(_db.clientes)
              ..where(
                (c) =>
                    c.excluidoEm.isNull() &
                    c.arquivadoEm.isNull() &
                    c.diasAtendimento.isNotNull() &
                    c.tipo.isIn(const ['FIXO', 'TEMPORARIO']),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.nome)]))
            .get();
    final existentes = <String>{};
    for (final s
        in await (_db.select(_db.servicos)..where(
              (s) =>
                  s.excluidoEm.isNull() &
                  s.data.isBiggerOrEqualValue(ini) &
                  s.data.isSmallerThanValue(fim),
            ))
            .get()) {
      if (s.situacao == SituacaoServico.cancelado.codigo &&
          s.chaveAgenda == null) {
        continue;
      }
      existentes.add('${s.clienteId}|${_dia(s.data)}');
    }
    final inverno = await lerPeriodoInverno(_db);
    final saida = <VisitaPrevista>[];
    for (
      var d = ini;
      d.isBefore(fim);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if (d.isBefore(hoje)) continue;
      for (final c in clientes) {
        if (!visitaPrevistaNoDia(
          c.diasAtendimento,
          c.frequenciaVisita,
          c.referenciaVisita,
          d,
          frequenciaInverno: c.frequenciaInverno,
          inverno: inverno,
        )) {
          continue;
        }
        if (existentes.contains('${c.id}|${_dia(d)}')) continue;
        saida.add(VisitaPrevista(c, d));
      }
    }
    return saida;
  }

  /// Cria as visitas da prévia (mesma regra). Gerar de novo não duplica.
  /// Devolve quantas visitas foram criadas.
  Future<int> gerarRotina(
    String executorId,
    DateTime mes, {
    required String tipoId,
    String? tecnicoId,
    int hora = horaPadrao,
  }) async {
    final previa = await previaRotina(executorId, mes);
    var criadas = 0;
    await _db.transaction(() async {
      for (final v in previa) {
        final chave = 'ROTINA:${v.cliente.id}:${_dia(v.data)}';
        final ja = await (_db.select(
          _db.servicos,
        )..where((s) => s.chaveAgenda.equals(chave))).getSingleOrNull();
        if (ja != null) continue;
        final r = await atendimentos.registrar(
          executorId,
          v.cliente.id,
          DadosServico(
            tipoId: tipoId,
            natureza: NaturezaServico.rotina,
            data: DateTime(v.data.year, v.data.month, v.data.day, hora),
            situacao: SituacaoServico.agendado,
            tecnicoId: tecnicoId,
          ),
        );
        await (_db.update(_db.servicos)..where((s) => s.id.equals(r.servicoId)))
            .write(ServicosCompanion(chaveAgenda: Value(chave)));
        criadas++;
      }
    });
    return criadas;
  }

  // -------------------------------------------------------------------------
  // Check-in e check-out
  // -------------------------------------------------------------------------

  /// Chegada do técnico: a visita passa a "Em andamento". [em] é o horário
  /// do aparelho (vem do celular). Repetir não muda nada.
  Future<void> checkin(String executorId, String servicoId, {DateTime? em}) =>
      _marcar(executorId, servicoId, entrada: true, em: em);

  /// Saída do técnico: guarda o horário. Concluir a visita é feito pelo
  /// registro do serviço ([concluir]).
  Future<void> checkout(String executorId, String servicoId, {DateTime? em}) =>
      _marcar(executorId, servicoId, entrada: false, em: em);

  Future<void> _marcar(
    String executorId,
    String servicoId, {
    required bool entrada,
    DateTime? em,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    await _db.transaction(() async {
      final s = await _servico(servicoId);
      if (s.situacao == SituacaoServico.cancelado.codigo) {
        throw ErroRegra('Esta visita foi cancelada.');
      }
      if (entrada ? s.checkinEm != null : s.checkoutEm != null) return;
      final quando = em ?? _agora();
      await (_db.update(
        _db.servicos,
      )..where((t) => t.id.equals(servicoId))).write(
        ServicosCompanion(
          checkinEm: entrada ? Value(quando) : const Value.absent(),
          checkoutEm: entrada ? const Value.absent() : Value(quando),
          situacao: entrada && s.situacao == SituacaoServico.agendado.codigo
              ? Value(SituacaoServico.emAndamento.codigo)
              : const Value.absent(),
          tecnicoId: s.tecnicoId == null
              ? Value(executorId)
              : const Value.absent(),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(s.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: servicoId,
        antes: {entrada ? 'checkin' : 'checkout': null},
        depois: {entrada ? 'checkin' : 'checkout': _texto(quando)},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Concluir a visita
  // -------------------------------------------------------------------------

  /// Conclui a visita agendada com os dados do serviço feito (tipo,
  /// descrição, equipamentos, materiais) e os produtos aplicados. Usa o
  /// mesmo registro (mesmo número de OS). Se ainda não houve check-out,
  /// marca agora. Repetir (reenvio) não aplica nada de novo.
  Future<int> concluir(
    String executorId,
    String servicoId,
    DadosServico dados, {
    List<AplicacaoDados> aplicacoes = const [],
    DateTime? em,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    return _db.transaction(() async {
      final s = await _servico(servicoId);
      if (s.situacao == SituacaoServico.concluido.codigo) return 0;
      if (s.situacao == SituacaoServico.cancelado.codigo) {
        throw ErroRegra('Esta visita foi cancelada.');
      }
      final pendencias = await atendimentos.concluirAgendado(
        executorId,
        servicoId,
        DadosServico(
          tipoId: dados.tipoId,
          natureza: dados.natureza,
          data: dados.data,
          situacao: SituacaoServico.concluido,
          descricao: dados.descricao,
          piscinaId: dados.piscinaId,
          tecnicoId: dados.tecnicoId ?? s.tecnicoId ?? executorId,
          observacoes: dados.observacoes,
          equipamentoIds: dados.equipamentoIds,
          materiais: dados.materiais,
          tipoManutencao: dados.tipoManutencao,
          tarefas: dados.tarefas,
        ),
        aplicacoes,
      );
      final quando = em ?? _agora();
      await (_db.update(
        _db.servicos,
      )..where((t) => t.id.equals(servicoId))).write(
        ServicosCompanion(
          checkinEm: s.checkinEm == null ? Value(quando) : const Value.absent(),
          checkoutEm: s.checkoutEm == null
              ? Value(quando)
              : const Value.absent(),
        ),
      );
      return pendencias;
    });
  }

  // -------------------------------------------------------------------------

  Future<ServicoRow> _servico(String id) async {
    final s = await (_db.select(
      _db.servicos,
    )..where((t) => t.id.equals(id) & t.excluidoEm.isNull())).getSingleOrNull();
    if (s == null) throw ErroRegra('Visita não encontrada.');
    return s;
  }

  static String _dia(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _texto(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/'
      '${d.year} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}
