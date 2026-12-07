import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/servico_clientes.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../piscinas/calculo_volume.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'consumo.dart';

/// Dados editáveis de um equipamento.
class DadosEquipamento {
  const DadosEquipamento({
    required this.identificacao,
    required this.categoriaId,
    this.piscinaId,
    this.nome,
    this.marca,
    this.modelo,
    this.numeroSerie,
    this.potencia,
    this.unidadePotencia,
    this.tensao,
    this.dataInstalacao,
    this.estado,
    this.observacoes,
  });

  final String identificacao;
  final String categoriaId;
  final String? piscinaId;
  final String? nome;
  final String? marca;
  final String? modelo;
  final String? numeroSerie;
  final double? potencia;
  final UnidadePotencia? unidadePotencia;
  final String? tensao;
  final DateTime? dataInstalacao;
  final EstadoConservacao? estado;
  final String? observacoes;

  bool get temPotencia => potencia != null;

  List<String> problemas() => [
    if (identificacao.trim().isEmpty)
      'Dê uma identificação ao equipamento (ex.: Motor da cascata).',
    if (identificacao.trim().length > 80)
      'A identificação deve ter até 80 letras.',
    // Potência é opcional (ex.: um filtro), mas se informada precisa da
    // unidade e de um valor razoável.
    if (potencia != null) ...problemasPotencia(potencia, unidadePotencia),
  ];
}

/// Equipamento com categoria, regime vigente e cálculo de consumo.
class FichaEquipamento {
  FichaEquipamento({
    required this.equipamento,
    required this.categoria,
    required this.regime,
    this.piscinaNome,
    this.substitutoNome,
  });

  final EquipamentoRow equipamento;
  final CategoriaEquipamentoRow categoria;

  /// Regime de funcionamento vigente (nulo = não informado / desligado).
  final RegimeFuncionamentoRow? regime;
  final String? piscinaNome;

  /// Identificação do equipamento que entrou no lugar deste.
  final String? substitutoNome;

  String get id => equipamento.id;
  SituacaoEquipamento get situacao =>
      SituacaoEquipamento.porCodigo(equipamento.situacao);
  bool get emUso => situacao == SituacaoEquipamento.emUso;
  GrupoEquipamento get grupo => GrupoEquipamento.porCodigo(categoria.grupo);
  UnidadePotencia? get unidade => switch (equipamento.potenciaUnidade) {
    null => null,
    final c => UnidadePotencia.porCodigo(c),
  };
  EstadoConservacao? get estado => switch (equipamento.estadoConservacao) {
    null => null,
    final c => EstadoConservacao.porCodigo(c),
  };

  DadosRegime? get dadosRegime => switch (regime) {
    null => null,
    final r => DadosRegime(
      quantidade: r.quantidade,
      horasDia: r.horasDia,
      diasMes: r.diasMes,
    ),
  };

  /// Consumo estimado (nulo se faltar potência ou horário de funcionamento).
  CalculoConsumo? get consumo {
    final p = equipamento.potenciaValor;
    final u = unidade;
    final r = dadosRegime;
    if (p == null || u == null || r == null) return null;
    return calcularConsumo(potencia: p, unidade: u, regime: r);
  }

  /// Ex.: "1,00 CV", "800 W".
  String? get potenciaTexto {
    final p = equipamento.potenciaValor;
    final u = unidade;
    if (p == null || u == null) return null;
    final casas = p == p.roundToDouble() && u == UnidadePotencia.watt ? 0 : 2;
    return '${formatarNumero(p, casas: casas)} ${u.simbolo}';
  }

  DadosEquipamento get dados {
    final e = equipamento;
    return DadosEquipamento(
      identificacao: e.identificacao,
      categoriaId: e.categoriaId,
      piscinaId: e.piscinaId,
      nome: e.nome,
      marca: e.marca,
      modelo: e.modelo,
      numeroSerie: e.numeroSerie,
      potencia: e.potenciaValor,
      unidadePotencia: unidade,
      tensao: e.tensao,
      dataInstalacao: e.dataInstalacao,
      estado: estado,
      observacoes: e.observacoes,
    );
  }
}

/// Linha do resumo de consumo.
class ItemConsumo {
  ItemConsumo(this.ficha, this.calculo);

  final FichaEquipamento ficha;
  final CalculoConsumo calculo;
}

/// Resumo do consumo estimado dos equipamentos em uso do cliente.
class ResumoConsumo {
  ResumoConsumo({
    required this.itens,
    required this.semDados,
    required this.tarifa,
  });

  /// Equipamentos com potência e horário informados.
  final List<ItemConsumo> itens;

  /// Equipamentos com potência mas sem horário (ou vice-versa).
  final List<FichaEquipamento> semDados;

  /// Tarifa vigente em R$/kWh (nula se não informada).
  final TarifaEnergiaRow? tarifa;

  double get totalKwh => itens.fold(0, (s, i) => s + i.calculo.kwhMes);

  /// Custo mensal estimado (nulo sem tarifa).
  double? get custoTotal => tarifa == null ? null : totalKwh * tarifa!.valorKwh;
}

/// Cadastro de equipamentos e consumo de energia. Toda operação confere a
/// permissão de quem executa.
class ServicoEquipamentos {
  ServicoEquipamentos(
    this._db, {
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'equipamentos';
  static const _tabelaTarifas = 'tarifas_energia';

  // -------------------------------------------------------------------------
  // Categorias
  // -------------------------------------------------------------------------

  /// Categorias ativas, por grupo e nome ("Outros" por último no grupo).
  Future<List<CategoriaEquipamentoRow>> categorias(String executorId) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final lista = await (_db.select(
      _db.categoriasEquipamento,
    )..where((c) => c.excluidoEm.isNull() & c.arquivadoEm.isNull())).get();
    int ordemGrupo(String g) => GrupoEquipamento.porCodigo(g).index;
    lista.sort((a, b) {
      final g = ordemGrupo(a.grupo).compareTo(ordemGrupo(b.grupo));
      if (g != 0) return g;
      final oa = a.nome == 'Outros' ? 1 : 0;
      final ob = b.nome == 'Outros' ? 1 : 0;
      if (oa != ob) return oa - ob;
      return normalizarTexto(a.nome).compareTo(normalizarTexto(b.nome));
    });
    return lista;
  }

  /// Cria uma categoria nova no grupo (ou devolve a existente com o mesmo
  /// nome, sem duplicar).
  Future<String> criarCategoria(
    String executorId,
    GrupoEquipamento grupo,
    String nome,
  ) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    final limpo = nome.trim();
    if (limpo.isEmpty) throw ErroRegra('Informe o nome da categoria.');
    if (limpo.length > 60) {
      throw ErroRegra('O nome da categoria deve ter até 60 letras.');
    }
    return _db.transaction(() async {
      final mesmas = await (_db.select(
        _db.categoriasEquipamento,
      )..where((c) => c.grupo.equals(grupo.codigo))).get();
      for (final c in mesmas) {
        if (normalizarTexto(c.nome) == normalizarTexto(limpo)) return c.id;
      }
      final id = novoId();
      final agora = _agora();
      await _db
          .into(_db.categoriasEquipamento)
          .insert(
            CategoriasEquipamentoCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              grupo: grupo.codigo,
              nome: limpo,
            ),
          );
      await _auditoria.registrarOperacao(
        tabela: 'categorias_equipamento',
        registroId: id,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      return id;
    });
  }

  // -------------------------------------------------------------------------
  // Consulta
  // -------------------------------------------------------------------------

  /// Equipamentos do cliente: em uso primeiro (por grupo e identificação),
  /// depois retirados e substituídos.
  Future<List<FichaEquipamento>> listar(
    String executorId,
    String clienteId, {
    bool incluirForaDeUso = true,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final linhas =
        await (_db.select(_db.equipamentos)..where(
              (e) =>
                  e.clienteId.equals(clienteId) &
                  e.excluidoEm.isNull() &
                  (incluirForaDeUso
                      ? const Constant(true)
                      : e.situacao.equals(SituacaoEquipamento.emUso.codigo)),
            ))
            .get();
    final fichas = [for (final l in linhas) await _completar(l)];
    fichas.sort((a, b) {
      if (a.emUso != b.emUso) return a.emUso ? -1 : 1;
      final g = a.grupo.index.compareTo(b.grupo.index);
      if (g != 0) return g;
      return normalizarTexto(a.equipamento.identificacao)
          .compareTo(normalizarTexto(b.equipamento.identificacao));
    });
    return fichas;
  }

  Future<FichaEquipamento> ficha(
    String executorId,
    String equipamentoId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _ficha(equipamentoId);
  }

  /// Todos os regimes de funcionamento do equipamento, do mais recente ao
  /// mais antigo.
  Future<List<RegimeFuncionamentoRow>> historicoRegimes(
    String executorId,
    String equipamentoId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return (_db.select(_db.regimesFuncionamento)
          ..where(
            (r) =>
                r.equipamentoId.equals(equipamentoId) & r.excluidoEm.isNull(),
          )
          ..orderBy([
            (r) => OrderingTerm.desc(r.vigenteDesde),
            (r) => OrderingTerm.desc(r.criadoEm),
          ]))
        .get();
  }

  /// Resumo de consumo estimado dos equipamentos em uso.
  Future<ResumoConsumo> resumoConsumo(
    String executorId,
    String clienteId,
  ) async {
    final lista = await listar(executorId, clienteId, incluirForaDeUso: false);
    final itens = <ItemConsumo>[];
    final semDados = <FichaEquipamento>[];
    for (final f in lista) {
      final c = f.consumo;
      if (c != null) {
        itens.add(ItemConsumo(f, c));
      } else if (f.equipamento.potenciaValor != null || f.regime != null) {
        semDados.add(f);
      }
    }
    return ResumoConsumo(
      itens: itens,
      semDados: semDados,
      tarifa: await _tarifaVigente(clienteId),
    );
  }

  Future<TarifaEnergiaRow?> tarifaAtual(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return _tarifaVigente(clienteId);
  }

  /// Histórico de alterações dos equipamentos e da tarifa do cliente, do
  /// mais recente ao mais antigo.
  Future<List<ItemHistorico>> historicoDoCliente(
    String executorId,
    String clienteId,
  ) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    final equipamentos = await (_db.select(
      _db.equipamentos,
    )..where((e) => e.clienteId.equals(clienteId))).get();
    final tarifas = await (_db.select(
      _db.tarifasEnergia,
    )..where((t) => t.clienteId.equals(clienteId))).get();
    final nomes = {for (final e in equipamentos) e.id: e.identificacao};
    final idsTarifa = {for (final t in tarifas) t.id};
    if (nomes.isEmpty && idsTarifa.isEmpty) return const [];
    final registros =
        await (_db.select(_db.auditoria)
              ..where(
                (a) =>
                    (a.tabela.equals(_tabela) & a.registroId.isIn(nomes.keys)) |
                    (a.tabela.equals(_tabelaTarifas) &
                        a.registroId.isIn(idsTarifa)),
              )
              ..orderBy([(a) => OrderingTerm.desc(a.seq)]))
            .get();
    final idsUsuarios = {for (final r in registros) ?r.usuarioId};
    final usuarios = {
      for (final u in await (_db.select(
        _db.usuarios,
      )..where((u) => u.id.isIn(idsUsuarios))).get())
        u.id: u.nome,
    };
    return [
      for (final r in registros)
        ItemHistorico(
          r,
          usuarios[r.usuarioId],
          contexto: r.tabela == _tabelaTarifas
              ? 'Tarifa de energia'
              : 'Equipamento "${nomes[r.registroId]}"',
        ),
    ];
  }

  // -------------------------------------------------------------------------
  // Gravação
  // -------------------------------------------------------------------------

  /// Cadastra um equipamento. Com [regime], já registra o horário de
  /// funcionamento (para o cálculo de consumo).
  Future<String> criar(
    String executorId,
    String clienteId,
    DadosEquipamento dados, {
    DadosRegime? regime,
  }) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    _validar(dados, regime);
    final id = novoId();
    await _db.transaction(() async {
      await _clienteEditavel(clienteId);
      await _validarVinculos(clienteId, dados);
      await _identificacaoLivre(clienteId, dados.identificacao, null);
      final agora = _agora();
      await _db
          .into(_db.equipamentos)
          .insert(
            _companion(dados).copyWith(
              id: Value(id),
              clienteId: Value(clienteId),
              criadoEm: Value(agora),
              criadoPor: Value(executorId),
              atualizadoEm: Value(agora),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
            ),
          );
      if (regime != null) {
        await _inserirRegime(executorId, id, regime, agora);
      }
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

  /// Altera os dados do equipamento. Cada campo modificado vai para o
  /// histórico. O horário de funcionamento muda por [alterarRegime].
  Future<void> alterar(
    String executorId,
    String equipamentoId,
    DadosEquipamento dados,
  ) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    _validar(dados, null);
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      final e = atual.equipamento;
      if (!atual.emUso) {
        throw ErroRegra(
          'Este equipamento está ${atual.situacao.nome.toLowerCase()}; o '
          'cadastro fica só para consulta.',
        );
      }
      await _clienteEditavel(e.clienteId);
      await _validarVinculos(e.clienteId, dados);
      await _identificacaoLivre(e.clienteId, dados.identificacao, e.id);
      await (_db.update(
        _db.equipamentos,
      )..where((t) => t.id.equals(e.id))).write(
        _companion(dados).copyWith(
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(e.versao + 1),
        ),
      );
      await _auditar(executorId, atual, await _ficha(e.id));
    });
  }

  /// Muda o horário de funcionamento: encerra o regime vigente e cria um
  /// novo a partir de [desde] (padrão: agora). O anterior fica no
  /// histórico. Com [regime] nulo, apenas encerra o vigente (equipamento
  /// desligado).
  Future<void> alterarRegime(
    String executorId,
    String equipamentoId,
    DadosRegime? regime, {
    DateTime? desde,
  }) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    if (regime != null) {
      final p = regime.problemas();
      if (p.isNotEmpty) throw ErroRegra(p.join('\n'));
    }
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      if (!atual.emUso) {
        throw ErroRegra('Só é possível mudar o horário de equipamento em uso.');
      }
      await _clienteEditavel(atual.equipamento.clienteId);
      final vigente = atual.regime;
      final inicio = desde ?? _agora();
      if (vigente != null &&
          regime != null &&
          atual.dadosRegime!.igual(regime)) {
        return; // Nada mudou.
      }
      if (vigente == null && regime == null) return;
      if (vigente != null) {
        if (inicio.isBefore(vigente.vigenteDesde)) {
          throw ErroRegra(
            'A data do novo horário não pode ser anterior ao horário atual.',
          );
        }
        await _encerrarRegime(executorId, vigente, inicio);
      }
      if (regime != null) {
        await _inserirRegime(executorId, equipamentoId, regime, inicio);
      }
      String? texto(DadosRegime? r) => r == null
          ? null
          : '${r.quantidade} × ${formatarNumero(r.horasDia)} h/dia × '
                '${formatarNumero(r.diasMes)} dias/mês';
      await _auditoria.registrarAlteracoes(
        tabela: _tabela,
        registroId: equipamentoId,
        antes: {'regime': texto(atual.dadosRegime)},
        depois: {'regime': texto(regime)},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Retira o equipamento de funcionamento (sem substituto). O cadastro e o
  /// histórico continuam ligados a ele.
  Future<void> retirar(
    String executorId,
    String equipamentoId, {
    String? motivo,
    DateTime? data,
  }) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      if (!atual.emUso) {
        throw ErroRegra('Este equipamento já está fora de uso.');
      }
      await _clienteEditavel(atual.equipamento.clienteId);
      await _tirarDeUso(
        executorId,
        atual,
        SituacaoEquipamento.retirado,
        data ?? _agora(),
        motivo,
        null,
      );
    });
  }

  /// Substitui o equipamento por um novo. O antigo fica como "Substituído"
  /// (com o histórico), e o novo herda o horário de funcionamento, a menos
  /// que outro [regime] seja informado. Devolve o ID do novo.
  Future<String> substituir(
    String executorId,
    String equipamentoId,
    DadosEquipamento novo, {
    DadosRegime? regime,
    String? motivo,
    DateTime? data,
  }) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    _validar(novo, regime);
    final novoIdEquip = novoId();
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      final e = atual.equipamento;
      if (!atual.emUso) {
        throw ErroRegra('Só é possível substituir equipamento em uso.');
      }
      await _clienteEditavel(e.clienteId);
      await _validarVinculos(e.clienteId, novo);
      final quando = data ?? _agora();
      await _tirarDeUso(
        executorId,
        atual,
        SituacaoEquipamento.substituido,
        quando,
        motivo,
        novoIdEquip,
      );
      await _identificacaoLivre(e.clienteId, novo.identificacao, null);
      final agora = _agora();
      await _db
          .into(_db.equipamentos)
          .insert(
            _companion(novo).copyWith(
              id: Value(novoIdEquip),
              clienteId: Value(e.clienteId),
              criadoEm: Value(agora),
              criadoPor: Value(executorId),
              atualizadoEm: Value(agora),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
            ),
          );
      final herdado = regime ?? atual.dadosRegime;
      if (herdado != null) {
        await _inserirRegime(executorId, novoIdEquip, herdado, quando);
      }
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: novoIdEquip,
        operacao: OperacaoAuditoria.criacao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
    return novoIdEquip;
  }

  /// Volta a pôr em uso um equipamento retirado (não vale para
  /// substituído, cujo lugar já foi ocupado).
  Future<void> reativar(String executorId, String equipamentoId) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      final e = atual.equipamento;
      if (atual.situacao != SituacaoEquipamento.retirado) {
        throw ErroRegra(
          atual.emUso
              ? 'Este equipamento já está em uso.'
              : 'Equipamento substituído não volta a uso; cadastre-o de novo '
                    'se ele for reinstalado.',
        );
      }
      await _clienteEditavel(e.clienteId);
      await _identificacaoLivre(e.clienteId, e.identificacao, e.id);
      await (_db.update(
        _db.equipamentos,
      )..where((t) => t.id.equals(e.id))).write(
        EquipamentosCompanion(
          situacao: Value(SituacaoEquipamento.emUso.codigo),
          retiradoEm: const Value(null),
          motivoRetirada: const Value(null),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(e.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: e.id,
        operacao: OperacaoAuditoria.restauracao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Exclui um equipamento cadastrado por engano (fica marcado no banco).
  Future<void> excluir(String executorId, String equipamentoId) async {
    await _permissoes.exigir(executorId, P.equipamentosEditar);
    await _db.transaction(() async {
      final atual = await _ficha(equipamentoId);
      final e = atual.equipamento;
      await _clienteEditavel(e.clienteId);
      final substituiu = await _db.equipamentos
          .count(
            where: (t) =>
                t.substituidoPorId.equals(e.id) & t.excluidoEm.isNull(),
          )
          .getSingle();
      if (substituiu > 0) {
        throw ErroRegra(
          'Este equipamento entrou no lugar de outro; para não perder o '
          'histórico, retire-o em vez de excluir.',
        );
      }
      // Manutenções e serviços (Entrega 8) acrescentarão aqui a
      // verificação de vínculos que impedem a exclusão.
      final agora = _agora();
      await (_db.update(
        _db.equipamentos,
      )..where((t) => t.id.equals(e.id))).write(
        EquipamentosCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(e.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabela,
        registroId: e.id,
        operacao: OperacaoAuditoria.exclusao,
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Registra a tarifa de energia do cliente (R$/kWh). A anterior fica no
  /// histórico.
  Future<void> definirTarifa(
    String executorId,
    String clienteId,
    double valorKwh,
  ) async {
    await _permissoes.exigir(executorId, P.clientesEditar);
    if (valorKwh <= 0 || valorKwh > 10) {
      throw ErroRegra('Informe a tarifa em R\$ por kWh (ex.: 0,85).');
    }
    await _db.transaction(() async {
      await _clienteEditavel(clienteId);
      final anterior = await _tarifaVigente(clienteId);
      if (anterior != null && anterior.valorKwh == valorKwh) return;
      final agora = _agora();
      final id = novoId();
      await _db
          .into(_db.tarifasEnergia)
          .insert(
            TarifasEnergiaCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              clienteId: clienteId,
              valorKwh: valorKwh,
              vigenteDesde: agora,
            ),
          );
      await _auditoria.registrarAlteracoes(
        tabela: _tabelaTarifas,
        registroId: id,
        antes: {
          'valor_kwh': anterior == null
              ? null
              : formatarNumero(anterior.valorKwh, casas: 4),
        },
        depois: {'valor_kwh': formatarNumero(valorKwh, casas: 4)},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Apoio
  // -------------------------------------------------------------------------

  void _validar(DadosEquipamento dados, DadosRegime? regime) {
    final p = [...dados.problemas(), ...?regime?.problemas()];
    if (p.isNotEmpty) throw ErroRegra(p.join('\n'));
  }

  EquipamentosCompanion _companion(DadosEquipamento d) => EquipamentosCompanion(
    piscinaId: Value(d.piscinaId),
    categoriaId: Value(d.categoriaId),
    identificacao: Value(d.identificacao.trim()),
    nome: Value(textoOuNulo(d.nome)),
    marca: Value(textoOuNulo(d.marca)),
    modelo: Value(textoOuNulo(d.modelo)),
    numeroSerie: Value(textoOuNulo(d.numeroSerie)),
    potenciaValor: Value(d.potencia),
    potenciaUnidade: Value(
      d.potencia == null ? null : d.unidadePotencia?.codigo,
    ),
    tensao: Value(textoOuNulo(d.tensao)),
    dataInstalacao: Value(d.dataInstalacao),
    estadoConservacao: Value(d.estado?.codigo),
    observacoes: Value(textoOuNulo(d.observacoes)),
  );

  Future<void> _inserirRegime(
    String executorId,
    String equipamentoId,
    DadosRegime r,
    DateTime desde,
  ) async {
    final agora = _agora();
    await _db
        .into(_db.regimesFuncionamento)
        .insert(
          RegimesFuncionamentoCompanion.insert(
            id: novoId(),
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            equipamentoId: equipamentoId,
            quantidade: Value(r.quantidade),
            horasDia: r.horasDia,
            diasMes: r.diasMes,
            vigenteDesde: desde,
          ),
        );
  }

  Future<void> _encerrarRegime(
    String executorId,
    RegimeFuncionamentoRow r,
    DateTime ate,
  ) => (_db.update(_db.regimesFuncionamento)..where((t) => t.id.equals(r.id)))
      .write(
        RegimesFuncionamentoCompanion(
          vigenteAte: Value(ate),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(r.versao + 1),
        ),
      );

  Future<void> _tirarDeUso(
    String executorId,
    FichaEquipamento atual,
    SituacaoEquipamento situacao,
    DateTime quando,
    String? motivo,
    String? substitutoId,
  ) async {
    final e = atual.equipamento;
    await (_db.update(_db.equipamentos)..where((t) => t.id.equals(e.id))).write(
      EquipamentosCompanion(
        situacao: Value(situacao.codigo),
        retiradoEm: Value(quando),
        motivoRetirada: Value(textoOuNulo(motivo)),
        substituidoPorId: Value(substitutoId),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(e.versao + 1),
      ),
    );
    final vigente = atual.regime;
    if (vigente != null) {
      await _encerrarRegime(
        executorId,
        vigente,
        quando.isBefore(vigente.vigenteDesde) ? vigente.vigenteDesde : quando,
      );
    }
    await _auditoria.registrarOperacao(
      tabela: _tabela,
      registroId: e.id,
      operacao: OperacaoAuditoria.arquivamento,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabela,
      registroId: e.id,
      antes: {'situacao': atual.situacao.nome},
      depois: {'situacao': situacao.nome},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<void> _validarVinculos(String clienteId, DadosEquipamento d) async {
    final cat =
        await (_db.select(
              _db.categoriasEquipamento,
            )..where((c) => c.id.equals(d.categoriaId) & c.excluidoEm.isNull()))
            .getSingleOrNull();
    if (cat == null) throw ErroRegra('Escolha a categoria do equipamento.');
    final piscinaId = d.piscinaId;
    if (piscinaId != null) {
      final p =
          await (_db.select(_db.piscinas)..where(
                (t) =>
                    t.id.equals(piscinaId) &
                    t.clienteId.equals(clienteId) &
                    t.excluidoEm.isNull(),
              ))
              .getSingleOrNull();
      if (p == null) {
        throw ErroRegra('A piscina escolhida não é deste cliente.');
      }
    }
  }

  Future<void> _clienteEditavel(String clienteId) async {
    final c = await (_db.select(
      _db.clientes,
    )..where((t) => t.id.equals(clienteId))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    if (c.arquivadoEm != null) {
      throw ErroRegra(
        'O cliente está arquivado. Reative o cliente para alterar os '
        'equipamentos.',
      );
    }
  }

  Future<void> _identificacaoLivre(
    String clienteId,
    String identificacao,
    String? ignorarId,
  ) async {
    final nome = normalizarTexto(identificacao);
    final outros =
        await (_db.select(_db.equipamentos)..where(
              (e) =>
                  e.clienteId.equals(clienteId) &
                  e.excluidoEm.isNull() &
                  e.situacao.equals(SituacaoEquipamento.emUso.codigo),
            ))
            .get();
    for (final e in outros) {
      if (e.id != ignorarId && normalizarTexto(e.identificacao) == nome) {
        throw ErroRegra(
          'Já existe um equipamento em uso chamado "${e.identificacao}". '
          'Use outra identificação (ex.: Motor da cascata, Motor do '
          'aquecedor).',
        );
      }
    }
  }

  Future<TarifaEnergiaRow?> _tarifaVigente(String clienteId) =>
      (_db.select(_db.tarifasEnergia)
            ..where(
              (t) => t.clienteId.equals(clienteId) & t.excluidoEm.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm.desc(t.vigenteDesde),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  Future<FichaEquipamento> _ficha(String equipamentoId) async {
    final e = await (_db.select(
      _db.equipamentos,
    )..where((t) => t.id.equals(equipamentoId))).getSingleOrNull();
    if (e == null || e.excluidoEm != null) {
      throw ErroRegra('Equipamento não encontrado.');
    }
    return _completar(e);
  }

  Future<FichaEquipamento> _completar(EquipamentoRow e) async {
    final categoria = await (_db.select(
      _db.categoriasEquipamento,
    )..where((c) => c.id.equals(e.categoriaId))).getSingle();
    final regime =
        await (_db.select(_db.regimesFuncionamento)
              ..where(
                (r) =>
                    r.equipamentoId.equals(e.id) &
                    r.vigenteAte.isNull() &
                    r.excluidoEm.isNull(),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.vigenteDesde)])
              ..limit(1))
            .getSingleOrNull();
    String? piscinaNome;
    final piscinaId = e.piscinaId;
    if (piscinaId != null) {
      piscinaNome =
          (await (_db.select(
                _db.piscinas,
              )..where((p) => p.id.equals(piscinaId))).getSingleOrNull())
              ?.identificacao;
    }
    String? substitutoNome;
    final subId = e.substituidoPorId;
    if (subId != null) {
      substitutoNome = (await (_db.select(
        _db.equipamentos,
      )..where((p) => p.id.equals(subId))).getSingleOrNull())?.identificacao;
    }
    return FichaEquipamento(
      equipamento: e,
      categoria: categoria,
      regime: regime,
      piscinaNome: piscinaNome,
      substitutoNome: substitutoNome,
    );
  }

  Future<void> _auditar(
    String executorId,
    FichaEquipamento antes,
    FichaEquipamento depois,
  ) => _auditoria.registrarAlteracoes(
    tabela: _tabela,
    registroId: antes.id,
    antes: _mapa(antes),
    depois: _mapa(depois),
    usuarioId: executorId,
    dispositivoId: dispositivoId,
  );

  static Map<String, Object?> _mapa(FichaEquipamento f) {
    final e = f.equipamento;
    final d = e.dataInstalacao;
    return {
      'identificacao': e.identificacao,
      'categoria': f.categoria.nome,
      'piscina': f.piscinaNome,
      'nome': e.nome,
      'marca': e.marca,
      'modelo': e.modelo,
      'numero_serie': e.numeroSerie,
      'potencia': f.potenciaTexto,
      'tensao': e.tensao,
      'data_instalacao': d == null
          ? null
          : '${d.day.toString().padLeft(2, '0')}/'
                '${d.month.toString().padLeft(2, '0')}/${d.year}',
      'estado_conservacao': f.estado?.nome,
      'observacoes': e.observacoes,
    };
  }
}
