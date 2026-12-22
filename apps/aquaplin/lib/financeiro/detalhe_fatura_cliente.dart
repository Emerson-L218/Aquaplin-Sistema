import 'dart:typed_data';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../orcamentos/tela_orcamentos.dart'
    show enviarWhatsAppProvider, marcaPdf, salvarPdfProvider;
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'dialogo_nova_fatura.dart' show CamposPessoaFatura;
import 'detalhe_lancamento.dart';
import 'lembrar_pagamento.dart';
import 'tela_faturas_clientes.dart';

/// Abre a fatura de um cliente.
Future<void> abrirFaturaCliente(BuildContext context, String id) =>
    showDialog<void>(
      context: context,
      builder: (_) => DetalheFaturaDialogo(faturaId: id),
    );

/// O PDF da fatura no modelo da AquaPlin.
Future<Uint8List> pdfDaFatura(WidgetRef ref, DetalheFaturaCliente d) async {
  final empresa = await ref.read(servicoOrcamentosProvider).dadosEmpresa();
  final pix = await ref
      .read(servicoFinanceiroProvider)
      .chavePix(ref.read(sessaoProvider)!.usuarioId);
  final m = await marcaPdf(ref);
  return gerarPdfFatura(
    d,
    empresa,
    logo: m.logo,
    assinatura: m.assinatura,
    fontes: m.fontes,
    chavePix: pix,
  );
}

/// Abre a conversa do cliente com a mensagem pronta e deixa o PDF da fatura
/// selecionado na pasta, para arrastar. Quem envia é a pessoa. Devolve o
/// aviso para a tela, ou `null` se não abriu.
Future<String?> enviarFaturaWhatsApp(WidgetRef ref, String faturaId) async {
  final usuario = ref.read(sessaoProvider)!.usuarioId;
  final fin = ref.read(servicoFinanceiroProvider);
  final d = await fin.detalheFaturaCliente(usuario, faturaId);
  final base = conversaDoCliente(d.cliente);
  if (base == null) {
    throw ErroRegra(
      d.completa.semCadastro
          ? 'Esta fatura está sem WhatsApp. Abra a fatura, clique em Alterar '
                'e preencha.'
          : 'O cliente não tem WhatsApp nem telefone cadastrado. Preencha na '
                'ficha do cliente.',
    );
  }
  final empresa = await ref.read(servicoOrcamentosProvider).dadosEmpresa();
  final texto = mensagemEnvioFatura(
    d.completa,
    empresa.nome,
    chavePix: await fin.chavePix(usuario),
  );
  // %20 nos espaços (o WhatsApp não entende o "+" de formulário).
  final caminho = await ref.read(enviarWhatsAppProvider)(
    d.nomeArquivoPdf,
    await pdfDaFatura(ref, d),
    Uri.parse('$base?text=${Uri.encodeComponent(texto)}'),
    subpasta: 'faturas',
  );
  if (caminho == null) return null;
  await fin.registrarEnvioFatura(usuario, faturaId);
  return 'Conversa aberta com a mensagem pronta. Arraste o PDF (já '
      'selecionado na pasta) para a conversa: $caminho';
}

/// Tudo de uma fatura: valores, ajustes, recebimentos e histórico.
class DetalheFaturaDialogo extends ConsumerStatefulWidget {
  const DetalheFaturaDialogo({super.key, required this.faturaId});
  final String faturaId;

  @override
  ConsumerState<DetalheFaturaDialogo> createState() =>
      _DetalheFaturaDialogoState();
}

class _DetalheFaturaDialogoState extends ConsumerState<DetalheFaturaDialogo> {
  DetalheFaturaCliente? _d;
  Object? _erro;
  bool _ocupado = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;
  String get _u => _sessao.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final d = await _fin.detalheFaturaCliente(_u, widget.faturaId);
      if (mounted) setState(() => _d = d);
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _acao(Future<void> Function() f, String? sucesso) async {
    setState(() => _ocupado = true);
    try {
      await f();
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      await _carregar();
      if (mounted && sucesso != null) mostrarAviso(context, sucesso);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  /// Uma janela que já gravou: recarrega se a pessoa confirmou.
  Future<void> _janela(Widget dialogo, String sucesso) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => dialogo,
    );
    if (ok == true) await _acao(() async {}, sucesso);
  }

  Future<void> _desfazer(AjusteFatura a) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Desfazer ajuste de ${formatarDinheiro(a.ajuste.valor.abs())}',
      rotulo: 'Motivo *',
      explicacao: 'O ajuste continua guardado no histórico, riscado.',
      confirmar: 'Desfazer',
    );
    if (motivo == null) return;
    await _acao(
      () => _fin.desfazerAjusteFatura(_u, a.ajuste.id, motivo),
      'Ajuste desfeito.',
    );
  }

  Future<void> _estornar(BaixaRow b) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Estornar recebimento de ${formatarDinheiro(b.valor)}',
      rotulo: 'Motivo do estorno *',
      explicacao:
          'Use quando o recebimento foi registrado errado. Ele continua '
          'guardado, marcado como estornado.',
      confirmar: 'Estornar',
    );
    if (motivo == null) return;
    await _acao(
      () => _fin.estornarBaixa(_u, b.id, motivo),
      'Recebimento estornado.',
    );
  }

  Future<void> _cancelar() async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Cancelar fatura',
      rotulo: 'Motivo *',
      explicacao: _d!.completa.tipo == TipoFatura.cobranca
          ? 'Só a fatura é cancelada. A conta a receber do serviço continua '
                'valendo e pode ganhar outra fatura.'
          : 'A fatura continua guardada, mas deixa de ser cobrada. Depois '
                'você pode gerar outra. Se houver recebimentos, estorne-os '
                'antes.',
      confirmar: 'Cancelar fatura',
    );
    if (motivo == null) return;
    await _acao(
      () => _fin.cancelarFatura(_u, widget.faturaId, motivo),
      'Fatura cancelada.',
    );
  }

  Future<void> _pdf() => _acao(() async {
    final d = _d!;
    final bytes = await pdfDaFatura(ref, d);
    final caminho = await ref.read(salvarPdfProvider)(d.nomeArquivoPdf, bytes);
    if (caminho != null && mounted) {
      mostrarAviso(context, 'PDF salvo em $caminho');
    }
  }, null);

  Future<void> _whatsApp() => _acao(() async {
    final aviso = await enviarFaturaWhatsApp(ref, widget.faturaId);
    if (aviso != null && mounted) mostrarAviso(context, aviso);
  }, null);

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      title: d == null ? null : _Cabecalho(d),
      content: SizedBox(
        width: 900,
        height: 540,
        child: _erro != null
            ? Text('Não foi possível abrir: $_erro')
            : d == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(child: _corpo(d)),
      ),
      actions: [
        // Em tela estreita os botões quebram a linha.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 2,
          runSpacing: 6,
          children: [
            if (d != null) ..._acoes(d),
            TextButton(
              key: const ValueKey('fatura.fechar'),
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _acoes(DetalheFaturaCliente d) {
    final gera =
        _sessao.pode(P.financeiroLancar) &&
        _sessao.pode(P.mensalidadesGerenciar);
    final admin = _sessao.pode(P.financeiroAprovar);
    final c = d.completa;
    final rascunho = c.situacao == SituacaoFaturaCliente.rascunho;
    final ativa = c.situacao != SituacaoFaturaCliente.cancelada;
    VoidCallback? livre(VoidCallback f) => _ocupado ? null : f;
    return [
      if (gera && ativa && (rascunho || admin))
        TextButton.icon(
          key: const ValueKey('fatura.cancelar'),
          style: TextButton.styleFrom(foregroundColor: CoresAquaplin.erro),
          onPressed: livre(_cancelar),
          icon: const Icon(Icons.block, size: 18),
          label: const Text('Cancelar fatura'),
        ),
      TextButton.icon(
        key: const ValueKey('fatura.pdf'),
        onPressed: livre(_pdf),
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: const Text('Salvar PDF'),
      ),
      if (c.emitida && _sessao.pode(P.financeiroLancar))
        TextButton.icon(
          key: const ValueKey('fatura.whatsapp'),
          onPressed: livre(_whatsApp),
          icon: const Icon(Icons.chat_outlined, size: 18),
          label: const Text('WhatsApp'),
        ),
      if (gera && ativa)
        TextButton.icon(
          key: const ValueKey('fatura.alterar'),
          onPressed: livre(
            () => _janela(_DialogoAlterar(d.fatura), 'Fatura alterada.'),
          ),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Alterar'),
        ),
      if (admin && ativa)
        OutlinedButton.icon(
          key: const ValueKey('fatura.ajustar'),
          onPressed: livre(
            () => _janela(DialogoAjusteFatura(d.fatura), 'Fatura ajustada.'),
          ),
          icon: const Icon(Icons.tune, size: 18),
          label: const Text('Ajustar valor'),
        ),
      if (gera && rascunho)
        FilledButton.icon(
          key: const ValueKey('fatura.emitir'),
          onPressed: livre(
            () => _acao(
              () => _fin.emitirFaturas(_u, [d.fatura.id]),
              'Fatura emitida.',
            ),
          ),
          icon: const Icon(Icons.done, size: 18),
          label: const Text('Emitir'),
        ),
      if (_sessao.pode(P.financeiroLancar) && c.saldo > 0 && c.parcela != null)
        FilledButton.icon(
          key: const ValueKey('fatura.receber'),
          onPressed: livre(
            () => _janela(
              DialogoBaixa(parcela: c.parcela!, tipo: TipoLancamento.receita),
              'Recebimento registrado.',
            ),
          ),
          icon: const Icon(Icons.payments_outlined, size: 18),
          label: const Text('Receber'),
        ),
    ];
  }

  Widget _corpo(DetalheFaturaCliente d) {
    final f = d.fatura;
    final c = d.completa;
    final documento = textoOuNulo(d.cliente.documento);
    final ativa = c.situacao != SituacaoFaturaCliente.cancelada;
    const pequeno = TextStyle(fontSize: 12.5);
    TextStyle riscado(bool sim) => TextStyle(
      fontSize: 12.5,
      decoration: sim ? TextDecoration.lineThrough : null,
      color: sim ? CoresAquaplin.textoSecundario : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!ativa)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Cancelada em '
              '${f.canceladaEm == null ? '—' : formatarDataHora(f.canceladaEm!)}'
              ': ${f.motivoCancelamento ?? ''}',
              style: const TextStyle(color: CoresAquaplin.erro),
            ),
          ),
        LinhaAdaptavel(
          children: [
            Expanded(
              child: Secao(
                titulo: 'Fatura',
                child: Column(
                  children: [
                    LinhaInfo(
                      'Cliente',
                      '${d.cliente.nome}${c.semCadastro ? ' (sem cadastro)' : ''}',
                    ),
                    if (c.semCadastro)
                      LinhaInfo(
                        'WhatsApp',
                        f.pessoaWhatsapp == null
                            ? '—'
                            : formatarTelefone(f.pessoaWhatsapp),
                      ),
                    LinhaInfo(
                      'CPF/CNPJ',
                      documento == null ? '—' : formatarDocumento(documento),
                    ),
                    LinhaInfo(
                      'Mês de referência',
                      '${nomeMes(f.competencia)}'
                          '${c.mensal ? '' : ' · fatura avulsa'}',
                    ),
                    LinhaInfo('Serviços prestados', f.descricao),
                    LinhaInfo(
                      'Emissão',
                      f.emitidaEm == null
                          ? '—'
                          : formatarDataHora(f.emitidaEm!),
                    ),
                    LinhaInfo('Vencimento', formatarData(f.vencimento)),
                    if (textoOuNulo(f.observacoes) != null)
                      LinhaInfo('Observações', f.observacoes!),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10, height: 10),
            Expanded(
              child: Secao(
                titulo: 'Valores',
                child: Column(
                  children: [
                    LinhaInfo(
                      'Valor original',
                      formatarDinheiro(f.valorOriginal),
                    ),
                    LinhaInfo('Ajustes', textoAjustes(c.ajustes)),
                    LinhaInfo('Valor final', formatarDinheiro(f.valorFinal)),
                    if (c.emitida) ...[
                      LinhaInfo('Recebido', formatarDinheiro(c.recebido)),
                      LinhaInfo('Falta receber', formatarDinheiro(c.saldo)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Ajustes desta fatura',
          child: d.ajustes.isEmpty
              ? Text(
                  c.mensal
                      ? 'Nenhum ajuste. A mensalidade do cadastro nunca muda '
                            'com um ajuste.'
                      : 'Nenhum ajuste.',
                  style: pequeno,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final a in d.ajustes)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${formatarDataHora(a.ajuste.criadoEm)} · '
                              '${a.usuario ?? '—'} · ${a.tipo.nome} · de '
                              '${formatarDinheiro(a.ajuste.valorAnterior)} '
                              'para ${formatarDinheiro(a.ajuste.valorNovo)} · '
                              '${a.ajuste.justificativa}'
                              '${a.desfeito ? ' · DESFEITO: ${a.ajuste.motivoDesfazer ?? ''}' : ''}',
                              style: riscado(a.desfeito),
                            ),
                          ),
                          if (!a.desfeito &&
                              ativa &&
                              _sessao.pode(P.financeiroAprovar))
                            TextButton(
                              key: ValueKey('fatura.desfazer.${a.ajuste.id}'),
                              onPressed: () => _desfazer(a),
                              child: const Text('Desfazer'),
                            ),
                        ],
                      ),
                  ],
                ),
        ),
        if (d.recebimentos.isNotEmpty) ...[
          const SizedBox(height: 10),
          Secao(
            titulo: 'Recebimentos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final b in d.recebimentos)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${formatarData(b.data)} · '
                          '${formatarDinheiro(b.valor)}'
                          '${d.conciliados[b.id] == null ? '' : ' · conciliado com o banco: ${d.conciliados[b.id]!.descricao}'}'
                          '${b.estornadaEm == null ? '' : ' · ESTORNADO: ${b.motivoEstorno ?? ''}'}',
                          style: riscado(b.estornadaEm != null),
                        ),
                      ),
                      if (b.estornadaEm == null &&
                          !d.conciliados.containsKey(b.id) &&
                          _sessao.pode(P.financeiroLancar))
                        TextButton(
                          onPressed: () => _estornar(b),
                          child: const Text('Estornar'),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Secao(
          titulo: 'Histórico',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final i in d.historico) LinhaHistoricoFinanceiro(i),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho(this.d);
  final DetalheFaturaCliente d;

  @override
  Widget build(BuildContext context) {
    final f = d.fatura;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(gradient: CoresAquaplin.degradeCabecalho),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${f.numero == null ? 'Fatura' : formatarNumeroFatura(f.numero!)}'
              ' · ${d.cliente.nome} · ${mesAno(f.competencia)} · '
              '${d.completa.textoSituacao}',
              key: const ValueKey('fatura.titulo'),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatarDinheiro(f.valorFinal),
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

/// Ajuste pontual do valor, com justificativa e o novo valor na hora.
class DialogoAjusteFatura extends ConsumerStatefulWidget {
  const DialogoAjusteFatura(this.fatura, {super.key});
  final FaturaRow fatura;

  @override
  ConsumerState<DialogoAjusteFatura> createState() =>
      _DialogoAjusteFaturaState();
}

class _DialogoAjusteFaturaState extends ConsumerState<DialogoAjusteFatura> {
  final _form = GlobalKey<FormState>();
  final _valor = TextEditingController();
  final _motivo = TextEditingController();
  TipoAjusteFatura _tipo = TipoAjusteFatura.desconto;
  String? _erro;
  bool _salvando = false;

  @override
  void dispose() {
    _valor.dispose();
    _motivo.dispose();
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
          .ajustarFatura(
            ref.read(sessaoProvider)!.usuarioId,
            widget.fatura.id,
            tipo: _tipo,
            valor: lerReais(_valor.text)!,
            justificativa: _motivo.text,
          );
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      if (mounted) setState(() => _erro = 'Só o administrador pode ajustar.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final atual = widget.fatura.valorFinal;
    final v = lerReais(_valor.text);
    final novo = v == null ? atual : atual + _tipo.diferenca(v, atual);
    return AlertDialog(
      title: const Text('Ajustar o valor da fatura'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Vale só para esta fatura. A mensalidade do cadastro do '
                  'cliente continua a mesma.',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TipoAjusteFatura>(
                  key: const ValueKey('ajuste.tipo'),
                  initialValue: _tipo,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de ajuste *',
                  ),
                  items: [
                    for (final t in TipoAjusteFatura.values)
                      DropdownMenuItem(value: t, child: Text(t.nome)),
                  ],
                  onChanged: (t) => setState(() => _tipo = t!),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('ajuste.valor'),
                  controller: _valor,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: _tipo.sinal == 0
                        ? 'Novo valor final (R\$) *'
                        : 'Valor do ajuste (R\$) *',
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: validarReais,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('ajuste.motivo'),
                  controller: _motivo,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Justificativa *',
                    hintText: 'Ex.: não houve visita na 2ª semana',
                  ),
                  validator: (t) => (t ?? '').trim().isEmpty
                      ? 'Escreva a justificativa'
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  'De ${formatarDinheiro(atual)} para ${formatarDinheiro(novo)}',
                  key: const ValueKey('ajuste.previa'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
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
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('ajuste.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar ajuste'),
        ),
      ],
    );
  }
}

/// Descrição dos serviços, vencimento e observações.
class _DialogoAlterar extends ConsumerStatefulWidget {
  const _DialogoAlterar(this.fatura);
  final FaturaRow fatura;

  @override
  ConsumerState<_DialogoAlterar> createState() => _DialogoAlterarState();
}

class _DialogoAlterarState extends ConsumerState<_DialogoAlterar> {
  final _form = GlobalKey<FormState>();
  late final _descricao = TextEditingController(text: widget.fatura.descricao);
  late final _vencimento = TextEditingController(
    text: formatarData(widget.fatura.vencimento),
  );
  late final _obs = TextEditingController(text: widget.fatura.observacoes);
  late final _nome = TextEditingController(text: widget.fatura.pessoaNome);
  late final _whatsapp = TextEditingController(
    text: formatarTelefone(widget.fatura.pessoaWhatsapp),
  );
  late final _documento = TextEditingController(
    text: formatarDocumento(widget.fatura.pessoaDocumento),
  );
  bool get _mensal => widget.fatura.tipo == TipoFatura.mensal.codigo;
  bool get _semCadastro => widget.fatura.clienteId == null;
  bool _salvando = false;

  @override
  void dispose() {
    _descricao.dispose();
    _vencimento.dispose();
    _obs.dispose();
    _nome.dispose();
    _whatsapp.dispose();
    _documento.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .alterarFatura(
            ref.read(sessaoProvider)!.usuarioId,
            widget.fatura.id,
            descricao: _descricao.text,
            vencimento: lerData(_vencimento.text)!,
            observacoes: _obs.text,
            pessoa: _semCadastro
                ? PessoaFatura(
                    nome: _nome.text,
                    whatsapp: _whatsapp.text,
                    documento: _documento.text,
                  )
                : null,
          );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Alterar dados da fatura'),
    content: SizedBox(
      width: 460,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_semCadastro) ...[
                TextFormField(
                  key: const ValueKey('alterar.nome'),
                  controller: _nome,
                  decoration: const InputDecoration(labelText: 'Nome *'),
                  validator: (t) =>
                      (t ?? '').trim().isEmpty ? 'Informe o nome' : null,
                ),
                const SizedBox(height: 10),
                CamposPessoaFatura(whatsapp: _whatsapp, documento: _documento),
                const SizedBox(height: 10),
              ],
              TextFormField(
                key: const ValueKey('alterar.descricao'),
                controller: _descricao,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Serviços prestados *',
                  helperText: _mensal
                      ? 'A próxima fatura do cliente já vem com este texto'
                      : null,
                ),
                validator: (t) =>
                    (t ?? '').trim().isEmpty ? 'Descreva os serviços' : null,
              ),
              const SizedBox(height: 10),
              CampoData(controller: _vencimento, rotulo: 'Vencimento'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _obs,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observações (aparecem no PDF)',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _salvando ? null : () => Navigator.pop(context, false),
        child: const Text('Voltar'),
      ),
      FilledButton(
        key: const ValueKey('alterar.salvar'),
        onPressed: _salvando ? null : _salvar,
        child: const Text('Salvar'),
      ),
    ],
  );
}
