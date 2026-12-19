part of 'servico_financeiro.dart';

/// Parte de um lançamento que cabe a uma Ordem de Serviço.
class RateioOs {
  const RateioOs(this.servicoId, this.valor);
  final String servicoId;

  /// Centavos.
  final int valor;
}

/// Uma OS para escolher (número, cliente, data e tipo).
class OpcaoOs {
  OpcaoOs({required this.servico, required this.cliente, this.tipo});
  final ServicoRow servico;
  final String cliente;
  final String? tipo;

  String get rotulo =>
      '${formatarNumeroOs(servico.numeroOs)} · $cliente · '
      '${servico.data.day.toString().padLeft(2, '0')}/'
      '${servico.data.month.toString().padLeft(2, '0')}'
      '${tipo == null ? '' : ' · $tipo'}';
}

/// Comprovante enviado junto com a despesa do técnico.
class DadosComprovante {
  const DadosComprovante({
    required this.nomeArquivo,
    required this.bytes,
    this.tipo = TipoComprovante.cupom,
  });
  final String nomeArquivo;
  final List<int> bytes;
  final TipoComprovante tipo;
}

/// Despesa registrada pelo técnico (normalmente no celular). Entra como
/// "Aguardando aprovação" até o administrador aprovar ou recusar.
class DadosDespesaTecnico {
  const DadosDespesaTecnico({
    required this.descricao,
    required this.valor,
    required this.categoriaId,
    required this.data,
    this.subcategoriaId,
    this.forma,
    this.parcelas = 1,
    this.servicoId,
    this.finalidade,
    this.observacoes,
    this.comprovante,
  });

  final String descricao;

  /// Centavos.
  final int valor;
  final String categoriaId;
  final String? subcategoriaId;
  final DateTime data;
  final TipoFormaPagamento? forma;
  final int parcelas;

  /// OS em que o gasto foi feito (o cliente vem da OS).
  final String? servicoId;
  final String? finalidade;
  final String? observacoes;
  final DadosComprovante? comprovante;
}

/// Um lançamento ligado à OS, com a parte que cabe a ela.
class LinhaOs {
  LinhaOs({
    required this.lancamento,
    required this.valor,
    required this.pago,
    required this.rateado,
    this.categoria,
  });

  final LancamentoRow lancamento;

  /// Parte desta OS (o total, se não for rateado).
  final int valor;

  /// Quanto desta parte já foi pago/recebido (proporcional, se rateado).
  final int pago;
  final bool rateado;
  final String? categoria;

  TipoLancamento get tipo => TipoLancamento.doCodigo(lancamento.tipo);
  ClassificacaoDespesa? get classificacao =>
      ClassificacaoDespesa.doCodigo(lancamento.classificacao);
}

/// Financeiro de uma Ordem de Serviço: receitas, custos diretos e o
/// resultado estimado. Custos indiretos e investimentos ligados à OS
/// aparecem à parte e **não** entram no resultado.
class FinanceiroOs {
  FinanceiroOs({
    required this.servico,
    required this.receitas,
    required this.custosDiretos,
    required this.outrosCustos,
    required this.aguardando,
  });

  final ServicoRow servico;
  final List<LinhaOs> receitas;
  final List<LinhaOs> custosDiretos;

  /// Indiretos e investimentos ligados à OS (fora do resultado).
  final List<LinhaOs> outrosCustos;

  /// Despesas do técnico ainda não aprovadas (fora dos totais).
  final List<LinhaOs> aguardando;

  int get totalReceitas => receitas.fold(0, (s, l) => s + l.valor);
  int get totalCustosDiretos => custosDiretos.fold(0, (s, l) => s + l.valor);
  int get resultado => totalReceitas - totalCustosDiretos;
  int get recebido => receitas.fold(0, (s, l) => s + l.pago);
}

/// Ordens de Serviço no Financeiro (Entrega F3): rateio entre OS, o
/// financeiro de cada OS e as despesas do técnico.
extension ServicoOsFinanceiro on ServicoFinanceiro {
  // ---------------------------------------------------------------------
  // Escolher a OS
  // ---------------------------------------------------------------------

  /// OS pelo número ("125", "OS 00125") ou pelo nome do cliente, das mais
  /// recentes para as mais antigas.
  Future<List<OpcaoOs>> buscarOs(
    String executorId,
    String texto, {
    int limite = 20,
  }) async {
    await _exigirAlgum(executorId, [P.financeiroLancar, P.despesasProprias]);
    final s = _db.servicos;
    final c = _db.clientes;
    final q = _db.select(s).join([
      innerJoin(c, c.id.equalsExp(s.clienteId)),
      leftOuterJoin(_db.tiposServico, _db.tiposServico.id.equalsExp(s.tipoId)),
    ]);
    Expression<bool> w = s.excluidoEm.isNull();
    final t = texto.trim();
    if (t.isNotEmpty) {
      final n = int.tryParse(t.replaceAll(RegExp(r'\D'), ''));
      Expression<bool> busca =
          c.nome.like('%$t%') | c.indiceBusca.like('%${normalizarTexto(t)}%');
      if (n != null) busca = busca | s.numeroOs.equals(n);
      w = w & busca;
    }
    q
      ..where(w)
      ..orderBy([OrderingTerm.desc(s.data), OrderingTerm.desc(s.criadoEm)])
      ..limit(limite);
    return [
      for (final r in await q.get())
        OpcaoOs(
          servico: r.readTable(s),
          cliente: r.readTable(c).nome,
          tipo: r.readTableOrNull(_db.tiposServico)?.nome,
        ),
    ];
  }

  /// Agilidade (celular): as OS do dia, as do próprio técnico primeiro e a
  /// mais recente no topo (é a sugerida na despesa).
  Future<List<OpcaoOs>> osDoDia(String executorId, DateTime dia) async {
    await _exigirAlgum(executorId, [P.despesasProprias, P.financeiroLancar]);
    final ini = soData(dia);
    final fim = ini.add(const Duration(days: 1));
    final s = _db.servicos;
    final c = _db.clientes;
    final q = _db.select(s).join([
      innerJoin(c, c.id.equalsExp(s.clienteId)),
      leftOuterJoin(_db.tiposServico, _db.tiposServico.id.equalsExp(s.tipoId)),
    ]);
    q
      ..where(
        s.excluidoEm.isNull() &
            s.data.isBiggerOrEqualValue(ini) &
            s.data.isSmallerThanValue(fim) &
            s.situacao.isNotValue('CANCELADO'),
      )
      ..orderBy([OrderingTerm.desc(s.criadoEm)]);
    final lista = [
      for (final r in await q.get())
        OpcaoOs(
          servico: r.readTable(s),
          cliente: r.readTable(c).nome,
          tipo: r.readTableOrNull(_db.tiposServico)?.nome,
        ),
    ];
    // Estável: mantém a ordem (mais recente primeiro) dentro de cada grupo.
    return [
      ...lista.where((o) => o.servico.tecnicoId == executorId),
      ...lista.where((o) => o.servico.tecnicoId != executorId),
    ];
  }

  // ---------------------------------------------------------------------
  // Financeiro da OS
  // ---------------------------------------------------------------------

  Future<FinanceiroOs> financeiroDaOs(
    String executorId,
    String servicoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final servico = await (_db.select(
      _db.servicos,
    )..where((s) => s.id.equals(servicoId))).getSingleOrNull();
    if (servico == null) throw ErroRegra('Ordem de Serviço não encontrada.');
    final diretos =
        await (_db.select(_db.lancamentos)..where(
              (l) => l.servicoId.equals(servicoId) & l.excluidoEm.isNull(),
            ))
            .get();
    final rateios =
        await (_db.select(_db.lancamentoRateios)..where(
              (r) => r.servicoId.equals(servicoId) & r.excluidoEm.isNull(),
            ))
            .get();
    final rateados = rateios.isEmpty
        ? <String, LancamentoRow>{}
        : {
            for (final l
                in await (_db.select(_db.lancamentos)..where(
                      (l) => l.id.isIn(rateios.map((r) => r.lancamentoId)),
                    ))
                    .get())
              l.id: l,
          };
    final nomesCat = {
      for (final c in await _db.select(_db.categoriasFinanceiras).get())
        c.id: c.nome,
    };
    Future<int> pagoDe(String lancamentoId) async =>
        (await _parcelas(lancamentoId)).fold<int>(0, (s, p) => s + p.valorPago);

    final linhas = <LinhaOs>[];
    for (final l in diretos) {
      linhas.add(
        LinhaOs(
          lancamento: l,
          valor: l.valorTotal,
          pago: await pagoDe(l.id),
          rateado: false,
          categoria: nomesCat[l.categoriaId],
        ),
      );
    }
    for (final r in rateios) {
      final l = rateados[r.lancamentoId];
      if (l == null || l.excluidoEm != null) continue;
      final pagoTotal = await pagoDe(l.id);
      linhas.add(
        LinhaOs(
          lancamento: l,
          valor: r.valor,
          pago: l.valorTotal == 0 ? 0 : pagoTotal * r.valor ~/ l.valorTotal,
          rateado: true,
          categoria: nomesCat[l.categoriaId],
        ),
      );
    }
    final validas = linhas.where(
      (x) =>
          x.lancamento.canceladoEm == null &&
          x.lancamento.aprovacao != AprovacaoLancamento.recusado.codigo,
    );
    bool aguarda(LinhaOs x) =>
        x.lancamento.aprovacao == AprovacaoLancamento.aguardando.codigo;
    return FinanceiroOs(
      servico: servico,
      receitas: [
        for (final x in validas)
          if (!aguarda(x) && x.tipo == TipoLancamento.receita) x,
      ],
      custosDiretos: [
        for (final x in validas)
          if (!aguarda(x) &&
              x.tipo == TipoLancamento.despesa &&
              x.classificacao == ClassificacaoDespesa.direto)
            x,
      ],
      outrosCustos: [
        for (final x in validas)
          if (!aguarda(x) &&
              x.tipo == TipoLancamento.despesa &&
              x.classificacao != ClassificacaoDespesa.direto)
            x,
      ],
      aguardando: [
        for (final x in validas)
          if (aguarda(x)) x,
      ],
    );
  }

  /// Rateios de um lançamento (para o detalhe).
  Future<List<(RateioOsRow, OpcaoOs?)>> rateiosDoLancamento(
    String executorId,
    String lancamentoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final rs =
        await (_db.select(_db.lancamentoRateios)..where(
              (r) =>
                  r.lancamentoId.equals(lancamentoId) & r.excluidoEm.isNull(),
            ))
            .get();
    final saida = <(RateioOsRow, OpcaoOs?)>[];
    for (final r in rs) {
      final s = await (_db.select(
        _db.servicos,
      )..where((t) => t.id.equals(r.servicoId))).getSingleOrNull();
      final c = s == null
          ? null
          : await (_db.select(
              _db.clientes,
            )..where((t) => t.id.equals(s.clienteId))).getSingleOrNull();
      saida.add((
        r,
        s == null ? null : OpcaoOs(servico: s, cliente: c?.nome ?? '—'),
      ));
    }
    return saida;
  }

  // ---------------------------------------------------------------------
  // Despesas do técnico
  // ---------------------------------------------------------------------

  /// Registra uma despesa do próprio usuário (o técnico, no celular). Entra
  /// como "Aguardando aprovação"; quem gastou é o próprio usuário. Com
  /// [id] já existente não faz nada (reenvio da sincronização).
  Future<String> registrarDespesaTecnico(
    String executorId,
    DadosDespesaTecnico d, {
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.despesasProprias);
    final novo = id ?? novoId();
    final ja = await (_db.select(
      _db.lancamentos,
    )..where((l) => l.id.equals(novo))).getSingleOrNull();
    if (ja != null) return novo;
    final cat = await _categoria(d.categoriaId);
    // Gasto feito numa OS é custo direto dela (o pedido, TESTE 1), salvo
    // investimento; sem OS vale o padrão da categoria (ou indireto). O
    // administrador pode corrigir ao aprovar.
    final padrao = ClassificacaoDespesa.doCodigo(cat.classificacaoPadrao);
    final classificacao = d.servicoId != null
        ? (padrao == ClassificacaoDespesa.investimento
              ? padrao!
              : ClassificacaoDespesa.direto)
        : padrao ?? ClassificacaoDespesa.indireto;
    await _db.transaction(() async {
      await _registrar(
        executorId,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: d.descricao,
          categoriaId: d.categoriaId,
          subcategoriaId: d.subcategoriaId,
          classificacao: classificacao,
          valorTotal: d.valor,
          dataOperacao: d.data,
          formaPagamentoId: d.forma == null ? null : idFormaPadrao(d.forma!),
          servicoId: d.servicoId,
          finalidade: d.finalidade,
          observacoes: d.observacoes,
          responsavelId: executorId,
          parcelas: d.parcelas,
          origem: OrigemLancamento.tecnico,
        ),
        id: novo,
        aguardando: true,
      );
      final c = d.comprovante;
      if (c != null) {
        await _gravarComprovante(
          executorId,
          novo,
          tipo: c.tipo,
          nomeArquivo: c.nomeArquivo,
          bytes: c.bytes,
        );
      }
    });
    return novo;
  }

  /// Corrige uma despesa do próprio técnico enquanto ela aguarda a
  /// aprovação (descrição, valor, categoria, data, forma, parcelas, OS,
  /// finalidade e observações). O comprovante continua o mesmo. Depois de
  /// aprovada ou recusada, só o escritório corrige. [versaoBase]: a versão
  /// que o celular leu (se o escritório mudou depois, é recusada).
  Future<void> corrigirDespesaTecnico(
    String executorId,
    String id,
    DadosDespesaTecnico d, {
    int? versaoBase,
  }) async {
    await _permissoes.exigir(executorId, P.despesasProprias);
    final descricao = d.descricao.trim();
    if (descricao.isEmpty) throw ErroRegra('Informe a descrição.');
    if (d.valor <= 0) throw ErroRegra('Informe um valor maior que zero.');
    if (d.valor > 100000000000) {
      throw ErroRegra('Valor muito alto. Confira o número.');
    }
    if (d.parcelas < 1 || d.parcelas > 120) {
      throw ErroRegra('A quantidade de parcelas deve ser de 1 a 120.');
    }
    await _db.transaction(() async {
      final antes = await (_db.select(
        _db.lancamentos,
      )..where((l) => l.id.equals(id))).getSingleOrNull();
      if (antes == null) throw ErroRegra('Despesa não encontrada.');
      conferirVersao(
        antes.versao,
        versaoBase,
        excluido: antes.excluidoEm != null || antes.canceladoEm != null,
      );
      if (antes.responsavelId != executorId ||
          antes.origem != OrigemLancamento.tecnico.codigo) {
        throw AcessoNegado(P.financeiroAprovar);
      }
      if (antes.aprovacao != AprovacaoLancamento.aguardando.codigo) {
        throw ErroConflito(
          'O escritório já conferiu esta despesa; a correção não foi '
          'aplicada. Fale com o escritório.',
        );
      }
      final cat = await _categoria(d.categoriaId);
      final padrao = ClassificacaoDespesa.doCodigo(cat.classificacaoPadrao);
      final classificacao = d.servicoId != null
          ? (padrao == ClassificacaoDespesa.investimento
                ? padrao!
                : ClassificacaoDespesa.direto)
          : padrao ?? ClassificacaoDespesa.indireto;
      await _validarCategoria(
        TipoLancamento.despesa,
        d.categoriaId,
        d.subcategoriaId,
      );
      final clienteId = d.servicoId == null
          ? null
          : (await (_db.select(
                  _db.servicos,
                )..where((s) => s.id.equals(d.servicoId!))).getSingleOrNull())
                ?.clienteId;
      final formaId = d.forma == null ? null : idFormaPadrao(d.forma!);
      await _validarLigacoes(
        clienteId: clienteId,
        servicoId: d.servicoId,
        formaId: formaId,
        responsavelId: executorId,
      );
      final data = soData(d.data);
      final competencia = inicioDoMes(d.data);
      await (_db.update(_db.lancamentos)..where((l) => l.id.equals(id))).write(
        LancamentosCompanion(
          descricao: Value(descricao),
          categoriaId: Value(d.categoriaId),
          subcategoriaId: Value(d.subcategoriaId),
          classificacao: Value(classificacao.codigo),
          dataOperacao: Value(data),
          competencia: Value(competencia),
          valorTotal: Value(d.valor),
          formaPagamentoId: Value(formaId),
          clienteId: Value(clienteId),
          servicoId: Value(d.servicoId),
          finalidade: Value(textoOuNulo(d.finalidade)),
          observacoes: Value(textoOuNulo(d.observacoes)),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(antes.versao + 1),
        ),
      );
      // Valor, parcelas ou data mudaram: as parcelas são refeitas (as
      // antigas ficam no histórico como excluídas).
      final parcelas = await _parcelas(id);
      final mudouParcelas =
          d.valor != antes.valorTotal ||
          d.parcelas != parcelas.length ||
          !data.isAtSameMomentAs(antes.dataOperacao);
      if (mudouParcelas) {
        final agora = _agora();
        for (final p in parcelas) {
          await (_db.update(
            _db.lancamentoParcelas,
          )..where((t) => t.id.equals(p.id))).write(
            LancamentoParcelasCompanion(
              excluidoEm: Value(agora),
              atualizadoEm: Value(agora),
              atualizadoPor: Value(executorId),
              versao: Value(p.versao + 1),
            ),
          );
          await _auditoria.registrarOperacao(
            tabela: ServicoFinanceiro._tabParc,
            registroId: p.id,
            operacao: OperacaoAuditoria.exclusao,
            usuarioId: executorId,
            dispositivoId: dispositivoId,
          );
        }
        final modo = await modoCompetencia();
        final valores = dividirEmParcelas(d.valor, d.parcelas);
        final vencs = vencimentosMensais(data, d.parcelas);
        for (var i = 0; i < d.parcelas; i++) {
          final pid = novoId();
          await _db
              .into(_db.lancamentoParcelas)
              .insert(
                LancamentoParcelasCompanion.insert(
                  id: pid,
                  criadoEm: agora,
                  atualizadoEm: agora,
                  criadoPor: Value(executorId),
                  atualizadoPor: Value(executorId),
                  dispositivoOrigem: Value(dispositivoId),
                  lancamentoId: id,
                  numero: i + 1,
                  totalParcelas: d.parcelas,
                  valor: valores[i],
                  competencia: modo == ModoCompetenciaParcelas.parcela
                      ? somarMeses(competencia, i, dia: 1)
                      : competencia,
                  vencimento: vencs[i],
                ),
              );
          await _criado(ServicoFinanceiro._tabParc, pid, executorId);
        }
      }
      await _auditoria.registrarAlteracoes(
        tabela: ServicoFinanceiro._tabLanc,
        registroId: id,
        antes: antes.toJson(),
        depois: (await _lancamento(id)).toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// As despesas que o próprio usuário registrou (com a situação).
  Future<List<LinhaFinanceira>> minhasDespesas(String executorId) async {
    await _permissoes.exigir(executorId, P.despesasProprias);
    final q = _db.select(_db.lancamentoParcelas).join([
      innerJoin(
        _db.lancamentos,
        _db.lancamentos.id.equalsExp(_db.lancamentoParcelas.lancamentoId),
      ),
      leftOuterJoin(
        _db.categoriasFinanceiras,
        _db.categoriasFinanceiras.id.equalsExp(_db.lancamentos.categoriaId),
      ),
      leftOuterJoin(
        _db.clientes,
        _db.clientes.id.equalsExp(_db.lancamentos.clienteId),
      ),
    ]);
    final l = _db.lancamentos;
    final p = _db.lancamentoParcelas;
    q
      ..where(
        l.responsavelId.equals(executorId) &
            l.origem.equals(OrigemLancamento.tecnico.codigo) &
            l.excluidoEm.isNull() &
            p.excluidoEm.isNull(),
      )
      ..orderBy([
        OrderingTerm.desc(l.dataOperacao),
        OrderingTerm.desc(l.criadoEm),
        OrderingTerm.asc(p.numero),
      ]);
    return [
      for (final r in await q.get())
        LinhaFinanceira(
          parcela: r.readTable(p),
          lancamento: r.readTable(l),
          categoria: r.readTableOrNull(_db.categoriasFinanceiras)?.nome,
          cliente: r.readTableOrNull(_db.clientes)?.nome,
        ),
    ];
  }

  /// Passa uma despesa (ex.: do técnico, paga no crédito) para as faturas
  /// de um cartão da empresa: as parcelas passam a ser pagas pela fatura.
  Future<void> vincularAoCartao(
    String executorId,
    String lancamentoId,
    String cartaoId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroAprovar);
    await _db.transaction(() async {
      final l = await _lancamento(lancamentoId);
      if (l.tipo != TipoLancamento.despesa.codigo) {
        throw ErroRegra('Cartão de crédito é só para despesas.');
      }
      if (l.canceladoEm != null) {
        throw ErroRegra('Lançamento cancelado não pode ser alterado.');
      }
      if (l.cartaoId != null) throw ErroRegra('Já está num cartão.');
      final parcelas = await _parcelas(lancamentoId);
      if (parcelas.any((p) => p.valorPago > 0)) {
        throw ErroRegra(
          'Já há pagamento registrado. Estorne-o antes de passar para o cartão.',
        );
      }
      final cartao = await _cartao(cartaoId);
      if (!cartao.ativo) throw ErroRegra('Este cartão está desativado.');
      final base = referenciaDaFatura(
        cartao.diaFechamento,
        cartao.diaVencimento,
        l.dataOperacao,
      );
      for (final p in parcelas) {
        final f = await _garantirFatura(
          executorId,
          cartao,
          somarMeses(base, p.numero - 1, dia: 1),
        );
        await _gravarParcela(
          executorId,
          p,
          LancamentoParcelasCompanion(
            faturaId: Value(f.id),
            vencimento: Value(f.vencimento),
          ),
        );
      }
      final agora = _agora();
      await (_db.update(
        _db.lancamentos,
      )..where((t) => t.id.equals(lancamentoId))).write(
        LancamentosCompanion(
          cartaoId: Value(cartaoId),
          contaId: const Value(null),
          formaPagamentoId: Value(idFormaPadrao(TipoFormaPagamento.credito)),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(l.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: ServicoFinanceiro._tabLanc,
        registroId: lancamentoId,
        antes: {'cartaoId': null},
        depois: {'cartaoId': cartaoId},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  // ---------------------------------------------------------------------

  Future<void> _validarRateio(DadosLancamento d) async {
    if (d.rateio.isEmpty) return;
    if (d.recorrenciaMeses > 1) {
      throw ErroRegra('Rateio entre OS não pode ser recorrente.');
    }
    if (d.rateio.length < 2) {
      throw ErroRegra('Para dividir, escolha pelo menos duas OS.');
    }
    if (d.servicoId != null) {
      throw ErroRegra('Escolha uma OS só ou divida entre várias, não os dois.');
    }
    final ids = d.rateio.map((r) => r.servicoId).toSet();
    if (ids.length != d.rateio.length) {
      throw ErroRegra('A mesma OS aparece duas vezes na divisão.');
    }
    if (d.rateio.any((r) => r.valor <= 0)) {
      throw ErroRegra('Cada OS precisa de um valor maior que zero.');
    }
    final soma = d.rateio.fold(0, (s, r) => s + r.valor);
    if (soma != d.valorTotal) {
      throw ErroRegra(
        'A soma das partes (${formatarDinheiro(soma)}) tem de ser igual ao '
        'valor total (${formatarDinheiro(d.valorTotal)}).',
      );
    }
    for (final r in d.rateio) {
      await _validarLigacoes(servicoId: r.servicoId);
    }
  }

  Future<void> _gravarRateio(
    String executorId,
    String lancamentoId,
    List<RateioOs> rateio,
  ) async {
    final agora = _agora();
    for (final r in rateio) {
      final id = novoId();
      await _db
          .into(_db.lancamentoRateios)
          .insert(
            LancamentoRateiosCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              lancamentoId: lancamentoId,
              servicoId: r.servicoId,
              valor: r.valor,
            ),
          );
      await _criado('lancamento_rateios', id, executorId);
    }
  }
}

/// Divide [total] centavos igualmente entre [n] OS (centavos na última).
List<RateioOs> dividirEntreOs(int total, List<String> servicoIds) {
  final v = dividirEmParcelas(total, servicoIds.length);
  return [
    for (var i = 0; i < servicoIds.length; i++) RateioOs(servicoIds[i], v[i]),
  ];
}
