part of 'servico_financeiro.dart';

/// Dados do cadastro de um cartão de crédito.
class DadosCartao {
  const DadosCartao({
    required this.nome,
    required this.diaFechamento,
    required this.diaVencimento,
    this.instituicao,
    this.finalDigitos,
    this.limite,
    this.contaPagamentoId,
    this.ativo = true,
  });

  final String nome;
  final String? instituicao;

  /// Só os 4 últimos dígitos (opcional).
  final String? finalDigitos;

  /// Limite em centavos (opcional).
  final int? limite;
  final int diaFechamento;
  final int diaVencimento;
  final String? contaPagamentoId;
  final bool ativo;
}

/// Situação de uma fatura, calculada pelas datas e pelos pagamentos.
enum SituacaoFatura {
  futura('Futura'),
  aberta('Aberta'),
  fechada('Fechada'),
  vencida('Vencida'),
  parcial('Paga em parte'),
  paga('Paga');

  const SituacaoFatura(this.nome);
  final String nome;
}

/// Uma fatura com os totais das parcelas que caem nela.
class ResumoFatura {
  ResumoFatura({
    required this.fatura,
    required this.cartao,
    required this.total,
    required this.pago,
    required this.quantidade,
    required this.situacao,
  });

  final FaturaCartaoRow fatura;
  final CartaoCreditoRow cartao;

  /// Soma das parcelas válidas (centavos).
  final int total;
  final int pago;
  final int quantidade;
  final SituacaoFatura situacao;
  int get emAberto => total - pago;
}

/// Cartão com a fatura atual, a próxima a vencer e o limite comprometido.
class ResumoCartao {
  ResumoCartao({
    required this.cartao,
    required this.faturas,
    required this.comprometido,
    this.contaPagamento,
  });

  final CartaoCreditoRow cartao;
  final List<ResumoFatura> faturas;

  /// Tudo o que ainda não foi pago (fatura atual + parcelas futuras).
  final int comprometido;
  final String? contaPagamento;

  int? get disponivel =>
      cartao.limite == null ? null : cartao.limite! - comprometido;

  /// A fatura que está recebendo as compras agora.
  ResumoFatura? get atual =>
      faturas.where((f) => f.situacao == SituacaoFatura.aberta).firstOrNull;

  /// A próxima fatura com valor a pagar (a mais antiga em aberto).
  ResumoFatura? get proximaAPagar => faturas
      .where(
        (f) =>
            f.emAberto > 0 &&
            f.situacao != SituacaoFatura.futura &&
            f.situacao != SituacaoFatura.aberta,
      )
      .firstOrNull;
}

/// A fatura, as parcelas que caem nela e os pagamentos.
class DetalheFatura {
  DetalheFatura({
    required this.resumo,
    required this.linhas,
    required this.pagamentos,
    required this.nomes,
  });

  final ResumoFatura resumo;
  final List<LinhaFinanceira> linhas;

  /// Inclui os estornados (marcados).
  final List<PagamentoFaturaRow> pagamentos;

  /// Nomes legíveis: `conta:<pagamento>`, `usuario:<pagamento>`,
  /// `estorno:<pagamento>`.
  final Map<String, String> nomes;
}

/// Cartões de crédito e faturas (Entrega F2).
///
/// Regra central: a compra no cartão gera a despesa e as parcelas (uma em
/// cada fatura). O pagamento da fatura só **liquida** essas parcelas: sai da
/// conta na data do pagamento e nunca vira uma despesa nova.
extension ServicoCartoes on ServicoFinanceiro {
  static const _tabCartao = 'cartoes_credito';
  static const _tabFatura = 'faturas_cartao';
  static const _tabPagFatura = 'pagamentos_fatura';

  Future<List<CartaoCreditoRow>> cartoes(
    String executorId, {
    bool incluirInativos = false,
  }) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroLancar]);
    return (_db.select(_db.cartoesCredito)
          ..where(
            (c) =>
                c.excluidoEm.isNull() &
                (incluirInativos ? const Constant(true) : c.ativo),
          )
          ..orderBy([(c) => OrderingTerm.asc(c.nome)]))
        .get();
  }

  /// Cadastra ([id] nulo) ou altera um cartão. Mudar os dias de fechamento
  /// e vencimento vale para as faturas novas; as já criadas não mudam.
  Future<String> salvarCartao(
    String executorId,
    DadosCartao d, {
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroContas);
    final nome = d.nome.trim();
    if (nome.isEmpty) throw ErroRegra('Informe o nome do cartão.');
    for (final (rotulo, dia) in [
      ('fechamento', d.diaFechamento),
      ('vencimento', d.diaVencimento),
    ]) {
      if (dia < 1 || dia > 31) {
        throw ErroRegra('O dia de $rotulo deve ser de 1 a 31.');
      }
    }
    if (d.diaFechamento == d.diaVencimento) {
      throw ErroRegra(
        'O fechamento e o vencimento não podem ser no mesmo dia.',
      );
    }
    final finalDigitos = textoOuNulo(d.finalDigitos);
    if (finalDigitos != null && !RegExp(r'^\d{4}$').hasMatch(finalDigitos)) {
      throw ErroRegra(
        'Informe só os 4 últimos números do cartão (nunca o número todo).',
      );
    }
    if (d.limite != null && d.limite! < 0) {
      throw ErroRegra('O limite não pode ser negativo.');
    }
    await _validarLigacoes(contaId: d.contaPagamentoId);
    return _db.transaction(() async {
      final agora = _agora();
      final dados = CartoesCreditoCompanion(
        nome: Value(nome),
        instituicao: Value(textoOuNulo(d.instituicao)),
        finalDigitos: Value(finalDigitos),
        limite: Value(d.limite),
        diaFechamento: Value(d.diaFechamento),
        diaVencimento: Value(d.diaVencimento),
        contaPagamentoId: Value(d.contaPagamentoId),
        ativo: Value(d.ativo),
        atualizadoEm: Value(agora),
        atualizadoPor: Value(executorId),
      );
      if (id == null) {
        final novo = novoId();
        await _db
            .into(_db.cartoesCredito)
            .insert(
              dados.copyWith(
                id: Value(novo),
                criadoEm: Value(agora),
                criadoPor: Value(executorId),
                dispositivoOrigem: Value(dispositivoId),
              ),
            );
        await _criado(_tabCartao, novo, executorId);
        return novo;
      }
      final antes = await _cartao(id);
      await (_db.update(_db.cartoesCredito)..where((c) => c.id.equals(id)))
          .write(dados.copyWith(versao: Value(antes.versao + 1)));
      await _auditoria.registrarAlteracoes(
        tabela: _tabCartao,
        registroId: id,
        antes: antes.toJson(),
        depois: (await _cartao(id)).toJson(),
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      return id;
    });
  }

  /// Em que fatura cairia uma compra feita em [compra] (para mostrar antes
  /// de salvar). Devolve o mês e as datas de cada parcela.
  List<({DateTime referencia, DateTime vencimento})> previaFaturas(
    CartaoCreditoRow c,
    DateTime compra,
    int parcelas, {
    DateTime? primeiraFatura,
  }) {
    final base = inicioDoMes(
      primeiraFatura ??
          referenciaDaFatura(c.diaFechamento, c.diaVencimento, compra),
    );
    return [
      for (var i = 0; i < parcelas; i++)
        (
          referencia: somarMeses(base, i, dia: 1),
          vencimento: datasDaFatura(
            c.diaFechamento,
            c.diaVencimento,
            somarMeses(base, i, dia: 1),
          ).vencimento,
        ),
    ];
  }

  /// Cartões com as faturas (mais antigas primeiro) e o limite usado.
  Future<List<ResumoCartao>> resumoCartoes(
    String executorId, {
    bool incluirInativos = false,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final lista = await cartoes(executorId, incluirInativos: incluirInativos);
    final contas = {
      for (final c in await _db.select(_db.contasFinanceiras).get())
        c.id: c.nome,
    };
    return [
      for (final c in lista)
        await () async {
          final faturas = await _resumosDoCartao(c);
          return ResumoCartao(
            cartao: c,
            faturas: faturas,
            comprometido: faturas.fold(0, (s, f) => s + f.emAberto),
            contaPagamento: contas[c.contaPagamentoId],
          );
        }(),
    ];
  }

  Future<List<ResumoFatura>> faturas(String executorId, String cartaoId) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    return _resumosDoCartao(await _cartao(cartaoId));
  }

  Future<DetalheFatura> detalheFatura(
    String executorId,
    String faturaId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final f = await _fatura(faturaId);
    final resumo = (await _resumosDoCartao(await _cartao(f.cartaoId)))
        .firstWhere((r) => r.fatura.id == faturaId);
    final linhas = await pesquisar(
      executorId,
      FiltroLancamentos(faturaId: faturaId),
    );
    final pagamentos =
        await (_db.select(_db.pagamentosFatura)
              ..where((p) => p.faturaId.equals(faturaId))
              ..orderBy([(p) => OrderingTerm.asc(p.data)]))
            .get();
    final contas = {
      for (final c in await _db.select(_db.contasFinanceiras).get())
        c.id: c.nome,
    };
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final nomes = <String, String>{};
    for (final p in pagamentos) {
      if (contas[p.contaId] != null) {
        nomes['conta:${p.id}'] = contas[p.contaId]!;
      }
      if (usuarios[p.criadoPor] != null) {
        nomes['usuario:${p.id}'] = usuarios[p.criadoPor]!;
      }
      if (usuarios[p.estornadoPor] != null) {
        nomes['estorno:${p.id}'] = usuarios[p.estornadoPor]!;
      }
    }
    return DetalheFatura(
      resumo: resumo,
      linhas: linhas,
      pagamentos: pagamentos,
      nomes: nomes,
    );
  }

  /// Paga a fatura (toda ou parte). Sai da conta na [data] e liquida as
  /// parcelas da fatura, das compras mais antigas para as mais novas.
  /// **Não** cria despesa: a despesa é a compra, já lançada.
  Future<String> pagarFatura(
    String executorId,
    String faturaId, {
    required DateTime data,
    required int valor,
    String? contaId,
    String? observacoes,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    if (valor <= 0) throw ErroRegra('Informe um valor maior que zero.');
    await _validarLigacoes(contaId: contaId);
    return _db.transaction(() async {
      final f = await _fatura(faturaId);
      final abertas = await _parcelasAbertasDaFatura(faturaId);
      final aberto = abertas.fold(0, (s, p) => s + p.valor - p.valorPago);
      if (aberto <= 0) throw ErroRegra('Esta fatura não tem valor em aberto.');
      if (valor > aberto) {
        throw ErroRegra(
          'O valor passa do que falta pagar nesta fatura '
          '(${formatarDinheiro(aberto)}).',
        );
      }
      final id = novoId();
      final agora = _agora();
      await _db
          .into(_db.pagamentosFatura)
          .insert(
            PagamentosFaturaCompanion.insert(
              id: id,
              criadoEm: agora,
              atualizadoEm: agora,
              criadoPor: Value(executorId),
              atualizadoPor: Value(executorId),
              dispositivoOrigem: Value(dispositivoId),
              faturaId: f.id,
              data: soData(data),
              valor: valor,
              contaId: Value(contaId),
              observacoes: Value(textoOuNulo(observacoes)),
            ),
          );
      await _criado(_tabPagFatura, id, executorId);
      var resta = valor;
      for (final p in abertas) {
        if (resta <= 0) break;
        final parte = (p.valor - p.valorPago).clamp(0, resta);
        if (parte <= 0) continue;
        await _baixar(
          executorId,
          p.id,
          DadosBaixa(
            data: data,
            valor: parte,
            contaId: contaId,
            observacoes: 'Pagamento da fatura',
          ),
          pagamentoFaturaId: id,
        );
        resta -= parte;
      }
      return id;
    });
  }

  /// Estorna um pagamento de fatura lançado errado: as parcelas voltam a
  /// ficar em aberto. Tudo continua guardado, marcado.
  Future<void> estornarPagamentoFatura(
    String executorId,
    String pagamentoId,
    String motivo,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    final m = motivo.trim();
    if (m.isEmpty) throw ErroRegra('Informe o motivo do estorno.');
    await _db.transaction(() async {
      final pg = await (_db.select(
        _db.pagamentosFatura,
      )..where((t) => t.id.equals(pagamentoId))).getSingleOrNull();
      if (pg == null) throw ErroRegra('Pagamento não encontrado.');
      if (pg.estornadoEm != null) throw ErroRegra('Já foi estornado.');
      if (pg.criadoPor != executorId) {
        await _permissoes.exigir(executorId, P.financeiroAprovar);
      }
      final agora = _agora();
      await (_db.update(
        _db.pagamentosFatura,
      )..where((t) => t.id.equals(pagamentoId))).write(
        PagamentosFaturaCompanion(
          estornadoEm: Value(agora),
          estornadoPor: Value(executorId),
          motivoEstorno: Value(m),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(pg.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: _tabPagFatura,
        registroId: pagamentoId,
        antes: {'situacao': 'VALIDO'},
        depois: {'situacao': 'ESTORNADO', 'motivoEstorno': m},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
      final baixas =
          await (_db.select(_db.baixas)..where(
                (b) =>
                    b.pagamentoFaturaId.equals(pagamentoId) &
                    b.estornadaEm.isNull(),
              ))
              .get();
      for (final b in baixas) {
        await _estornarBaixa(executorId, b, m);
      }
    });
  }

  /// Passa uma parcela ainda não paga para outra fatura do mesmo cartão
  /// (quando o banco lançou a compra num mês diferente).
  Future<void> moverParcelaDeFatura(
    String executorId,
    String parcelaId,
    DateTime referencia,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroLancar);
    await _db.transaction(() async {
      final p = await _parcela(parcelaId);
      final l = await _lancamento(p.lancamentoId);
      if (l.cartaoId == null || p.faturaId == null) {
        throw ErroRegra('Esta parcela não é de cartão de crédito.');
      }
      if (l.canceladoEm != null) {
        throw ErroRegra('Lançamento cancelado não pode ser alterado.');
      }
      if (p.valorPago > 0) {
        throw ErroRegra(
          'Esta parcela já tem pagamento. Estorne o pagamento da fatura antes.',
        );
      }
      final f = await _garantirFatura(
        executorId,
        await _cartao(l.cartaoId!),
        inicioDoMes(referencia),
      );
      if (f.id == p.faturaId) return;
      await _gravarParcela(
        executorId,
        p,
        LancamentoParcelasCompanion(
          faturaId: Value(f.id),
          vencimento: Value(f.vencimento),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------

  Future<CartaoCreditoRow> _cartao(String id) async {
    final c = await (_db.select(
      _db.cartoesCredito,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (c == null || c.excluidoEm != null) {
      throw ErroRegra('Cartão não encontrado.');
    }
    return c;
  }

  Future<FaturaCartaoRow> _fatura(String id) async {
    final f = await (_db.select(
      _db.faturasCartao,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null || f.excluidoEm != null) {
      throw ErroRegra('Fatura não encontrada.');
    }
    return f;
  }

  /// A fatura do mês [referencia] do cartão, criada se ainda não existe.
  Future<FaturaCartaoRow> _garantirFatura(
    String executorId,
    CartaoCreditoRow c,
    DateTime referencia,
  ) async {
    final ref = inicioDoMes(referencia);
    final existente =
        await (_db.select(_db.faturasCartao)..where(
              (f) =>
                  f.cartaoId.equals(c.id) &
                  f.referencia.equals(ref) &
                  f.excluidoEm.isNull(),
            ))
            .getSingleOrNull();
    if (existente != null) return existente;
    final datas = datasDaFatura(c.diaFechamento, c.diaVencimento, ref);
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.faturasCartao)
        .insert(
          FaturasCartaoCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            cartaoId: c.id,
            referencia: ref,
            fechamento: datas.fechamento,
            vencimento: datas.vencimento,
          ),
        );
    await _criado(_tabFatura, id, executorId);
    return _fatura(id);
  }

  /// Parcelas da fatura que ainda têm valor a pagar, das compras mais
  /// antigas para as mais novas (canceladas e recusadas ficam de fora).
  Future<List<ParcelaRow>> _parcelasAbertasDaFatura(String faturaId) async {
    final q = _db.select(_db.lancamentoParcelas).join([
      innerJoin(
        _db.lancamentos,
        _db.lancamentos.id.equalsExp(_db.lancamentoParcelas.lancamentoId),
      ),
    ]);
    final p = _db.lancamentoParcelas;
    final l = _db.lancamentos;
    q
      ..where(
        p.faturaId.equals(faturaId) &
            p.excluidoEm.isNull() &
            l.canceladoEm.isNull() &
            l.aprovacao.isNotValue(AprovacaoLancamento.recusado.codigo) &
            p.situacao.isNotValue(SituacaoParcela.pago.codigo),
      )
      ..orderBy([
        OrderingTerm.asc(l.dataOperacao),
        OrderingTerm.asc(l.numero),
        OrderingTerm.asc(p.numero),
      ]);
    return [for (final r in await q.get()) r.readTable(p)];
  }

  Future<List<ResumoFatura>> _resumosDoCartao(CartaoCreditoRow c) async {
    final faturas =
        await (_db.select(_db.faturasCartao)
              ..where((f) => f.cartaoId.equals(c.id) & f.excluidoEm.isNull())
              ..orderBy([(f) => OrderingTerm.asc(f.referencia)]))
            .get();
    if (faturas.isEmpty) return [];
    final q = _db.select(_db.lancamentoParcelas).join([
      innerJoin(
        _db.lancamentos,
        _db.lancamentos.id.equalsExp(_db.lancamentoParcelas.lancamentoId),
      ),
    ]);
    final p = _db.lancamentoParcelas;
    final l = _db.lancamentos;
    q.where(
      p.faturaId.isIn(faturas.map((f) => f.id)) &
          p.excluidoEm.isNull() &
          l.canceladoEm.isNull() &
          l.aprovacao.isNotValue(AprovacaoLancamento.recusado.codigo),
    );
    final total = <String, int>{},
        pago = <String, int>{},
        qtd = <String, int>{};
    for (final r in await q.get()) {
      final parc = r.readTable(p);
      total[parc.faturaId!] = (total[parc.faturaId!] ?? 0) + parc.valor;
      pago[parc.faturaId!] = (pago[parc.faturaId!] ?? 0) + parc.valorPago;
      qtd[parc.faturaId!] = (qtd[parc.faturaId!] ?? 0) + 1;
    }
    final hoje = soData(_agora());
    // A fatura "aberta" é a primeira que ainda não fechou; as seguintes
    // são futuras.
    final atual = faturas
        .where((f) => hoje.isBefore(f.fechamento))
        .map((f) => f.id)
        .firstOrNull;
    var depoisDaAtual = false;
    return [
      for (final f in faturas)
        () {
          final t = total[f.id] ?? 0;
          final pg = pago[f.id] ?? 0;
          final SituacaoFatura s;
          if (t > 0 && pg >= t) {
            s = SituacaoFatura.paga;
          } else if (pg > 0) {
            s = SituacaoFatura.parcial;
          } else if (f.id == atual) {
            s = SituacaoFatura.aberta;
          } else if (depoisDaAtual || hoje.isBefore(f.fechamento)) {
            s = SituacaoFatura.futura;
          } else if (hoje.isAfter(f.vencimento)) {
            s = SituacaoFatura.vencida;
          } else {
            s = SituacaoFatura.fechada;
          }
          if (f.id == atual) depoisDaAtual = true;
          return ResumoFatura(
            fatura: f,
            cartao: c,
            total: t,
            pago: pg,
            quantidade: qtd[f.id] ?? 0,
            situacao: s,
          );
        }(),
    ];
  }
}
