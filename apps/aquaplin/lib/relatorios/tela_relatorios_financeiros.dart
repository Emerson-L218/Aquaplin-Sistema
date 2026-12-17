import 'dart:convert';
import 'dart:typed_data';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Salva a planilha (janela "Salvar como"). Devolve onde ficou, ou `null`
/// se cancelou. Os testes substituem.
final salvarPlanilhaProvider =
    Provider<Future<String?> Function(String nome, String csv)>(
      (ref) => (nome, csv) async {
        // BOM: o Excel abre os acentos certos.
        final bytes = Uint8List.fromList([
          0xEF,
          0xBB,
          0xBF,
          ...utf8.encode(csv),
        ]);
        final uri = await FilePicker.saveFile(
          dialogTitle: 'Salvar a planilha',
          fileName: nome,
          bytes: bytes,
          mimeType: 'text/csv',
        );
        return uri?.toFilePath();
      },
    );

/// Períodos prontos.
enum PeriodoRelatorio {
  mes('Mês'),
  trimestre('Trimestre'),
  ano('Ano');

  const PeriodoRelatorio(this.nome);
  final String nome;
}

/// As abas do relatório.
enum AbaRelatorio {
  entradasSaidas('Entradas e saídas'),
  porOs('Por OS'),
  tecnico('Por técnico'),
  cliente('Por cliente'),
  fornecedor('Por fornecedor'),
  categoria('Por categoria'),
  parcelas('Parcelas futuras'),
  caixa('Fluxo de caixa'),
  anos('Comparar anos');

  const AbaRelatorio(this.nome);
  final String nome;

  AgrupamentoFinanceiro? get agrupamento => switch (this) {
    tecnico => AgrupamentoFinanceiro.tecnico,
    cliente => AgrupamentoFinanceiro.cliente,
    fornecedor => AgrupamentoFinanceiro.fornecedor,
    categoria => AgrupamentoFinanceiro.categoria,
    _ => null,
  };
}

/// Relatórios › Financeiro (Entrega F8): entradas e saídas, resultado por
/// OS, por técnico, cliente, fornecedor e categoria, parcelas futuras,
/// fluxo de caixa e comparação de anos. Tudo pode virar planilha.
class TelaRelatoriosFinanceiros extends ConsumerStatefulWidget {
  const TelaRelatoriosFinanceiros({super.key});

  @override
  ConsumerState<TelaRelatoriosFinanceiros> createState() =>
      _TelaRelatoriosFinanceirosState();
}

class _TelaRelatoriosFinanceirosState
    extends ConsumerState<TelaRelatoriosFinanceiros> {
  AbaRelatorio _aba = AbaRelatorio.entradasSaidas;
  PeriodoRelatorio _periodo = PeriodoRelatorio.mes;
  DateTime _base = inicioDoMes(DateTime.now());
  VisaoFinanceira _visao = VisaoFinanceira.competencia;
  bool _carregando = false;
  Object? _erro;
  int _versaoCarregada = -1;

  EntradasSaidas? _es;
  List<SaldoConferido> _saldos = const [];
  List<ResultadoOs> _os = const [];
  List<LinhaAgrupada> _grupos = const [];
  ParcelasFuturas? _parcelas;
  FluxoCaixa? _fluxo;
  (List<MesFinanceiro>, List<MesFinanceiro>)? _anos;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  DateTime get _inicio => switch (_periodo) {
    PeriodoRelatorio.mes => _base,
    PeriodoRelatorio.trimestre => DateTime(
      _base.year,
      ((_base.month - 1) ~/ 3) * 3 + 1,
    ),
    PeriodoRelatorio.ano => DateTime(_base.year),
  };

  DateTime get _fim => somarMeses(_inicio, switch (_periodo) {
    PeriodoRelatorio.mes => 1,
    PeriodoRelatorio.trimestre => 3,
    PeriodoRelatorio.ano => 12,
  }, dia: 1);

  String get _rotuloPeriodo => switch (_periodo) {
    PeriodoRelatorio.mes => mesAno(_inicio),
    PeriodoRelatorio.trimestre =>
      '${(_inicio.month - 1) ~/ 3 + 1}º trimestre de ${_inicio.year}',
    PeriodoRelatorio.ano => '${_inicio.year}',
  };

  void _andar(int passos) {
    setState(() {
      _base = somarMeses(
        _inicio,
        passos *
            switch (_periodo) {
              PeriodoRelatorio.mes => 1,
              PeriodoRelatorio.trimestre => 3,
              PeriodoRelatorio.ano => 12,
            },
        dia: 1,
      );
    });
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    try {
      final ini = _inicio;
      final fim = _fim;
      switch (_aba) {
        case AbaRelatorio.entradasSaidas:
          _es = await _fin.entradasESaidas(_u, ini, fim, visao: _visao);
          _saldos = await _fin.saldosConferidos(_u);
        case AbaRelatorio.porOs:
          _os = await _fin.resultadoPorOs(_u, ini, fim);
        case AbaRelatorio.tecnico ||
            AbaRelatorio.cliente ||
            AbaRelatorio.fornecedor ||
            AbaRelatorio.categoria:
          _grupos = await _fin.agrupar(
            _u,
            ini,
            fim,
            _aba.agrupamento!,
            visao: _visao,
          );
        case AbaRelatorio.parcelas:
          _parcelas = await _fin.parcelasFuturas(_u);
        case AbaRelatorio.caixa:
          _fluxo = await _fin.fluxoDeCaixa(_u, ini, fim);
        case AbaRelatorio.anos:
          _anos = await _fin.comparativoAnual(_u, _inicio.year);
      }
      if (mounted) {
        setState(() {
          _erro = null;
          _carregando = false;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _erro = e;
          _carregando = false;
        });
      }
    }
  }

  // ---------------------------------------------------------------------
  // Planilha
  // ---------------------------------------------------------------------

  List<List<Object?>> _linhasPlanilha() {
    double r(int c) => reaisDePlanilha(c);
    switch (_aba) {
      case AbaRelatorio.entradasSaidas:
        final es = _es!;
        return [
          ['Entradas e saídas', _rotuloPeriodo, _visao.nome],
          ['Grupo', 'Tipo', 'Valor (R\$)', 'Período anterior (R\$)'],
          for (final g in es.entradas)
            [g.nome, 'Entrada', r(g.valor), r(g.anterior)],
          for (final g in es.saidas)
            [g.nome, 'Saída', r(g.valor), r(g.anterior)],
          [
            'Total de entradas',
            '',
            r(es.totalEntradas),
            r(es.entradasAnterior),
          ],
          ['Total de saídas', '', r(es.totalSaidas), r(es.saidasAnterior)],
          ['Resultado', '', r(es.resultado), r(es.resultadoAnterior)],
          [
            'Aguardando aprovação (fora dos totais)',
            '',
            r(es.aguardandoAprovacao),
            null,
          ],
        ];
      case AbaRelatorio.porOs:
        return [
          ['Resultado por OS', _rotuloPeriodo],
          [
            'OS',
            'Cliente',
            'Data',
            'Receitas (R\$)',
            'Custos diretos (R\$)',
            'Resultado (R\$)',
            'Outros custos (R\$)',
          ],
          for (final o in _os)
            [
              o.numeroOs,
              o.cliente,
              formatarData(o.data),
              r(o.receitas),
              r(o.custosDiretos),
              r(o.resultado),
              r(o.outrosCustos),
            ],
        ];
      case AbaRelatorio.tecnico ||
          AbaRelatorio.cliente ||
          AbaRelatorio.fornecedor ||
          AbaRelatorio.categoria:
        return [
          [_aba.nome, _rotuloPeriodo, _visao.nome],
          [
            _aba.agrupamento!.nome,
            'Receitas (R\$)',
            'Despesas (R\$)',
            'Custos diretos (R\$)',
            'Resultado (R\$)',
            'Lançamentos',
          ],
          for (final l in _grupos)
            [
              l.nome,
              r(l.receitas),
              r(l.despesas),
              r(l.diretos),
              r(l.resultado),
              l.quantidade,
            ],
        ];
      case AbaRelatorio.parcelas:
        final p = _parcelas!;
        return [
          ['Parcelas futuras (em aberto)'],
          [
            'Mês',
            'A receber (R\$)',
            'A pagar (R\$)',
            'Saldo (R\$)',
            'A receber parcelado (R\$)',
            'A pagar parcelado (R\$)',
          ],
          [
            'Vencidas',
            r(p.vencidasReceber),
            r(p.vencidasPagar),
            null,
            null,
            null,
          ],
          for (final m in p.meses)
            [
              mesAno(m.mes),
              r(m.aReceber),
              r(m.aPagar),
              r(m.saldo),
              r(m.aReceberParcelado),
              r(m.aPagarParcelado),
            ],
        ];
      case AbaRelatorio.caixa:
        final f = _fluxo!;
        return [
          ['Fluxo de caixa', _rotuloPeriodo],
          ['Dia', 'Entradas (R\$)', 'Saídas (R\$)', 'Saldo (R\$)'],
          ['Saldo inicial', null, null, r(f.saldoInicial)],
          for (final d in f.dias)
            [formatarData(d.dia), r(d.entradas), r(d.saidas), r(d.saldo)],
          [
            'Previsto (em aberto)',
            r(f.previstoEntradas),
            r(f.previstoSaidas),
            r(f.saldoPrevisto),
          ],
        ];
      case AbaRelatorio.anos:
        final (atual, anterior) = _anos!;
        return [
          ['Comparar anos', '${_inicio.year} × ${_inicio.year - 1}'],
          [
            'Mês',
            'Receitas ${_inicio.year} (R\$)',
            'Receitas ${_inicio.year - 1} (R\$)',
            'Despesas ${_inicio.year} (R\$)',
            'Despesas ${_inicio.year - 1} (R\$)',
            'Resultado ${_inicio.year} (R\$)',
            'Resultado ${_inicio.year - 1} (R\$)',
          ],
          for (var i = 0; i < 12; i++)
            [
              _nomesMeses[i],
              r(atual[i].receitas),
              r(anterior[i].receitas),
              r(atual[i].despesas),
              r(anterior[i].despesas),
              r(atual[i].resultado),
              r(anterior[i].resultado),
            ],
        ];
    }
  }

  Future<void> _exportar() async {
    try {
      final nome =
          'AquaPlin ${_aba.nome} ${_rotuloPeriodo.replaceAll('/', '-')}.csv';
      final caminho = await ref.read(salvarPlanilhaProvider)(
        nome,
        csvRelatorio(_linhasPlanilha()),
      );
      if (caminho != null && mounted) {
        mostrarAviso(context, 'Planilha salva em $caminho');
      }
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  // ---------------------------------------------------------------------
  // Tela
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final usaPeriodo = _aba != AbaRelatorio.parcelas;
    final usaVisao =
        _aba == AbaRelatorio.entradasSaidas || _aba.agrupamento != null;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Relatórios financeiros',
        icone: Icons.insights_outlined,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('relfin.exportar'),
            onPressed: _carregando || _erro != null ? null : _exportar,
            icon: const Icon(Icons.table_view_outlined, color: Colors.white),
            label: const Text(
              'Exportar planilha',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final a in AbaRelatorio.values)
                  ChoiceChip(
                    key: ValueKey('relfin.aba.${a.name}'),
                    label: Text(a.nome),
                    selected: _aba == a,
                    onSelected: (_) {
                      setState(() => _aba = a);
                      _carregar();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (usaPeriodo && _aba != AbaRelatorio.anos)
                  SegmentedButton<PeriodoRelatorio>(
                    segments: [
                      for (final p in PeriodoRelatorio.values)
                        ButtonSegment(value: p, label: Text(p.nome)),
                    ],
                    selected: {_periodo},
                    onSelectionChanged: (s) {
                      setState(() => _periodo = s.first);
                      _carregar();
                    },
                  ),
                if (usaPeriodo)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const ValueKey('relfin.anterior'),
                        tooltip: 'Anterior',
                        onPressed: () => _andar(
                          _aba == AbaRelatorio.anos
                              ? (_periodo == PeriodoRelatorio.ano ? -1 : -12)
                              : -1,
                        ),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        _aba == AbaRelatorio.anos
                            ? '${_inicio.year} × ${_inicio.year - 1}'
                            : _rotuloPeriodo,
                        key: const ValueKey('relfin.periodo'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: CoresAquaplin.marinho,
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('relfin.proximo'),
                        tooltip: 'Próximo',
                        onPressed: () => _andar(
                          _aba == AbaRelatorio.anos
                              ? (_periodo == PeriodoRelatorio.ano ? 1 : 12)
                              : 1,
                        ),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                if (usaVisao)
                  SegmentedButton<VisaoFinanceira>(
                    key: const ValueKey('relfin.visao'),
                    segments: const [
                      ButtonSegment(
                        value: VisaoFinanceira.competencia,
                        label: Text('Competência'),
                        tooltip: 'A que mês o valor pertence (pago ou não)',
                      ),
                      ButtonSegment(
                        value: VisaoFinanceira.caixa,
                        label: Text('Caixa'),
                        tooltip: 'Quando o dinheiro entrou ou saiu de fato',
                      ),
                    ],
                    selected: {_visao},
                    onSelectionChanged: (s) {
                      setState(() => _visao = s.first);
                      _carregar();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _erro != null
                  ? Text('Não foi possível carregar: $_erro')
                  : !_temDados
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(child: _conteudo()),
            ),
          ],
        ),
      ),
    );
  }

  bool get _temDados => switch (_aba) {
    AbaRelatorio.entradasSaidas => _es != null,
    AbaRelatorio.parcelas => _parcelas != null,
    AbaRelatorio.caixa => _fluxo != null,
    AbaRelatorio.anos => _anos != null,
    _ => true,
  };

  Widget _conteudo() => switch (_aba) {
    AbaRelatorio.entradasSaidas => _EntradasSaidas(_es!, _saldos),
    AbaRelatorio.porOs => _PorOs(_os),
    AbaRelatorio.parcelas => _Parcelas(_parcelas!),
    AbaRelatorio.caixa => _Fluxo(_fluxo!),
    AbaRelatorio.anos => _Anos(_anos!, _inicio.year),
    _ => _Agrupado(_grupos, _aba.agrupamento!),
  };
}

const _nomesMeses = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

const _pequeno = TextStyle(fontSize: 11, color: CoresAquaplin.textoSecundario);

// -----------------------------------------------------------------------
// Peças
// -----------------------------------------------------------------------

class _Indicador extends StatelessWidget {
  const _Indicador(
    this.rotulo,
    this.valor,
    this.cor, {
    this.anterior,
    this.chave,
    this.maiorEhMelhor = true,
  });

  final String rotulo;
  final int valor;
  final Color cor;
  final int? anterior;
  final String? chave;
  final bool maiorEhMelhor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: cor, width: 4)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 3)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: _pequeno.copyWith(fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            formatarDinheiro(valor),
            key: chave == null ? null : ValueKey<String>(chave!),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
          if (anterior != null)
            _Variacao(valor, anterior!, maiorEhMelhor: maiorEhMelhor),
        ],
      ),
    );
  }
}

/// "▲ 12% (antes R$ ...)".
class _Variacao extends StatelessWidget {
  const _Variacao(this.valor, this.anterior, {this.maiorEhMelhor = true});

  final int valor;
  final int anterior;
  final bool maiorEhMelhor;

  @override
  Widget build(BuildContext context) {
    if (anterior == 0) {
      return Text(
        valor == 0 ? 'igual ao anterior' : 'antes: R\$ 0,00',
        style: _pequeno,
      );
    }
    final pct = ((valor - anterior) * 100 / anterior.abs()).round();
    if (pct == 0) return const Text('= igual ao anterior', style: _pequeno);
    final subiu = pct > 0;
    final cor = subiu == maiorEhMelhor
        ? CoresAquaplin.sucesso
        : CoresAquaplin.erro;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          subiu ? Icons.arrow_upward : Icons.arrow_downward,
          size: 12,
          color: cor,
        ),
        Text(
          '${pct.abs()}% (antes ${formatarDinheiro(anterior)})',
          style: TextStyle(fontSize: 11, color: cor),
        ),
      ],
    );
  }
}

/// Barras horizontais: rótulo, barra proporcional, valor.
class _Barras extends StatelessWidget {
  const _Barras(this.itens, this.cor);

  final List<(String, int)> itens;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final maior = itens.fold(0, (m, i) => i.$2.abs() > m ? i.$2.abs() : m);
    if (maior == 0) return const Text('Nada neste período.', style: _pequeno);
    return Column(
      children: [
        for (final (rotulo, valor) in itens)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 190,
                  child: Text(
                    rotulo,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 14,
                        width: c.maxWidth * valor.abs() / maior,
                        color: (valor < 0 ? CoresAquaplin.erro : cor)
                            .withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    formatarDinheiro(valor),
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Tabela simples com cabeçalho azul-claro.
class _Tabela extends StatelessWidget {
  const _Tabela({
    required this.cabecalho,
    required this.linhas,
    this.larguras = const {},
    this.direita = const {},
    this.chaveLinha,
  });

  final List<String> cabecalho;
  final List<List<Widget>> linhas;
  final Map<int, TableColumnWidth> larguras;
  final Set<int> direita;
  final String Function(int)? chaveLinha;

  @override
  Widget build(BuildContext context) {
    Widget celula(Widget w, int col, {bool cab = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Align(
        alignment: direita.contains(col)
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: cab
            ? DefaultTextStyle.merge(
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: CoresAquaplin.marinho,
                ),
                child: w,
              )
            : DefaultTextStyle.merge(
                style: const TextStyle(fontSize: 13),
                child: w,
              ),
      ),
    );
    return Table(
      columnWidths: larguras,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFE6EEF9)),
          children: [
            for (final (i, c) in cabecalho.indexed)
              celula(Text(c), i, cab: true),
          ],
        ),
        for (final (n, l) in linhas.indexed)
          TableRow(
            key: chaveLinha == null ? null : ValueKey(chaveLinha!(n)),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE3E8EF))),
            ),
            children: [for (final (i, w) in l.indexed) celula(w, i)],
          ),
      ],
    );
  }
}

Text _dinheiro(int v, {bool negrito = false, bool corResultado = false}) =>
    Text(
      formatarDinheiro(v),
      style: TextStyle(
        fontWeight: negrito ? FontWeight.w700 : null,
        color: corResultado
            ? (v < 0 ? CoresAquaplin.erro : CoresAquaplin.sucesso)
            : null,
      ),
    );

// -----------------------------------------------------------------------
// Abas
// -----------------------------------------------------------------------

class _EntradasSaidas extends StatelessWidget {
  const _EntradasSaidas(this.es, this.saldos);

  final EntradasSaidas es;
  final List<SaldoConferido> saldos;

  @override
  Widget build(BuildContext context) {
    final caixa = es.visao == VisaoFinanceira.caixa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caixa
              ? 'Visão de caixa: só o que entrou e saiu de fato no período '
                    '(pagamentos e recebimentos registrados).'
              : 'Visão de competência: o que pertence ao período, pago ou '
                    'não. A comparação é com o período anterior de mesmo '
                    'tamanho.',
          style: _pequeno.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Indicador(
              caixa ? 'Entrou de fato' : 'Total de entradas',
              es.totalEntradas,
              CoresAquaplin.sucesso,
              anterior: es.entradasAnterior,
              chave: 'relfin.entradas',
            ),
            _Indicador(
              caixa ? 'Saiu de fato' : 'Total de saídas',
              es.totalSaidas,
              CoresAquaplin.erro,
              anterior: es.saidasAnterior,
              chave: 'relfin.saidas',
              maiorEhMelhor: false,
            ),
            _Indicador(
              'Resultado do período',
              es.resultado,
              es.resultado < 0 ? CoresAquaplin.erro : CoresAquaplin.marinho,
              anterior: es.resultadoAnterior,
              chave: 'relfin.resultado',
            ),
            for (final c in ClassificacaoDespesa.values)
              _Indicador(
                switch (c) {
                  ClassificacaoDespesa.direto => 'Custos diretos',
                  ClassificacaoDespesa.indireto =>
                    'Custos indiretos (com administrativas)',
                  ClassificacaoDespesa.investimento => 'Investimentos',
                },
                es.porClassificacao[c] ?? 0,
                CoresAquaplin.medio,
              ),
          ],
        ),
        if (es.quantidadeAguardando > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${es.quantidadeAguardando} despesa(s) do técnico aguardando '
              'aprovação: ${formatarDinheiro(es.aguardandoAprovacao)} '
              '(fora dos totais até você aprovar).',
              key: const ValueKey('relfin.aguardando'),
              style: const TextStyle(color: CoresAquaplin.alerta),
            ),
          ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, c) {
            final lado = c.maxWidth > 900;
            final entradas = Secao(
              titulo: 'Entradas · ${formatarDinheiro(es.totalEntradas)}',
              child: _Barras([
                for (final g in es.entradas) (g.nome, g.valor),
              ], CoresAquaplin.sucesso),
            );
            final saidas = Secao(
              titulo: 'Saídas · ${formatarDinheiro(es.totalSaidas)}',
              child: _Barras([
                for (final g in es.saidas) (g.nome, g.valor),
              ], CoresAquaplin.erro),
            );
            return lado
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: entradas),
                      const SizedBox(width: 10),
                      Expanded(child: saidas),
                    ],
                  )
                : Column(children: [entradas, saidas]);
          },
        ),
        Secao(
          titulo: 'Saldo bancário conferido com o extrato',
          child: saldos.isEmpty
              ? const Text(
                  'Importe um extrato com saldo em Financeiro › Extratos e '
                  'conciliação para ver o saldo do banco aqui.',
                  style: _pequeno,
                )
              : _Tabela(
                  cabecalho: const [
                    'Conta',
                    'Data do extrato',
                    'Saldo no banco',
                    'Saldo no sistema',
                    'Diferença',
                  ],
                  direita: const {2, 3, 4},
                  linhas: [
                    for (final s in saldos)
                      [
                        Text(s.conta.nome),
                        Text(formatarData(s.em)),
                        _dinheiro(s.saldoBanco),
                        _dinheiro(s.saldoSistema),
                        Text(
                          s.diferenca == 0
                              ? 'Conferido ✓'
                              : formatarDinheiro(s.diferenca),
                          style: TextStyle(
                            color: s.diferenca == 0
                                ? CoresAquaplin.sucesso
                                : CoresAquaplin.alerta,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _PorOs extends StatelessWidget {
  const _PorOs(this.lista);

  final List<ResultadoOs> lista;

  @override
  Widget build(BuildContext context) {
    if (lista.isEmpty) {
      return const Text(
        'Nenhuma OS com receitas ou custos neste período.',
        style: _pequeno,
      );
    }
    final rec = lista.fold(0, (s, o) => s + o.receitas);
    final dir = lista.fold(0, (s, o) => s + o.custosDiretos);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Indicador('Receitas das OS', rec, CoresAquaplin.sucesso),
            _Indicador('Custos diretos', dir, CoresAquaplin.erro),
            _Indicador(
              'Resultado das OS',
              rec - dir,
              rec - dir < 0 ? CoresAquaplin.erro : CoresAquaplin.marinho,
              chave: 'relfin.os.resultado',
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Resultado = receitas − custos diretos da OS (pela competência). '
          'Custos indiretos e investimentos ligados à OS aparecem em "Outros '
          'custos" e não entram no resultado.',
          style: _pequeno,
        ),
        const SizedBox(height: 8),
        _Tabela(
          cabecalho: const [
            'OS',
            'Cliente',
            'Data',
            'Receitas',
            'Custos diretos',
            'Resultado',
            'Margem',
            'Outros custos',
          ],
          larguras: const {1: FlexColumnWidth(2)},
          direita: const {3, 4, 5, 6, 7},
          chaveLinha: (i) => 'relfin.os.${lista[i].numeroOs}',
          linhas: [
            for (final o in lista)
              [
                Text(
                  o.numeroOs,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(o.cliente),
                Text(formatarData(o.data)),
                _dinheiro(o.receitas),
                _dinheiro(o.custosDiretos),
                _dinheiro(o.resultado, negrito: true, corResultado: true),
                Text(o.margem == null ? '–' : '${(o.margem! * 100).round()}%'),
                _dinheiro(o.outrosCustos),
              ],
          ],
        ),
      ],
    );
  }
}

class _Agrupado extends StatelessWidget {
  const _Agrupado(this.linhas, this.por);

  final List<LinhaAgrupada> linhas;
  final AgrupamentoFinanceiro por;

  @override
  Widget build(BuildContext context) {
    if (linhas.isEmpty) {
      return const Text('Nada neste período.', style: _pequeno);
    }
    final soDespesas =
        por == AgrupamentoFinanceiro.tecnico ||
        por == AgrupamentoFinanceiro.fornecedor;
    final explicacao = switch (por) {
      AgrupamentoFinanceiro.tecnico =>
        'Despesas pelo técnico da OS; sem OS, por quem fez o gasto.',
      AgrupamentoFinanceiro.cliente =>
        'Receitas e despesas ligadas a cada cliente (direto ou pela OS): o '
            'resultado mostra quanto cada cliente deixa para a empresa.',
      AgrupamentoFinanceiro.fornecedor =>
        'Quanto foi gasto com cada fornecedor.',
      AgrupamentoFinanceiro.categoria => 'Receitas e despesas por categoria.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(explicacao, style: _pequeno.copyWith(fontSize: 12)),
        const SizedBox(height: 8),
        Secao(
          titulo: por == AgrupamentoFinanceiro.cliente
              ? 'Resultado por cliente'
              : 'Despesas por ${por.nome.toLowerCase()}',
          child: _Barras(
            [
              for (final l in linhas.take(10))
                (
                  l.nome,
                  por == AgrupamentoFinanceiro.cliente
                      ? l.resultado
                      : l.despesas,
                ),
            ],
            por == AgrupamentoFinanceiro.cliente
                ? CoresAquaplin.sucesso
                : CoresAquaplin.erro,
          ),
        ),
        _Tabela(
          cabecalho: [
            por.nome,
            if (!soDespesas) 'Receitas',
            'Despesas',
            'Custos diretos',
            if (!soDespesas) 'Resultado',
            'Lançamentos',
          ],
          larguras: const {0: FlexColumnWidth(2)},
          direita: soDespesas ? const {1, 2, 3} : const {1, 2, 3, 4, 5},
          chaveLinha: (i) => 'relfin.linha.${linhas[i].nome}',
          linhas: [
            for (final l in linhas)
              [
                Text(l.nome),
                if (!soDespesas) _dinheiro(l.receitas),
                _dinheiro(l.despesas),
                _dinheiro(l.diretos),
                if (!soDespesas)
                  _dinheiro(l.resultado, negrito: true, corResultado: true),
                Text('${l.quantidade}'),
              ],
          ],
        ),
      ],
    );
  }
}

class _Parcelas extends StatelessWidget {
  const _Parcelas(this.p);

  final ParcelasFuturas p;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Indicador(
              'A receber (12 meses)',
              p.totalReceber,
              CoresAquaplin.sucesso,
              chave: 'relfin.parcelas.receber',
            ),
            _Indicador(
              'A pagar (12 meses)',
              p.totalPagar,
              CoresAquaplin.erro,
              chave: 'relfin.parcelas.pagar',
            ),
            _Indicador(
              'Vencidas a receber',
              p.vencidasReceber,
              CoresAquaplin.alerta,
            ),
            _Indicador(
              'Vencidas a pagar',
              p.vencidasPagar,
              CoresAquaplin.alerta,
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Contas em aberto pela data de vencimento (o que ainda falta pagar '
          'ou receber). "Parcelado" é a parte que vem de compras ou vendas em '
          '2 vezes ou mais, como as do cartão.',
          style: _pequeno,
        ),
        const SizedBox(height: 8),
        _Tabela(
          cabecalho: const [
            'Mês',
            'A receber',
            'A pagar',
            'Saldo do mês',
            'Parcelado a receber',
            'Parcelado a pagar',
          ],
          direita: const {1, 2, 3, 4, 5},
          chaveLinha: (i) => 'relfin.parcelas.${mesAno(p.meses[i].mes)}',
          linhas: [
            for (final m in p.meses)
              [
                Text(mesAno(m.mes)),
                _dinheiro(m.aReceber),
                _dinheiro(m.aPagar),
                _dinheiro(m.saldo, negrito: true, corResultado: true),
                _dinheiro(m.aReceberParcelado),
                _dinheiro(m.aPagarParcelado),
              ],
          ],
        ),
      ],
    );
  }
}

class _Fluxo extends StatelessWidget {
  const _Fluxo(this.f);

  final FluxoCaixa f;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Indicador('Saldo no início', f.saldoInicial, CoresAquaplin.medio),
            _Indicador('Entrou', f.entradas, CoresAquaplin.sucesso),
            _Indicador('Saiu', f.saidas, CoresAquaplin.erro),
            _Indicador(
              'Saldo no fim',
              f.saldoFinal,
              CoresAquaplin.marinho,
              chave: 'relfin.caixa.final',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6FA),
            border: Border.all(color: const Color(0xFFD5DCE6)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'PREVISTO (não é dinheiro real ainda): contas em aberto com '
            'vencimento até o fim do período. A receber '
            '${formatarDinheiro(f.previstoEntradas)}, a pagar '
            '${formatarDinheiro(f.previstoSaidas)}. Se tudo for pago em '
            'dia, o saldo chega a ${formatarDinheiro(f.saldoPrevisto)}.',
            key: const ValueKey('relfin.caixa.previsto'),
          ),
        ),
        const SizedBox(height: 8),
        if (f.dias.isEmpty)
          const Text(
            'Nenhum pagamento ou recebimento registrado neste período.',
            style: _pequeno,
          )
        else
          _Tabela(
            cabecalho: const ['Dia', 'Entrou', 'Saiu', 'Saldo no fim do dia'],
            direita: const {1, 2, 3},
            linhas: [
              for (final d in f.dias)
                [
                  Text(formatarData(d.dia)),
                  d.entradas == 0 ? const Text('–') : _dinheiro(d.entradas),
                  d.saidas == 0 ? const Text('–') : _dinheiro(d.saidas),
                  _dinheiro(d.saldo, negrito: true),
                ],
            ],
          ),
        const SizedBox(height: 6),
        const Text(
          'Saldo de todas as contas (caixa, banco e carteiras) pelo que está '
          'registrado no sistema. Para conferir com o banco, veja "Entradas e '
          'saídas" › Saldo bancário conferido.',
          style: _pequeno,
        ),
      ],
    );
  }
}

class _Anos extends StatelessWidget {
  const _Anos(this.dados, this.ano);

  final (List<MesFinanceiro>, List<MesFinanceiro>) dados;
  final int ano;

  @override
  Widget build(BuildContext context) {
    final (atual, anterior) = dados;
    int soma(List<MesFinanceiro> l, int Function(MesFinanceiro) f) =>
        l.fold(0, (s, m) => s + f(m));
    final maior = [
      for (final m in [...atual, ...anterior]) ...[m.receitas, m.despesas],
    ].fold(0, (a, b) => a > b ? a : b);
    Widget coluna(int v, Color cor) => Container(
      width: 9,
      height: maior == 0 || v <= 0
          ? 0
          : (120 * v / maior).clamp(2, 120).toDouble(),
      color: cor,
    );
    const corAtual = CoresAquaplin.marinho;
    final corAnterior = CoresAquaplin.medio.withValues(alpha: 0.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Indicador(
              'Receitas $ano',
              soma(atual, (m) => m.receitas),
              CoresAquaplin.sucesso,
              anterior: soma(anterior, (m) => m.receitas),
              chave: 'relfin.anos.receitas',
            ),
            _Indicador(
              'Despesas $ano',
              soma(atual, (m) => m.despesas),
              CoresAquaplin.erro,
              anterior: soma(anterior, (m) => m.despesas),
              maiorEhMelhor: false,
            ),
            _Indicador(
              'Resultado $ano',
              soma(atual, (m) => m.resultado),
              CoresAquaplin.marinho,
              anterior: soma(anterior, (m) => m.resultado),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Receitas mês a mês: $ano × ${ano - 1}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 14,
                children: [
                  _LegendaCor('$ano', corAtual),
                  _LegendaCor('${ano - 1}', corAnterior),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 150,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 12; i++)
                      Expanded(
                        child: Tooltip(
                          message:
                              '${_nomesMeses[i]}\n'
                              '$ano: ${formatarDinheiro(atual[i].receitas)}\n'
                              '${ano - 1}: '
                              '${formatarDinheiro(anterior[i].receitas)}',
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  coluna(anterior[i].receitas, corAnterior),
                                  const SizedBox(width: 2),
                                  coluna(atual[i].receitas, corAtual),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _nomesMeses[i].substring(0, 3),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Tabela(
          cabecalho: [
            'Mês',
            'Receitas $ano',
            'Receitas ${ano - 1}',
            'Despesas $ano',
            'Despesas ${ano - 1}',
            'Resultado $ano',
            'Resultado ${ano - 1}',
          ],
          direita: const {1, 2, 3, 4, 5, 6},
          linhas: [
            for (var i = 0; i < 12; i++)
              [
                Text(_nomesMeses[i]),
                _dinheiro(atual[i].receitas),
                _dinheiro(anterior[i].receitas),
                _dinheiro(atual[i].despesas),
                _dinheiro(anterior[i].despesas),
                _dinheiro(
                  atual[i].resultado,
                  negrito: true,
                  corResultado: true,
                ),
                _dinheiro(anterior[i].resultado),
              ],
          ],
        ),
      ],
    );
  }
}

class _LegendaCor extends StatelessWidget {
  const _LegendaCor(this.texto, this.cor);

  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10, color: cor),
      const SizedBox(width: 4),
      Text(texto, style: const TextStyle(fontSize: 12)),
    ],
  );
}
