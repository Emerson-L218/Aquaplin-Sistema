part of 'servico_financeiro.dart';

/// Totais de um mês para o gráfico mês a mês.
class MesFinanceiro {
  MesFinanceiro({
    required this.mes,
    required this.receitas,
    required this.despesas,
    required this.recebido,
    required this.pago,
  });

  final DateTime mes;

  /// Competência: o que pertence ao mês (pago ou não). Centavos.
  final int receitas;
  final int despesas;

  /// Caixa: o que entrou e saiu de fato no mês. Centavos.
  final int recebido;
  final int pago;

  int get resultado => receitas - despesas;
  int get saldoCaixa => recebido - pago;
}

/// Uma categoria no resumo por categoria.
class LinhaCategoria {
  LinhaCategoria({
    required this.categoria,
    required this.total,
    required this.quantidade,
    required this.anterior,
    required this.subcategorias,
  });

  final String categoria;

  /// Centavos no período escolhido (competência).
  final int total;

  /// Quantos lançamentos.
  final int quantidade;

  /// Total no período anterior de mesmo tamanho (para comparar).
  final int anterior;

  /// Subcategorias com o total de cada uma (maiores primeiro).
  final List<(String, int)> subcategorias;
}

/// Resumo por categoria de um período.
class ResumoCategorias {
  ResumoCategorias({
    required this.inicio,
    required this.fim,
    required this.receitas,
    required this.despesas,
  });

  final DateTime inicio;

  /// Exclusive.
  final DateTime fim;
  final List<LinhaCategoria> receitas;
  final List<LinhaCategoria> despesas;

  int get totalReceitas => receitas.fold(0, (s, l) => s + l.total);
  int get totalDespesas => despesas.fold(0, (s, l) => s + l.total);
}

/// Painel financeiro: gráfico mês a mês e resumo por categoria.
extension PainelFinanceiro on ServicoFinanceiro {
  /// Os [meses] meses até [ate] (inclusive), do mais antigo ao mais novo.
  /// Só lançamentos aprovados e não cancelados.
  Future<List<MesFinanceiro>> evolucaoMensal(
    String executorId,
    DateTime ate, {
    int meses = 12,
  }) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final fim = somarMeses(inicioDoMes(ate), 1, dia: 1);
    final ini = somarMeses(inicioDoMes(ate), -(meses - 1), dia: 1);
    final chaves = [for (var i = 0; i < meses; i++) somarMeses(ini, i, dia: 1)];
    final rec = {for (final m in chaves) m: 0};
    final desp = {for (final m in chaves) m: 0};
    final entrou = {for (final m in chaves) m: 0};
    final saiu = {for (final m in chaves) m: 0};
    final lancs = await _lancamentosValidos();
    final parcelas = await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.excluidoEm.isNull())).get();
    final porId = {for (final p in parcelas) p.id: p};
    for (final p in parcelas) {
      final l = lancs[p.lancamentoId];
      if (l == null) continue;
      if (p.competencia.isBefore(ini) || !p.competencia.isBefore(fim)) continue;
      final m = inicioDoMes(p.competencia);
      if (l.tipo == TipoLancamento.receita.codigo) {
        rec[m] = rec[m]! + p.valor;
      } else {
        desp[m] = desp[m]! + p.valor;
      }
    }
    for (final b in await (_db.select(
      _db.baixas,
    )..where((b) => b.estornadaEm.isNull() & b.excluidoEm.isNull())).get()) {
      if (b.data.isBefore(ini) || !b.data.isBefore(fim)) continue;
      final p = porId[b.parcelaId];
      final l = p == null ? null : lancs[p.lancamentoId];
      if (l == null) continue;
      final m = inicioDoMes(b.data);
      if (l.tipo == TipoLancamento.receita.codigo) {
        entrou[m] = entrou[m]! + b.valor;
      } else {
        saiu[m] = saiu[m]! + b.valor;
      }
    }
    return [
      for (final m in chaves)
        MesFinanceiro(
          mes: m,
          receitas: rec[m]!,
          despesas: desp[m]!,
          recebido: entrou[m]!,
          pago: saiu[m]!,
        ),
    ];
  }

  /// Receitas e despesas por categoria (e subcategoria) de [inicio] a
  /// [fim] (exclusive), pela competência, com o período anterior de mesmo
  /// tamanho para comparar.
  Future<ResumoCategorias> resumoPorCategoria(
    String executorId,
    DateTime inicio,
    DateTime fim,
  ) async {
    await _permissoes.exigir(executorId, P.financeiroVer);
    final meses = (fim.year - inicio.year) * 12 + fim.month - inicio.month;
    final antIni = somarMeses(inicio, -meses, dia: 1);
    final nomes = {
      for (final c in await _db.select(_db.categoriasFinanceiras).get())
        c.id: c.nome,
    };
    final lancs = await _lancamentosValidos();
    final parcelas = await (_db.select(
      _db.lancamentoParcelas,
    )..where((p) => p.excluidoEm.isNull())).get();
    final total = <String, int>{};
    final anterior = <String, int>{};
    final qtd = <String, Set<String>>{};
    final subs = <String, Map<String, int>>{};
    for (final p in parcelas) {
      final l = lancs[p.lancamentoId];
      if (l == null) continue;
      final chave = '${l.tipo}|${l.categoriaId}';
      if (!p.competencia.isBefore(antIni) && p.competencia.isBefore(inicio)) {
        anterior[chave] = (anterior[chave] ?? 0) + p.valor;
        continue;
      }
      if (p.competencia.isBefore(inicio) || !p.competencia.isBefore(fim)) {
        continue;
      }
      total[chave] = (total[chave] ?? 0) + p.valor;
      qtd.putIfAbsent(chave, () => {}).add(l.id);
      final sub = l.subcategoriaId == null
          ? '(sem subcategoria)'
          : nomes[l.subcategoriaId] ?? '—';
      final m = subs.putIfAbsent(chave, () => {});
      m[sub] = (m[sub] ?? 0) + p.valor;
    }
    List<LinhaCategoria> linhas(TipoLancamento tipo) {
      final r = <LinhaCategoria>[];
      for (final chave in {...total.keys, ...anterior.keys}) {
        final [t, cat] = chave.split('|');
        if (t != tipo.codigo) continue;
        final s = [
          for (final e in (subs[chave] ?? const <String, int>{}).entries)
            (e.key, e.value),
        ]..sort((a, b) => b.$2.compareTo(a.$2));
        r.add(
          LinhaCategoria(
            categoria: nomes[cat] ?? '—',
            total: total[chave] ?? 0,
            quantidade: qtd[chave]?.length ?? 0,
            anterior: anterior[chave] ?? 0,
            subcategorias: s.length == 1 && s.single.$1 == '(sem subcategoria)'
                ? const []
                : s,
          ),
        );
      }
      return r..sort((a, b) => b.total.compareTo(a.total));
    }

    return ResumoCategorias(
      inicio: inicio,
      fim: fim,
      receitas: linhas(TipoLancamento.receita),
      despesas: linhas(TipoLancamento.despesa),
    );
  }

  Future<Map<String, LancamentoRow>> _lancamentosValidos() async => {
    for (final l
        in await (_db.select(_db.lancamentos)..where(
              (t) =>
                  t.excluidoEm.isNull() &
                  t.canceladoEm.isNull() &
                  t.aprovacao.equals(AprovacaoLancamento.aprovado.codigo),
            ))
            .get())
      l.id: l,
  };
}
