import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';

/// Financeiro › Contas, categorias e formas de pagamento.
class TelaCadastrosFinanceiros extends ConsumerStatefulWidget {
  const TelaCadastrosFinanceiros({super.key});

  @override
  ConsumerState<TelaCadastrosFinanceiros> createState() =>
      _TelaCadastrosFinanceirosState();
}

class _TelaCadastrosFinanceirosState
    extends ConsumerState<TelaCadastrosFinanceiros> {
  List<ContaFinanceiraRow> _contas = const [];
  List<CategoriaFinanceiraRow> _catDespesa = const [];
  List<CategoriaFinanceiraRow> _catReceita = const [];
  List<FormaPagamentoRow> _formas = const [];
  ModoCompetenciaParcelas _modo = ModoCompetenciaParcelas.parcela;
  bool _carregado = false;

  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final u = _sessao.usuarioId;
    final contas = await _fin.contas(u, incluirInativas: true);
    final d = await _fin.categorias(
      u,
      TipoLancamento.despesa,
      incluirInativas: true,
    );
    final r = await _fin.categorias(
      u,
      TipoLancamento.receita,
      incluirInativas: true,
    );
    final f = await _fin.formasPagamento(u, incluirInativas: true);
    final m = await _fin.modoCompetencia();
    if (!mounted) return;
    setState(() {
      _contas = contas;
      _catDespesa = d;
      _catReceita = r;
      _formas = f;
      _modo = m;
      _carregado = true;
    });
  }

  Future<void> _acao(Future<void> Function() f) async {
    try {
      await f();
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sessaoProvider)!;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Contas, categorias e formas de pagamento',
        icone: Icons.tune,
        preencher: true,
        child: !_carregado
            ? const Center(child: CircularProgressIndicator())
            : Material(
                type: MaterialType.transparency,
                child: DefaultTabController(
                  length: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TabBar(
                        isScrollable: true,
                        tabs: [
                          Tab(text: 'Contas e caixa'),
                          Tab(text: 'Categorias de despesa'),
                          Tab(text: 'Categorias de receita'),
                          Tab(text: 'Formas de pagamento e regras'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _abaContas(s.pode(P.financeiroContas)),
                            _abaCategorias(
                              TipoLancamento.despesa,
                              _catDespesa,
                              s.pode(P.financeiroCategorias),
                            ),
                            _abaCategorias(
                              TipoLancamento.receita,
                              _catReceita,
                              s.pode(P.financeiroCategorias),
                            ),
                            _abaFormas(s.pode(P.financeiroContas)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _abaContas(bool pode) {
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        if (pode)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              key: const ValueKey('contas.nova'),
              onPressed: () => _editarConta(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nova conta'),
            ),
          ),
        for (final c in _contas)
          ListTile(
            leading: Icon(
              TipoConta.doCodigo(c.tipo) == TipoConta.caixa
                  ? Icons.payments_outlined
                  : Icons.account_balance_outlined,
            ),
            title: Text(c.nome + (c.ativa ? '' : ' (inativa)')),
            subtitle: Text(
              [
                TipoConta.doCodigo(c.tipo).nome,
                ?c.banco,
                if (c.agencia != null) 'ag. ${c.agencia}',
                if (c.numero != null) 'conta ${c.numero}',
                'saldo inicial ${formatarDinheiro(c.saldoInicial)}'
                    '${c.saldoInicialEm == null ? '' : ' em ${formatarData(c.saldoInicialEm!)}'}',
              ].join(' · '),
            ),
            trailing: pode
                ? IconButton(
                    tooltip: 'Alterar',
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: () => _editarConta(c),
                  )
                : null,
          ),
      ],
    );
  }

  Future<void> _editarConta([ContaFinanceiraRow? c]) async {
    final nome = TextEditingController(text: c?.nome);
    final banco = TextEditingController(text: c?.banco);
    final agencia = TextEditingController(text: c?.agencia);
    final numero = TextEditingController(text: c?.numero);
    final saldo = TextEditingController(
      text: c == null ? '' : formatarCentavos(c.saldoInicial),
    );
    final data = TextEditingController(
      text: c?.saldoInicialEm == null ? '' : formatarData(c!.saldoInicialEm!),
    );
    var tipo = c == null ? TipoConta.banco : TipoConta.doCodigo(c.tipo);
    var ativa = c?.ativa ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(c == null ? 'Nova conta' : 'Alterar conta'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('conta.nome'),
                  controller: nome,
                  decoration: const InputDecoration(
                    labelText: 'Nome *',
                    hintText: 'Ex.: Banco do Brasil PJ',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<TipoConta>(
                  initialValue: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: [
                    for (final t in TipoConta.values)
                      DropdownMenuItem(value: t, child: Text(t.nome)),
                  ],
                  onChanged: (v) => set(() => tipo = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: banco,
                  decoration: const InputDecoration(labelText: 'Banco'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: agencia,
                        decoration: const InputDecoration(labelText: 'Agência'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: numero,
                        decoration: const InputDecoration(labelText: 'Conta'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: saldo,
                        decoration: const InputDecoration(
                          labelText: 'Saldo inicial (R\$)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: data,
                        decoration: const InputDecoration(
                          labelText: 'Saldo em (data)',
                          hintText: 'dd/mm/aaaa',
                        ),
                      ),
                    ),
                  ],
                ),
                if (c != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Conta ativa'),
                    value: ativa,
                    onChanged: (v) => set(() => ativa = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const ValueKey('conta.salvar'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _acao(
      () => _fin
          .salvarConta(
            _sessao.usuarioId,
            id: c?.id,
            nome: nome.text,
            tipo: tipo,
            banco: banco.text,
            agencia: agencia.text,
            numero: numero.text,
            saldoInicial: lerReais(saldo.text) ?? 0,
            saldoInicialEm: lerData(data.text),
            ativa: ativa,
          )
          .then((_) {}),
    );
  }

  Widget _abaCategorias(
    TipoLancamento tipo,
    List<CategoriaFinanceiraRow> cats,
    bool pode,
  ) {
    final principais = cats.where((c) => c.paiId == null).toList();
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        if (pode)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              key: ValueKey('categorias.nova.${tipo.codigo}'),
              onPressed: () => _novaCategoria(tipo, null),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nova categoria'),
            ),
          ),
        for (final c in principais) ...[
          _linhaCategoria(c, pode, sub: false),
          for (final s in cats.where((s) => s.paiId == c.id))
            _linhaCategoria(s, pode, sub: true),
          if (pode)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _novaCategoria(tipo, c),
                  icon: const Icon(Icons.subdirectory_arrow_right, size: 16),
                  label: Text('Subcategoria em ${c.nome}'),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _linhaCategoria(
    CategoriaFinanceiraRow c,
    bool pode, {
    required bool sub,
  }) {
    final cl = ClassificacaoDespesa.doCodigo(c.classificacaoPadrao);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.only(left: sub ? 40 : 8, right: 8),
      title: Text(
        c.nome + (c.ativa ? '' : ' (desativada)'),
        style: TextStyle(
          fontWeight: sub ? FontWeight.normal : FontWeight.w600,
          color: c.ativa ? null : CoresAquaplin.textoSecundario,
        ),
      ),
      subtitle: cl == null ? null : Text('Sugere: ${cl.nome}'),
      trailing: pode
          ? Switch(
              value: c.ativa,
              onChanged: (v) => _acao(
                () => _fin.alterarCategoria(
                  _sessao.usuarioId,
                  c.id,
                  nome: c.nome,
                  classificacaoPadrao: cl,
                  ativa: v,
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _novaCategoria(
    TipoLancamento tipo,
    CategoriaFinanceiraRow? pai,
  ) async {
    final nome = await pedirMotivo(
      context,
      titulo: pai == null
          ? 'Nova categoria'
          : 'Nova subcategoria em ${pai.nome}',
      rotulo: 'Nome *',
      confirmar: 'Criar',
    );
    if (nome == null) return;
    var classificacao = ClassificacaoDespesa.doCodigo(pai?.classificacaoPadrao);
    if (tipo == TipoLancamento.despesa && pai == null && mounted) {
      classificacao = await showDialog<ClassificacaoDespesa>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Que classificação esta categoria sugere?'),
          children: [
            for (final c in ClassificacaoDespesa.values)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, c),
                child: Text('${c.nome} — ${c.explicacao}'),
              ),
          ],
        ),
      );
    }
    await _acao(
      () => _fin
          .criarCategoria(
            _sessao.usuarioId,
            tipo: tipo,
            nome: nome,
            paiId: pai?.id,
            classificacaoPadrao: classificacao,
          )
          .then((_) {}),
    );
  }

  Widget _abaFormas(bool pode) {
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        Secao(
          titulo: 'Compras parceladas no resultado do mês (competência)',
          child: RadioGroup<ModoCompetenciaParcelas>(
            groupValue: _modo,
            onChanged: (v) {
              if (!pode || v == null) return;
              _acao(() => _fin.definirModoCompetencia(_sessao.usuarioId, v));
            },
            child: Column(
              children: [
                for (final m in ModoCompetenciaParcelas.values)
                  RadioListTile<ModoCompetenciaParcelas>(
                    dense: true,
                    value: m,
                    enabled: pode,
                    title: Text(m.nome),
                    subtitle: Text(
                      m == ModoCompetenciaParcelas.parcela
                          ? 'Ex.: R\$ 1.200,00 em 3× → R\$ 400,00 em dezembro, '
                                'janeiro e fevereiro (recomendado)'
                          : 'Ex.: R\$ 1.200,00 em 3× → R\$ 1.200,00 em dezembro',
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Formas de pagamento',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in _formas)
                SwitchListTile(
                  dense: true,
                  title: Text(f.nome),
                  subtitle: Text(TipoFormaPagamento.doCodigo(f.tipo).nome),
                  value: f.ativa,
                  onChanged: pode
                      ? (v) => _acao(
                          () => _fin.ativarFormaPagamento(
                            _sessao.usuarioId,
                            f.id,
                            v,
                          ),
                        )
                      : null,
                ),
              if (pode)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      final nome = await pedirMotivo(
                        context,
                        titulo: 'Nova forma de pagamento',
                        rotulo: 'Nome *',
                        explicacao: 'Ex.: Vale-refeição, Cheque',
                        confirmar: 'Criar',
                      );
                      if (nome == null) return;
                      await _acao(
                        () => _fin
                            .criarFormaPagamento(
                              _sessao.usuarioId,
                              nome: nome,
                              tipo: TipoFormaPagamento.outro,
                            )
                            .then((_) {}),
                      );
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nova forma de pagamento'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
