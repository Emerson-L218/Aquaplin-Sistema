import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import 'comum_financeiro.dart';
import 'tela_extratos.dart';

const explicacaoDesfazerConciliacao =
    'O recebimento criado pela conciliação é estornado e a fatura volta a '
    'ficar em aberto. O que já estava lançado à mão continua. A linha do banco '
    'e o histórico permanecem.';

/// Escolhe a fatura (ou as faturas) que um recebimento do banco paga:
/// inteira, em parte, várias de uma vez ou com sobra. Devolve o texto do
/// aviso, ou `null` se nada mudou.
class DialogoConciliarFaturas extends ConsumerStatefulWidget {
  const DialogoConciliarFaturas({
    super.key,
    required this.transacao,
    this.sugeridas = const [],
  });

  final ExtratoTransacaoRow transacao;
  final List<FaturaCompleta> sugeridas;

  @override
  ConsumerState<DialogoConciliarFaturas> createState() =>
      _DialogoConciliarFaturasState();
}

class _DialogoConciliarFaturasState
    extends ConsumerState<DialogoConciliarFaturas> {
  final _busca = TextEditingController();

  /// Fatura escolhida → campo com o valor.
  final Map<String, TextEditingController> _valores = {};
  List<FaturaCompleta>? _abertas;
  SobraPagamento _sobra = SobraPagamento.credito;
  bool _lembrar = true;
  bool _ocupado = false;
  String? _erro;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ExtratoTransacaoRow get _t => widget.transacao;

  int get _soma =>
      _valores.values.fold(0, (s, c) => s + (lerReais(c.text) ?? 0));
  int get _resto => _t.valor - _soma;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    for (final c in _valores.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final r = await _fin.faturasEmAberto(_u);
      if (!mounted) return;
      setState(() {
        _abertas = r;
        for (final s in widget.sugeridas) {
          final f = r.where((x) => x.fatura.id == s.fatura.id).firstOrNull;
          if (f != null) _marcar(f);
        }
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = '$e');
    }
  }

  /// Já preenche com o que falta na fatura ou com o que resta do pagamento.
  void _marcar(FaturaCompleta f) {
    final v = _resto < f.saldo ? _resto : f.saldo;
    _valores[f.fatura.id] = TextEditingController(
      text: v > 0 ? formatarCentavos(v) : '',
    );
  }

  /// Marcada só fatura de quem não está no cadastro: não há "próxima
  /// fatura" para o crédito nem cliente para reconhecer depois.
  bool get _semCadastro =>
      _valores.isNotEmpty &&
      {
        ...widget.sugeridas,
        ...?_abertas,
      }.any((f) => _valores.containsKey(f.fatura.id) && f.semCadastro);
  SobraPagamento get _sobraEscolhida =>
      _semCadastro ? SobraPagamento.outraReceita : _sobra;

  Future<void> _salvar() async {
    final partes = <String, int>{};
    for (final MapEntry(key: id, value: c) in _valores.entries) {
      final v = lerReais(c.text);
      if (v == null || v <= 0) {
        setState(() => _erro = 'Informe o valor de cada fatura marcada.');
        return;
      }
      partes[id] = v;
    }
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await _fin.conciliarComFaturas(
        _u,
        _t.id,
        partes,
        sobra: _resto > 0 ? _sobraEscolhida : null,
        lembrarPagador: _lembrar,
      );
      if (mounted) Navigator.pop(context, 'Conciliado.');
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _erro = e is ErroRegra ? e.mensagem : '$e';
        });
      }
    }
  }

  Future<void> _outraReceita() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancarDoExtrato(transacao: _t),
    );
    if (ok == true && mounted) Navigator.pop(context, 'Receita lançada.');
  }

  Future<void> _semEfeito() async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Marcar como sem efeito',
      rotulo: 'Motivo *',
      explicacao:
          'Use para o que não é receita, como transferência entre contas da '
          'empresa.',
    );
    if (motivo == null) return;
    try {
      await _fin.marcarSemEfeito(_u, _t.id, motivo);
      if (mounted) Navigator.pop(context, 'Marcado como sem efeito.');
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final abertas = _abertas;
    final busca = _busca.text.trim().toLowerCase();
    final lista = [
      for (final f in abertas ?? const <FaturaCompleta>[])
        if (_valores.containsKey(f.fatura.id) ||
            busca.isEmpty ||
            f.cliente.indiceBusca.contains(busca) ||
            f.cliente.nome.toLowerCase().contains(busca))
          f,
    ];
    // Marcadas primeiro; depois as de valor igual.
    int ordem(FaturaCompleta f) => _valores.containsKey(f.fatura.id)
        ? 0
        : f.saldo == _t.valor
        ? 1
        : 2;
    final ordenadas = [
      for (final o in [0, 1, 2]) ...lista.where((f) => ordem(f) == o),
    ];
    final resto = _resto;
    return AlertDialog(
      title: const Text('Qual fatura este recebimento paga?'),
      content: SizedBox(
        width: 720,
        height: 470,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${formatarData(_t.data)} · ${_t.descricao} · '
              '${formatarDinheiro(_t.valor)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('escolher.busca'),
              controller: _busca,
              decoration: const InputDecoration(
                labelText: 'Procurar cliente',
                suffixIcon: Icon(Icons.search, size: 18),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: abertas == null
                  ? const Center(child: CircularProgressIndicator())
                  : ordenadas.isEmpty
                  ? const Center(child: Text('Nenhuma fatura em aberto.'))
                  : Material(
                      type: MaterialType.transparency,
                      child: ListView(
                        children: [for (final f in ordenadas) _linha(f)],
                      ),
                    ),
            ),
            const Divider(),
            if (_valores.isNotEmpty) ...[
              Text(
                resto == 0
                    ? 'O recebimento fica todo usado.'
                    : resto > 0
                    ? 'Sobram ${formatarDinheiro(resto)}. O que fazer?'
                    : 'Passou ${formatarDinheiro(-resto)} do valor recebido.',
                key: const ValueKey('escolher.resto'),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: resto < 0 ? CoresAquaplin.erro : null,
                ),
              ),
              if (resto > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SegmentedButton<SobraPagamento>(
                    key: const ValueKey('escolher.sobra'),
                    showSelectedIcon: false,
                    segments: [
                      if (!_semCadastro)
                        const ButtonSegment(
                          value: SobraPagamento.credito,
                          label: Text('Crédito na próxima fatura'),
                        ),
                      const ButtonSegment(
                        value: SobraPagamento.outraReceita,
                        label: Text('Outra receita'),
                      ),
                    ],
                    selected: {_sobraEscolhida},
                    onSelectionChanged: (s) => setState(() => _sobra = s.first),
                  ),
                ),
              if (!_semCadastro)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _lembrar,
                  onChanged: (v) => setState(() => _lembrar = v ?? true),
                  title: const Text(
                    'Reconhecer este pagador nas próximas vezes',
                  ),
                ),
            ],
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: CoresAquaplin.erro)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _ocupado ? null : _semEfeito,
          child: const Text('Sem efeito'),
        ),
        TextButton(
          key: const ValueKey('escolher.receita'),
          onPressed: _ocupado ? null : _outraReceita,
          child: const Text('Não é fatura: lançar receita'),
        ),
        TextButton(
          onPressed: _ocupado ? null : () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('escolher.salvar'),
          onPressed: _ocupado || _valores.isEmpty || resto < 0 ? null : _salvar,
          child: const Text('Conciliar'),
        ),
      ],
    );
  }

  Widget _linha(FaturaCompleta f) {
    final campo = _valores[f.fatura.id];
    return Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            key: ValueKey(
              'escolher.${f.cliente.nome}.${mesAno(f.fatura.competencia)}',
            ),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: campo != null,
            onChanged: (v) => setState(() {
              if (v == true) {
                _marcar(f);
              } else {
                _valores.remove(f.fatura.id)?.dispose();
              }
            }),
            title: Text('${f.cliente.nome} · ${mesAno(f.fatura.competencia)}'),
            subtitle: Text(
              [
                'vence ${formatarData(f.fatura.vencimento)}',
                'valor final ${formatarDinheiro(f.fatura.valorFinal)}',
                if (f.recebido > 0) 'falta ${formatarDinheiro(f.saldo)}',
                if (f.saldo == _t.valor) 'mesmo valor',
              ].join(' · '),
            ),
          ),
        ),
        if (campo != null)
          SizedBox(
            width: 130,
            child: TextField(
              key: ValueKey('escolher.valor.${f.cliente.nome}'),
              controller: campo,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: 'Usar (R\$)'),
              onChanged: (_) => setState(() {}),
            ),
          ),
      ],
    );
  }
}
