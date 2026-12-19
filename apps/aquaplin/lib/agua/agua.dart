import 'dart:math' as math;

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../estoque/dialogos_estoque.dart';
import '../servicos/servicos_cliente.dart' show comHoraAtual;
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

// ---------------------------------------------------------------------------
// Cores e textos
// ---------------------------------------------------------------------------

Color corSituacaoAgua(SituacaoAgua s) => switch (s) {
  SituacaoAgua.ideal => CoresAquaplin.sucesso,
  SituacaoAgua.atencao => CoresAquaplin.alerta,
  SituacaoAgua.fora => CoresAquaplin.erro,
};

/// "7,4" (pH) ou "2,5 ppm".
String textoParametro(ParametroAgua p, double v, {bool unidade = true}) {
  final n = formatarNumero(v, casas: p.casas);
  return unidade && p.unidade.isNotEmpty ? '$n ${p.unidade}' : n;
}

/// "7,2 a 7,6".
String textoFaixa(ParametroAgua p, FaixaAgua f) =>
    '${textoParametro(p, f.minIdeal, unidade: false)} a '
    '${textoParametro(p, f.maxIdeal)}';

/// Etiqueta colorida com um valor medido ("pH 7,4").
class SeloAgua extends StatelessWidget {
  const SeloAgua({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.situacao,
  });

  final String rotulo;
  final String valor;
  final SituacaoAgua situacao;

  @override
  Widget build(BuildContext context) {
    final cor = corSituacaoAgua(situacao);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.1),
        border: Border.all(color: cor.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$rotulo ',
              style: const TextStyle(color: CoresAquaplin.textoSecundario),
            ),
            TextSpan(
              text: valor,
              style: TextStyle(color: cor, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 12.5),
      ),
    );
  }
}

/// Valores de uma medição em etiquetas coloridas (verde, amarelo, vermelho).
class ResumoMedicao extends StatelessWidget {
  const ResumoMedicao({super.key, required this.dados, required this.faixas});

  final DadosMedicao dados;
  final Map<ParametroAgua, FaixaAgua> faixas;

  @override
  Widget build(BuildContext context) {
    final combinado = cloroCombinado(dados.cloroLivre, dados.cloroTotal);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final p in ParametroAgua.values)
          if (dados.valor(p) case final v?)
            SeloAgua(
              rotulo: p == ParametroAgua.alcalinidade ? 'Alcalinidade' : p.nome,
              valor: textoParametro(p, v),
              situacao: faixas[p]!.avaliar(v),
            ),
        if (combinado != null && combinado > 0)
          SeloAgua(
            rotulo: 'Combinado',
            valor: '${formatarNumero(combinado, casas: 1)} ppm',
            situacao: situacaoCloroCombinado(combinado),
          ),
        if (dados.aspecto case final a?)
          SeloAgua(
            rotulo: 'Água',
            valor: a.nome.toLowerCase(),
            situacao: a == AspectoAgua.cristalina
                ? SituacaoAgua.ideal
                : SituacaoAgua.atencao,
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Medir a água (celular e PC)
// ---------------------------------------------------------------------------

/// Abre a medição da água; as sugestões de correção podem ser aplicadas
/// ali mesmo. Retorna `true` se gravou algo.
Future<bool> medirAgua(
  BuildContext context, {
  required String clienteId,
  String? servicoId,
  MedicaoDetalhe? existente,
}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DialogoMedicao(
      clienteId: clienteId,
      servicoId: servicoId,
      existente: existente,
    ),
  );
  return r ?? false;
}

/// No celular a janela usa quase toda a largura da tela.
EdgeInsets _margemDialogo(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600
    ? const EdgeInsets.symmetric(horizontal: 10, vertical: 24)
    : const EdgeInsets.symmetric(horizontal: 40, vertical: 24);

class DialogoMedicao extends ConsumerStatefulWidget {
  const DialogoMedicao({
    super.key,
    required this.clienteId,
    this.servicoId,
    this.existente,
  });

  final String clienteId;
  final String? servicoId;

  /// Medição já salva que está sendo corrigida (abre preenchida).
  final MedicaoDetalhe? existente;

  @override
  ConsumerState<DialogoMedicao> createState() => _DialogoMedicaoState();
}

class _DialogoMedicaoState extends ConsumerState<DialogoMedicao> {
  final _campos = {
    for (final p in ParametroAgua.values) p: TextEditingController(),
  };
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _observacoes = TextEditingController();
  AspectoAgua? _aspecto;
  String? _piscinaId;
  List<FichaPiscina> _piscinas = const [];
  MedicaoDetalhe? _ultima;
  Map<ParametroAgua, FaixaAgua>? _faixas;
  String? _erro;
  bool _salvando = false;

  /// Depois de salvar: sugestões de correção (ideia C).
  List<SugestaoCorrecao>? _sugestoes;
  double? _volume;
  final _aplicadas = <String>{};

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    if (widget.existente case final e?) {
      for (final p in ParametroAgua.values) {
        final v = e.dados.valor(p);
        _campos[p]!.text = v == null ? '' : formatarNumero(v, casas: p.casas);
      }
      _data.text = formatarData(e.medicao.data);
      _observacoes.text = e.medicao.observacoes ?? '';
      _aspecto = e.dados.aspecto;
    }
    for (final c in _campos.values) {
      c.addListener(() => setState(() {}));
    }
    _carregar();
  }

  Future<void> _carregar() async {
    final agua = ref.read(servicoAguaProvider);
    final piscinas = await ref
        .read(servicoPiscinasProvider)
        .listar(_u, widget.clienteId, incluirDesativadas: false);
    final faixas = await agua.faixas();
    final ultima = await agua.ultima(_u, widget.clienteId);
    if (!mounted) return;
    final existente = widget.existente;
    setState(() {
      _piscinas = piscinas;
      _faixas = faixas;
      _ultima = existente == null ? ultima : null;
      _piscinaId = existente != null
          ? existente.medicao.piscinaId
          : ultima?.medicao.piscinaId ??
                (piscinas.length == 1 ? piscinas.single.id : null);
    });
  }

  @override
  void dispose() {
    for (final c in [..._campos.values, _data, _observacoes]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _ler(ParametroAgua p) {
    try {
      return lerDecimal(_campos[p]!.text);
    } on FormatException {
      return null;
    }
  }

  /// Botões + e − (ideia B): partem do valor digitado, da última medição
  /// ou do meio da faixa ideal.
  void _somar(ParametroAgua p, int sinal) {
    final base = _ler(p) ?? _ultima?.dados.valor(p) ?? _faixas![p]!.alvo;
    final v = math.max(0.0, base + sinal * p.passo);
    _campos[p]!.text = formatarNumero(v, casas: p.casas);
  }

  /// "Repetir a última" (ideia B): copia os valores para só ajustar.
  void _repetirUltima() {
    final u = _ultima!.dados;
    for (final p in ParametroAgua.values) {
      final v = u.valor(p);
      _campos[p]!.text = v == null ? '' : formatarNumero(v, casas: p.casas);
    }
    setState(() => _aspecto = u.aspecto);
  }

  DadosMedicao? _montar() {
    final data = lerData(_data.text);
    if (data == null) {
      setState(() => _erro = 'Informe a data (dd/mm/aaaa).');
      return null;
    }
    for (final p in ParametroAgua.values) {
      if (_campos[p]!.text.trim().isNotEmpty && _ler(p) == null) {
        setState(() => _erro = '${p.nome}: digite só números, ex.: 7,4');
        return null;
      }
    }
    final antes = widget.existente?.medicao;
    final d = DadosMedicao(
      data: antes != null && formatarData(antes.data) == formatarData(data)
          ? antes.data
          : comHoraAtual(data),
      piscinaId: _piscinaId,
      servicoId: antes?.servicoId ?? widget.servicoId,
      tecnicoId: antes?.tecnicoId,
      ph: _ler(ParametroAgua.ph),
      alcalinidade: _ler(ParametroAgua.alcalinidade),
      cloroLivre: _ler(ParametroAgua.cloroLivre),
      cloroTotal: _ler(ParametroAgua.cloroTotal),
      aspecto: _aspecto,
      observacoes: _observacoes.text,
    );
    final problemas = d.problemas();
    if (problemas.isNotEmpty) {
      setState(() => _erro = problemas.first);
      return null;
    }
    return d;
  }

  Future<void> _salvar() async {
    final d = _montar();
    if (d == null) return;
    setState(() {
      _erro = null;
      _salvando = true;
    });
    try {
      final agua = ref.read(servicoAguaProvider);
      if (widget.existente case final e?) {
        await agua.alterar(_u, e.medicao.id, d);
      } else {
        await agua.registrar(_u, widget.clienteId, d);
      }
      ref.read(versaoAguaProvider.notifier).alterou();
      final sugestoes = await agua.sugerir(_u, widget.clienteId, d);
      if (!mounted) return;
      if (sugestoes.isEmpty) {
        Navigator.of(context).pop(true);
        return;
      }
      final piscina = _piscinas
          .where((p) => p.id == (_piscinaId ?? _piscinas.singleOrNull?.id))
          .firstOrNull;
      setState(() {
        _sugestoes = sugestoes;
        _volume = piscina?.piscina.volumeM3;
      });
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado catch (e) {
      setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _aplicar(SugestaoCorrecao s) async {
    final p = s.parametro;
    final atual = _ler(p)!;
    final r = await showDialog<Object>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoLancamento(
        clienteId: widget.clienteId,
        tipo: TipoLancamentoEstoque.saida,
        produto: s.produto,
        quantidade: s.quantidade,
        observacoes:
            'Correção de ${p.nome}: de ${textoParametro(p, atual)} para '
            '${textoParametro(p, s.alvo)}',
      ),
    );
    if (r != null) {
      ref.read(versaoEstoqueProvider.notifier).alterou();
      setState(() => _aplicadas.add(s.produto.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sugestoes case final s?) return _telaSugestoes(s);
    final faixas = _faixas;
    return AlertDialog(
      insetPadding: _margemDialogo(context),
      title: Text(
        widget.existente == null ? 'Medir a água' : 'Corrigir a medição',
      ),
      content: SizedBox(
        width: 520,
        child: faixas == null
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_ultima case final u?) ...[
                      Text(
                        'Última medição · ${formatarData(u.medicao.data)}'
                        '${u.tecnicoNome == null ? '' : ' · ${u.tecnicoNome}'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ResumoMedicao(dados: u.dados, faixas: faixas),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('agua.repetir'),
                          onPressed: _repetirUltima,
                          icon: const Icon(Icons.content_copy, size: 16),
                          label: const Text('Repetir valores da última'),
                        ),
                      ),
                      const Divider(),
                    ],
                    if (_piscinas.length > 1)
                      DropdownButtonFormField<String>(
                        key: const ValueKey('agua.piscina'),
                        initialValue: _piscinaId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Piscina'),
                        items: [
                          for (final p in _piscinas)
                            DropdownMenuItem(
                              value: p.id,
                              child: Text(
                                '${p.piscina.identificacao} · '
                                '${formatarNumero(p.piscina.volumeM3)} m³',
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _piscinaId = v),
                      ),
                    for (final p in ParametroAgua.values)
                      _linhaParametro(p, faixas[p]!),
                    _linhaCombinado(),
                    const SizedBox(height: 10),
                    const Text(
                      'Aspecto da água',
                      style: TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final a in AspectoAgua.values)
                          ChoiceChip(
                            key: ValueKey('agua.aspecto.${a.codigo}'),
                            label: Text(a.nome),
                            selected: _aspecto == a,
                            onSelected: (s) =>
                                setState(() => _aspecto = s ? a : null),
                          ),
                      ],
                    ),
                    TextField(
                      key: const ValueKey('agua.data'),
                      controller: _data,
                      decoration: const InputDecoration(
                        labelText: 'Data',
                        hintText: 'dd/mm/aaaa',
                      ),
                    ),
                    TextField(
                      key: const ValueKey('agua.observacoes'),
                      controller: _observacoes,
                      decoration: const InputDecoration(
                        labelText: 'Observações',
                      ),
                    ),
                    if (_erro case final e?) ...[
                      const SizedBox(height: 8),
                      Text(
                        e,
                        style: const TextStyle(color: CoresAquaplin.erro),
                      ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('agua.salvar'),
          onPressed: _salvando || faixas == null ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }

  Widget _linhaParametro(ParametroAgua p, FaixaAgua f) {
    final v = _ler(p);
    final situacao = v == null ? null : f.avaliar(v);
    final cor = situacao == null ? null : corSituacaoAgua(situacao);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${p.nome}${p.unidade.isEmpty ? '' : ' (${p.unidade})'}'
                  '${p.obrigatorio ? ' *' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  situacao == null
                      ? 'ideal ${textoFaixa(p, f)}'
                      : '${situacao.nome} · ideal ${textoFaixa(p, f)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cor ?? CoresAquaplin.textoSecundario,
                    fontWeight: situacao == null ? null : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('agua.menos.${p.codigo}'),
            tooltip: 'Menos ${formatarNumero(p.passo, casas: p.casas)}',
            onPressed: () => _somar(p, -1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 84,
            child: TextField(
              key: ValueKey('agua.valor.${p.codigo}'),
              controller: _campos[p],
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: cor,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: cor != null,
                fillColor: cor?.withValues(alpha: 0.08),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('agua.mais.${p.codigo}'),
            tooltip: 'Mais ${formatarNumero(p.passo, casas: p.casas)}',
            onPressed: () => _somar(p, 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  Widget _linhaCombinado() {
    final c = cloroCombinado(
      _ler(ParametroAgua.cloroLivre),
      _ler(ParametroAgua.cloroTotal),
    );
    if (c == null) return const SizedBox.shrink();
    final s = situacaoCloroCombinado(c);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        'Cloro combinado: ${formatarNumero(c, casas: 1)} ppm'
        '${s == SituacaoAgua.ideal ? '' : ' (acima de 0,2: fazer supercloração)'}',
        key: const ValueKey('agua.combinado'),
        style: TextStyle(
          fontSize: 12,
          color: corSituacaoAgua(s),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _telaSugestoes(List<SugestaoCorrecao> sugestoes) {
    final sessao = ref.watch(sessaoProvider)!;
    final podeAplicar = sessao.pode(P.estoqueAplicar);
    return AlertDialog(
      insetPadding: _margemDialogo(context),
      title: const Text('Medição guardada'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sugestão de correção',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: CoresAquaplin.marinho,
                ),
              ),
              const SizedBox(height: 6),
              for (final s in sugestoes)
                Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s.produto.produto.nome}: '
                                '${formatarQuantidade(s.quantidade, s.unidade)}',
                                key: ValueKey(
                                  'agua.sugestao.${s.produto.produto.nome}',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${s.sobe ? 'Sobe' : 'Baixa'} o ${s.parametro.nome} '
                                'de ${textoParametro(s.parametro, _ler(s.parametro)!)} '
                                'para ${textoParametro(s.parametro, s.alvo)} · '
                                '${s.produto.produto.marca}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                s.temNoCliente
                                    ? 'O cliente tem '
                                          '${formatarQuantidade(s.saldoNoCliente!, s.unidade)} em casa'
                                    : 'O cliente não tem este produto em casa',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: s.temNoCliente
                                      ? CoresAquaplin.sucesso
                                      : CoresAquaplin.alerta,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_aplicadas.contains(s.produto.id))
                          const Chip(
                            avatar: Icon(Icons.check, size: 16),
                            label: Text('Aplicado'),
                          )
                        else if (podeAplicar)
                          FilledButton.tonal(
                            key: ValueKey(
                              'agua.aplicar.${s.produto.produto.nome}',
                            ),
                            onPressed: () => _aplicar(s),
                            child: const Text('Aplicar'),
                          ),
                      ],
                    ),
                  ),
                ),
              Text(
                'Calculado pelo volume da piscina'
                '${_volume == null ? '' : ' (${formatarQuantidade(_volume!)} m³)'} '
                'e pela dose cadastrada no produto, para chegar ao meio da '
                'faixa ideal. Confira o rótulo antes de aplicar.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          key: const ValueKey('agua.concluir'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Concluir'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Aba "Água" da ficha do cliente (PC)
// ---------------------------------------------------------------------------

class SecaoAgua extends ConsumerStatefulWidget {
  const SecaoAgua({
    super.key,
    required this.clienteId,
    required this.clienteArquivado,
  });

  final String clienteId;
  final bool clienteArquivado;

  @override
  ConsumerState<SecaoAgua> createState() => _SecaoAguaState();
}

class _SecaoAguaState extends ConsumerState<SecaoAgua> {
  ParametroAgua _grafico = ParametroAgua.ph;
  String? _piscinaId;

  @override
  Widget build(BuildContext context) {
    ref.watch(versaoAguaProvider);
    final sessao = ref.watch(sessaoProvider)!;
    final faixas = ref.watch(faixasAguaProvider).value;
    return FutureBuilder<List<MedicaoDetalhe>>(
      future: ref
          .read(servicoAguaProvider)
          .listar(sessao.usuarioId, widget.clienteId),
      builder: (context, snap) {
        final todas = snap.data;
        if (todas == null || faixas == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final piscinas = {
          for (final m in todas) ?m.medicao.piscinaId: m.piscinaNome ?? '—',
        };
        final lista = _piscinaId == null
            ? todas
            : todas.where((m) => m.medicao.piscinaId == _piscinaId).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (sessao.pode(P.servicosRegistrar) &&
                    !widget.clienteArquivado)
                  FilledButton.icon(
                    key: const ValueKey('agua.nova'),
                    onPressed: () async {
                      if (await medirAgua(
                        context,
                        clienteId: widget.clienteId,
                      )) {
                        ref.read(versaoAguaProvider.notifier).alterou();
                      }
                    },
                    icon: const Icon(Icons.water_drop_outlined),
                    label: const Text('Nova medição'),
                  ),
                const SizedBox(width: 10),
                if (piscinas.length > 1)
                  DropdownButton<String?>(
                    value: _piscinaId,
                    items: [
                      const DropdownMenuItem(child: Text('Todas as piscinas')),
                      for (final MapEntry(:key, :value) in piscinas.entries)
                        DropdownMenuItem(value: key, child: Text(value)),
                    ],
                    onChanged: (v) => setState(() => _piscinaId = v),
                  ),
                const Spacer(),
                if (sessao.pode(P.configuracoesGerais))
                  TextButton.icon(
                    key: const ValueKey('agua.faixas'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const DialogoFaixasAgua(),
                    ),
                    icon: const Icon(Icons.tune, size: 18),
                    label: const Text('Faixas ideais'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (lista.isEmpty)
              const Secao(
                titulo: 'Parâmetros da água',
                child: Text(
                  'Nenhuma medição ainda. As medições feitas pelo técnico no '
                  'celular aparecem aqui depois da sincronização.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              )
            else ...[
              Secao(
                titulo: 'Evolução',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final p in ParametroAgua.values)
                          ChoiceChip(
                            key: ValueKey('agua.grafico.${p.codigo}'),
                            label: Text(p.nome),
                            selected: _grafico == p,
                            onSelected: (_) => setState(() => _grafico = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GraficoAgua(
                      parametro: _grafico,
                      faixa: faixas[_grafico]!,
                      medicoes: lista.take(30).toList().reversed.toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Secao(
                titulo: 'Medições (${lista.length})',
                child: _TabelaMedicoes(
                  medicoes: lista,
                  faixas: faixas,
                  podeExcluir: sessao.pode(P.clientesEditar),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TabelaMedicoes extends ConsumerWidget {
  const _TabelaMedicoes({
    required this.medicoes,
    required this.faixas,
    required this.podeExcluir,
  });

  final List<MedicaoDetalhe> medicoes;
  final Map<ParametroAgua, FaixaAgua> faixas;
  final bool podeExcluir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DataCell valor(ParametroAgua p, double? v) => DataCell(
      v == null
          ? const Text('—')
          : Text(
              textoParametro(p, v, unidade: false),
              style: TextStyle(
                color: corSituacaoAgua(faixas[p]!.avaliar(v)),
                fontWeight: FontWeight.w700,
              ),
            ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 34,
        dataRowMinHeight: 30,
        dataRowMaxHeight: 40,
        columnSpacing: 18,
        columns: [
          const DataColumn(label: Text('Data')),
          const DataColumn(label: Text('Piscina')),
          const DataColumn(label: Text('pH'), numeric: true),
          const DataColumn(label: Text('Cloro livre'), numeric: true),
          const DataColumn(label: Text('Cloro total'), numeric: true),
          const DataColumn(label: Text('Combinado'), numeric: true),
          const DataColumn(label: Text('Alcalinidade'), numeric: true),
          const DataColumn(label: Text('Aspecto')),
          const DataColumn(label: Text('Técnico')),
          const DataColumn(label: Text('Observações')),
          if (podeExcluir) const DataColumn(label: Text('')),
        ],
        rows: [
          for (final m in medicoes)
            DataRow(
              cells: [
                DataCell(Text(formatarData(m.medicao.data))),
                DataCell(Text(m.piscinaNome ?? '—')),
                valor(ParametroAgua.ph, m.medicao.ph),
                valor(ParametroAgua.cloroLivre, m.medicao.cloroLivre),
                valor(ParametroAgua.cloroTotal, m.medicao.cloroTotal),
                DataCell(() {
                  final c = cloroCombinado(
                    m.medicao.cloroLivre,
                    m.medicao.cloroTotal,
                  );
                  if (c == null) return const Text('—');
                  return Text(
                    formatarNumero(c, casas: 1),
                    style: TextStyle(
                      color: corSituacaoAgua(situacaoCloroCombinado(c)),
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }()),
                valor(ParametroAgua.alcalinidade, m.medicao.alcalinidade),
                DataCell(
                  Text(AspectoAgua.doCodigo(m.medicao.aspecto)?.nome ?? '—'),
                ),
                DataCell(Text(m.tecnicoNome ?? '—')),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      m.medicao.observacoes ?? '',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (podeExcluir)
                  DataCell(
                    IconButton(
                      tooltip: 'Excluir medição digitada errada',
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: CoresAquaplin.erro,
                      ),
                      onPressed: () async {
                        if (!await confirmar(
                          context,
                          titulo: 'Excluir medição',
                          mensagem:
                              'Excluir a medição de '
                              '${formatarData(m.medicao.data)}? Ela fica '
                              'guardada no histórico de alterações.',
                          acao: 'Excluir',
                        )) {
                          return;
                        }
                        await ref
                            .read(servicoAguaProvider)
                            .excluir(
                              ref.read(sessaoProvider)!.usuarioId,
                              m.medicao.id,
                            );
                        ref.read(versaoAguaProvider.notifier).alterou();
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Gráfico de linha de um parâmetro, com a faixa ideal em verde.
class GraficoAgua extends StatelessWidget {
  const GraficoAgua({
    super.key,
    required this.parametro,
    required this.faixa,
    required this.medicoes,
  });

  final ParametroAgua parametro;
  final FaixaAgua faixa;

  /// Da mais antiga para a mais recente.
  final List<MedicaoDetalhe> medicoes;

  @override
  Widget build(BuildContext context) {
    final pontos = [
      for (final m in medicoes)
        if (m.dados.valor(parametro) case final v?) (m.medicao.data, v),
    ];
    if (pontos.isEmpty) {
      return const SizedBox(
        height: 60,
        child: Center(
          child: Text(
            'Nenhuma medição deste parâmetro.',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 200,
          child: CustomPaint(
            key: ValueKey('agua.grafico.${parametro.codigo}.desenho'),
            painter: _PintorGrafico(
              parametro: parametro,
              faixa: faixa,
              pontos: pontos,
              fonte: DefaultTextStyle.of(context).style.fontFamily,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Faixa verde: ideal (${textoFaixa(parametro, faixa)}). '
          'Últimas ${pontos.length} medições, de '
          '${formatarData(pontos.first.$1)} a ${formatarData(pontos.last.$1)}.',
          style: const TextStyle(
            fontSize: 11.5,
            color: CoresAquaplin.textoSecundario,
          ),
        ),
      ],
    );
  }
}

class _PintorGrafico extends CustomPainter {
  _PintorGrafico({
    required this.parametro,
    required this.faixa,
    required this.pontos,
    this.fonte,
  });

  final ParametroAgua parametro;
  final FaixaAgua faixa;
  final List<(DateTime, double)> pontos;
  final String? fonte;

  @override
  void paint(Canvas canvas, Size size) {
    const esquerda = 44.0;
    const base = 18.0;
    final valores = [for (final p in pontos) p.$2];
    var minimo = [...valores, faixa.minAceitavel].reduce(math.min);
    var maximo = [...valores, faixa.maxAceitavel].reduce(math.max);
    final folga = (maximo - minimo) * 0.08 + parametro.passo;
    minimo = math.max(0, minimo - folga);
    maximo += folga;
    final largura = size.width - esquerda - 8;
    final altura = size.height - base - 6;
    double y(double v) => 6 + altura * (1 - (v - minimo) / (maximo - minimo));
    double x(int i) => pontos.length == 1
        ? esquerda + largura / 2
        : esquerda + largura * i / (pontos.length - 1);

    // Faixas: amarela (aceitável) e verde (ideal).
    canvas.drawRect(
      Rect.fromLTRB(
        esquerda,
        y(faixa.maxAceitavel),
        esquerda + largura,
        y(faixa.minAceitavel),
      ),
      Paint()..color = CoresAquaplin.alerta.withValues(alpha: 0.07),
    );
    canvas.drawRect(
      Rect.fromLTRB(
        esquerda,
        y(faixa.maxIdeal),
        esquerda + largura,
        y(faixa.minIdeal),
      ),
      Paint()..color = CoresAquaplin.sucesso.withValues(alpha: 0.14),
    );

    // Eixo com os limites da faixa ideal.
    for (final v in [faixa.minIdeal, faixa.maxIdeal]) {
      _texto(
        canvas,
        textoParametro(parametro, v, unidade: false),
        Offset(esquerda - 6, y(v)),
        alinharDireita: true,
      );
    }
    canvas.drawLine(
      Offset(esquerda, 6),
      Offset(esquerda, 6 + altura),
      Paint()..color = CoresAquaplin.borda,
    );

    // Linha e pontos coloridos.
    final linha = Path();
    for (final (i, p) in pontos.indexed) {
      final o = Offset(x(i), y(p.$2));
      i == 0 ? linha.moveTo(o.dx, o.dy) : linha.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      linha,
      Paint()
        ..color = CoresAquaplin.medio
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (final (i, p) in pontos.indexed) {
      final o = Offset(x(i), y(p.$2));
      canvas.drawCircle(
        o,
        4.5,
        Paint()..color = corSituacaoAgua(faixa.avaliar(p.$2)),
      );
      canvas.drawCircle(
        o,
        4.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    // Datas da primeira e da última medição.
    _texto(
      canvas,
      formatarData(pontos.first.$1).substring(0, 5),
      Offset(x(0), size.height - 8),
    );
    if (pontos.length > 1) {
      _texto(
        canvas,
        formatarData(pontos.last.$1).substring(0, 5),
        Offset(x(pontos.length - 1), size.height - 8),
      );
    }
  }

  void _texto(
    Canvas canvas,
    String texto,
    Offset centro, {
    bool alinharDireita = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: 10.5,
          fontFamily: fonte,
          color: CoresAquaplin.textoSecundario,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = alinharDireita ? centro.dx - tp.width : centro.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, centro.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_PintorGrafico old) =>
      old.parametro != parametro || old.faixa != faixa || old.pontos != pontos;
}

// ---------------------------------------------------------------------------
// Faixas ideais (administrador)
// ---------------------------------------------------------------------------

class DialogoFaixasAgua extends ConsumerStatefulWidget {
  const DialogoFaixasAgua({super.key});

  @override
  ConsumerState<DialogoFaixasAgua> createState() => _DialogoFaixasAguaState();
}

class _DialogoFaixasAguaState extends ConsumerState<DialogoFaixasAgua> {
  Map<ParametroAgua, List<TextEditingController>>? _campos;
  String? _erro;

  @override
  void initState() {
    super.initState();
    ref.read(servicoAguaProvider).faixas().then((f) {
      if (!mounted) return;
      setState(() {
        _campos = {
          for (final MapEntry(key: p, value: x) in f.entries)
            p: [
              for (final v in [
                x.minAceitavel,
                x.minIdeal,
                x.maxIdeal,
                x.maxAceitavel,
              ])
                TextEditingController(text: formatarNumero(v, casas: p.casas)),
            ],
        };
      });
    });
  }

  @override
  void dispose() {
    for (final l in _campos?.values ?? const <List<TextEditingController>>[]) {
      for (final c in l) {
        c.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    final campos = _campos!;
    final u = ref.read(sessaoProvider)!.usuarioId;
    final agua = ref.read(servicoAguaProvider);
    final atuais = await agua.faixas();
    try {
      for (final MapEntry(key: p, value: cs) in campos.entries) {
        final v = [for (final c in cs) lerDecimal(c.text)];
        if (v.contains(null)) {
          throw ErroRegra('${p.nome}: preencha os quatro valores.');
        }
        final f = FaixaAgua(
          minAceitavel: v[0]!,
          minIdeal: v[1]!,
          maxIdeal: v[2]!,
          maxAceitavel: v[3]!,
        );
        final problemas = f.problemas();
        if (problemas.isNotEmpty) {
          throw ErroRegra('${p.nome}: ${problemas.first}');
        }
        final a = atuais[p]!;
        if (a.minIdeal == f.minIdeal &&
            a.maxIdeal == f.maxIdeal &&
            a.minAceitavel == f.minAceitavel &&
            a.maxAceitavel == f.maxAceitavel) {
          continue;
        }
        await agua.definirFaixa(u, p, f);
      }
      ref.read(versaoAguaProvider.notifier).alterou();
      if (mounted) Navigator.of(context).pop();
    } on FormatException {
      setState(() => _erro = 'Digite só números, ex.: 7,2');
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final campos = _campos;
    return AlertDialog(
      title: const Text('Faixas ideais da água'),
      content: SizedBox(
        width: 600,
        child: campos == null
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Entre os valores ideais o número fica verde; entre os '
                    'aceitáveis, amarelo; fora deles, vermelho. Vale para o '
                    'PC e, depois de sincronizar, para o celular.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(flex: 3, child: SizedBox()),
                      for (final t in [
                        'Mín. aceitável',
                        'Mín. ideal',
                        'Máx. ideal',
                        'Máx. aceitável',
                      ])
                        Expanded(
                          flex: 2,
                          child: Text(
                            t,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                    ],
                  ),
                  for (final MapEntry(key: p, value: cs) in campos.entries)
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            p.unidade.isEmpty
                                ? p.nome
                                : '${p.nome} (${p.unidade})',
                          ),
                        ),
                        for (final (i, c) in cs.indexed)
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: TextField(
                                key: ValueKey('faixa.${p.codigo}.$i'),
                                controller: c,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(
                                  isDense: true,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (_erro case final e?) ...[
                    const SizedBox(height: 8),
                    Text(e, style: const TextStyle(color: CoresAquaplin.erro)),
                  ],
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('faixas.salvar'),
          onPressed: campos == null ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
