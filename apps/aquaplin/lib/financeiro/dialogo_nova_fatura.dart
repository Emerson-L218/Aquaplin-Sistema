import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import 'comum_financeiro.dart';

/// Fatura avulsa, para qualquer cliente: uma cobrança nova ou o documento
/// de uma conta a receber que já existe (OS, orçamento aprovado).
/// Devolve o id da fatura criada, ou `null`.
class DialogoNovaFatura extends ConsumerStatefulWidget {
  const DialogoNovaFatura({super.key, this.cobranca, this.cliente});

  /// Já escolhida (aberto pelo lançamento).
  final CobrancaSemFatura? cobranca;
  final Escolha? cliente;

  @override
  ConsumerState<DialogoNovaFatura> createState() => _DialogoNovaFaturaState();
}

class _DialogoNovaFaturaState extends ConsumerState<DialogoNovaFatura> {
  final _form = GlobalKey<FormState>();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  final _vencimento = TextEditingController(
    text: formatarData(DateTime.now().add(const Duration(days: 7))),
  );
  final _obs = TextEditingController();
  late Escolha? _cliente = widget.cliente;
  late CobrancaSemFatura? _cobranca = widget.cobranca;
  List<CobrancaSemFatura> _abertas = const [];
  String? _erro;
  bool _salvando = false;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    if (_cobranca case final c?) {
      _abertas = [c];
      _preencher(c);
    }
  }

  @override
  void dispose() {
    for (final c in [_descricao, _valor, _vencimento, _obs]) {
      c.dispose();
    }
    super.dispose();
  }

  void _preencher(CobrancaSemFatura c) {
    _descricao.text = c.lancamento.descricao;
    _valor.text = formatarCentavos(c.parcela.valor);
    _vencimento.text = formatarData(c.parcela.vencimento);
  }

  Future<void> _escolherCliente(Escolha? e) async {
    setState(() {
      _cliente = e;
      _cobranca = null;
      _abertas = const [];
      _erro = null;
    });
    if (e == null) return;
    try {
      final abertas = await _fin.cobrancasSemFatura(_u, e.id);
      if (mounted && _cliente?.id == e.id) setState(() => _abertas = abertas);
    } on Object catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  Future<void> _salvar({required bool emitir}) async {
    final cliente = _cliente;
    if (cliente == null) {
      setState(() => _erro = 'Escolha o cliente.');
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final String id;
      if (_cobranca case final c?) {
        id = await _fin.criarFaturaDaCobranca(
          _u,
          c.lancamento.id,
          descricao: _descricao.text,
          observacoes: _obs.text,
        );
      } else {
        id = await _fin.criarFaturaAvulsa(
          _u,
          clienteId: cliente.id,
          descricao: _descricao.text,
          valor: lerReais(_valor.text)!,
          vencimento: lerData(_vencimento.text)!,
          observacoes: _obs.text,
          emitir: emitir,
        );
      }
      if (mounted) Navigator.pop(context, id);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final existente = _cobranca != null;
    const espaco = SizedBox(height: 10);
    return AlertDialog(
      title: const Text('Nova fatura'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),
                if (widget.cobranca == null)
                  CampoBusca(
                    key: const ValueKey('novaFatura.cliente'),
                    rotulo: 'Cliente *',
                    dica: 'Nome, telefone ou documento (qualquer tipo)',
                    valor: _cliente,
                    buscar: (t) => buscarClientes(ref, t),
                    aoEscolher: _escolherCliente,
                  )
                else
                  Text('Cliente: ${_cliente?.nome ?? ''}'),
                if (_erro != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _erro!,
                      style: const TextStyle(
                        color: CoresAquaplin.erro,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                if (_abertas.isNotEmpty && widget.cobranca == null) ...[
                  espaco,
                  DropdownButtonFormField<CobrancaSemFatura?>(
                    key: ValueKey('novaFatura.cobranca.${_cliente?.id}'),
                    initialValue: _cobranca,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'O que cobrar',
                      helperText:
                          'Este cliente já tem conta a receber sem fatura. '
                          'Se for o mesmo serviço, escolha-a na lista para '
                          'não cobrar duas vezes.',
                      helperMaxLines: 3,
                    ),
                    items: [
                      const DropdownMenuItem<CobrancaSemFatura?>(
                        value: null,
                        child: Text('Cobrança nova'),
                      ),
                      for (final c in _abertas)
                        DropdownMenuItem(
                          value: c,
                          child: Text(
                            '${formatarDinheiro(c.parcela.valor)} · '
                            '${c.lancamento.descricao}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (c) => setState(() {
                      _cobranca = c;
                      if (c != null) _preencher(c);
                    }),
                  ),
                ],
                espaco,
                TextFormField(
                  key: const ValueKey('novaFatura.descricao'),
                  controller: _descricao,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Serviços prestados *',
                    hintText: 'Ex.: troca da areia do filtro',
                  ),
                  validator: (t) =>
                      (t ?? '').trim().isEmpty ? 'Descreva os serviços' : null,
                ),
                espaco,
                if (existente)
                  Text(
                    'Valor ${formatarDinheiro(_cobranca!.parcela.valor)} · '
                    'vence em ${formatarData(_cobranca!.parcela.vencimento)}. '
                    'A fatura usa esta mesma cobrança: nada é lançado de novo.',
                    key: const ValueKey('novaFatura.existente'),
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: const ValueKey('novaFatura.valor'),
                          controller: _valor,
                          decoration: const InputDecoration(
                            labelText: 'Valor (R\$) *',
                          ),
                          validator: (t) => (lerReais(t ?? '') ?? 0) <= 0
                              ? 'Informe o valor'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CampoData(
                          controller: _vencimento,
                          rotulo: 'Vencimento',
                        ),
                      ),
                    ],
                  ),
                espaco,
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
          onPressed: _salvando ? null : () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        if (!existente)
          OutlinedButton(
            key: const ValueKey('novaFatura.rascunho'),
            onPressed: _salvando ? null : () => _salvar(emitir: false),
            child: const Text('Salvar rascunho'),
          ),
        FilledButton(
          key: const ValueKey('novaFatura.emitir'),
          onPressed: _salvando ? null : () => _salvar(emitir: true),
          child: const Text('Emitir fatura'),
        ),
      ],
    );
  }
}
