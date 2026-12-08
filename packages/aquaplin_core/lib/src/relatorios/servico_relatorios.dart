import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../banco/banco.dart';
import '../clientes/servico_clientes.dart' show formatarCodigoCliente;
import '../estoque/servico_estoque.dart';
import '../produtos/servico_produtos.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_permissoes.dart';

/// Mês do calendário (ano e mês).
class Mes implements Comparable<Mes> {
  const Mes(this.ano, this.mes);

  factory Mes.de(DateTime d) => Mes(d.year, d.month);

  final int ano;
  final int mes;

  DateTime get inicio => DateTime(ano, mes);
  DateTime get fim => DateTime(ano, mes + 1);
  Mes somar(int meses) {
    final d = DateTime(ano, mes + meses);
    return Mes(d.year, d.month);
  }

  @override
  int compareTo(Mes other) =>
      ano != other.ano ? ano - other.ano : mes - other.mes;

  @override
  bool operator ==(Object other) =>
      other is Mes && other.ano == ano && other.mes == mes;

  @override
  int get hashCode => ano * 12 + mes;

  static const _nomes = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];

  /// Ex.: "dez/2026".
  String get rotulo => '${_nomes[mes - 1]}/$ano';

  @override
  String toString() => rotulo;
}

/// Períodos do comparativo (documento, item 9.6).
enum PeriodoComparacao {
  mesAtual('Mês atual', 'mês anterior', 1),
  tresMeses('Últimos 3 meses', '3 meses anteriores', 3),
  seisMeses('Últimos 6 meses', '6 meses anteriores', 6),
  anual('Últimos 12 meses', '12 meses anteriores', 12);

  const PeriodoComparacao(this.nome, this.nomeAnterior, this.meses);
  final String nome;
  final String nomeAnterior;
  final int meses;
}

/// Uma linha do comparativo. Sem dados suficientes, [anterior] (e o que
/// depende dele) fica nulo: nada de comparação inventada.
class Comparacao {
  Comparacao({
    required this.periodo,
    required this.inicio,
    required this.atual,
    required this.anterior,
    required this.mediaMensal,
  });

  final PeriodoComparacao periodo;
  final DateTime inicio;

  /// Consumo no período (nulo se o período começa antes dos dados).
  final double? atual;

  /// Consumo no período anterior, de mesmo tamanho.
  final double? anterior;

  /// Média mensal no período.
  final double? mediaMensal;

  double? get diferenca {
    final a = atual, b = anterior;
    if (a == null || b == null) return null;
    return _r(a - b);
  }

  /// Aumento (positivo) ou redução (negativo) em %. Nulo se o anterior é 0.
  double? get percentual {
    final a = atual, b = anterior;
    if (a == null || b == null || b == 0) return null;
    return _r((a - b) / b * 100);
  }
}

/// Consumo (aplicações confirmadas) de um produto.
class ConsumoProduto {
  ConsumoProduto({
    required this.produto,
    required this.mensal,
    required this.inicioDados,
    required this.hoje,
  });

  final ProdutoComCategoria produto;

  /// Consumo dos últimos 12 meses (inclui o mês atual), do mais antigo ao
  /// mais recente. Meses antes do início dos dados ficam de fora.
  final Map<Mes, double> mensal;

  /// Data do primeiro registro de estoque deste produto no escopo.
  final DateTime inicioDados;
  final DateTime hoje;

  String get unidade => produto.produto.unidadeMedida ?? '';

  double get total12Meses => _r(mensal.values.fold(0.0, (t, v) => t + v));

  /// Meses inteiros com dados: sem o mês atual (ainda não acabou) e sem o
  /// mês em que os registros começaram, se começaram depois do dia 1.
  List<MapEntry<Mes, double>> get mesesCompletos {
    final dia = DateTime(inicioDados.year, inicioDados.month, inicioDados.day);
    return [
      for (final e in mensal.entries)
        if (e.key != Mes.de(hoje) && !e.key.inicio.isBefore(dia)) e,
    ];
  }

  /// Média mensal real dos meses completos; nula sem pelo menos 1 mês.
  double? get mediaMensal {
    final m = mesesCompletos;
    if (m.isEmpty) return null;
    return _r(m.fold(0.0, (t, e) => t + e.value) / m.length);
  }

  MapEntry<Mes, double>? get mesMaior {
    final m = mesesCompletos;
    if (m.length < 2) return null;
    return m.reduce((a, b) => b.value > a.value ? b : a);
  }

  MapEntry<Mes, double>? get mesMenor {
    final m = mesesCompletos;
    if (m.length < 2) return null;
    return m.reduce((a, b) => b.value < a.value ? b : a);
  }

  /// Variação do consumo entre os meses (coeficiente de variação, em %).
  /// Nula com menos de 3 meses completos ou média zero.
  double? get variacao {
    final m = mesesCompletos.map((e) => e.value).toList();
    if (m.length < 3) return null;
    final media = m.reduce((a, b) => a + b) / m.length;
    if (media <= 0) return null;
    final dp = math.sqrt(
      m.fold(0.0, (t, v) => t + (v - media) * (v - media)) / m.length,
    );
    return _r(dp / media * 100);
  }
}

/// Produto de um cliente que precisa de reposição.
class ReposicaoNecessaria {
  ReposicaoNecessaria(this.clienteId, this.clienteNome, this.linha);

  final String clienteId;
  final String clienteNome;
  final LinhaEstoque linha;
}

/// Relatório de consumo (documento, item 9.7).
class RelatorioConsumo {
  RelatorioConsumo({
    required this.produtos,
    required this.reposicoes,
    required this.meses,
    required this.hoje,
  });

  /// Produtos com consumo nos últimos 12 meses, do mais ao menos consumido
  /// (pela média mensal; cada um na própria unidade).
  final List<ConsumoProduto> produtos;
  final List<ReposicaoNecessaria> reposicoes;

  /// Os 12 meses do relatório, do mais antigo ao atual.
  final List<Mes> meses;
  final DateTime hoje;

  /// Produtos com maior variação de consumo entre os meses.
  List<ConsumoProduto> get maiorVariacao =>
      produtos.where((p) => p.variacao != null).toList()
        ..sort((a, b) => b.variacao!.compareTo(a.variacao!));
}

/// Relatórios, comparativos e detalhes de consumo. Só para quem tem a
/// permissão restrita [P.relatoriosConsumo] (nesta etapa, o administrador).
class ServicoRelatorios {
  ServicoRelatorios(this._db, {DateTime Function()? relogio})
    : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final DateTime Function() _agora;

  late final _permissoes = ServicoPermissoes(_db);
  late final _estoque = ServicoEstoque(_db, relogio: _agora);

  /// Comparativo de consumo de um produto (de um cliente ou de todos).
  Future<List<Comparacao>> comparativo(
    String executorId,
    String produtoId, {
    String? clienteId,
  }) async {
    await _permissoes.exigir(executorId, P.relatoriosConsumo);
    final hoje = _agora();
    final inicio = await _inicioDados(
      produtoId: produtoId,
      clienteId: clienteId,
    );
    final aplic = await _aplicacoes(produtoId: produtoId, clienteId: clienteId);
    final atual = Mes.de(hoje);
    return [
      for (final p in PeriodoComparacao.values)
        _comparar(p, atual, inicio, aplic, hoje),
    ];
  }

  /// Relatório de consumo dos últimos 12 meses, de um cliente ou de todos.
  Future<RelatorioConsumo> consumo(
    String executorId, {
    String? clienteId,
  }) async {
    await _permissoes.exigir(executorId, P.relatoriosConsumo);
    final hoje = _agora();
    final atual = Mes.de(hoje);
    final meses = [for (var i = 11; i >= 0; i--) atual.somar(-i)];
    final aplic = await _aplicacoes(
      clienteId: clienteId,
      desde: meses.first.inicio,
    );
    final porProduto = <String, List<MovimentacaoEstoqueRow>>{};
    for (final a in aplic) {
      porProduto.putIfAbsent(a.produtoId, () => []).add(a);
    }
    final produtos = <ConsumoProduto>[];
    for (final MapEntry(key: pid, value: lista) in porProduto.entries) {
      final inicio =
          await _inicioDados(produtoId: pid, clienteId: clienteId) ?? hoje;
      final mensal = <Mes, double>{
        for (final m in meses)
          if (m.fim.isAfter(inicio)) m: 0.0,
      };
      for (final a in lista) {
        final m = Mes.de(a.data);
        mensal[m] = _r((mensal[m] ?? 0) + a.quantidade);
      }
      produtos.add(
        ConsumoProduto(
          produto: await _produto(pid),
          mensal: Map.fromEntries(
            mensal.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
          ),
          inicioDados: inicio,
          hoje: hoje,
        ),
      );
    }
    produtos.sort((a, b) {
      final ma = a.mediaMensal ?? a.total12Meses;
      final mb = b.mediaMensal ?? b.total12Meses;
      return mb.compareTo(ma);
    });
    return RelatorioConsumo(
      produtos: produtos,
      reposicoes: await _reposicoes(executorId, clienteId),
      meses: meses,
      hoje: hoje,
    );
  }

  /// Clientes que têm algum registro de estoque (para o filtro).
  Future<List<(String, String)>> clientesComEstoque(String executorId) async {
    await _permissoes.exigir(executorId, P.relatoriosConsumo);
    final linhas =
        await (_db.select(_db.clientes)
              ..where(
                (c) =>
                    c.excluidoEm.isNull() &
                    c.id.isInQuery(
                      _db.selectOnly(_db.lotesEstoque)
                        ..addColumns([_db.lotesEstoque.clienteId]),
                    ),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.nome)]))
            .get();
    return [
      for (final c in linhas)
        (c.id, '${formatarCodigoCliente(c.codigo)} – ${c.nome}'),
    ];
  }

  // -------------------------------------------------------------------------

  Comparacao _comparar(
    PeriodoComparacao p,
    Mes atual,
    DateTime? inicioDados,
    List<MovimentacaoEstoqueRow> aplic,
    DateTime hoje,
  ) {
    final inicio = atual.somar(-(p.meses - 1)).inicio;
    final fim = atual.fim;
    final inicioAnterior = atual.somar(-(2 * p.meses - 1)).inicio;
    double soma(DateTime de, DateTime ate) => _r(
      aplic
          .where((a) => !a.data.isBefore(de) && a.data.isBefore(ate))
          .fold(0.0, (t, a) => t + a.quantidade),
    );
    // Só compara quando os dados cobrem o período inteiro.
    final temAtual = inicioDados != null && !inicioDados.isAfter(inicio);
    final temAnterior =
        inicioDados != null && !inicioDados.isAfter(inicioAnterior);
    final atualQ = temAtual ? soma(inicio, fim) : null;
    return Comparacao(
      periodo: p,
      inicio: inicio,
      atual: atualQ,
      anterior: temAnterior ? soma(inicioAnterior, inicio) : null,
      mediaMensal: atualQ == null ? null : _r(atualQ / p.meses),
    );
  }

  Future<List<MovimentacaoEstoqueRow>> _aplicacoes({
    String? produtoId,
    String? clienteId,
    DateTime? desde,
  }) =>
      (_db.select(_db.movimentacoesEstoque)..where(
            (m) =>
                m.tipo.equals('SAIDA') &
                m.situacao.equals('CONFIRMADA') &
                m.motivo.equals(MotivoMovimentacao.aplicacao.codigo) &
                (produtoId == null
                    ? const Constant(true)
                    : m.produtoId.equals(produtoId)) &
                (clienteId == null
                    ? const Constant(true)
                    : m.clienteId.equals(clienteId)) &
                (desde == null
                    ? const Constant(true)
                    : m.data.isBiggerOrEqualValue(desde)),
          ))
          .get();

  /// Primeiro registro (entrada ou saída) do produto no escopo.
  Future<DateTime?> _inicioDados({
    required String produtoId,
    String? clienteId,
  }) async {
    final lotes =
        await (_db.select(_db.lotesEstoque)..where(
              (l) =>
                  l.produtoId.equals(produtoId) &
                  (clienteId == null
                      ? const Constant(true)
                      : l.clienteId.equals(clienteId)),
            ))
            .get();
    final saidas = await _aplicacoes(
      produtoId: produtoId,
      clienteId: clienteId,
    );
    final datas = [
      ...lotes.map((l) => l.dataEntrada),
      ...saidas.map((s) => s.data),
    ]..sort();
    return datas.firstOrNull;
  }

  Future<List<ReposicaoNecessaria>> _reposicoes(
    String executorId,
    String? clienteId,
  ) async {
    final clientes = clienteId == null
        ? await (_db.select(
            _db.clientes,
          )..where((c) => c.excluidoEm.isNull() & c.arquivadoEm.isNull())).get()
        : await (_db.select(
            _db.clientes,
          )..where((c) => c.id.equals(clienteId))).get();
    final r = <ReposicaoNecessaria>[];
    for (final c in clientes) {
      for (final l in await _estoque.estoqueDoCliente(executorId, c.id)) {
        final s = l.situacao;
        final precisa =
            s == SituacaoEstoque.repor ||
            s == SituacaoEstoque.abaixoMinimo ||
            (s == SituacaoEstoque.semEstoque && l.saidas > 0);
        if (precisa) r.add(ReposicaoNecessaria(c.id, c.nome, l));
      }
    }
    r.sort((a, b) {
      final ma = a.linha.saldoEmMeses ?? -1;
      final mb = b.linha.saldoEmMeses ?? -1;
      return ma.compareTo(mb);
    });
    return r;
  }

  Future<ProdutoComCategoria> _produto(String id) async {
    final p = await (_db.select(
      _db.produtos,
    )..where((t) => t.id.equals(id))).getSingle();
    final c = await (_db.select(
      _db.categoriasProduto,
    )..where((t) => t.id.equals(p.categoriaId))).getSingle();
    return ProdutoComCategoria(p, c);
  }
}

double _r(double v) => (v * 1000).roundToDouble() / 1000;
