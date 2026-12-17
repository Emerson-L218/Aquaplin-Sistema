import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import 'detalhe_lancamento.dart';
import 'dialogo_lancamento.dart';

/// Financeiro de uma Ordem de Serviço (no detalhe do serviço): receitas,
/// custos diretos e o resultado estimado, com atalhos para lançar.
class SecaoFinanceiroOs extends ConsumerStatefulWidget {
  const SecaoFinanceiroOs({super.key, required this.servicoId});

  final String servicoId;

  @override
  ConsumerState<SecaoFinanceiroOs> createState() => _SecaoFinanceiroOsState();
}

class _SecaoFinanceiroOsState extends ConsumerState<SecaoFinanceiroOs> {
  FinanceiroOs? _f;
  OpcaoOs? _os;
  List<MovimentacaoEmpresaDetalhe> _doDeposito = const [];
  PrevistoOs? _previsto;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final sessao = ref.read(sessaoProvider)!;
    final fin = ref.read(servicoFinanceiroProvider);
    final f = await fin.financeiroDaOs(sessao.usuarioId, widget.servicoId);
    OpcaoOs? os;
    if (f.servico.numeroOs != null && sessao.pode(P.financeiroLancar)) {
      os = (await fin.buscarOs(
        sessao.usuarioId,
        '${f.servico.numeroOs}',
      )).where((o) => o.servico.id == widget.servicoId).firstOrNull;
    }
    // Produtos tirados do depósito para esta OS (os comprados já para ela
    // estão na despesa da compra).
    final deposito = (await fin.produtosDaEmpresaNaOs(
      sessao.usuarioId,
      widget.servicoId,
    )).where((m) => m.mov.compraItemId == null).toList();
    final previsto = await ref
        .read(servicoOrcamentosProvider)
        .previstoDaOs(sessao.usuarioId, widget.servicoId);
    if (mounted) {
      setState(() {
        _f = f;
        _os = os;
        _doDeposito = deposito;
        _previsto = previsto;
      });
    }
  }

  Future<void> _lancar(TipoLancamento tipo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: tipo, os: _os),
    );
    if (ok == true) await _carregar();
  }

  Future<void> _abrir(String id) async {
    await abrirDetalheLancamento(context, id);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final f = _f;
    if (f == null) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: LinearProgressIndicator(),
      );
    }
    final sessao = ref.watch(sessaoProvider)!;
    final linhas = [
      ...f.receitas,
      ...f.custosDiretos,
      ...f.outrosCustos,
      ...f.aguardando,
    ];
    return Column(
      key: const ValueKey('os.financeiro'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _Total('Receitas', f.totalReceitas, CoresAquaplin.sucesso),
            _Total('Custos diretos', f.totalCustosDiretos, CoresAquaplin.erro),
            _Total(
              'Resultado estimado',
              f.resultado,
              f.resultado < 0 ? CoresAquaplin.erro : CoresAquaplin.marinho,
            ),
            _Total('Já recebido', f.recebido, CoresAquaplin.medio),
          ],
        ),
        if (_previsto case final p?)
          Padding(
            key: const ValueKey('os.previsto'),
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Previsto no ${p.orcamento.numero}: receita '
              '${formatarDinheiro(p.receitaPrevista)}, custo '
              '${formatarDinheiro(p.custoPrevisto)}, resultado '
              '${formatarDinheiro(p.receitaPrevista - p.custoPrevisto)}. '
              'Realizado: custos diretos '
              '${formatarDinheiro(f.totalCustosDiretos)}, resultado '
              '${formatarDinheiro(f.resultado)}.',
              style: const TextStyle(
                fontSize: 12,
                color: CoresAquaplin.marinho,
              ),
            ),
          ),
        const SizedBox(height: 6),
        if (linhas.isEmpty)
          const Text(
            'Nenhum lançamento ligado a esta OS.',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          )
        else
          for (final l in linhas) _linha(l, f),
        if (f.outrosCustos.isNotEmpty || f.aguardando.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Custos indiretos, investimentos e despesas aguardando aprovação '
              'aparecem na lista, mas não entram no resultado.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ),
        if (_doDeposito.isNotEmpty)
          Padding(
            key: const ValueKey('os.deposito'),
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Do estoque da AquaPlin: ${[for (final m in _doDeposito) '${m.produto} ${formatarQuantidade(-m.mov.quantidade)} (custo ${formatarDinheiro(((m.mov.custoUnitario ?? 0) * -m.mov.quantidade).round())})'].join(' · ')}. '
              'Esse custo já foi lançado na compra; não entra de novo no resultado.',
              style: const TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ),
        if (sessao.pode(P.financeiroLancar))
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: const ValueKey('os.lancarReceita'),
                onPressed: () => _lancar(TipoLancamento.receita),
                icon: const Icon(Icons.arrow_downward, size: 18),
                label: const Text('Lançar receita desta OS'),
              ),
              TextButton.icon(
                key: const ValueKey('os.lancarDespesa'),
                onPressed: () => _lancar(TipoLancamento.despesa),
                icon: const Icon(Icons.arrow_upward, size: 18),
                label: const Text('Lançar despesa desta OS'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _linha(LinhaOs l, FinanceiroOs f) {
    final receita = l.tipo == TipoLancamento.receita;
    final aguardando = f.aguardando.contains(l);
    final fora = f.outrosCustos.contains(l);
    final extra = [
      if (l.rateado) 'parte do rateio',
      if (aguardando) 'aguardando aprovação',
      if (fora) l.classificacao?.nome.toLowerCase() ?? 'fora do resultado',
    ];
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        receita ? Icons.arrow_downward : Icons.arrow_upward,
        color: receita ? CoresAquaplin.sucesso : CoresAquaplin.erro,
        size: 18,
      ),
      title: Text(
        '${formatarNumeroLancamento(l.lancamento.numero)} · '
        '${l.lancamento.descricao}',
      ),
      subtitle: Text(
        [
          formatarData(l.lancamento.dataOperacao),
          ?l.categoria,
          ...extra,
        ].join(' · '),
      ),
      trailing: Text(
        formatarDinheiro(l.valor),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: aguardando || fora ? CoresAquaplin.textoSecundario : null,
        ),
      ),
      onTap: () => _abrir(l.lancamento.id),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      border: Border.all(color: CoresAquaplin.borda),
      borderRadius: BorderRadius.circular(4),
      color: Colors.white,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 11,
            color: CoresAquaplin.textoSecundario,
          ),
        ),
        Text(
          formatarDinheiro(valor),
          style: TextStyle(fontWeight: FontWeight.w700, color: cor),
        ),
      ],
    ),
  );
}
