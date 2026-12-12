import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'detalhe_lancamento.dart';

/// Financeiro › Fornecedores: cadastro e, para quem vê o Financeiro, as
/// compras e pagamentos de cada fornecedor.
class TelaFornecedores extends ConsumerStatefulWidget {
  const TelaFornecedores({super.key});

  @override
  ConsumerState<TelaFornecedores> createState() => _TelaFornecedoresState();
}

class _TelaFornecedoresState extends ConsumerState<TelaFornecedores> {
  final _texto = TextEditingController();
  bool _arquivados = false;
  List<FornecedorRow>? _lista;
  FornecedorRow? _aberto;
  List<LinhaFinanceira>? _lancamentos;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final l = await ref
        .read(servicoFornecedoresProvider)
        .pesquisar(
          _executor,
          texto: _texto.text,
          incluirArquivados: _arquivados,
        );
    if (mounted) setState(() => _lista = l);
  }

  Future<void> _abrir(FornecedorRow f) async {
    setState(() {
      _aberto = f;
      _lancamentos = null;
    });
    if (!ref.read(sessaoProvider)!.pode(P.financeiroVer)) return;
    final l = await ref
        .read(servicoFinanceiroProvider)
        .pesquisar(_executor, FiltroLancamentos(fornecedorId: f.id));
    if (mounted && _aberto?.id == f.id) setState(() => _lancamentos = l);
  }

  Future<void> _editar([FornecedorRow? f]) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoFornecedor(existente: f),
    );
    if (ok == true) {
      await _carregar();
      if (f != null) {
        final novo = await ref
            .read(servicoFornecedoresProvider)
            .fornecedor(_executor, f.id);
        await _abrir(novo);
      }
    }
  }

  Future<void> _arquivar(FornecedorRow f) async {
    try {
      await ref
          .read(servicoFornecedoresProvider)
          .arquivar(_executor, f.id, f.arquivadoEm == null);
      setState(() => _aberto = null);
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _lista;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 380,
            child: Painel(
              titulo: 'Fornecedores',
              icone: Icons.local_shipping_outlined,
              preencher: true,
              acoes: [
                TextButton.icon(
                  key: const ValueKey('fornecedores.novo'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => _editar(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Novo'),
                ),
              ],
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _texto,
                      decoration: const InputDecoration(
                        labelText: 'Procurar',
                        hintText: 'Nome, CNPJ, telefone ou código',
                        suffixIcon: Icon(Icons.search, size: 18),
                      ),
                      onChanged: (_) => _carregar(),
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mostrar arquivados'),
                      value: _arquivados,
                      onChanged: (v) {
                        _arquivados = v ?? false;
                        _carregar();
                      },
                    ),
                    Expanded(
                      child: lista == null
                          ? const Center(child: CircularProgressIndicator())
                          : lista.isEmpty
                          ? const Center(child: Text('Nenhum fornecedor.'))
                          : ListView(
                              children: [
                                for (final f in lista)
                                  ListTile(
                                    dense: true,
                                    selected: _aberto?.id == f.id,
                                    title: Text(f.nome),
                                    subtitle: Text(
                                      [
                                        formatarCodigoFornecedor(f.codigo),
                                        if (f.documento != null)
                                          formatarDocumento(f.documento),
                                        if (f.arquivadoEm != null) 'arquivado',
                                      ].join(' · '),
                                    ),
                                    onTap: () => _abrir(f),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Painel(
              titulo: _aberto?.nome ?? 'Escolha um fornecedor',
              icone: Icons.store_outlined,
              preencher: true,
              acoes: [
                if (_aberto != null) ...[
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => _editar(_aberto),
                    child: const Text('Alterar'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => _arquivar(_aberto!),
                    child: Text(
                      _aberto!.arquivadoEm == null ? 'Arquivar' : 'Reativar',
                    ),
                  ),
                ],
              ],
              child: _aberto == null
                  ? const SizedBox()
                  : Material(
                      type: MaterialType.transparency,
                      child: _ficha(_aberto!),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ficha(FornecedorRow f) {
    final lancs = _lancamentos;
    var total = 0, aberto = 0;
    for (final l in lancs ?? const <LinhaFinanceira>[]) {
      if (l.cancelado) continue;
      total += l.parcela.valor;
      aberto += l.emAberto;
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinhaInfo('Código', formatarCodigoFornecedor(f.codigo)),
          LinhaInfo('CPF/CNPJ', formatarDocumento(f.documento)),
          LinhaInfo('Telefone', formatarTelefone(f.telefone)),
          LinhaInfo('E-mail', f.email ?? '—'),
          LinhaInfo('Contato', f.contato ?? '—'),
          LinhaInfo('Observações', f.observacoes ?? '—'),
          const SizedBox(height: 10),
          if (lancs != null)
            Secao(
              titulo:
                  'Compras e pagamentos · total ${formatarDinheiro(total)} · '
                  'em aberto ${formatarDinheiro(aberto)}',
              child: lancs.isEmpty
                  ? const Text('Nenhum lançamento com este fornecedor.')
                  : Material(
                      type: MaterialType.transparency,
                      child: Column(
                        children: [
                          for (final l in lancs)
                            ListTile(
                              dense: true,
                              title: Text(
                                '${formatarNumeroLancamento(l.lancamento.numero)} · '
                                '${l.lancamento.descricao}',
                              ),
                              subtitle: Text(
                                'Parcela ${l.parcela.numero}/${l.parcela.totalParcelas}'
                                ' · vence ${formatarData(l.parcela.vencimento)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(formatarDinheiro(l.parcela.valor)),
                                  const SizedBox(width: 8),
                                  () {
                                    final (t, c) = situacaoParcela(
                                      l,
                                      DateTime.now(),
                                    );
                                    return EtiquetaSituacao(t, c);
                                  }(),
                                ],
                              ),
                              onTap: () => abrirDetalheLancamento(
                                context,
                                l.lancamento.id,
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Cadastro ou alteração de fornecedor.
class DialogoFornecedor extends ConsumerStatefulWidget {
  const DialogoFornecedor({super.key, this.existente});

  final FornecedorRow? existente;

  @override
  ConsumerState<DialogoFornecedor> createState() => _DialogoFornecedorState();
}

class _DialogoFornecedorState extends ConsumerState<DialogoFornecedor> {
  late final _nome = TextEditingController(text: widget.existente?.nome);
  late final _doc = TextEditingController(
    text: widget.existente?.documento == null
        ? ''
        : formatarDocumento(widget.existente!.documento),
  );
  late final _tel = TextEditingController(
    text: widget.existente?.telefone == null
        ? ''
        : formatarTelefone(widget.existente!.telefone),
  );
  late final _email = TextEditingController(text: widget.existente?.email);
  late final _contato = TextEditingController(text: widget.existente?.contato);
  late final _obs = TextEditingController(text: widget.existente?.observacoes);
  String? _erro;

  Future<void> _salvar() async {
    final dados = DadosFornecedor(
      nome: _nome.text,
      documento: _doc.text,
      telefone: _tel.text,
      email: _email.text,
      contato: _contato.text,
      observacoes: _obs.text,
    );
    final s = ref.read(servicoFornecedoresProvider);
    final u = ref.read(sessaoProvider)!.usuarioId;
    try {
      if (widget.existente == null) {
        await s.criar(u, dados);
      } else {
        await s.alterar(u, widget.existente!.id, dados);
      }
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para esta ação.');
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(TextEditingController c, String rotulo, String chave) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            key: ValueKey('fornecedor.$chave'),
            controller: c,
            decoration: InputDecoration(labelText: rotulo),
          ),
        );
    return AlertDialog(
      title: Text(
        widget.existente == null ? 'Novo fornecedor' : 'Alterar fornecedor',
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            campo(_nome, 'Nome ou razão social *', 'nome'),
            campo(_doc, 'CPF ou CNPJ', 'documento'),
            campo(_tel, 'Telefone', 'telefone'),
            campo(_email, 'E-mail', 'email'),
            campo(_contato, 'Pessoa de contato', 'contato'),
            campo(_obs, 'Observações', 'observacoes'),
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: CoresAquaplin.erro)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('fornecedor.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
