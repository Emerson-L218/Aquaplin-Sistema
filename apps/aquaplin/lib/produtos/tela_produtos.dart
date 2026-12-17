import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Filtro da lista de produtos (guardado enquanto o programa está aberto).
class _FiltroLista extends Notifier<FiltroProdutos> {
  @override
  FiltroProdutos build() => const FiltroProdutos();

  void definir(FiltroProdutos f) => state = f;
}

final _filtroProvider = NotifierProvider<_FiltroLista, FiltroProdutos>(
  _FiltroLista.new,
);

final _paginaProvider = FutureProvider.autoDispose<PaginaProdutos>((ref) {
  ref.watch(versaoProdutosProvider);
  final sessao = ref.watch(sessaoProvider)!;
  return ref
      .watch(servicoProdutosProvider)
      .pesquisar(sessao.usuarioId, ref.watch(_filtroProvider));
});

final _marcasProvider = FutureProvider.autoDispose<List<String>>((ref) {
  ref.watch(versaoProdutosProvider);
  final sessao = ref.watch(sessaoProvider)!;
  return ref.watch(servicoProdutosProvider).marcas(sessao.usuarioId);
});

final _categoriasProvider =
    FutureProvider.autoDispose<List<CategoriaProdutoRow>>((ref) {
      ref.watch(versaoProdutosProvider);
      final sessao = ref.watch(sessaoProvider)!;
      return ref.watch(servicoProdutosProvider).categorias(sessao.usuarioId);
    });

/// Produtos → Base oficial de produtos: pesquisa por nome, marca,
/// categoria e função. O administrador define a unidade, desativa e, como
/// procedimento autorizado, cadastra produtos fora da planilha.
class TelaProdutos extends ConsumerStatefulWidget {
  const TelaProdutos({super.key});

  @override
  ConsumerState<TelaProdutos> createState() => _TelaProdutosState();
}

const _manter = Object();

class _TelaProdutosState extends ConsumerState<TelaProdutos> {
  late final _pesquisa = TextEditingController(
    text: ref.read(_filtroProvider).texto,
  );

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  void _filtrar({
    String? texto,
    Object? marca = _manter,
    Object? categoriaId = _manter,
    bool? inativos,
    int deslocamento = 0,
  }) {
    final f = ref.read(_filtroProvider);
    ref
        .read(_filtroProvider.notifier)
        .definir(
          FiltroProdutos(
            texto: texto ?? f.texto,
            marca: identical(marca, _manter) ? f.marca : marca as String?,
            categoriaId: identical(categoriaId, _manter)
                ? f.categoriaId
                : categoriaId as String?,
            incluirInativos: inativos ?? f.incluirInativos,
            limite: f.limite,
            deslocamento: deslocamento,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final filtro = ref.watch(_filtroProvider);
    final pagina = ref.watch(_paginaProvider);
    final marcas = ref.watch(_marcasProvider).value ?? const [];
    final categorias = ref.watch(_categoriasProvider).value ?? const [];
    final semFiltro =
        filtro.texto.isEmpty &&
        filtro.marca == null &&
        filtro.categoriaId == null;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Base oficial de produtos',
        icone: Icons.science_outlined,
        preencher: true,
        acoes: [
          if (sessao.pode(P.produtosImportar))
            TextButton.icon(
              key: const ValueKey('produtos.importar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => ref
                  .read(paginaAtivaProvider.notifier)
                  .abrir(Paginas.importarProdutos),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Importar planilha'),
            ),
          if (sessao.pode(P.produtosCadastrar))
            TextButton.icon(
              key: const ValueKey('produtos.cadastrar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => _cadastrar(context),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Cadastrar produto'),
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 340,
                  child: TextField(
                    key: const ValueKey('produtos.pesquisa'),
                    controller: _pesquisa,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: 'Nome, marca, categoria ou função',
                      suffixIcon: _pesquisa.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar pesquisa',
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _pesquisa.clear();
                                _filtrar(texto: '');
                              },
                            ),
                    ),
                    onChanged: (t) => _filtrar(texto: t),
                  ),
                ),
                DropdownMenu<String?>(
                  key: ValueKey('produtos.filtroMarca.${marcas.length}'),
                  width: 200,
                  label: const Text('Marca'),
                  initialSelection: filtro.marca,
                  onSelected: (m) => _filtrar(marca: m),
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todas'),
                    for (final m in marcas)
                      DropdownMenuEntry(value: m, label: m),
                  ],
                ),
                DropdownMenu<String?>(
                  key: ValueKey(
                    'produtos.filtroCategoria.${categorias.length}',
                  ),
                  width: 240,
                  label: const Text('Categoria'),
                  initialSelection: filtro.categoriaId,
                  onSelected: (c) => _filtrar(categoriaId: c),
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todas'),
                    for (final c in categorias)
                      DropdownMenuEntry(value: c.id, label: c.nome),
                  ],
                ),
                if (sessao.pode(P.produtosCadastrar))
                  FilterChip(
                    key: const ValueKey('produtos.inativos'),
                    label: const Text('Mostrar desativados'),
                    selected: filtro.incluirInativos,
                    onSelected: (v) => _filtrar(inativos: v),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (pagina) {
                AsyncData(:final value) when value.total == 0 => _Vazio(
                  semFiltro: semFiltro,
                  podeImportar: sessao.pode(P.produtosImportar),
                ),
                AsyncData(:final value) => _Tabela(
                  pagina: value,
                  podeEditar: sessao.pode(P.produtosCadastrar),
                ),
                AsyncError(:final error) => Center(child: Text('$error')),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (pagina.value case final p? when p.total > 0)
              _Paginacao(
                pagina: p,
                filtro: filtro,
                irPara: (d) => _filtrar(deslocamento: d),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _cadastrar(BuildContext context) async {
    final marcas = ref.read(_marcasProvider).value ?? const <String>[];
    final categorias = [
      for (final c
          in ref.read(_categoriasProvider).value ??
              const <CategoriaProdutoRow>[])
        c.nome,
    ];
    final criado = await showDialog<bool>(
      context: context,
      builder: (_) =>
          DialogoCadastroProduto(marcas: marcas, categorias: categorias),
    );
    if (criado == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto cadastrado na base.')),
      );
    }
  }
}

class _Vazio extends ConsumerWidget {
  const _Vazio({required this.semFiltro, required this.podeImportar});

  final bool semFiltro;
  final bool podeImportar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!semFiltro) {
      return const Center(
        child: Text(
          'Nenhum produto encontrado para esta pesquisa.',
          style: TextStyle(color: CoresAquaplin.textoSecundario),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: CoresAquaplin.claro,
          ),
          const SizedBox(height: 8),
          const Text(
            'A base de produtos ainda está vazia.',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            podeImportar
                ? 'Importe a planilha oficial (AquaPlin_Produtos_Marcas.xlsx) '
                      'para começar.'
                : 'Peça ao administrador para importar a planilha oficial.',
            style: const TextStyle(color: CoresAquaplin.textoSecundario),
          ),
          if (podeImportar) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => ref
                  .read(paginaAtivaProvider.notifier)
                  .abrir(Paginas.importarProdutos),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Importar planilha'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tabela extends ConsumerWidget {
  const _Tabela({required this.pagina, required this.podeEditar});

  final PaginaProdutos pagina;
  final bool podeEditar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: limites.maxWidth),
            child: DataTable(
              headingRowHeight: 34,
              dataRowMinHeight: 32,
              dataRowMaxHeight: 42,
              columnSpacing: 16,
              horizontalMargin: 12,
              headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
              columns: [
                const DataColumn(label: Text('Produto')),
                const DataColumn(label: Text('Marca')),
                const DataColumn(label: Text('Categoria')),
                const DataColumn(label: Text('Função')),
                const DataColumn(label: Text('Unidade')),
                const DataColumn(
                  label: Tooltip(
                    message:
                        'Dose usual: sugere a quantidade no serviço pelo '
                        'volume da piscina',
                    child: Text('Dose'),
                  ),
                ),
                const DataColumn(
                  label: Tooltip(
                    message:
                        'Correção da água: sugere produto e quantidade pela '
                        'medição de pH, cloro ou alcalinidade',
                    child: Text('Correção da água'),
                  ),
                ),
                if (podeEditar) const DataColumn(label: Text('')),
              ],
              rows: [
                for (final p in pagina.itens)
                  DataRow(
                    key: ValueKey('produtos.linha.${p.produto.chave}'),
                    color: p.ativo
                        ? null
                        : const WidgetStatePropertyAll(Color(0xFFF3F3F3)),
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: Text(
                                p.produto.nome,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: p.ativo
                                      ? null
                                      : CoresAquaplin.textoSecundario,
                                  decoration: p.ativo
                                      ? null
                                      : TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                            if (p.manual) ...[
                              const SizedBox(width: 6),
                              const _EtiquetaManual(),
                            ],
                          ],
                        ),
                      ),
                      DataCell(Text(p.produto.marca)),
                      DataCell(Text(p.categoria.nome)),
                      DataCell(
                        SizedBox(
                          width: 280,
                          child: Tooltip(
                            message: p.produto.funcao ?? '',
                            waitDuration: const Duration(milliseconds: 600),
                            child: Text(
                              p.produto.funcao ?? '—',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        podeEditar
                            ? _SeletorUnidade(produto: p)
                            : Text(p.produto.unidadeMedida ?? '—'),
                      ),
                      DataCell(_BotaoDose(produto: p, editavel: podeEditar)),
                      DataCell(
                        _BotaoCorrecao(produto: p, editavel: podeEditar),
                      ),
                      if (podeEditar) DataCell(_BotaoAtivo(produto: p)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Marca os produtos cadastrados fora da planilha oficial.
class _EtiquetaManual extends StatelessWidget {
  const _EtiquetaManual();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Cadastrado manualmente (não veio da planilha oficial)',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          border: Border.all(color: CoresAquaplin.alerta),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'manual',
          style: TextStyle(fontSize: 11, color: CoresAquaplin.alerta),
        ),
      ),
    );
  }
}

/// Unidade de medida (kg, L…), definida pelo administrador.
class _SeletorUnidade extends ConsumerWidget {
  const _SeletorUnidade({required this.produto});

  final ProdutoComCategoria produto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final atual = produto.produto.unidadeMedida;
    return PopupMenuButton<String>(
      key: ValueKey('produtos.unidade.${produto.produto.chave}'),
      tooltip: 'Definir unidade de medida',
      onSelected: (u) async {
        final sessao = ref.read(sessaoProvider)!;
        await ref
            .read(servicoProdutosProvider)
            .definirUnidade(sessao.usuarioId, produto.id, u.isEmpty ? null : u);
        ref.read(versaoProdutosProvider.notifier).alterou();
      },
      itemBuilder: (_) => [
        for (final u in unidadesProduto)
          PopupMenuItem(
            key: ValueKey('produtos.unidade.opcao.$u'),
            value: u,
            child: Text(u),
          ),
        const PopupMenuItem(value: '', child: Text('Sem unidade')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: CoresAquaplin.borda),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              atual ?? 'definir',
              style: TextStyle(
                color: atual == null ? CoresAquaplin.textoSecundario : null,
                fontStyle: atual == null ? FontStyle.italic : null,
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}

/// "0,04 kg a cada 10 m³".
String descreverDose(double dosePorM3, String? unidade) =>
    '${formatarQuantidade(dosePorM3 * 10, unidade)} a cada 10 m³';

/// Dose usual por volume de água (só administrador define).
class _BotaoDose extends ConsumerWidget {
  const _BotaoDose({required this.produto, required this.editavel});

  final ProdutoComCategoria produto;
  final bool editavel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dose = produto.produto.dosePorM3;
    final unidade = produto.produto.unidadeMedida;
    final texto = dose == null ? '—' : descreverDose(dose, unidade);
    if (!editavel) return Text(texto);
    return TextButton(
      key: ValueKey('produtos.dose.${produto.produto.chave}'),
      onPressed: unidade == null
          ? null
          : () async {
              final r = await showDialog<_ResultadoDose>(
                context: context,
                builder: (_) => _DialogoDose(produto: produto),
              );
              if (r == null) return;
              final sessao = ref.read(sessaoProvider)!;
              await ref
                  .read(servicoProdutosProvider)
                  .definirDose(sessao.usuarioId, produto.id, r.dosePorM3);
              ref.read(versaoProdutosProvider.notifier).alterou();
            },
      child: Text(
        unidade == null
            ? 'defina a unidade'
            : dose == null
            ? 'definir'
            : texto,
        style: TextStyle(
          fontStyle: dose == null ? FontStyle.italic : null,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _ResultadoDose {
  const _ResultadoDose(this.dosePorM3);
  final double? dosePorM3;
}

class _DialogoDose extends StatefulWidget {
  const _DialogoDose({required this.produto});

  final ProdutoComCategoria produto;

  @override
  State<_DialogoDose> createState() => _DialogoDoseState();
}

class _DialogoDoseState extends State<_DialogoDose> {
  late final _quantidade = TextEditingController(
    text: widget.produto.produto.dosePorM3 == null
        ? ''
        : formatarQuantidade(widget.produto.produto.dosePorM3! * 10),
  );
  int _base = 10;
  String? _erro;

  @override
  void dispose() {
    _quantidade.dispose();
    super.dispose();
  }

  void _salvar() {
    double? q;
    try {
      q = lerDecimal(_quantidade.text);
    } on FormatException {
      q = null;
    }
    if (q == null || q <= 0) {
      setState(() => _erro = 'Informe uma quantidade maior que zero.');
      return;
    }
    Navigator.pop(context, _ResultadoDose(q / _base));
  }

  @override
  Widget build(BuildContext context) {
    final unidade = widget.produto.produto.unidadeMedida ?? '';
    return AlertDialog(
      title: Text('Dose de ${widget.produto.produto.nome}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('dose.quantidade'),
                    controller: _quantidade,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Quantidade',
                      suffixText: unidade,
                      errorText: _erro,
                    ),
                    onSubmitted: (_) => _salvar(),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('a cada'),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  key: const ValueKey('dose.base'),
                  value: _base,
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1 m³')),
                    DropdownMenuItem(value: 10, child: Text('10 m³')),
                    DropdownMenuItem(value: 100, child: Text('100 m³')),
                  ],
                  onChanged: (v) => setState(() => _base = v ?? 10),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '1 m³ = 1.000 litros. No registro do serviço, a quantidade é '
              'sugerida pelo volume da piscina; o técnico pode mudar.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.produto.produto.dosePorM3 != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _ResultadoDose(null)),
            child: const Text('Apagar dose'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('dose.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

/// "0,2 kg a cada 10 m³ sobe o pH em 0,2".
String? descreverCorrecao(ProdutoRow p) {
  final par = ParametroAgua.doCodigoOuNulo(p.correcaoParametro);
  final dose = p.correcaoDosePorM3;
  final efeito = p.correcaoEfeito;
  if (par == null || dose == null || efeito == null) return null;
  final mudanca = formatarNumero(
    efeito.abs(),
    casas: par.casas == 0 ? 0 : 2,
  ).replaceFirst(RegExp(r',?0+$'), '');
  return '${descreverDose(dose, p.unidadeMedida)} '
      '${efeito > 0 ? 'sobe' : 'baixa'} o ${par.nome} em $mudanca'
      '${par.unidade.isEmpty ? '' : ' ${par.unidade}'}';
}

/// Como o produto corrige a água (só administrador define).
class _BotaoCorrecao extends ConsumerWidget {
  const _BotaoCorrecao({required this.produto, required this.editavel});

  final ProdutoComCategoria produto;
  final bool editavel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texto = descreverCorrecao(produto.produto);
    final unidade = produto.produto.unidadeMedida;
    if (!editavel) return Text(texto ?? '—');
    return TextButton(
      key: ValueKey('produtos.correcao.${produto.produto.chave}'),
      onPressed: unidade == null
          ? null
          : () async {
              final r = await showDialog<_ResultadoCorrecao>(
                context: context,
                builder: (_) => _DialogoCorrecao(produto: produto),
              );
              if (r == null) return;
              final sessao = ref.read(sessaoProvider)!;
              await ref
                  .read(servicoProdutosProvider)
                  .definirCorrecao(
                    sessao.usuarioId,
                    produto.id,
                    parametro: r.parametro?.codigo,
                    dosePorM3: r.dosePorM3,
                    efeito: r.efeito,
                  );
              ref.read(versaoProdutosProvider.notifier).alterou();
            },
      child: Text(
        unidade == null ? 'defina a unidade' : texto ?? 'definir',
        style: TextStyle(
          fontStyle: texto == null ? FontStyle.italic : null,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _ResultadoCorrecao {
  const _ResultadoCorrecao(this.parametro, this.dosePorM3, this.efeito);
  final ParametroAgua? parametro;
  final double? dosePorM3;
  final double? efeito;
}

class _DialogoCorrecao extends StatefulWidget {
  const _DialogoCorrecao({required this.produto});

  final ProdutoComCategoria produto;

  @override
  State<_DialogoCorrecao> createState() => _DialogoCorrecaoState();
}

class _DialogoCorrecaoState extends State<_DialogoCorrecao> {
  ProdutoRow get _p => widget.produto.produto;
  late ParametroAgua? _parametro =
      ParametroAgua.doCodigoOuNulo(_p.correcaoParametro) ?? _palpiteParametro();
  late bool _sobe = (_p.correcaoEfeito ?? 1) > 0;
  late final _quantidade = TextEditingController(
    text: _p.correcaoDosePorM3 == null
        ? ''
        : formatarQuantidade(_p.correcaoDosePorM3! * 10),
  );
  late final _efeito = TextEditingController(
    text: _p.correcaoEfeito == null
        ? ''
        : formatarQuantidade(_p.correcaoEfeito!.abs()),
  );
  int _base = 10;
  String? _erro;

  /// Sugere o parâmetro pelo nome/função do produto (só como ponto de
  /// partida; o administrador confirma).
  ParametroAgua? _palpiteParametro() {
    final t = '${_p.nome} ${_p.funcao ?? ''}'.toLowerCase();
    if (t.contains('alcalin')) return ParametroAgua.alcalinidade;
    if (t.contains('ph') || t.contains('barrilha')) return ParametroAgua.ph;
    if (t.contains('cloro')) return ParametroAgua.cloroLivre;
    return null;
  }

  @override
  void dispose() {
    _quantidade.dispose();
    _efeito.dispose();
    super.dispose();
  }

  void _salvar() {
    double? q;
    double? e;
    try {
      q = lerDecimal(_quantidade.text);
      e = lerDecimal(_efeito.text);
    } on FormatException {
      q = null;
    }
    if (_parametro == null) {
      setState(() => _erro = 'Escolha o parâmetro que o produto corrige.');
      return;
    }
    if (q == null || q <= 0 || e == null || e <= 0) {
      setState(() => _erro = 'Preencha a quantidade e quanto ela muda.');
      return;
    }
    Navigator.pop(
      context,
      _ResultadoCorrecao(_parametro, q / _base, _sobe ? e : -e),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unidade = _p.unidadeMedida ?? '';
    final par = _parametro;
    return AlertDialog(
      title: Text('Correção da água · ${_p.nome}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ParametroAgua>(
              key: const ValueKey('correcao.parametro'),
              initialValue: par,
              decoration: const InputDecoration(
                labelText: 'Parâmetro que o produto corrige',
              ),
              items: [
                for (final p in ParametroAgua.values.where((p) => p.corrigivel))
                  DropdownMenuItem(value: p, child: Text(p.nome)),
              ],
              onChanged: (v) => setState(() => _parametro = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('correcao.quantidade'),
                    controller: _quantidade,
                    decoration: InputDecoration(
                      labelText: 'Quantidade',
                      suffixText: unidade,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('a cada'),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: _base,
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1 m³')),
                    DropdownMenuItem(value: 10, child: Text('10 m³')),
                    DropdownMenuItem(value: 100, child: Text('100 m³')),
                  ],
                  onChanged: (v) => setState(() => _base = v ?? 10),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SegmentedButton<bool>(
                  key: const ValueKey('correcao.sentido'),
                  segments: const [
                    ButtonSegment(value: true, label: Text('sobe')),
                    ButtonSegment(value: false, label: Text('baixa')),
                  ],
                  selected: {_sobe},
                  onSelectionChanged: (v) => setState(() => _sobe = v.first),
                ),
                const SizedBox(width: 10),
                Text('o ${par?.nome ?? 'parâmetro'} em'),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const ValueKey('correcao.efeito'),
                    controller: _efeito,
                    decoration: InputDecoration(
                      suffixText: par?.unidade ?? '',
                      hintText: par == ParametroAgua.ph ? 'ex.: 0,2' : null,
                    ),
                  ),
                ),
              ],
            ),
            if (_erro case final e?) ...[
              const SizedBox(height: 8),
              Text(e, style: const TextStyle(color: CoresAquaplin.erro)),
            ],
            const SizedBox(height: 8),
            const Text(
              'Use a informação do rótulo do produto. Ao medir a água, o '
              'aplicativo calcula a quantidade pelo volume da piscina para '
              'chegar ao meio da faixa ideal; o técnico confirma ou muda.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (_p.correcaoParametro != null)
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              const _ResultadoCorrecao(null, null, null),
            ),
            child: const Text('Apagar correção'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('correcao.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _BotaoAtivo extends ConsumerWidget {
  const _BotaoAtivo({required this.produto});

  final ProdutoComCategoria produto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ativo = produto.ativo;
    return IconButton(
      key: ValueKey('produtos.ativo.${produto.produto.chave}'),
      tooltip: ativo ? 'Desativar produto' : 'Reativar produto',
      icon: Icon(
        ativo ? Icons.block : Icons.restore,
        size: 18,
        color: ativo ? CoresAquaplin.erro : CoresAquaplin.sucesso,
      ),
      onPressed: () async {
        if (ativo &&
            !await confirmar(
              context,
              titulo: 'Desativar produto',
              mensagem:
                  '"${produto.descricao}" deixará de aparecer nas pesquisas '
                  'e nos lançamentos. Nada é apagado: estoques e históricos '
                  'continuam guardados e ele pode ser reativado depois.',
              acao: 'Desativar',
            )) {
          return;
        }
        final sessao = ref.read(sessaoProvider)!;
        await ref
            .read(servicoProdutosProvider)
            .definirAtivo(sessao.usuarioId, produto.id, ativo: !ativo);
        ref.read(versaoProdutosProvider.notifier).alterou();
      },
    );
  }
}

class _Paginacao extends StatelessWidget {
  const _Paginacao({
    required this.pagina,
    required this.filtro,
    required this.irPara,
  });

  final PaginaProdutos pagina;
  final FiltroProdutos filtro;
  final void Function(int deslocamento) irPara;

  @override
  Widget build(BuildContext context) {
    final inicio = filtro.deslocamento + 1;
    final fim = filtro.deslocamento + pagina.itens.length;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Text(
            pagina.total == 1
                ? '1 produto'
                : 'Mostrando $inicio–$fim de ${pagina.total} produtos',
            key: const ValueKey('produtos.total'),
            style: const TextStyle(color: CoresAquaplin.textoSecundario),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Página anterior',
            onPressed: filtro.deslocamento > 0
                ? () => irPara(
                    (filtro.deslocamento - filtro.limite).clamp(0, 1 << 30),
                  )
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Próxima página',
            onPressed: fim < pagina.total
                ? () => irPara(filtro.deslocamento + filtro.limite)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cadastro manual (procedimento autorizado)
// ---------------------------------------------------------------------------

class DialogoCadastroProduto extends ConsumerStatefulWidget {
  const DialogoCadastroProduto({
    super.key,
    required this.marcas,
    required this.categorias,
  });

  final List<String> marcas;
  final List<String> categorias;

  @override
  ConsumerState<DialogoCadastroProduto> createState() =>
      _DialogoCadastroProdutoState();
}

class _DialogoCadastroProdutoState
    extends ConsumerState<DialogoCadastroProduto> {
  final _marca = TextEditingController();
  final _categoria = TextEditingController();
  final _nome = TextEditingController();
  final _funcao = TextEditingController();
  String? _unidade;
  List<String> _problemas = const [];
  bool _gravando = false;

  @override
  void dispose() {
    for (final c in [_marca, _categoria, _nome, _funcao]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _gravar() async {
    final dados = DadosProduto(
      marca: _marca.text,
      categoria: _categoria.text,
      nome: _nome.text,
      funcao: _funcao.text.trim().isEmpty ? null : _funcao.text,
      unidade: _unidade,
    );
    final problemas = dados.problemas();
    setState(() => _problemas = problemas);
    if (problemas.isNotEmpty) return;
    setState(() => _gravando = true);
    try {
      final sessao = ref.read(sessaoProvider)!;
      await ref
          .read(servicoProdutosProvider)
          .cadastrarManual(sessao.usuarioId, dados);
      ref.read(versaoProdutosProvider.notifier).alterou();
      if (mounted) Navigator.of(context).pop(true);
    } on ErroRegra catch (e) {
      setState(() {
        _problemas = [e.mensagem];
        _gravando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cadastrar produto'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E0),
                  border: Border.all(color: CoresAquaplin.alerta),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Use só para um produto que ainda não está na planilha '
                  'oficial. Ele fica marcado como "Cadastro manual" e, se '
                  'depois aparecer na planilha com a mesma marca e o mesmo '
                  'nome, a importação mostra as diferenças para você decidir.',
                ),
              ),
              const SizedBox(height: 12),
              _CampoComSugestoes(
                chave: 'produto.marca',
                rotulo: 'Marca *',
                controle: _marca,
                sugestoes: widget.marcas,
              ),
              const SizedBox(height: 10),
              _CampoComSugestoes(
                chave: 'produto.categoria',
                rotulo: 'Categoria *',
                controle: _categoria,
                sugestoes: widget.categorias,
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('produto.nome'),
                controller: _nome,
                decoration: const InputDecoration(
                  labelText: 'Nome do produto *',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('produto.funcao'),
                controller: _funcao,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Função'),
              ),
              const SizedBox(height: 10),
              DropdownMenu<String?>(
                key: const ValueKey('produto.unidade'),
                width: 200,
                label: const Text('Unidade de medida'),
                initialSelection: _unidade,
                onSelected: (u) => setState(() => _unidade = u),
                dropdownMenuEntries: [
                  const DropdownMenuEntry(value: null, label: 'Definir depois'),
                  for (final u in unidadesProduto)
                    DropdownMenuEntry(value: u, label: u),
                ],
              ),
              for (final p in _problemas)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    p,
                    style: const TextStyle(color: CoresAquaplin.erro),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gravando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('produto.gravar'),
          onPressed: _gravando ? null : _gravar,
          child: const Text('Cadastrar'),
        ),
      ],
    );
  }
}

/// Campo de texto com uma lista dos valores já usados (marca, categoria).
class _CampoComSugestoes extends StatelessWidget {
  const _CampoComSugestoes({
    required this.chave,
    required this.rotulo,
    required this.controle,
    required this.sugestoes,
  });

  final String chave;
  final String rotulo;
  final TextEditingController controle;
  final List<String> sugestoes;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: ValueKey(chave),
      controller: controle,
      decoration: InputDecoration(
        labelText: rotulo,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 32,
          maxHeight: 30,
        ),
        suffixIcon: sugestoes.isEmpty
            ? null
            : PopupMenuButton<String>(
                tooltip: 'Escolher da lista',
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.arrow_drop_down, size: 20),
                onSelected: (v) => controle.text = v,
                itemBuilder: (_) => [
                  for (final s in sugestoes)
                    PopupMenuItem(value: s, child: Text(s)),
                ],
              ),
      ),
    );
  }
}
