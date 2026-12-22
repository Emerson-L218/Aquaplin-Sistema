import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../servicos/anexos.dart'
    show abrirArquivoProvider, escolherAnexosProvider;
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'detalhe_fatura_cliente.dart';
import 'dialogo_lancamento.dart';
import 'dialogo_nova_fatura.dart';
import 'lembrar_pagamento.dart';

/// Abre o detalhe de um lançamento (rastreabilidade completa).
Future<void> abrirDetalheLancamento(BuildContext context, String id) =>
    showDialog<void>(
      context: context,
      builder: (_) => DetalheLancamentoDialogo(lancamentoId: id),
    );

/// Tudo sobre um lançamento: origem, ligações, parcelas, pagamentos,
/// comprovantes e histórico. As ações dependem das permissões.
class DetalheLancamentoDialogo extends ConsumerStatefulWidget {
  const DetalheLancamentoDialogo({super.key, required this.lancamentoId});

  final String lancamentoId;

  @override
  ConsumerState<DetalheLancamentoDialogo> createState() =>
      _DetalheLancamentoDialogoState();
}

class _DetalheLancamentoDialogoState
    extends ConsumerState<DetalheLancamentoDialogo> {
  DetalheLancamento? _d;
  List<ItemHistoricoFinanceiro> _historico = const [];
  List<(RateioOsRow, OpcaoOs?)> _rateios = const [];
  List<ConciliacaoDoLancamento> _conciliacoes = const [];
  MensalidadeEmAberto? _lembrete;
  String? _faturaId;

  /// Conta a receber em aberto que pode ganhar uma fatura.
  CobrancaSemFatura? _semFatura;
  bool _verHistorico = false;
  Object? _erro;

  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final d = await _fin.detalhe(_sessao.usuarioId, widget.lancamentoId);
      final h = await _fin.historico(_sessao.usuarioId, widget.lancamentoId);
      final r = await _fin.rateiosDoLancamento(
        _sessao.usuarioId,
        widget.lancamentoId,
      );
      final c = await _fin.conciliacoesDoLancamento(
        _sessao.usuarioId,
        widget.lancamentoId,
      );
      final m = await _fin.mensalidadeEmAbertoDoLancamento(
        _sessao.usuarioId,
        widget.lancamentoId,
      );
      final fatura = await _fin.faturaDoLancamento(widget.lancamentoId);
      final clienteId = d.lancamento.clienteId;
      final semFatura = fatura != null || clienteId == null
          ? null
          : (await _fin.cobrancasSemFatura(
              _sessao.usuarioId,
              clienteId,
            )).where((c) => c.lancamento.id == widget.lancamentoId).firstOrNull;
      if (mounted) {
        setState(() {
          _d = d;
          _faturaId = fatura;
          _semFatura = semFatura;
          _lembrete = m;
          _historico = h;
          _rateios = r;
          _conciliacoes = c;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _acao(Future<void> Function() f, String sucesso) async {
    try {
      await f();
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      await _carregar();
      if (mounted) mostrarAviso(context, sucesso);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _baixar(ParcelaRow p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoBaixa(parcela: p, tipo: _d!.tipo),
    );
    if (ok == true) {
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      await _carregar();
    }
  }

  Future<void> _ajustarVencimento(ParcelaRow p) async {
    final d = await showDatePicker(
      context: context,
      initialDate: p.vencimento,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 10),
      helpText: 'Novo vencimento da parcela ${p.numero}/${p.totalParcelas}',
    );
    if (d == null) return;
    await _acao(
      () => _fin.alterarVencimento(_sessao.usuarioId, p.id, d),
      'Vencimento ajustado.',
    );
  }

  Future<void> _estornar(BaixaRow b) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Estornar pagamento de ${formatarDinheiro(b.valor)}',
      rotulo: 'Motivo do estorno *',
      explicacao:
          'Use quando o pagamento foi registrado errado. Ele continua '
          'guardado, marcado como estornado.',
      confirmar: 'Estornar',
    );
    if (motivo == null) return;
    await _acao(
      () => _fin.estornarBaixa(_sessao.usuarioId, b.id, motivo),
      'Pagamento estornado.',
    );
  }

  Future<void> _cancelar() async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Cancelar lançamento',
      rotulo: 'Motivo *',
      explicacao:
          'O lançamento continua guardado (com o motivo), mas sai dos '
          'totais. Se houver pagamentos, estorne-os antes.',
      confirmar: 'Cancelar lançamento',
    );
    if (motivo == null) return;
    await _acao(
      () => _fin.cancelar(_sessao.usuarioId, widget.lancamentoId, motivo),
      'Lançamento cancelado.',
    );
  }

  Future<void> _decidir(bool aprovar) async {
    String? motivo;
    if (!aprovar) {
      motivo = await pedirMotivo(
        context,
        titulo: 'Recusar despesa',
        rotulo: 'Motivo da recusa *',
        confirmar: 'Recusar',
      );
      if (motivo == null) return;
    }
    await _acao(
      () => _fin.decidirAprovacao(
        _sessao.usuarioId,
        widget.lancamentoId,
        aprovar: aprovar,
        motivo: motivo,
      ),
      aprovar ? 'Despesa aprovada.' : 'Despesa recusada.',
    );
  }

  Future<void> _corrigir() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: _d!.tipo, existente: _d),
    );
    if (ok == true) await _carregar();
  }

  /// Agilidade: abre um lançamento novo já preenchido como este.
  Future<void> _lancarParecido() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancamento(tipo: _d!.tipo, modelo: _d),
    );
    if (ok == true && mounted) {
      mostrarAviso(context, 'Lançamento parecido registrado.');
    }
  }

  Future<void> _mudarFatura(ParcelaRow p) async {
    final atual = inicioDoMes(p.vencimento);
    final escolhido = await showDialog<DateTime>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          'Mudar a parcela ${p.numero}/${p.totalParcelas} para a fatura de:',
        ),
        children: [
          for (final m in [-2, -1, 1, 2, 3])
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, somarMeses(atual, m, dia: 1)),
              child: Text(mesAno(somarMeses(atual, m, dia: 1))),
            ),
        ],
      ),
    );
    if (escolhido == null) return;
    await _acao(
      () => _fin.moverParcelaDeFatura(_sessao.usuarioId, p.id, escolhido),
      'Parcela passada para a fatura de ${mesAno(escolhido)}.',
    );
  }

  /// Despesa paga no crédito (ex.: do técnico) passa para as faturas do
  /// cartão da empresa.
  Future<void> _vincularCartao() async {
    final cartoes = await _fin.cartoes(_sessao.usuarioId);
    if (!mounted) return;
    if (cartoes.isEmpty) {
      mostrarAviso(context, 'Cadastre o cartão em Financeiro › Cartões.');
      return;
    }
    final escolhido = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Em qual cartão foi a compra?'),
        children: [
          for (final c in cartoes)
            SimpleDialogOption(
              key: ValueKey('detalhe.cartao.${c.id}'),
              onPressed: () => Navigator.pop(context, c.id),
              child: Text(
                '${c.nome}${c.finalDigitos == null ? '' : ' · final ${c.finalDigitos}'}',
              ),
            ),
        ],
      ),
    );
    if (escolhido == null) return;
    await _acao(
      () => _fin.vincularAoCartao(
        _sessao.usuarioId,
        widget.lancamentoId,
        escolhido,
      ),
      'Despesa passada para as faturas do cartão.',
    );
  }

  Future<void> _anexar() async {
    final arquivos = await ref.read(escolherAnexosProvider)();
    if (arquivos.isEmpty || !mounted) return;
    final tipo = await showDialog<TipoComprovante>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Que comprovante é este?'),
        children: [
          for (final t in TipoComprovante.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, t),
              child: Text(t.nome),
            ),
        ],
      ),
    );
    if (tipo == null) return;
    await _acao(
      () async {
        for (final a in arquivos) {
          await _fin.adicionarComprovante(
            _sessao.usuarioId,
            widget.lancamentoId,
            tipo: tipo,
            nomeArquivo: a.nome,
            bytes: a.bytes,
          );
        }
      },
      arquivos.length == 1 ? 'Comprovante anexado.' : 'Comprovantes anexados.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      title: d == null ? const SizedBox(height: 8) : _Cabecalho(detalhe: d),
      content: SizedBox(
        width: 860,
        height: 560,
        child: _erro != null
            ? Text('Não foi possível abrir: $_erro')
            : d == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(child: _corpo(d)),
      ),
      actions: [
        if (d != null) ..._acoes(d),
        TextButton(
          key: const ValueKey('detalhe.fechar'),
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }

  /// Fatura desta mesma conta a receber (não cria outra).
  Future<void> _gerarFatura(DetalheLancamento d) async {
    final id = await showDialog<String>(
      context: context,
      builder: (_) => DialogoNovaFatura(
        cobranca: _semFatura,
        cliente: Escolha(
          d.lancamento.clienteId!,
          d.nomes['cliente'] ?? 'Cliente',
        ),
      ),
    );
    if (id == null || !mounted) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    await abrirFaturaCliente(context, id);
    if (mounted) await _carregar();
  }

  List<Widget> _acoes(DetalheLancamento d) {
    final s = _sessao;
    final l = d.lancamento;
    final cancelado = l.canceladoEm != null;
    return [
      if (s.pode(P.financeiroLancar) &&
          OrigemLancamento.doCodigo(l.origem) != OrigemLancamento.mensalidade)
        TextButton.icon(
          key: const ValueKey('detalhe.parecido'),
          onPressed: _lancarParecido,
          icon: const Icon(Icons.copy_all_outlined, size: 18),
          label: const Text('Lançar parecido'),
        ),
      if (_faturaId != null)
        TextButton.icon(
          key: const ValueKey('detalhe.fatura'),
          onPressed: () async {
            await abrirFaturaCliente(context, _faturaId!);
            if (mounted) await _carregar();
          },
          icon: const Icon(Icons.request_quote_outlined, size: 18),
          label: const Text('Ver fatura'),
        ),
      if (_semFatura != null &&
          s.pode(P.financeiroLancar) &&
          s.pode(P.mensalidadesGerenciar))
        TextButton.icon(
          key: const ValueKey('detalhe.gerarFatura'),
          onPressed: () => _gerarFatura(d),
          icon: const Icon(Icons.request_quote_outlined, size: 18),
          label: const Text('Gerar fatura'),
        ),
      if (_lembrete != null && s.pode(P.financeiroLancar))
        TextButton.icon(
          key: const ValueKey('detalhe.lembrar'),
          onPressed: () => _acao(
            () => lembrarPagamento(ref, _lembrete!),
            'Conversa aberta com a mensagem pronta. Envie pelo WhatsApp.',
          ),
          icon: const Icon(Icons.chat, size: 18),
          label: const Text('Lembrar pagamento'),
        ),
      if (!cancelado && s.pode(P.financeiroLancar))
        TextButton.icon(
          key: const ValueKey('detalhe.anexar'),
          onPressed: _anexar,
          icon: const Icon(Icons.attach_file, size: 18),
          label: const Text('Anexar comprovante'),
        ),
      if (!cancelado &&
          s.pode(P.financeiroLancar) &&
          (l.criadoPor == s.usuarioId || s.pode(P.financeiroAprovar)))
        TextButton.icon(
          key: const ValueKey('detalhe.corrigir'),
          onPressed: _corrigir,
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Corrigir dados'),
        ),
      if (!cancelado &&
          s.pode(P.financeiroAprovar) &&
          l.aprovacao == AprovacaoLancamento.aguardando.codigo) ...[
        TextButton(
          onPressed: () => _decidir(false),
          child: const Text('Recusar'),
        ),
        FilledButton(
          onPressed: () => _decidir(true),
          child: const Text('Aprovar'),
        ),
      ],
      if (!cancelado &&
          s.pode(P.financeiroAprovar) &&
          l.tipo == TipoLancamento.despesa.codigo &&
          l.cartaoId == null &&
          d.totalPago == 0 &&
          l.formaPagamentoId == idFormaPadrao(TipoFormaPagamento.credito))
        TextButton.icon(
          key: const ValueKey('detalhe.vincularCartao'),
          onPressed: _vincularCartao,
          icon: const Icon(Icons.credit_card, size: 18),
          label: const Text('Passar para o cartão'),
        ),
      if (!cancelado && s.pode(P.financeiroAprovar))
        TextButton.icon(
          key: const ValueKey('detalhe.cancelar'),
          style: TextButton.styleFrom(foregroundColor: CoresAquaplin.erro),
          onPressed: _cancelar,
          icon: const Icon(Icons.block, size: 18),
          label: const Text('Cancelar lançamento'),
        ),
    ];
  }

  Widget _corpo(DetalheLancamento d) {
    final l = d.lancamento;
    final n = d.nomes;
    final origem = OrigemLancamento.doCodigo(l.origem);
    final classificacao = ClassificacaoDespesa.doCodigo(l.classificacao);
    final aprovacao = AprovacaoLancamento.doCodigo(l.aprovacao);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (l.canceladoEm != null)
          _Aviso(
            'Cancelado em ${formatarDataHora(l.canceladoEm!)}'
            '${n['cancelador'] == null ? '' : ' por ${n['cancelador']}'}: '
            '${l.motivoCancelamento ?? ''}',
          ),
        if (aprovacao != AprovacaoLancamento.aprovado)
          _Aviso(
            aprovacao == AprovacaoLancamento.aguardando
                ? 'Aguardando aprovação do administrador. Aparece nos '
                      'relatórios separado dos totais.'
                : 'Recusado: ${l.motivoCancelamento ?? ''}',
          ),
        LinhaAdaptavel(
          children: [
            Expanded(
              child: Secao(
                titulo: 'Por que este lançamento existe',
                child: Column(
                  children: [
                    LinhaInfo('Origem', origem.nome),
                    LinhaInfo(
                      'Categoria',
                      [?n['categoria'], ?n['subcategoria']].join(' › '),
                    ),
                    if (classificacao != null)
                      LinhaInfo('Classificação', classificacao.nome),
                    LinhaInfo('Finalidade', l.finalidade ?? '—'),
                    LinhaInfo('Cliente', n['cliente'] ?? '—'),
                    LinhaInfo('Fornecedor', n['fornecedor'] ?? '—'),
                    if (n['os'] != null)
                      LinhaInfo('Ordem de Serviço', n['os']!),
                    if (l.observacoes != null)
                      LinhaInfo('Observações', l.observacoes!),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Secao(
                titulo: 'Quem, quando e como',
                child: Column(
                  children: [
                    LinhaInfo(
                      l.tipo == 'DESPESA' ? 'Quem gastou' : 'Responsável',
                      n['responsavel'] ?? '—',
                    ),
                    LinhaInfo(
                      'Lançado por',
                      '${n['criador'] ?? '—'} em ${formatarDataHora(l.criadoEm)}',
                    ),
                    LinhaInfo('Data da operação', formatarData(l.dataOperacao)),
                    LinhaInfo('Competência', mesAno(l.competencia)),
                    LinhaInfo('Forma', n['forma'] ?? '—'),
                    if (n['cartao'] != null)
                      LinhaInfo('Cartão', n['cartao']!)
                    else
                      LinhaInfo('Conta', n['conta'] ?? '—'),
                    LinhaInfo(
                      'Conciliação',
                      'Ainda não conciliado (Entrega F5)',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Secao(
          titulo:
              'Parcelas · total ${formatarDinheiro(l.valorTotal)} · '
              '${l.tipo == 'DESPESA' ? 'pago' : 'recebido'} '
              '${formatarDinheiro(d.totalPago)} · em aberto '
              '${formatarDinheiro(d.totalEmAberto)}',
          child: Column(children: [for (final p in d.parcelas) _parcela(d, p)]),
        ),
        if (_rateios.isNotEmpty) ...[
          const SizedBox(height: 10),
          Secao(
            titulo: 'Dividido entre ${_rateios.length} Ordens de Serviço',
            child: Column(
              children: [
                for (final (r, o) in _rateios)
                  LinhaInfo(
                    o?.rotulo ?? 'OS removida',
                    formatarDinheiro(r.valor),
                  ),
              ],
            ),
          ),
        ],
        if (d.recorrentes.isNotEmpty) ...[
          const SizedBox(height: 10),
          Secao(
            titulo: 'Mesma recorrência (${d.recorrentes.length + 1} meses)',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in d.recorrentes)
                  ActionChip(
                    label: Text(
                      '${mesAno(r.competencia)} · '
                      '${formatarNumeroLancamento(r.numero)}',
                    ),
                    onPressed: () => abrirDetalheLancamento(context, r.id),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Secao(
          titulo: 'Conciliação com o extrato do banco',
          child: _conciliacoes.isEmpty
              ? const Text(
                  'Ainda não conciliado com o extrato.',
                  key: ValueKey('detalhe.conciliacao.nao'),
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                )
              : Column(
                  key: const ValueKey('detalhe.conciliacao'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in _conciliacoes)
                      Text(
                        'Conciliado: ${c.conta} · ${formatarData(c.data)} · '
                        '${c.descricao} · ${formatarDinheiro(c.valor)}',
                        style: const TextStyle(color: CoresAquaplin.sucesso),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Comprovantes (${d.comprovantes.length})',
          child: d.comprovantes.isEmpty
              ? const Text(
                  'Nenhum comprovante anexado.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                )
              : Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      for (final c in d.comprovantes)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: Text(c.nomeOriginal),
                          subtitle: Text(
                            '${TipoComprovante.doCodigo(c.tipo).nome} · '
                            '${formatarTamanho(c.tamanho)} · '
                            '${formatarDataHora(c.criadoEm)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Abrir',
                                icon: const Icon(Icons.open_in_new, size: 18),
                                onPressed: () => ref.read(abrirArquivoProvider)(
                                  _fin.arquivoComprovante(c).path,
                                ),
                              ),
                              if (_sessao.pode(P.financeiroAprovar))
                                IconButton(
                                  tooltip: 'Remover (anexado por engano)',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  onPressed: () => _acao(
                                    () => _fin.removerComprovante(
                                      _sessao.usuarioId,
                                      c.id,
                                    ),
                                    'Comprovante removido.',
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Histórico de alterações (${_historico.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton(
                key: const ValueKey('detalhe.historico'),
                onPressed: () => setState(() => _verHistorico = !_verHistorico),
                child: Text(_verHistorico ? 'Esconder' : 'Mostrar o histórico'),
              ),
              if (_verHistorico)
                for (final h in _historico) LinhaHistoricoFinanceiro(h),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _parcela(DetalheLancamento d, ParcelaRow p) {
    final s = _sessao;
    final linha = LinhaFinanceira(parcela: p, lancamento: d.lancamento);
    final (texto, cor) = situacaoParcela(linha, DateTime.now());
    final aberta = p.valor > p.valorPago;
    final ativo =
        d.lancamento.canceladoEm == null &&
        d.lancamento.aprovacao != AprovacaoLancamento.recusado.codigo;
    final baixas = d.baixas[p.id] ?? const [];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  '${p.numero}/${p.totalParcelas}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              SizedBox(width: 110, child: Text(formatarDinheiro(p.valor))),
              SizedBox(
                width: 150,
                child: Text(
                  p.faturaId != null
                      ? 'Fatura ${mesAno(p.vencimento)}'
                      : 'Vence ${formatarData(p.vencimento)}',
                ),
              ),
              SizedBox(
                width: 160,
                child: Text('Competência ${mesAno(p.competencia)}'),
              ),
              EtiquetaSituacao(texto, cor),
              const Spacer(),
              if (ativo &&
                  aberta &&
                  p.faturaId != null &&
                  p.valorPago == 0 &&
                  s.pode(P.financeiroLancar))
                TextButton(
                  key: ValueKey('detalhe.mudarFatura.${p.numero}'),
                  onPressed: () => _mudarFatura(p),
                  child: const Text('Mudar de fatura'),
                ),
              if (ativo &&
                  aberta &&
                  p.faturaId == null &&
                  s.pode(P.financeiroLancar)) ...[
                IconButton(
                  tooltip: 'Ajustar vencimento',
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  onPressed: () => _ajustarVencimento(p),
                ),
                FilledButton.tonal(
                  key: ValueKey('detalhe.baixar.${p.numero}'),
                  onPressed: () => _baixar(p),
                  child: Text(
                    d.lancamento.tipo == 'DESPESA'
                        ? 'Registrar pagamento'
                        : 'Registrar recebimento',
                  ),
                ),
              ],
            ],
          ),
          for (final b in baixas)
            Padding(
              padding: const EdgeInsets.only(left: 60, top: 2),
              child: Row(
                children: [
                  Icon(
                    b.estornadaEm == null ? Icons.check : Icons.undo,
                    size: 14,
                    color: b.estornadaEm == null
                        ? CoresAquaplin.sucesso
                        : CoresAquaplin.textoSecundario,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        '${formatarDinheiro(b.valor)} em ${formatarData(b.data)}',
                        ?d.nomes['forma:${b.id}'],
                        ?d.nomes['conta:${b.id}'],
                        if (d.nomes['baixa:${b.id}'] != null)
                          'por ${d.nomes['baixa:${b.id}']}',
                        if (b.pagamentoFaturaId != null) 'pago na fatura',
                        if (b.estornadaEm != null)
                          'ESTORNADO: ${b.motivoEstorno ?? ''}',
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12,
                        decoration: b.estornadaEm == null
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                  if (b.estornadaEm == null &&
                      b.pagamentoFaturaId == null &&
                      ativo &&
                      s.pode(P.financeiroLancar))
                    TextButton(
                      onPressed: () => _estornar(b),
                      child: const Text('Estornar'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.detalhe});

  final DetalheLancamento detalhe;

  @override
  Widget build(BuildContext context) {
    final l = detalhe.lancamento;
    final despesa = l.tipo == 'DESPESA';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(gradient: CoresAquaplin.degradeCabecalho),
      child: Row(
        children: [
          Icon(
            despesa ? Icons.arrow_upward : Icons.arrow_downward,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${despesa ? 'Despesa' : 'Receita'} '
              '${formatarNumeroLancamento(l.numero)} · ${l.descricao}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            formatarDinheiro(l.valorTotal),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(8),
    color: const Color(0xFFFFF4E5),
    child: Text(texto, style: const TextStyle(color: CoresAquaplin.alerta)),
  );
}

/// Uma mudança do histórico: quando, quem, o quê, antes e depois.
class LinhaHistoricoFinanceiro extends StatelessWidget {
  const LinhaHistoricoFinanceiro(this.item, {super.key});
  final ItemHistoricoFinanceiro item;

  @override
  Widget build(BuildContext context) {
    final r = item.registro;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        '${formatarDataHora(r.registradoEm)} · ${item.usuario ?? '—'} · '
        '${item.descricao} · ${item.mudanca}',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

/// Registra um pagamento (ou recebimento) de uma parcela.
class DialogoBaixa extends ConsumerStatefulWidget {
  const DialogoBaixa({super.key, required this.parcela, required this.tipo});

  final ParcelaRow parcela;
  final TipoLancamento tipo;

  @override
  ConsumerState<DialogoBaixa> createState() => _DialogoBaixaState();
}

class _DialogoBaixaState extends ConsumerState<DialogoBaixa> {
  final _form = GlobalKey<FormState>();
  late final _valor = TextEditingController(
    text: formatarCentavos(widget.parcela.valor - widget.parcela.valorPago),
  );
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _obs = TextEditingController();
  List<ContaFinanceiraRow> _contas = const [];
  List<FormaPagamentoRow> _formas = const [];
  String? _contaId;
  String? _formaId;
  String? _erro;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final fin = ref.read(servicoFinanceiroProvider);
    final u = ref.read(sessaoProvider)!.usuarioId;
    Future.wait([fin.contas(u), fin.formasPagamento(u)]).then((r) {
      if (mounted) {
        setState(() {
          _contas = r[0] as List<ContaFinanceiraRow>;
          _formas = r[1] as List<FormaPagamentoRow>;
        });
      }
    });
  }

  @override
  void dispose() {
    _valor.dispose();
    _data.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .baixar(
            ref.read(sessaoProvider)!.usuarioId,
            widget.parcela.id,
            DadosBaixa(
              data: lerData(_data.text)!,
              valor: lerReais(_valor.text)!,
              contaId: _contaId,
              formaPagamentoId: _formaId,
              observacoes: _obs.text,
            ),
          );
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para esta ação.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.parcela;
    final despesa = widget.tipo == TipoLancamento.despesa;
    return AlertDialog(
      title: Text(
        '${despesa ? 'Pagamento' : 'Recebimento'} da parcela '
        '${p.numero}/${p.totalParcelas}',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Valor da parcela ${formatarDinheiro(p.valor)} · falta '
                '${formatarDinheiro(p.valor - p.valorPago)}',
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('baixa.valor'),
                controller: _valor,
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$) *',
                  helperText: 'Pode ser só uma parte',
                ),
                validator: validarReais,
              ),
              const SizedBox(height: 10),
              CampoData(controller: _data, rotulo: 'Data'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _formaId,
                decoration: const InputDecoration(labelText: 'Forma'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('—'),
                  ),
                  for (final f in _formas)
                    DropdownMenuItem<String?>(value: f.id, child: Text(f.nome)),
                ],
                onChanged: (v) => setState(() => _formaId = v),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _contaId,
                decoration: const InputDecoration(labelText: 'Conta'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('—'),
                  ),
                  for (final c in _contas)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.nome)),
                ],
                onChanged: (v) => setState(() => _contaId = v),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _obs,
                decoration: const InputDecoration(labelText: 'Observações'),
              ),
              if (_erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _erro!,
                    style: const TextStyle(color: CoresAquaplin.erro),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('baixa.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Registrar'),
        ),
      ],
    );
  }
}
