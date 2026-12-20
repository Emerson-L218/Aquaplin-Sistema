import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';

/// Mensalidade do cliente com o histórico de reajustes. Só aparece para
/// quem tem a permissão de mensalidades (administrador e gestor).
class BlocoMensalidade extends ConsumerStatefulWidget {
  const BlocoMensalidade({
    super.key,
    required this.clienteId,
    required this.editavel,
  });

  final String clienteId;
  final bool editavel;

  @override
  ConsumerState<BlocoMensalidade> createState() => _BlocoMensalidadeState();
}

class _BlocoMensalidadeState extends ConsumerState<BlocoMensalidade> {
  SituacaoMensalidade? _situacao;
  SituacaoMensalidade? _inverno;
  PeriodoInverno _periodo = PeriodoInverno.padrao;
  List<ItemMensalidade> _historico = const [];
  List<ItemMensalidade> _historicoInverno = const [];
  int? _diaVencimento;
  Object? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoClientes get _servico => ref.read(servicoClientesProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final s = await _servico.mensalidade(_executor, widget.clienteId);
      final h = await _servico.historicoMensalidades(
        _executor,
        widget.clienteId,
      );
      final si = await _servico.mensalidade(
        _executor,
        widget.clienteId,
        inverno: true,
      );
      final hi = await _servico.historicoMensalidades(
        _executor,
        widget.clienteId,
        inverno: true,
      );
      final periodo = await ref.read(servicoAgendaProvider).periodoInverno();
      final ficha = await _servico.ficha(_executor, widget.clienteId);
      if (mounted) {
        setState(() {
          _diaVencimento = ficha.cliente.diaVencimento;
          _situacao = s;
          _inverno = si;
          _periodo = periodo;
          _historico = h;
          _historicoInverno = hi;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _escolherDia() async {
    final dia = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Dia do vencimento da mensalidade'),
        children: [
          SizedBox(
            width: 320,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var d = 1; d <= 31; d++)
                  SizedBox(
                    width: 38,
                    child: OutlinedButton(
                      key: ValueKey('vencimento.dia.$d'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor:
                            d == (_diaVencimento ?? diaVencimentoPadrao)
                            ? CoresAquaplin.claro
                            : null,
                      ),
                      onPressed: () => Navigator.pop(context, d),
                      child: Text('$d'),
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 10, 24, 0),
            child: Text(
              'Em meses mais curtos (ex.: dia 31 em fevereiro), vence no '
              'último dia do mês.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
    if (dia == null) return;
    try {
      await _servico.definirDiaVencimento(_executor, widget.clienteId, dia);
      await _carregar();
    } on ErroRegra catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.mensagem)));
      }
    }
  }

  Future<void> _reajustar({bool inverno = false}) async {
    final atualInverno = _inverno?.atual?.valor;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoReajuste(
        clienteId: widget.clienteId,
        valorAtual: inverno
            ? (atualInverno == null || atualInverno == 0 ? null : atualInverno)
            : _situacao?.atual?.valor,
        inverno: inverno ? _periodo : null,
      ),
    );
    if (ok == true) {
      await _carregar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mensalidade registrada.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_erro != null) {
      return Text(
        'Não foi possível carregar a mensalidade: $_erro',
        style: const TextStyle(color: CoresAquaplin.erro),
      );
    }
    final s = _situacao;
    if (s == null) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: LinearProgressIndicator(),
      );
    }
    final atual = s.atual;
    final proxima = s.proxima;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mensalidade atual',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                  Text(
                    atual == null
                        ? 'Não informada'
                        : formatarReais(atual.valor),
                    key: const ValueKey('ficha.mensalidade.valor'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: atual == null
                          ? CoresAquaplin.textoSecundario
                          : CoresAquaplin.marinho,
                    ),
                  ),
                  if (atual != null)
                    Text(
                      'Vale desde ${formatarData(atual.vigenteDesde)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Vence todo dia '
                        '${_diaVencimento ?? diaVencimentoPadrao}'
                        '${_diaVencimento == null ? ' (padrão)' : ''}',
                        key: const ValueKey('ficha.mensalidade.vencimento'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (widget.editavel)
                        TextButton(
                          key: const ValueKey('ficha.mensalidade.dia'),
                          onPressed: _escolherDia,
                          child: const Text('mudar'),
                        ),
                    ],
                  ),
                  if (proxima != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Próximo valor: ${formatarReais(proxima.valor)} a '
                        'partir de ${formatarData(proxima.vigenteDesde)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CoresAquaplin.marinho,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.editavel)
              FilledButton.tonalIcon(
                key: const ValueKey('ficha.mensalidade.reajustar'),
                onPressed: _reajustar,
                icon: const Icon(Icons.trending_up, size: 18),
                label: Text(s.vazia ? 'Informar mensalidade' : 'Reajustar'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _blocoInverno(),
        const SizedBox(height: 10),
        const Text(
          'Histórico da mensalidade',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: CoresAquaplin.marinho,
          ),
        ),
        const SizedBox(height: 4),
        if (_historico.isEmpty)
          const Text(
            'Nenhum valor registrado ainda.',
            style: TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          )
        else
          for (final i in _historico) _LinhaHistorico(i),
        for (final i in _historicoInverno) _LinhaHistorico(i),
      ],
    );
  }

  /// Valor só dos meses do inverno (entra e sai sozinho no Financeiro).
  Widget _blocoInverno() {
    final atual = _inverno?.atual;
    final proxima = _inverno?.proxima;
    final temValor = atual != null && atual.valor > 0;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: CoresAquaplin.claro.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          const Icon(Icons.ac_unit, size: 18, color: CoresAquaplin.marinho),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mensalidade no inverno (${_periodo.texto})',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
                Text(
                  temValor
                      ? formatarReais(atual.valor)
                      : 'Igual à mensalidade normal',
                  key: const ValueKey('ficha.mensalidade.inverno'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: temValor
                        ? CoresAquaplin.marinho
                        : CoresAquaplin.textoSecundario,
                  ),
                ),
                if (proxima != null)
                  Text(
                    proxima.valor > 0
                        ? 'Próximo valor de inverno: '
                              '${formatarReais(proxima.valor)} a partir de '
                              '${formatarData(proxima.vigenteDesde)}'
                        : 'Volta ao valor normal a partir de '
                              '${formatarData(proxima.vigenteDesde)}',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
          if (widget.editavel)
            TextButton(
              key: const ValueKey('ficha.mensalidade.invernoBotao'),
              onPressed: () => _reajustar(inverno: true),
              child: Text(temValor ? 'Mudar' : 'Informar valor de inverno'),
            ),
        ],
      ),
    );
  }
}

class _LinhaHistorico extends StatelessWidget {
  const _LinhaHistorico(this.item);

  final ItemMensalidade item;

  @override
  Widget build(BuildContext context) {
    final anterior = item.valorAnterior;
    final quem = item.usuarioNome;
    final detalhes = [
      'registrado em ${formatarDataHora(item.registro.criadoEm)}',
      if (quem != null) 'por $quem',
    ].join(' ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                if (item.registro.inverno)
                  const TextSpan(
                    text: 'Inverno · ',
                    style: TextStyle(color: CoresAquaplin.marinho),
                  ),
                TextSpan(
                  text: 'A partir de ${formatarData(item.vigenteDesde)}: ',
                ),
                if (anterior != null)
                  TextSpan(
                    text: '${formatarReais(anterior)} → ',
                    style: const TextStyle(
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                TextSpan(
                  text: item.registro.inverno && item.valor == 0
                      ? 'igual à normal'
                      : formatarReais(item.valor),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (anterior == null)
                  const TextSpan(
                    text: ' (primeiro valor)',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  ),
              ],
            ),
            style: const TextStyle(fontSize: 13),
          ),
          Text(
            [?item.motivo, detalhes].join(' · '),
            style: const TextStyle(
              fontSize: 11,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pede o novo valor, a data a partir da qual vale e o motivo.
class DialogoReajuste extends ConsumerStatefulWidget {
  const DialogoReajuste({
    super.key,
    required this.clienteId,
    this.valorAtual,
    this.inverno,
  });

  final String clienteId;
  final double? valorAtual;

  /// Informado = valor da mensalidade de inverno (aceita 0 = igual à normal).
  final PeriodoInverno? inverno;

  @override
  ConsumerState<DialogoReajuste> createState() => _DialogoReajusteState();
}

class _DialogoReajusteState extends ConsumerState<DialogoReajuste> {
  final _form = GlobalKey<FormState>();
  final _valor = TextEditingController();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _motivo = TextEditingController();
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _valor.dispose();
    _data.dispose();
    _motivo.dispose();
    super.dispose();
  }

  String? _erroValor(String? texto) {
    try {
      final v = lerDecimal(texto ?? '');
      if (v == null) return 'Informe o valor';
      if (widget.inverno != null && v == 0) return null;
      if (v <= 0) return 'Maior que zero';
      return null;
    } on FormatException {
      return 'Só números, ex.: 280,00';
    }
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await ref
          .read(servicoClientesProvider)
          .reajustarMensalidade(
            ref.read(sessaoProvider)!.usuarioId,
            widget.clienteId,
            valor: lerDecimal(_valor.text)!,
            vigenteDesde: lerData(_data.text)!,
            motivo: _motivo.text,
            inverno: widget.inverno != null,
          );
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para alterar valores.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final atual = widget.valorAtual;
    return AlertDialog(
      title: Text(
        widget.inverno != null
            ? 'Mensalidade de inverno'
            : atual == null
            ? 'Informar mensalidade'
            : 'Reajustar mensalidade',
      ),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.inverno case final p?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Nos meses do inverno (${p.texto}) o Financeiro gera a '
                    'mensalidade com este valor; nos outros meses, com o '
                    'normal. Informe 0 para voltar a cobrar o valor normal '
                    'no inverno.',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (atual != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('Valor atual: ${formatarReais(atual)}'),
                ),
              TextFormField(
                key: const ValueKey('reajuste.valor'),
                controller: _valor,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Novo valor (R\$) *',
                  hintText: 'Ex.: 280,00',
                ),
                validator: _erroValor,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('reajuste.data'),
                controller: _data,
                decoration: InputDecoration(
                  labelText: 'Vale a partir de *',
                  hintText: 'dd/mm/aaaa',
                  suffixIcon: IconButton(
                    tooltip: 'Escolher no calendário',
                    icon: const Icon(Icons.calendar_month_outlined, size: 18),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: lerData(_data.text) ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (d != null) {
                        setState(() => _data.text = formatarData(d));
                      }
                    },
                  ),
                ),
                validator: (v) => lerData(v) == null ? 'Use dd/mm/aaaa' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('reajuste.motivo'),
                controller: _motivo,
                decoration: const InputDecoration(
                  labelText: 'Motivo (opcional)',
                  hintText: 'Ex.: reajuste anual, mais visitas por semana',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'O valor anterior fica guardado no histórico.',
                style: TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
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
          key: const ValueKey('reajuste.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

/// Reajusta a mensalidade de vários clientes de uma vez (ex.: reajuste
/// anual): percentual, data, motivo e prévia com cada cliente.
Future<void> abrirReajusteEmLote(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => const DialogoReajusteEmLote(),
);

class DialogoReajusteEmLote extends ConsumerStatefulWidget {
  const DialogoReajusteEmLote({super.key});

  @override
  ConsumerState<DialogoReajusteEmLote> createState() =>
      _DialogoReajusteEmLoteState();
}

class _DialogoReajusteEmLoteState extends ConsumerState<DialogoReajusteEmLote> {
  final _percentual = TextEditingController();
  late final _data = TextEditingController(
    text: formatarData(_primeiroDiaProximoMes(DateTime.now())),
  );
  final _motivo = TextEditingController();
  bool _arredondar = false;
  bool _ocupado = false;
  String? _erro;
  List<PreviaReajuste>? _previa;
  final _fora = <String>{};

  static DateTime _primeiroDiaProximoMes(DateTime d) =>
      DateTime(d.year, d.month + 1, 1);

  @override
  void dispose() {
    _percentual.dispose();
    _data.dispose();
    _motivo.dispose();
    super.dispose();
  }

  double? get _pct {
    try {
      return lerDecimal(_percentual.text.replaceAll('%', ''));
    } on FormatException {
      return null;
    }
  }

  Future<void> _calcular() async {
    final pct = _pct;
    final data = lerData(_data.text);
    if (pct == null || data == null) {
      setState(() {
        _erro = 'Informe o percentual (ex.: 5) e a data (dd/mm/aaaa).';
        _previa = null;
      });
      return;
    }
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      final previa = await ref
          .read(servicoClientesProvider)
          .previaReajusteEmLote(
            ref.read(sessaoProvider)!.usuarioId,
            percentual: pct,
            vigenteDesde: data,
            arredondarReais: _arredondar,
          );
      setState(() {
        _previa = previa;
        _fora.clear();
        if (_motivo.text.trim().isEmpty) {
          _motivo.text = 'Reajuste de ${formatarQuantidade(pct)}%';
        }
      });
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  List<PreviaReajuste> get _escolhidos => [
    for (final p in _previa ?? const <PreviaReajuste>[])
      if (!p.jaTemReajuste && !_fora.contains(p.clienteId)) p,
  ];

  Future<void> _aplicar() async {
    final itens = _escolhidos;
    if (itens.isEmpty) return;
    setState(() => _ocupado = true);
    try {
      final n = await ref
          .read(servicoClientesProvider)
          .reajustarEmLote(
            ref.read(sessaoProvider)!.usuarioId,
            itens,
            vigenteDesde: lerData(_data.text)!,
            motivo: _motivo.text,
          );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mensalidade reajustada em $n cliente(s).')),
      );
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previa = _previa;
    final escolhidos = _escolhidos;
    final antes = escolhidos.fold<double>(0, (s, p) => s + p.valorAtual);
    final depois = escolhidos.fold<double>(0, (s, p) => s + p.valorNovo);
    return AlertDialog(
      title: const Text('Reajustar mensalidades em lote'),
      content: SizedBox(
        width: 640,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 130,
                  child: TextField(
                    key: const ValueKey('lote.percentual'),
                    controller: _percentual,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Reajuste (%) *',
                      hintText: 'Ex.: 5',
                    ),
                    onSubmitted: (_) => _calcular(),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 150,
                  child: TextField(
                    key: const ValueKey('lote.data'),
                    controller: _data,
                    decoration: const InputDecoration(
                      labelText: 'Vale a partir de *',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const ValueKey('lote.motivo'),
                    controller: _motivo,
                    decoration: const InputDecoration(labelText: 'Motivo'),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Checkbox(
                  key: const ValueKey('lote.arredondar'),
                  value: _arredondar,
                  onChanged: (v) {
                    setState(() => _arredondar = v ?? false);
                    if (_previa != null) _calcular();
                  },
                ),
                const Text('Arredondar para reais inteiros'),
                const Spacer(),
                OutlinedButton.icon(
                  key: const ValueKey('lote.calcular'),
                  onPressed: _ocupado ? null : _calcular,
                  icon: const Icon(Icons.calculate_outlined, size: 18),
                  label: const Text('Ver prévia'),
                ),
              ],
            ),
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: CoresAquaplin.erro)),
            if (previa != null) ...[
              const SizedBox(height: 6),
              if (previa.isEmpty)
                const Text('Nenhum cliente com mensalidade cadastrada.')
              else ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final p in previa)
                        CheckboxListTile(
                          key: ValueKey(
                            'lote.cliente.${p.clienteNome}'
                            '${p.inverno ? '.inverno' : ''}',
                          ),
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          value:
                              !p.jaTemReajuste && !_fora.contains(p.clienteId),
                          onChanged: p.jaTemReajuste
                              ? null
                              : (v) => setState(
                                  () => v == true
                                      ? _fora.remove(p.clienteId)
                                      : _fora.add(p.clienteId),
                                ),
                          title: Text(
                            '${p.codigo} · ${p.clienteNome}'
                            '${p.inverno ? ' (inverno)' : ''}',
                          ),
                          subtitle: p.jaTemReajuste
                              ? const Text(
                                  'Já tem valor nesta data ou depois: fica '
                                  'de fora.',
                                )
                              : null,
                          secondary: Text(
                            '${formatarReais(p.valorAtual)} → '
                            '${formatarReais(p.valorNovo)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${escolhidos.length} cliente(s). Total por mês: '
                  '${formatarReais(antes)} → ${formatarReais(depois)}.',
                  key: const ValueKey('lote.total'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Os valores anteriores ficam guardados no histórico de '
                  'cada cliente.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _ocupado ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('lote.aplicar'),
          onPressed: _ocupado || escolhidos.isEmpty ? null : _aplicar,
          child: Text('Reajustar ${escolhidos.length} cliente(s)'),
        ),
      ],
    );
  }
}
