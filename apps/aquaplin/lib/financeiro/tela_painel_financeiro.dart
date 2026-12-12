import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'dialogo_lancamento.dart';

/// Financeiro › Painel: o que entrou e saiu de fato (caixa), o que pertence
/// ao mês (competência) e o que está em aberto, sem misturar previsto com
/// realizado.
class TelaPainelFinanceiro extends ConsumerStatefulWidget {
  const TelaPainelFinanceiro({super.key});

  @override
  ConsumerState<TelaPainelFinanceiro> createState() =>
      _TelaPainelFinanceiroState();
}

class _TelaPainelFinanceiroState extends ConsumerState<TelaPainelFinanceiro> {
  DateTime _mes = inicioDoMes(DateTime.now());
  ResumoFinanceiro? _resumo;
  List<ResumoCartao> _cartoes = const [];
  Object? _erro;
  int _versaoCarregada = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _oferecerMensalidades(),
    );
  }

  /// Agilidade: na primeira abertura do mês, oferece gerar as mensalidades
  /// (com prévia). Pergunta só uma vez por mês.
  Future<void> _oferecerMensalidades() async {
    final int n;
    try {
      n = await ref
          .read(servicoFinanceiroProvider)
          .mensalidadesParaOferecer(ref.read(sessaoProvider)!.usuarioId);
    } on Object {
      return;
    }
    if (n == 0 || !mounted) return;
    final ver = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mensalidades de ${mesAno(DateTime.now())}'),
        content: Text(
          n == 1
              ? 'Falta gerar a mensalidade de 1 cliente neste mês. Quer ver '
                    'a prévia agora?'
              : 'Falta gerar as mensalidades de $n clientes neste mês. Quer '
                    'ver a prévia agora?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            key: const ValueKey('painel.oferta.ver'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ver a prévia'),
          ),
        ],
      ),
    );
    if (ver == true && mounted) {
      ref
          .read(paginaAtivaProvider.notifier)
          .abrir(Paginas.financeiroMensalidades);
    }
  }

  Future<void> _carregar() async {
    try {
      final fin = ref.read(servicoFinanceiroProvider);
      final u = ref.read(sessaoProvider)!.usuarioId;
      final r = await fin.resumo(u, _mes);
      final cartoes = await fin.resumoCartoes(u);
      if (mounted) {
        setState(() {
          _resumo = r;
          _cartoes = cartoes;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _lancar(TipoLancamento tipo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: tipo),
    );
    if (ok == true && mounted) mostrarAviso(context, 'Lançamento registrado.');
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final sessao = ref.watch(sessaoProvider)!;
    final r = _resumo;
    return AtalhosLancamento(
      ativo: sessao.pode(P.financeiroLancar),
      aoLancar: _lancar,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Painel(
          titulo: 'Painel financeiro',
          icone: Icons.account_balance_wallet_outlined,
          preencher: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SeletorMes(
                    mes: _mes,
                    aoMudar: (m) {
                      setState(() => _mes = m);
                      _carregar();
                    },
                  ),
                  if (sessao.pode(P.financeiroLancar)) ...[
                    OutlinedButton.icon(
                      key: const ValueKey('painel.receita'),
                      onPressed: () => _lancar(TipoLancamento.receita),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Lançar receita (F2)'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('painel.despesa'),
                      onPressed: () => _lancar(TipoLancamento.despesa),
                      icon: const Icon(Icons.remove, size: 18),
                      label: const Text('Lançar despesa (F3)'),
                    ),
                  ],
                  if (sessao.pode(P.mensalidadesGerenciar)) ...[
                    OutlinedButton.icon(
                      onPressed: () => ref
                          .read(paginaAtivaProvider.notifier)
                          .abrir(Paginas.financeiroMensalidades),
                      icon: const Icon(Icons.event_repeat, size: 18),
                      label: const Text('Gerar mensalidades'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _erro != null
                    ? Text('Não foi possível carregar: $_erro')
                    : r == null
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(child: _conteudo(r)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _conteudo(ResumoFinanceiro r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Grupo(
          titulo: 'Dinheiro que entrou e saiu de fato (caixa)',
          explicacao: 'Soma dos recebimentos e pagamentos registrados com data neste mês.',
          cartoes: [
            _Cartao(
              'Entrou',
              r.recebido,
              CoresAquaplin.sucesso,
              'painel.recebido',
            ),
            _Cartao('Saiu', r.pago, CoresAquaplin.erro, 'painel.pago'),
            _Cartao(
              'Resultado do caixa',
              r.resultadoCaixa,
              r.resultadoCaixa >= 0
                  ? CoresAquaplin.marinho
                  : CoresAquaplin.erro,
              'painel.resultadoCaixa',
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Grupo(
          titulo: 'Receitas e despesas que pertencem ao mês (competência)',
          explicacao:
              'Inclui o que ainda não foi pago ou recebido. Parcelas de '
              'compras entram no mês de cada parcela.',
          cartoes: [
            _Cartao(
              'Receitas do mês',
              r.receitasCompetencia,
              CoresAquaplin.sucesso,
              'painel.receitasCompetencia',
            ),
            _Cartao(
              'Despesas do mês',
              r.despesasCompetencia,
              CoresAquaplin.erro,
              'painel.despesasCompetencia',
            ),
            _Cartao(
              'Resultado do mês',
              r.resultadoCompetencia,
              r.resultadoCompetencia >= 0
                  ? CoresAquaplin.marinho
                  : CoresAquaplin.erro,
              'painel.resultadoCompetencia',
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Grupo(
          titulo: 'Em aberto',
          explicacao: 'Previsto: ainda não entrou nem saiu.',
          cartoes: [
            _Cartao(
              'A receber neste mês',
              r.aReceberNoMes,
              CoresAquaplin.medio,
              'painel.aReceber',
            ),
            _Cartao(
              'A pagar neste mês',
              r.aPagarNoMes,
              CoresAquaplin.medio,
              'painel.aPagar',
            ),
            _Cartao(
              'Receitas vencidas',
              r.receitasVencidas,
              r.receitasVencidas > 0
                  ? CoresAquaplin.erro
                  : CoresAquaplin.textoSecundario,
              'painel.recVencidas',
            ),
            _Cartao(
              'Despesas vencidas',
              r.despesasVencidas,
              r.despesasVencidas > 0
                  ? CoresAquaplin.erro
                  : CoresAquaplin.textoSecundario,
              'painel.despVencidas',
            ),
            if (r.quantidadeAguardando > 0)
              _Cartao(
                'Aguardando aprovação (${r.quantidadeAguardando})',
                r.aguardandoAprovacao,
                CoresAquaplin.alerta,
                'painel.aguardando',
              ),
          ],
        ),
        if (_cartoes.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Grupo(
            titulo: 'Cartões de crédito',
            explicacao:
                'Próxima fatura a pagar de cada cartão. As compras já estão '
                'nas despesas: pagar a fatura não lança a despesa de novo.',
            cartoes: [
              for (final c in _cartoes)
                if (c.proximaAPagar ?? c.atual case final f?)
                  _Cartao(
                    '${c.cartao.nome} · fatura ${mesAno(f.fatura.referencia)} '
                        '· ${f.situacao.nome.toLowerCase()}',
                    f.emAberto,
                    f.situacao == SituacaoFatura.vencida
                        ? CoresAquaplin.erro
                        : CoresAquaplin.medio,
                    'painel.cartao.${c.cartao.id}',
                  ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        LinhaAdaptavel(
          children: [
            Expanded(
              child: Secao(
                titulo: 'Despesas do mês por classificação',
                child: _Barras([
                  for (final c in ClassificacaoDespesa.values)
                    (c.nome, r.despesasPorClassificacao[c] ?? 0),
                ], CoresAquaplin.erro),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Secao(
                titulo: 'Despesas do mês por categoria',
                child: _Barras(r.despesasPorCategoria, CoresAquaplin.erro),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinhaAdaptavel(
          children: [
            Expanded(
              child: Secao(
                titulo: 'Receitas do mês por categoria',
                child: _Barras(r.receitasPorCategoria, CoresAquaplin.sucesso),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Secao(
                titulo: 'Saldo das contas (registrado no sistema)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (c, saldo) in r.saldosContas)
                      LinhaInfo(c.nome, formatarDinheiro(saldo)),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Saldo inicial + recebimentos − pagamentos registrados '
                        'em cada conta. A conferência com o extrato do banco '
                        'chega na entrega de extratos e conciliação.',
                        style: TextStyle(
                          fontSize: 11,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Grupo extends StatelessWidget {
  const _Grupo({
    required this.titulo,
    required this.explicacao,
    required this.cartoes,
  });

  final String titulo;
  final String explicacao;
  final List<Widget> cartoes;

  @override
  Widget build(BuildContext context) {
    return Secao(
      titulo: titulo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            explicacao,
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 10, runSpacing: 10, children: cartoes),
        ],
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao(this.rotulo, this.valor, this.cor, this.chave);

  final String rotulo;
  final int valor;
  final Color cor;
  final String chave;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: cor, width: 4)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 3)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatarDinheiro(valor),
            key: ValueKey(chave),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barras horizontais simples (rótulo, barra proporcional, valor).
class _Barras extends StatelessWidget {
  const _Barras(this.itens, this.cor);

  final List<(String, int)> itens;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final maior = itens.fold(0, (m, i) => i.$2 > m ? i.$2 : m);
    if (maior == 0) {
      return const Text(
        'Nada neste mês.',
        style: TextStyle(color: CoresAquaplin.textoSecundario),
      );
    }
    return Column(
      children: [
        for (final (rotulo, valor) in itens.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 150,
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
                        width: c.maxWidth * valor / maior,
                        color: cor.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 110,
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
