part of 'servico_financeiro.dart';

/// Resultado de comparar uma fatura com o extrato.
enum ResultadoConciliacao {
  conciliado('Conciliado'),
  parcial('Pagamento parcial'),
  sugestao('Sugestão: confira'),
  divergente('Valor divergente'),
  pendente('Pendente'),
  naoIdentificado('Recebimento não identificado'),
  duplicidade('Possível duplicidade');

  const ResultadoConciliacao(this.nome);
  final String nome;
}

/// O que fazer com a parte do pagamento que passa das faturas escolhidas.
enum SobraPagamento {
  /// Fica como crédito e abate a próxima fatura gerada.
  credito,

  /// Fica como outra receita do cliente.
  outraReceita,
}

/// O cliente tem fatura em aberto com o valor que se quer lançar.
class FaturaEmAberto extends ErroRegra {
  FaturaEmAberto(this.fatura)
    : super(
        '${fatura.cliente.nome} tem a fatura de '
        '${mesAno(fatura.fatura.competencia)} em aberto com este valor. '
        'Concilie com a fatura para não contar a receita duas vezes.',
      );
  final FaturaCompleta fatura;
}

/// Uma linha das três colunas: fatura, extrato e resultado.
class LinhaConciliacao {
  LinhaConciliacao({
    required this.resultado,
    this.fatura,
    this.transacao,
    this.valorLigado = 0,
    this.outrasFaturas = const [],
    this.baixaId,
    this.segura = false,
    this.identificada = false,
    this.observacao,
  });

  final ResultadoConciliacao resultado;

  /// Nulo = recebimento sem fatura.
  final FaturaCompleta? fatura;

  /// Nulo = ainda não apareceu no extrato.
  final ExtratoTransacaoRow? transacao;

  /// Parte do recebimento que ficou nesta fatura (conciliado).
  final int valorLigado;

  /// O pagamento soma exatamente esta e estas faturas do mesmo cliente.
  final List<FaturaCompleta> outrasFaturas;

  /// O recebimento já foi lançado à mão: conciliar só liga os dois.
  final String? baixaId;

  /// Valor final e pagador conferem e não há outro candidato.
  final bool segura;

  /// O extrato traz o nome, o CPF/CNPJ ou um pagador conhecido.
  final bool identificada;
  final String? observacao;

  /// Já ligada a uma movimentação do banco.
  bool get ligada =>
      resultado == ResultadoConciliacao.conciliado ||
      resultado == ResultadoConciliacao.parcial;

  /// Quanto o banco recebeu a mais (ou a menos) que o que falta.
  int get diferenca => fatura == null || transacao == null
      ? 0
      : transacao!.valor -
            fatura!.saldo -
            outrasFaturas.fold<int>(0, (s, f) => s + f.saldo);
}

class ResumoConciliacao {
  int faturas = 0;

  /// Valor final das faturas emitidas do período.
  int faturado = 0;

  /// Entradas do banco no período (sem as marcadas "sem efeito").
  int recebidoNoBanco = 0;

  /// Parte das faturas do período já confirmada com o banco.
  int conciliado = 0;

  /// O que falta receber das faturas do período.
  int pendente = 0;
  int parciais = 0;
  int divergencias = 0;
  int naoIdentificados = 0;
  int duplicidades = 0;
}

class QuadroConciliacao {
  QuadroConciliacao(this.linhas, this.resumo);
  final List<LinhaConciliacao> linhas;
  final ResumoConciliacao resumo;

  int get seguras => linhas.where((l) => l.segura).length;
}

/// Conciliação do extrato com a **fatura** (valor final, já ajustado),
/// nunca com a mensalidade do cadastro. Só sugere: quem confirma é o
/// administrador. A fatura continua no mês dela; o dinheiro entra no caixa
/// na data do banco.
extension ConciliacaoFaturas on ServicoFinanceiro {
  static const _tabPagador = 'pagadores_conhecidos';
  static const _tabCredito = 'creditos_clientes';

  /// As três colunas do período `[inicio, fim)`: faturas dessa competência
  /// e entradas do banco nessas datas.
  Future<QuadroConciliacao> quadroConciliacao(
    String executorId,
    DateTime inicio,
    DateTime fim, {
    String? contaId,
    String texto = '',
    ResultadoConciliacao? resultado,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    final busca = _semAcentoMin(texto);
    bool noPeriodo(DateTime d) => !d.isBefore(inicio) && d.isBefore(fim);
    bool confere(FaturaCompleta? f, ExtratoTransacaoRow? t) =>
        busca.isEmpty ||
        _semAcentoMin(
          '${f?.cliente.nome ?? ''} ${f?.cliente.documento ?? ''} '
          '${t?.descricao ?? ''} ${t?.identificacao ?? ''}',
        ).contains(busca);

    final faturas = (await _faturasCompletas(
      _db.faturas.excluidoEm.isNull() &
          _db.faturas.situacao.equals(SituacaoFaturaCliente.emitida.codigo),
    ));
    final entradas = await _entradas(contaId);
    final porId = {for (final t in entradas) t.id: t};
    final porParcela = {for (final f in faturas) f.parcelaId: f};

    final linhas = <LinhaConciliacao>[];
    final comLinha = <String>{};
    final conciliadoPor = <String, int>{};
    final transacoesLigadas = <String>{};

    // 1. O que já está conciliado.
    final ativas =
        await (_db.select(_db.conciliacoes).join([
                innerJoin(
                  _db.baixas,
                  _db.baixas.id.equalsExp(_db.conciliacoes.baixaId),
                ),
              ])
              ..where(_db.conciliacoes.desfeitaEm.isNull())
              ..orderBy([OrderingTerm.asc(_db.baixas.data)]))
            .get();
    final baixasLigadas = <String>{};
    for (final r in ativas) {
      final b = r.readTable(_db.baixas);
      final c = r.readTable(_db.conciliacoes);
      baixasLigadas.add(b.id);
      final f = porParcela[b.parcelaId];
      final t = porId[c.transacaoId];
      if (f != null) {
        conciliadoPor[f.fatura.id] =
            (conciliadoPor[f.fatura.id] ?? 0) + b.valor;
      }
      if (t == null) continue;
      transacoesLigadas.add(t.id);
      if (!(f != null && noPeriodo(f.fatura.competencia)) &&
          !noPeriodo(t.data)) {
        continue;
      }
      if (f != null) comLinha.add(f.fatura.id);
      linhas.add(
        LinhaConciliacao(
          resultado: f == null || f.saldo <= 0
              ? ResultadoConciliacao.conciliado
              : ResultadoConciliacao.parcial,
          fatura: f,
          transacao: t,
          valorLigado: b.valor,
          identificada: true,
          observacao: f == null
              ? await _descricaoDaBaixa(b)
              : b.valor < t.valor
              ? '${formatarDinheiro(b.valor)} deste recebimento'
              : null,
        ),
      );
    }

    // 2. Entradas ainda sem fatura: sugestão, divergência ou não
    // identificada.
    final livres = [
      for (final t in entradas)
        if (!transacoesLigadas.contains(t.id) &&
            t.situacao != SituacaoTransacao.conciliada.codigo &&
            t.situacao != SituacaoTransacao.semEfeito.codigo)
          t,
    ];
    final sugestoes = await _sugerir(livres, faturas, baixasLigadas);
    for (final l in sugestoes) {
      final f = l.fatura;
      final daFatura = f != null && noPeriodo(f.fatura.competencia);
      if (!daFatura && !noPeriodo(l.transacao!.data)) continue;
      if (f != null) {
        comLinha
          ..add(f.fatura.id)
          ..addAll([for (final o in l.outrasFaturas) o.fatura.id]);
      }
      linhas.add(l);
    }

    // 3. Faturas que ainda não apareceram no extrato.
    final doPeriodo = [
      for (final f in faturas)
        if (noPeriodo(f.fatura.competencia)) f,
    ];
    for (final f in doPeriodo) {
      final parcialSemMais =
          comLinha.contains(f.fatura.id) || f.fatura.valorFinal == 0;
      if (parcialSemMais) continue;
      linhas.add(
        LinhaConciliacao(
          resultado: ResultadoConciliacao.pendente,
          fatura: f,
          observacao: f.recebido > 0
              ? 'Recebido ${formatarDinheiro(f.recebido)} à mão, ainda sem o '
                    'extrato'
              : null,
        ),
      );
    }

    linhas.sort((a, b) {
      final fa = a.fatura, fb = b.fatura;
      if ((fa == null) != (fb == null)) return fa == null ? 1 : -1;
      if (fa != null) {
        final c = fa.fatura.competencia.compareTo(fb!.fatura.competencia);
        if (c != 0) return c;
        final n = fa.cliente.indiceBusca.compareTo(fb.cliente.indiceBusca);
        if (n != 0) return n;
      }
      final ta = a.transacao, tb = b.transacao;
      if (ta == null || tb == null) return ta == null ? 1 : -1;
      final d = ta.data.compareTo(tb.data);
      return d != 0 ? d : ta.id.compareTo(tb.id);
    });

    final visiveis = [
      for (final l in linhas)
        if (confere(l.fatura, l.transacao)) l,
    ];
    final r = ResumoConciliacao();
    for (final f in doPeriodo) {
      if (busca.isNotEmpty &&
          !confere(f, null) &&
          !visiveis.any((l) => l.fatura?.fatura.id == f.fatura.id)) {
        continue;
      }
      r.faturas++;
      r.faturado += f.fatura.valorFinal;
      r.conciliado += conciliadoPor[f.fatura.id] ?? 0;
      r.pendente += f.saldo;
      if (f.situacao == SituacaoFaturaCliente.parcial) r.parciais++;
    }
    final contadas = <String>{};
    for (final l in visiveis) {
      final t = l.transacao;
      if (t == null || !contadas.add(t.id)) continue;
      if (noPeriodo(t.data)) r.recebidoNoBanco += t.valor;
      switch (l.resultado) {
        case ResultadoConciliacao.divergente:
          r.divergencias++;
        case ResultadoConciliacao.naoIdentificado:
          r.naoIdentificados++;
        case ResultadoConciliacao.duplicidade:
          r.duplicidades++;
        case _:
      }
    }
    return QuadroConciliacao([
      for (final l in visiveis)
        if (resultado == null || l.resultado == resultado) l,
    ], r);
  }

  /// Faturas emitidas que ainda têm o que receber (da mais antiga à mais
  /// nova), para escolher à mão.
  Future<List<FaturaCompleta>> faturasEmAberto(
    String executorId, {
    String? clienteId,
    String texto = '',
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    final busca = _semAcentoMin(texto);
    return [
      for (final f in await _faturasEmAberto(clienteId: clienteId))
        if (busca.isEmpty || _semAcentoMin(f.cliente.nome).contains(busca)) f,
    ];
  }

  /// Confirma o recebimento em uma ou mais faturas ([partes]: id da fatura
  /// → centavos). O que passar da soma precisa de um destino em [sobra].
  /// O dinheiro do banco entra uma única vez, na data do extrato.
  Future<void> conciliarComFaturas(
    String executorId,
    String transacaoId,
    Map<String, int> partes, {
    SobraPagamento? sobra,
    bool lembrarPagador = true,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _db.transaction(
      () => _conciliarComFaturas(
        executorId,
        transacaoId,
        partes,
        sobra: sobra,
        lembrarPagador: lembrarPagador,
      ),
    );
  }

  /// O recebimento já estava lançado à mão: só liga, sem criar outro.
  Future<void> conciliarComRecebimento(
    String executorId,
    String transacaoId,
    String baixaId,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _db.transaction(
      () => _ligarRecebimento(executorId, transacaoId, baixaId),
    );
  }

  /// Confirma de uma vez só as sugestões seguras do período: valor final e
  /// pagador conferem e não há outro candidato. Devolve quantas.
  Future<int> conciliarFaturasSeguras(
    String executorId,
    DateTime inicio,
    DateTime fim, {
    String? contaId,
  }) => _db.transaction(() async {
    final q = await quadroConciliacao(
      executorId,
      inicio,
      fim,
      contaId: contaId,
    );
    var n = 0;
    for (final l in q.linhas) {
      if (!l.segura) continue;
      if (l.baixaId != null) {
        await _ligarRecebimento(executorId, l.transacao!.id, l.baixaId!);
      } else {
        await _conciliarComFaturas(executorId, l.transacao!.id, {
          l.fatura!.fatura.id: l.transacao!.valor,
        }, lembrarPagador: false);
      }
      n++;
    }
    return n;
  });

  /// Decide uma possível repetição: [repetida] deixa a linha sem efeito;
  /// senão, ela volta para a conferência normal.
  Future<void> resolverDuplicidade(
    String executorId,
    String transacaoId, {
    required bool repetida,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroConciliar);
    await _db.transaction(() async {
      final t = await _transacao(transacaoId);
      if (t.duplicidadeDe == null) return;
      if (repetida) {
        await marcarSemEfeito(
          executorId,
          transacaoId,
          'Repetição de outra linha do extrato',
        );
        return;
      }
      await (_db.update(
        _db.extratoTransacoes,
      )..where((x) => x.id.equals(t.id))).write(
        ExtratoTransacoesCompanion(
          duplicidadeDe: const Value(null),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(t.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: ExtratosFinanceiro._tabTransacao,
        registroId: t.id,
        antes: {'duplicidadeDe': t.duplicidadeDe},
        depois: {'duplicidadeDe': null},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    });
  }

  /// Crédito que o cliente tem para a próxima fatura (centavos).
  Future<int> creditoDisponivel(String executorId, String clienteId) async {
    await _exigirAlgum(executorId, [P.financeiroVer, P.financeiroConciliar]);
    return (await _creditosLivres(clienteId))
        .fold<int>(0, (s, c) => s + c.valor);
  }

  // -------------------------------------------------------------------------
  // Internos
  // -------------------------------------------------------------------------

  Future<List<ExtratoTransacaoRow>> _entradas(String? contaId) =>
      (_db.select(_db.extratoTransacoes)
            ..where(
              (t) =>
                  t.excluidoEm.isNull() &
                  t.tipo.equals('ENTRADA') &
                  (contaId == null
                      ? const Constant(true)
                      : t.contaId.equals(contaId)),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.data),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  Future<List<FaturaCompleta>> _faturasEmAberto({String? clienteId}) async => [
    for (final f in await _faturasCompletas(
      _db.faturas.excluidoEm.isNull() &
          _db.faturas.situacao.equals(SituacaoFaturaCliente.emitida.codigo) &
          (clienteId == null
              ? const Constant(true)
              : _db.faturas.clienteId.equals(clienteId)),
    ))
      if (f.saldo > 0) f,
  ];

  Future<List<LinhaConciliacao>> _sugerir(
    List<ExtratoTransacaoRow> livres,
    List<FaturaCompleta> faturas,
    Set<String> baixasLigadas,
  ) async {
    if (livres.isEmpty) return const [];
    final conhecidos = <String, Set<String>>{};
    for (final p in await (_db.select(
      _db.pagadoresConhecidos,
    )..where((p) => p.excluidoEm.isNull())).get()) {
      (conhecidos[p.chave] ??= {}).add(p.clienteId);
    }
    final clientes = {for (final f in faturas) f.cliente.id: f.cliente};
    final porParcela = {
      for (final f in faturas)
        if (f.parcelaId != null) f.parcelaId!: f,
    };
    // Recebimentos lançados à mão, ainda sem o extrato.
    final aMao = [
      for (final b
          in await (_db.select(_db.baixas)..where(
                (b) =>
                    b.estornadaEm.isNull() &
                    b.excluidoEm.isNull() &
                    b.pagamentoFaturaId.isNull(),
              ))
              .get())
        if (porParcela.containsKey(b.parcelaId) &&
            !baixasLigadas.contains(b.id))
          b,
    ];

    final r = <LinhaConciliacao>[];
    for (final t in livres) {
      if (t.duplicidadeDe != null) {
        r.add(
          LinhaConciliacao(
            resultado: ResultadoConciliacao.duplicidade,
            transacao: t,
            observacao: 'Mesmo dia e valor de outra linha do extrato',
          ),
        );
        continue;
      }
      final banco = '${t.descricao} ${t.identificacao ?? ''}';
      final donos = {
        for (final c in clientes.values)
          if (extratoIdentifica(banco, c.nome, c.documento)) c.id,
        ...?conhecidos[chaveDoPagador(banco)],
      };

      // Já lançado à mão, com o mesmo valor e até 7 dias de diferença.
      final jaLancadas = [
        for (final b in aMao)
          if (b.valor == t.valor &&
              b.data.difference(t.data).inDays.abs() <= 7 &&
              (b.contaId == null || b.contaId == t.contaId) &&
              (donos.isEmpty ||
                  donos.contains(porParcela[b.parcelaId]!.cliente.id)))
            b,
      ];
      if (jaLancadas.isNotEmpty) {
        final b = jaLancadas.first;
        r.add(
          LinhaConciliacao(
            resultado: ResultadoConciliacao.sugestao,
            fatura: porParcela[b.parcelaId],
            transacao: t,
            baixaId: b.id,
            identificada: donos.isNotEmpty,
            segura: jaLancadas.length == 1 && donos.length == 1,
            observacao: 'Já lançado à mão: só falta ligar ao extrato',
          ),
        );
        continue;
      }

      // Faturas em aberto; o pagamento pode vir até um mês antes do mês da
      // fatura ou em qualquer data depois.
      final abertas = [
        for (final f in faturas)
          if (f.saldo > 0 &&
              !t.data.isBefore(somarMeses(f.fatura.competencia, -1, dia: 1)))
            f,
      ];
      final dele = [
        for (final f in abertas)
          if (donos.contains(f.cliente.id)) f,
      ];
      if (dele.isNotEmpty) {
        final iguais = [
          for (final f in dele)
            if (f.saldo == t.valor) f,
        ];
        if (iguais.isNotEmpty) {
          r.add(
            LinhaConciliacao(
              resultado: ResultadoConciliacao.sugestao,
              fatura: iguais.first,
              transacao: t,
              identificada: true,
              segura: iguais.length == 1 && donos.length == 1,
              observacao: iguais.length > 1
                  ? 'Há ${iguais.length} faturas com este valor: confira o mês'
                  : null,
            ),
          );
          continue;
        }
        final varias = donos.length == 1 ? _queSomam(dele, t.valor) : null;
        r.add(
          LinhaConciliacao(
            resultado: varias == null
                ? ResultadoConciliacao.divergente
                : ResultadoConciliacao.sugestao,
            fatura: varias?.first ?? dele.first,
            outrasFaturas: varias?.sublist(1) ?? const [],
            transacao: t,
            identificada: true,
            observacao: varias != null
                ? 'Soma exata de ${varias.length} faturas'
                : t.valor < dele.first.saldo
                ? 'Faltam ${formatarDinheiro(dele.first.saldo - t.valor)}'
                : 'Veio ${formatarDinheiro(t.valor - dele.first.saldo)} a mais',
          ),
        );
        continue;
      }

      // Pagador não reconhecido: só o valor final igual, perto do
      // vencimento, e nunca como sugestão segura.
      final porValor = donos.isNotEmpty
          ? const <FaturaCompleta>[]
          : [
              for (final f in abertas)
                if (f.saldo == t.valor &&
                    f.fatura.vencimento.difference(t.data).inDays.abs() <= 45)
                  f,
            ];
      if (porValor.length == 1) {
        r.add(
          LinhaConciliacao(
            resultado: ResultadoConciliacao.sugestao,
            fatura: porValor.single,
            transacao: t,
            observacao: 'Só o valor é igual: confira quem pagou',
          ),
        );
      } else {
        r.add(
          LinhaConciliacao(
            resultado: ResultadoConciliacao.naoIdentificado,
            transacao: t,
            identificada: donos.isNotEmpty,
            observacao: porValor.length > 1
                ? '${porValor.length} faturas têm este valor'
                : donos.length == 1
                ? '${clientes[donos.single]?.nome ?? 'Cliente'} não tem '
                      'fatura em aberto'
                : null,
          ),
        );
      }
    }

    // Dois recebimentos para a mesma fatura: nenhum é seguro.
    final disputas = <String, int>{};
    String alvo(LinhaConciliacao l) => l.baixaId ?? l.fatura!.fatura.id;
    for (final l in r) {
      if (l.fatura == null) continue;
      disputas[alvo(l)] = (disputas[alvo(l)] ?? 0) + 1;
      for (final o in l.outrasFaturas) {
        disputas[o.fatura.id] = (disputas[o.fatura.id] ?? 0) + 1;
      }
    }
    return [
      for (final l in r)
        l.fatura != null &&
                disputas[alvo(l)]! > 1 &&
                l.resultado == ResultadoConciliacao.sugestao
            ? LinhaConciliacao(
                resultado: l.resultado,
                fatura: l.fatura,
                transacao: l.transacao,
                outrasFaturas: l.outrasFaturas,
                baixaId: l.baixaId,
                identificada: l.identificada,
                observacao: 'Mais de um recebimento para esta fatura: confira',
              )
            : l,
    ];
  }

  /// As faturas mais antigas em sequência ou qualquer par que some o valor.
  static List<FaturaCompleta>? _queSomam(List<FaturaCompleta> fs, int valor) {
    var soma = 0;
    for (var i = 0; i < fs.length; i++) {
      soma += fs[i].saldo;
      if (i > 0 && soma == valor) return fs.sublist(0, i + 1);
    }
    for (var i = 0; i < fs.length; i++) {
      for (var j = i + 1; j < fs.length; j++) {
        if (fs[i].saldo + fs[j].saldo == valor) return [fs[i], fs[j]];
      }
    }
    return null;
  }

  Future<ExtratoTransacaoRow> _entradaLivre(String transacaoId) async {
    final t = await _transacao(transacaoId);
    if (t.tipo != 'ENTRADA') {
      throw ErroRegra('Só entradas do banco pagam faturas de clientes.');
    }
    if (t.situacao == SituacaoTransacao.conciliada.codigo) {
      throw ErroRegra('Esta movimentação já está conciliada.');
    }
    if (t.situacao == SituacaoTransacao.semEfeito.codigo) {
      throw ErroRegra(
        'Esta movimentação está "sem efeito". Volte-a para a conferência.',
      );
    }
    return t;
  }

  Future<void> _conciliarComFaturas(
    String executorId,
    String transacaoId,
    Map<String, int> partes, {
    SobraPagamento? sobra,
    required bool lembrarPagador,
  }) async {
    final t = await _entradaLivre(transacaoId);
    if (partes.isEmpty) throw ErroRegra('Escolha a fatura.');
    final resto = t.valor - partes.values.fold<int>(0, (s, v) => s + v);
    if (resto < 0) {
      throw ErroRegra(
        'A soma das faturas passa do valor recebido '
        '(${formatarDinheiro(t.valor)}).',
      );
    }
    if (resto > 0 && sobra == null) {
      throw ErroRegra(
        'Sobram ${formatarDinheiro(resto)}. Escolha o que fazer com a sobra.',
      );
    }
    final clientes = <String, FaturaCompleta>{};
    for (final MapEntry(key: id, value: valor) in partes.entries) {
      final f = (await _faturasCompletas(_db.faturas.id.equals(id)))
          .firstOrNull;
      if (f == null || !f.emitida || f.parcelaId == null) {
        throw ErroRegra('Só fatura emitida pode ser conciliada.');
      }
      clientes[f.cliente.id] = f;
      final baixa = await _baixar(
        executorId,
        f.parcelaId!,
        DadosBaixa(
          data: t.data,
          valor: valor,
          contaId: t.contaId,
          observacoes: 'Conciliado com o extrato: ${t.descricao}',
        ),
      );
      await _ligar(
        executorId,
        t,
        baixaId: baixa,
        baixaCriada: true,
        diferenca: 0,
      );
    }
    if (resto > 0) {
      if (clientes.length != 1) {
        throw ErroRegra(
          'A sobra só pode ficar com um cliente. Escolha faturas de um '
          'cliente só ou ajuste os valores.',
        );
      }
      await _guardarSobra(
        executorId,
        t,
        clientes.values.single,
        resto,
        credito: sobra == SobraPagamento.credito,
      );
    }
    if (lembrarPagador &&
        clientes.length == 1 &&
        !clientes.values.single.semCadastro) {
      await _aprenderPagador(executorId, t, clientes.keys.single);
    }
  }

  Future<void> _guardarSobra(
    String executorId,
    ExtratoTransacaoRow t,
    FaturaCompleta fatura,
    int valor, {
    required bool credito,
  }) async {
    final clienteId = fatura.fatura.clienteId;
    if (credito && clienteId == null) {
      throw ErroRegra(
        '${fatura.cliente.nome} não está no cadastro, então a sobra não pode '
        'virar crédito. Escolha lançar como outra receita.',
      );
    }
    final lancamento = (await _registrar(
      executorId,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: credito
            ? 'Crédito para a próxima fatura'
            : clienteId == null
            ? 'Pagamento a mais · ${fatura.cliente.nome}'
            : 'Pagamento a mais',
        categoriaId: idCategoriaPadrao(
          TipoLancamento.receita,
          credito ? categoriaMensalidades : 'Outras receitas',
        ),
        valorTotal: valor,
        dataOperacao: t.data,
        contaId: t.contaId,
        clienteId: clienteId,
        pagoEm: t.data,
        origem: OrigemLancamento.extrato,
      ),
    )).single;
    final parcela = (await _parcelas(lancamento)).single;
    final baixa = await (_db.select(
      _db.baixas,
    )..where((b) => b.parcelaId.equals(parcela.id))).getSingle();
    await _ligar(
      executorId,
      t,
      baixaId: baixa.id,
      baixaCriada: true,
      diferenca: 0,
    );
    if (!credito) return;
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.creditosClientes)
        .insert(
          CreditosClientesCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            clienteId: clienteId!,
            transacaoId: t.id,
            lancamentoId: lancamento,
            valor: valor,
          ),
        );
    await _criado(_tabCredito, id, executorId);
  }

  Future<void> _ligarRecebimento(
    String executorId,
    String transacaoId,
    String baixaId,
  ) async {
    final t = await _entradaLivre(transacaoId);
    final b = await (_db.select(
      _db.baixas,
    )..where((x) => x.id.equals(baixaId))).getSingleOrNull();
    if (b == null || b.estornadaEm != null) {
      throw ErroRegra('Este recebimento não existe mais. Atualize a tela.');
    }
    if (await _conciliada(b.id)) {
      throw ErroRegra('Este recebimento já está conciliado.');
    }
    if (b.valor != t.valor) {
      throw ErroRegra(
        'O recebimento lançado (${formatarDinheiro(b.valor)}) é diferente do '
        'valor do banco (${formatarDinheiro(t.valor)}).',
      );
    }
    if (b.contaId == null) {
      await (_db.update(_db.baixas)..where((x) => x.id.equals(b.id))).write(
        BaixasCompanion(
          contaId: Value(t.contaId),
          atualizadoEm: Value(_agora()),
          atualizadoPor: Value(executorId),
          versao: Value(b.versao + 1),
        ),
      );
      await _auditoria.registrarAlteracoes(
        tabela: ServicoFinanceiro._tabBaixa,
        registroId: b.id,
        antes: {'contaId': null},
        depois: {'contaId': t.contaId},
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    }
    await _ligar(executorId, t, baixaId: b.id, diferenca: 0);
  }

  Future<bool> _conciliada(String baixaId) async =>
      (await (_db.select(_db.conciliacoes)
                ..where(
                  (c) => c.baixaId.equals(baixaId) & c.desfeitaEm.isNull(),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<Map<String, ExtratoTransacaoRow>> _transacoesDasBaixas(
    List<String> baixas,
  ) async {
    if (baixas.isEmpty) return const {};
    final c = _db.conciliacoes, t = _db.extratoTransacoes;
    return {
      for (final r in await (_db.select(c).join([
        innerJoin(t, t.id.equalsExp(c.transacaoId)),
      ])..where(c.baixaId.isIn(baixas) & c.desfeitaEm.isNull())).get())
        r.readTable(c).baixaId!: r.readTable(t),
    };
  }

  Future<String> _descricaoDaBaixa(BaixaRow b) async {
    final p = await _parcela(b.parcelaId);
    return (await _lancamento(p.lancamentoId)).descricao;
  }

  /// Estorna o recebimento que a conciliação criou. A receita lançada só
  /// por causa do extrato é cancelada junto.
  Future<void> _desfazerBaixaDaConciliacao(
    String executorId,
    String baixaId,
    String motivo,
  ) async {
    final b = await (_db.select(
      _db.baixas,
    )..where((x) => x.id.equals(baixaId))).getSingle();
    if (b.estornadaEm != null) return;
    final texto = 'Conciliação desfeita: ${motivo.trim()}';
    await _estornarBaixa(executorId, b, texto);
    final l = await _lancamento((await _parcela(b.parcelaId)).lancamentoId);
    if (l.origem == OrigemLancamento.extrato.codigo && l.canceladoEm == null) {
      await cancelar(executorId, l.id, texto);
    }
  }

  /// Ao desfazer: o crédito da sobra deixa de existir (o abatimento é
  /// desfeito) e o pagador aprendido com esta linha é esquecido.
  Future<void> _esquecerDaTransacao(
    String executorId,
    String transacaoId,
    String motivo,
  ) async {
    final agora = _agora();
    for (final c
        in await (_db.select(_db.creditosClientes)..where(
              (c) => c.transacaoId.equals(transacaoId) & c.excluidoEm.isNull(),
            ))
            .get()) {
      if (c.ajusteId != null) {
        await desfazerAjusteFatura(
          executorId,
          c.ajusteId!,
          'Conciliação desfeita: ${motivo.trim()}',
        );
      }
      await (_db.update(
        _db.creditosClientes,
      )..where((x) => x.id.equals(c.id))).write(
        CreditosClientesCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(c.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabCredito,
        registroId: c.id,
        operacao: 'EXCLUSAO',
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    }
    for (final p
        in await (_db.select(_db.pagadoresConhecidos)..where(
              (p) => p.transacaoId.equals(transacaoId) & p.excluidoEm.isNull(),
            ))
            .get()) {
      await (_db.update(
        _db.pagadoresConhecidos,
      )..where((x) => x.id.equals(p.id))).write(
        PagadoresConhecidosCompanion(
          excluidoEm: Value(agora),
          atualizadoEm: Value(agora),
          atualizadoPor: Value(executorId),
          versao: Value(p.versao + 1),
        ),
      );
      await _auditoria.registrarOperacao(
        tabela: _tabPagador,
        registroId: p.id,
        operacao: 'EXCLUSAO',
        usuarioId: executorId,
        dispositivoId: dispositivoId,
      );
    }
  }

  /// Guarda quem pagou, se o extrato não traz o nome nem o CPF/CNPJ do
  /// próprio cliente.
  Future<void> _aprenderPagador(
    String executorId,
    ExtratoTransacaoRow t,
    String clienteId,
  ) async {
    final banco = '${t.descricao} ${t.identificacao ?? ''}';
    final chave = chaveDoPagador(banco);
    if (chave == null) return;
    final c = await (_db.select(
      _db.clientes,
    )..where((x) => x.id.equals(clienteId))).getSingle();
    if (extratoIdentifica(banco, c.nome, c.documento)) return;
    final ja =
        await (_db.select(_db.pagadoresConhecidos)..where(
              (p) =>
                  p.chave.equals(chave) &
                  p.clienteId.equals(clienteId) &
                  p.excluidoEm.isNull(),
            ))
            .get();
    if (ja.isNotEmpty) return;
    final id = novoId();
    final agora = _agora();
    await _db
        .into(_db.pagadoresConhecidos)
        .insert(
          PagadoresConhecidosCompanion.insert(
            id: id,
            criadoEm: agora,
            atualizadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            clienteId: clienteId,
            chave: chave,
            transacaoId: t.id,
          ),
        );
    await _criado(_tabPagador, id, executorId);
  }

  Future<List<CreditoClienteRow>> _creditosLivres(String clienteId) =>
      (_db.select(_db.creditosClientes)
            ..where(
              (c) =>
                  c.clienteId.equals(clienteId) &
                  c.ajusteId.isNull() &
                  c.excluidoEm.isNull(),
            )
            ..orderBy([(c) => OrderingTerm.asc(c.criadoEm)]))
          .get();

  /// Abate da fatura nova os créditos do cliente. Crédito igual ou maior que
  /// a fatura espera a próxima (a fatura não pode ficar zerada).
  Future<void> _abaterCreditos(String executorId, String faturaId) async {
    final clienteId = (await _faturaCliente(faturaId)).clienteId;
    if (clienteId == null) return;
    for (final c in await _creditosLivres(clienteId)) {
      final f = await _faturaCliente(faturaId);
      if (c.valor >= f.valorFinal) continue;
      final t = await _transacao(c.transacaoId);
      final ajuste = await _ajustar(
        executorId,
        faturaId,
        TipoAjusteFatura.abatimento,
        c.valor,
        'Crédito do pagamento de ${_dataBr(t.data)}',
      );
      await _gravarCredito(executorId, c, ajuste);
    }
  }

  /// Ajuste desfeito ou fatura cancelada: o crédito volta a ficar livre.
  Future<void> _liberarCreditos(String executorId, Set<String> ajustes) async {
    if (ajustes.isEmpty) return;
    for (final c in await (_db.select(
      _db.creditosClientes,
    )..where((c) => c.ajusteId.isIn(ajustes) & c.excluidoEm.isNull())).get()) {
      await _gravarCredito(executorId, c, null);
    }
  }

  Future<void> _gravarCredito(
    String executorId,
    CreditoClienteRow c,
    String? ajusteId,
  ) async {
    await (_db.update(
      _db.creditosClientes,
    )..where((x) => x.id.equals(c.id))).write(
      CreditosClientesCompanion(
        ajusteId: Value(ajusteId),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(c.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabCredito,
      registroId: c.id,
      antes: {'ajusteId': c.ajusteId},
      depois: {'ajusteId': ajusteId},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }
}

/// Palavras que o banco acrescenta ao nome de quem pagou.
const _palavrasDoBanco = {
  ..._palavrasGenericas,
  'pix',
  'ted',
  'doc',
  'tef',
  'cred',
  'deb',
  'rec',
  'receb',
  'qrcode',
  'code',
  'conta',
  'corrente',
  'banco',
  'agencia',
  'cpf',
  'cnpj',
  'via',
  'ref',
  'transferencias',
  'interbancaria',
  'eletronica',
  'outra',
  'titularidade',
};

/// Palavras do extrato que podem ser o nome de uma pessoa ou empresa.
Set<String> _nomesDoExtrato(String s) => {
  for (final p in _semAcentoMin(s).split(RegExp(r'[^a-z0-9]+')))
    if (p.length >= 3 &&
        !RegExp(r'\d').hasMatch(p) &&
        !_palavrasDoBanco.contains(p) &&
        !_ligacoesDeNome.contains(p))
      p,
};

/// Identifica o pagador no texto do extrato: o CPF/CNPJ completo ou, sem
/// ele, o nome com pelo menos duas palavras. Nulo = não dá para reconhecer.
String? chaveDoPagador(String textoBanco) {
  final semPontos = textoBanco.replaceAll(RegExp(r'(?<=\d)[.\-/](?=\d)'), '');
  for (final m in RegExp(
    r'(?<!\d)(\d{14}|\d{11})(?!\d)',
  ).allMatches(semPontos)) {
    if (validarDocumento(m[1]) == null) return m[1];
  }
  final nomes = _nomesDoExtrato(textoBanco).toList()..sort();
  return nomes.length < 2 ? null : nomes.join(' ');
}
