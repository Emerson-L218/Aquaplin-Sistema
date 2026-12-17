part of 'servico_financeiro.dart';

/// Como olhar os valores: pelo mês a que pertencem (competência) ou pelo
/// dia em que o dinheiro entrou ou saiu de fato (caixa).
enum VisaoFinanceira {
  competencia('Competência (a que mês pertence)'),
  caixa('Caixa (quando entrou ou saiu de fato)');

  const VisaoFinanceira(this.nome);
  final String nome;
}

/// Um grupo com o total do período e o do período anterior.
class GrupoValor {
  GrupoValor({
    required this.nome,
    required this.valor,
    required this.anterior,
    required this.quantidade,
  });

  final String nome;

  /// Centavos no período.
  final int valor;

  /// Centavos no período anterior de mesmo tamanho.
  final int anterior;

  /// Quantos lançamentos.
  final int quantidade;

  /// Variação em relação ao anterior (`null` se o anterior é zero).
  double? get variacao => anterior == 0 ? null : (valor - anterior) / anterior;
}

/// Painel de entradas e saídas do período (pedido, item 10).
class EntradasSaidas {
  EntradasSaidas({
    required this.inicio,
    required this.fim,
    required this.visao,
    required this.entradas,
    required this.saidas,
    required this.porClassificacao,
    required this.aguardandoAprovacao,
    required this.quantidadeAguardando,
  });

  final DateTime inicio;

  /// Exclusive.
  final DateTime fim;
  final VisaoFinanceira visao;

  /// Mensalidades, serviços extras, orçamentos executados, vendas, outros.
  final List<GrupoValor> entradas;

  /// Custos diretos, custos indiretos, investimentos, despesas
  /// administrativas, compras, despesas dos técnicos, outras.
  final List<GrupoValor> saidas;

  /// Totais de despesa por classificação (direto, indireto, investimento).
  final Map<ClassificacaoDespesa, int> porClassificacao;

  /// Despesas do técnico ainda não aprovadas: ficam à parte, fora dos
  /// totais, mas sempre aparecem.
  final int aguardandoAprovacao;
  final int quantidadeAguardando;

  int get totalEntradas => entradas.fold(0, (s, g) => s + g.valor);
  int get totalSaidas => saidas.fold(0, (s, g) => s + g.valor);
  int get resultado => totalEntradas - totalSaidas;
  int get entradasAnterior => entradas.fold(0, (s, g) => s + g.anterior);
  int get saidasAnterior => saidas.fold(0, (s, g) => s + g.anterior);
  int get resultadoAnterior => entradasAnterior - saidasAnterior;
}

/// Agrupar despesas e receitas por...
enum AgrupamentoFinanceiro {
  categoria('Categoria'),
  tecnico('Técnico'),
  cliente('Cliente'),
  fornecedor('Fornecedor');

  const AgrupamentoFinanceiro(this.nome);
  final String nome;
}

/// Uma linha dos relatórios por técnico, cliente, fornecedor ou categoria.
class LinhaAgrupada {
  LinhaAgrupada({
    required this.nome,
    required this.receitas,
    required this.despesas,
    required this.quantidade,
    this.diretos = 0,
  });

  final String nome;
  final int receitas;
  final int despesas;

  /// Parte das despesas que é custo direto.
  final int diretos;
  final int quantidade;

  int get resultado => receitas - despesas;
}

/// Resultado de uma Ordem de Serviço no período.
class ResultadoOs {
  ResultadoOs({
    required this.servicoId,
    required this.numeroOs,
    required this.cliente,
    required this.data,
    required this.receitas,
    required this.custosDiretos,
    required this.outrosCustos,
  });

  final String servicoId;
  final String numeroOs;
  final String cliente;
  final DateTime data;
  final int receitas;
  final int custosDiretos;

  /// Indiretos e investimentos ligados à OS (fora do resultado).
  final int outrosCustos;

  int get resultado => receitas - custosDiretos;

  /// Margem sobre a receita (`null` sem receita).
  double? get margem => receitas == 0 ? null : resultado / receitas;
}

/// Parcelas em aberto de um mês (contas a pagar e a receber futuras).
class MesParcelas {
  MesParcelas({
    required this.mes,
    required this.aReceber,
    required this.aPagar,
    required this.aReceberParcelado,
    required this.aPagarParcelado,
    required this.quantidade,
  });

  final DateTime mes;
  final int aReceber;
  final int aPagar;

  /// Parte que vem de compras ou vendas parceladas (2× ou mais).
  final int aReceberParcelado;
  final int aPagarParcelado;
  final int quantidade;

  int get saldo => aReceber - aPagar;
}

/// Contas em aberto: as vencidas e as dos próximos meses.
class ParcelasFuturas {
  ParcelasFuturas({
    required this.vencidasReceber,
    required this.vencidasPagar,
    required this.meses,
  });

  /// Em aberto com vencimento antes de hoje.
  final int vencidasReceber;
  final int vencidasPagar;
  final List<MesParcelas> meses;

  int get totalReceber => meses.fold(0, (s, m) => s + m.aReceber);
  int get totalPagar => meses.fold(0, (s, m) => s + m.aPagar);
}

/// Um dia do fluxo de caixa (só o que entrou e saiu de fato).
class DiaCaixa {
  DiaCaixa({
    required this.dia,
    required this.entradas,
    required this.saidas,
    required this.saldo,
  });

  final DateTime dia;
  final int entradas;
  final int saidas;

  /// Saldo de todas as contas no fim do dia (registrado no sistema).
  final int saldo;
}

/// Fluxo de caixa do período: realizado dia a dia e, à parte, o previsto
/// (contas em aberto até o fim do período). Previsto nunca entra no
/// realizado.
class FluxoCaixa {
  FluxoCaixa({
    required this.inicio,
    required this.fim,
    required this.saldoInicial,
    required this.dias,
    required this.previstoEntradas,
    required this.previstoSaidas,
  });

  final DateTime inicio;

  /// Exclusive.
  final DateTime fim;
  final int saldoInicial;
  final List<DiaCaixa> dias;
  final int previstoEntradas;
  final int previstoSaidas;

  int get entradas => dias.fold(0, (s, d) => s + d.entradas);
  int get saidas => dias.fold(0, (s, d) => s + d.saidas);
  int get saldoFinal => saldoInicial + entradas - saidas;
  int get saldoPrevisto => saldoFinal + previstoEntradas - previstoSaidas;
}

/// Um valor de um lançamento dentro do período (parcela ou baixa).
class _Movimento {
  _Movimento(this.lancamento, this.valor, this.atual);
  final LancamentoRow lancamento;
  final int valor;

  /// `true` = período escolhido; `false` = período anterior.
  final bool atual;
}

/// Relatórios financeiros (Entrega F8): entradas e saídas, por OS,
/// técnico, cliente, fornecedor e categoria, parcelas futuras, fluxo de
/// caixa e comparativo de anos. Só lançamentos aprovados e não
/// cancelados; despesas aguardando aprovação aparecem à parte.
extension RelatoriosFinanceiros on ServicoFinanceiro {
  /// Painel de entradas e saídas de [inicio] a [fim] (exclusive).
  Future<EntradasSaidas> entradasESaidas(
    String executorId,
    DateTime inicio,
    DateTime fim, {
    VisaoFinanceira visao = VisaoFinanceira.competencia,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final nomesCat = await _nomesCategorias();
    final movs = await _movimentos(inicio, fim, visao, comAnterior: true);
    final entradas = <String, (int, int, Set<String>)>{
      for (final g in _gruposEntrada) g: (0, 0, <String>{}),
    };
    final saidas = <String, (int, int, Set<String>)>{
      for (final g in _gruposSaida) g: (0, 0, <String>{}),
    };
    final porClass = {for (final c in ClassificacaoDespesa.values) c: 0};
    for (final m in movs) {
      final l = m.lancamento;
      final receita = l.tipo == TipoLancamento.receita.codigo;
      final grupo = receita
          ? _grupoEntrada(l, nomesCat[l.categoriaId])
          : _grupoSaida(l, nomesCat[l.categoriaId]);
      final alvo = receita ? entradas : saidas;
      final (v, a, ids) = alvo[grupo]!;
      alvo[grupo] = m.atual
          ? (v + m.valor, a, ids..add(l.id))
          : (v, a + m.valor, ids);
      if (!receita && m.atual) {
        final c = ClassificacaoDespesa.doCodigo(l.classificacao);
        if (c != null) porClass[c] = porClass[c]! + m.valor;
      }
    }
    // Aguardando aprovação (só competência do período).
    var aguardando = 0;
    final idsAguardando = <String>{};
    final pend =
        await (_db.select(_db.lancamentos)..where(
              (t) =>
                  t.excluidoEm.isNull() &
                  t.canceladoEm.isNull() &
                  t.aprovacao.equals(AprovacaoLancamento.aguardando.codigo),
            ))
            .get();
    for (final l in pend) {
      for (final p in await _parcelas(l.id)) {
        if (!p.competencia.isBefore(inicio) && p.competencia.isBefore(fim)) {
          aguardando += p.valor;
          idsAguardando.add(l.id);
        }
      }
    }
    List<GrupoValor> lista(Map<String, (int, int, Set<String>)> m) => [
      for (final e in m.entries)
        GrupoValor(
          nome: e.key,
          valor: e.value.$1,
          anterior: e.value.$2,
          quantidade: e.value.$3.length,
        ),
    ];
    return EntradasSaidas(
      inicio: inicio,
      fim: fim,
      visao: visao,
      entradas: lista(entradas),
      saidas: lista(saidas),
      porClassificacao: porClass,
      aguardandoAprovacao: aguardando,
      quantidadeAguardando: idsAguardando.length,
    );
  }

  /// Receitas e despesas do período por técnico, cliente, fornecedor ou
  /// categoria (maiores despesas primeiro; no cliente, maiores receitas).
  Future<List<LinhaAgrupada>> agrupar(
    String executorId,
    DateTime inicio,
    DateTime fim,
    AgrupamentoFinanceiro por, {
    VisaoFinanceira visao = VisaoFinanceira.competencia,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final movs = await _movimentos(inicio, fim, visao);
    final nomesCat = await _nomesCategorias();
    final usuarios = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final clientes = {
      for (final c in await _db.select(_db.clientes).get()) c.id: c.nome,
    };
    final fornecedores = {
      for (final f in await _db.select(_db.fornecedores).get()) f.id: f.nome,
    };
    final servicos = await _servicosPorId(
      movs.map((m) => m.lancamento.servicoId).nonNulls.toSet(),
    );
    final rec = <String, int>{};
    final desp = <String, int>{};
    final dir = <String, int>{};
    final qtd = <String, Set<String>>{};
    for (final m in movs) {
      final l = m.lancamento;
      final s = l.servicoId == null ? null : servicos[l.servicoId];
      final nome = switch (por) {
        AgrupamentoFinanceiro.categoria => nomesCat[l.categoriaId] ?? '—',
        AgrupamentoFinanceiro.tecnico =>
          // O técnico da OS; sem OS, quem fez o gasto.
          usuarios[s?.tecnicoId ?? l.responsavelId] ?? '(sem técnico)',
        AgrupamentoFinanceiro.cliente =>
          clientes[l.clienteId ?? s?.clienteId] ?? '(sem cliente)',
        AgrupamentoFinanceiro.fornecedor =>
          fornecedores[l.fornecedorId] ?? '(sem fornecedor)',
      };
      if (l.tipo == TipoLancamento.receita.codigo) {
        rec[nome] = (rec[nome] ?? 0) + m.valor;
      } else {
        desp[nome] = (desp[nome] ?? 0) + m.valor;
        if (l.classificacao == ClassificacaoDespesa.direto.codigo) {
          dir[nome] = (dir[nome] ?? 0) + m.valor;
        }
      }
      qtd.putIfAbsent(nome, () => {}).add(l.id);
    }
    final linhas = [
      for (final n in {...rec.keys, ...desp.keys})
        LinhaAgrupada(
          nome: n,
          receitas: rec[n] ?? 0,
          despesas: desp[n] ?? 0,
          diretos: dir[n] ?? 0,
          quantidade: qtd[n]?.length ?? 0,
        ),
    ];
    // Técnico e fornecedor só fazem sentido nas despesas.
    if (por == AgrupamentoFinanceiro.tecnico ||
        por == AgrupamentoFinanceiro.fornecedor) {
      linhas.removeWhere((x) => x.despesas == 0);
    }
    return linhas..sort(
      (a, b) => por == AgrupamentoFinanceiro.cliente
          ? b.receitas.compareTo(a.receitas)
          : b.despesas.compareTo(a.despesas),
    );
  }

  /// Resultado de cada OS com receitas ou custos no período (pela
  /// competência), com a parte dos rateios. Maiores resultados primeiro.
  Future<List<ResultadoOs>> resultadoPorOs(
    String executorId,
    DateTime inicio,
    DateTime fim,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final movs = await _movimentos(inicio, fim, VisaoFinanceira.competencia);
    final rateios = <String, List<RateioOsRow>>{};
    for (final r in await (_db.select(
      _db.lancamentoRateios,
    )..where((r) => r.excluidoEm.isNull())).get()) {
      rateios.putIfAbsent(r.lancamentoId, () => []).add(r);
    }
    final rec = <String, int>{};
    final dir = <String, int>{};
    final outros = <String, int>{};
    for (final m in movs) {
      final l = m.lancamento;
      final partes = <(String, int)>[
        if (l.servicoId != null) (l.servicoId!, m.valor),
        if (l.servicoId == null)
          for (final r in rateios[l.id] ?? const <RateioOsRow>[])
            (
              r.servicoId,
              l.valorTotal == 0 ? 0 : m.valor * r.valor ~/ l.valorTotal,
            ),
      ];
      for (final (os, v) in partes) {
        if (l.tipo == TipoLancamento.receita.codigo) {
          rec[os] = (rec[os] ?? 0) + v;
        } else if (l.classificacao == ClassificacaoDespesa.direto.codigo) {
          dir[os] = (dir[os] ?? 0) + v;
        } else {
          outros[os] = (outros[os] ?? 0) + v;
        }
      }
    }
    final ids = {...rec.keys, ...dir.keys, ...outros.keys};
    final servicos = await _servicosPorId(ids);
    final clientes = {
      for (final c in await _db.select(_db.clientes).get()) c.id: c.nome,
    };
    final r = [
      for (final id in ids)
        if (servicos[id] case final s?)
          ResultadoOs(
            servicoId: id,
            numeroOs: formatarNumeroOs(s.numeroOs),
            cliente: clientes[s.clienteId] ?? '—',
            data: s.data,
            receitas: rec[id] ?? 0,
            custosDiretos: dir[id] ?? 0,
            outrosCustos: outros[id] ?? 0,
          ),
    ];
    return r..sort((a, b) => b.resultado.compareTo(a.resultado));
  }

  /// Contas em aberto: vencidas e as dos próximos [meses] meses, com a
  /// parte que vem de parcelamentos.
  Future<ParcelasFuturas> parcelasFuturas(
    String executorId, {
    int meses = 12,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final hoje = soData(_agora());
    final ini = inicioDoMes(hoje);
    final chaves = [for (var i = 0; i < meses; i++) somarMeses(ini, i, dia: 1)];
    final fim = somarMeses(ini, meses, dia: 1);
    final rec = {for (final m in chaves) m: 0};
    final pag = {for (final m in chaves) m: 0};
    final recP = {for (final m in chaves) m: 0};
    final pagP = {for (final m in chaves) m: 0};
    final qtd = {for (final m in chaves) m: 0};
    var vencRec = 0, vencPag = 0;
    final lancs = await _lancamentosValidos();
    for (final p in await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.excluidoEm.isNull())).get()) {
      final l = lancs[p.lancamentoId];
      if (l == null) continue;
      final aberto = p.valor - p.valorPago;
      if (aberto <= 0) continue;
      final receita = l.tipo == TipoLancamento.receita.codigo;
      if (p.vencimento.isBefore(hoje)) {
        if (receita) {
          vencRec += aberto;
        } else {
          vencPag += aberto;
        }
        continue;
      }
      if (!p.vencimento.isBefore(fim)) continue;
      final m = inicioDoMes(p.vencimento);
      final parcelado = p.totalParcelas > 1;
      if (receita) {
        rec[m] = rec[m]! + aberto;
        if (parcelado) recP[m] = recP[m]! + aberto;
      } else {
        pag[m] = pag[m]! + aberto;
        if (parcelado) pagP[m] = pagP[m]! + aberto;
      }
      qtd[m] = qtd[m]! + 1;
    }
    return ParcelasFuturas(
      vencidasReceber: vencRec,
      vencidasPagar: vencPag,
      meses: [
        for (final m in chaves)
          MesParcelas(
            mes: m,
            aReceber: rec[m]!,
            aPagar: pag[m]!,
            aReceberParcelado: recP[m]!,
            aPagarParcelado: pagP[m]!,
            quantidade: qtd[m]!,
          ),
      ],
    );
  }

  /// Fluxo de caixa de [inicio] a [fim] (exclusive): entradas e saídas
  /// registradas, dia a dia, com o saldo de todas as contas. O previsto
  /// (contas em aberto com vencimento de hoje até o fim) vem à parte.
  Future<FluxoCaixa> fluxoDeCaixa(
    String executorId,
    DateTime inicio,
    DateTime fim,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final contas = await (_db.select(
      _db.contasFinanceiras,
    )..where((c) => c.excluidoEm.isNull())).get();
    final porConta = {for (final c in contas) c.id: c};
    final lancs = await _lancamentosValidos();
    final parcelas = {
      for (final p in await (_db.select(
        _db.lancamentoParcelas,
      )..where((p) => p.excluidoEm.isNull())).get())
        p.id: p,
    };
    // Saldo inicial: saldos iniciais das contas (definidos antes do início)
    // e tudo o que entrou e saiu antes do início.
    var saldoInicial = 0;
    for (final c in contas) {
      if (c.saldoInicialEm == null || c.saldoInicialEm!.isBefore(fim)) {
        saldoInicial += c.saldoInicial;
      }
    }
    final ent = <DateTime, int>{};
    final sai = <DateTime, int>{};
    for (final b in await (_db.select(
      _db.baixas,
    )..where((b) => b.estornadaEm.isNull() & b.excluidoEm.isNull())).get()) {
      final p = parcelas[b.parcelaId];
      final l = p == null ? null : lancs[p.lancamentoId];
      if (l == null) continue;
      final conta = b.contaId == null ? null : porConta[b.contaId];
      if (conta?.saldoInicialEm != null &&
          b.data.isBefore(conta!.saldoInicialEm!)) {
        continue; // já está no saldo inicial da conta
      }
      final entrada = l.tipo == TipoLancamento.receita.codigo;
      final v = entrada ? b.valor : -b.valor;
      if (b.data.isBefore(inicio)) {
        saldoInicial += v;
        continue;
      }
      if (!b.data.isBefore(fim)) continue;
      final d = soData(b.data);
      if (entrada) {
        ent[d] = (ent[d] ?? 0) + b.valor;
      } else {
        sai[d] = (sai[d] ?? 0) + b.valor;
      }
    }
    final dias = {...ent.keys, ...sai.keys}.toList()..sort();
    var saldo = saldoInicial;
    final linhas = <DiaCaixa>[];
    for (final d in dias) {
      saldo += (ent[d] ?? 0) - (sai[d] ?? 0);
      linhas.add(
        DiaCaixa(
          dia: d,
          entradas: ent[d] ?? 0,
          saidas: sai[d] ?? 0,
          saldo: saldo,
        ),
      );
    }
    final hoje = soData(_agora());
    var prevEnt = 0, prevSai = 0;
    for (final p in parcelas.values) {
      final l = lancs[p.lancamentoId];
      if (l == null) continue;
      final aberto = p.valor - p.valorPago;
      if (aberto <= 0) continue;
      if (p.vencimento.isBefore(hoje) || !p.vencimento.isBefore(fim)) continue;
      if (l.tipo == TipoLancamento.receita.codigo) {
        prevEnt += aberto;
      } else {
        prevSai += aberto;
      }
    }
    return FluxoCaixa(
      inicio: inicio,
      fim: fim,
      saldoInicial: saldoInicial,
      dias: linhas,
      previstoEntradas: prevEnt,
      previstoSaidas: prevSai,
    );
  }

  /// Os 12 meses de [ano] e os 12 do ano anterior, para comparar.
  Future<(List<MesFinanceiro>, List<MesFinanceiro>)> comparativoAnual(
    String executorId,
    int ano,
  ) async {
    final todos = await evolucaoMensal(
      executorId,
      DateTime(ano, 12),
      meses: 24,
    );
    return (todos.sublist(12), todos.sublist(0, 12));
  }

  // ---------------------------------------------------------------------
  // Internos
  // ---------------------------------------------------------------------

  static const _gruposEntrada = [
    'Mensalidades',
    'Serviços extras',
    'Orçamentos executados',
    'Vendas',
    'Outros recebimentos',
  ];

  static const _gruposSaida = [
    'Custos diretos',
    'Custos indiretos',
    'Investimentos',
    'Despesas administrativas',
    'Compras',
    'Despesas dos técnicos',
    'Outras despesas',
  ];

  String _grupoEntrada(LancamentoRow l, String? categoria) {
    final cat = normalizarTexto(categoria ?? '');
    if (l.origem == OrigemLancamento.mensalidade.codigo ||
        cat == normalizarTexto(categoriaMensalidades)) {
      return 'Mensalidades';
    }
    if (l.origem == OrigemLancamento.orcamento.codigo ||
        cat == 'orcamentos aprovados') {
      return 'Orçamentos executados';
    }
    if (cat.startsWith('venda')) return 'Vendas';
    if (l.servicoId != null ||
        cat == 'servicos extras' ||
        cat == 'instalacoes' ||
        cat == 'manutencoes') {
      return 'Serviços extras';
    }
    return 'Outros recebimentos';
  }

  /// Cada despesa entra em um grupo só (para os totais baterem): primeiro
  /// pela origem (técnico, compra), depois pela categoria administrativa
  /// e, por fim, pela classificação.
  String _grupoSaida(LancamentoRow l, String? categoria) {
    if (l.origem == OrigemLancamento.tecnico.codigo) {
      return 'Despesas dos técnicos';
    }
    if (l.origem == OrigemLancamento.compra.codigo) return 'Compras';
    final cat = normalizarTexto(categoria ?? '');
    if (cat == 'despesas administrativas') return 'Despesas administrativas';
    return switch (ClassificacaoDespesa.doCodigo(l.classificacao)) {
      ClassificacaoDespesa.direto => 'Custos diretos',
      ClassificacaoDespesa.indireto => 'Custos indiretos',
      ClassificacaoDespesa.investimento => 'Investimentos',
      null => 'Outras despesas',
    };
  }

  Future<Map<String, String>> _nomesCategorias() async => {
    for (final c in await _db.select(_db.categoriasFinanceiras).get())
      c.id: c.nome,
  };

  Future<Map<String, ServicoRow>> _servicosPorId(Set<String> ids) async =>
      ids.isEmpty
      ? const {}
      : {
          for (final s in await (_db.select(
            _db.servicos,
          )..where((t) => t.id.isIn(ids))).get())
            s.id: s,
        };

  /// Valores do período: parcelas pela competência ou baixas pela data.
  /// Com [comAnterior], também o período anterior de mesmo tamanho.
  Future<List<_Movimento>> _movimentos(
    DateTime inicio,
    DateTime fim,
    VisaoFinanceira visao, {
    bool comAnterior = false,
  }) async {
    final dias = fim.difference(inicio).inDays;
    final meses = (fim.year - inicio.year) * 12 + fim.month - inicio.month;
    // Períodos de meses inteiros comparam com os meses anteriores; os
    // demais, com o mesmo número de dias antes.
    final antIni = inicio.day == 1 && fim.day == 1 && meses > 0
        ? somarMeses(inicio, -meses, dia: 1)
        : inicio.subtract(Duration(days: dias));
    final lancs = await _lancamentosValidos();
    final r = <_Movimento>[];
    void adicionar(LancamentoRow l, DateTime quando, int valor) {
      if (!quando.isBefore(inicio) && quando.isBefore(fim)) {
        r.add(_Movimento(l, valor, true));
      } else if (comAnterior &&
          !quando.isBefore(antIni) &&
          quando.isBefore(inicio)) {
        r.add(_Movimento(l, valor, false));
      }
    }

    final parcelas = await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.excluidoEm.isNull())).get();
    if (visao == VisaoFinanceira.competencia) {
      for (final p in parcelas) {
        final l = lancs[p.lancamentoId];
        if (l != null) adicionar(l, p.competencia, p.valor);
      }
      return r;
    }
    final porId = {for (final p in parcelas) p.id: p};
    for (final b in await (_db.select(
      _db.baixas,
    )..where((b) => b.estornadaEm.isNull() & b.excluidoEm.isNull())).get()) {
      final p = porId[b.parcelaId];
      final l = p == null ? null : lancs[p.lancamentoId];
      if (l != null) adicionar(l, b.data, b.valor);
    }
    return r;
  }
}

/// Texto de planilha (CSV com ";", como o Excel em português abre) para
/// exportar qualquer relatório.
String csvRelatorio(List<List<Object?>> linhas) {
  String celula(Object? v) {
    final t = switch (v) {
      null => '',
      final double d => d.toStringAsFixed(2).replaceAll('.', ','),
      _ => '$v',
    };
    return t.contains(RegExp(r'[;"\n]')) ? '"${t.replaceAll('"', '""')}"' : t;
  }

  return [for (final l in linhas) l.map(celula).join(';')].join('\r\n');
}

/// Centavos como número de planilha ("1234,56").
double reaisDePlanilha(int centavos) => centavos / 100;
