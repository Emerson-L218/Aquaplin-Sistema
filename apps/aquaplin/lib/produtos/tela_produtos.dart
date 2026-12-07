import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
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
