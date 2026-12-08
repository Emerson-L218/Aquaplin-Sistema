import 'dart:async';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';

/// Abre a lista pesquisável da base oficial de produtos e devolve o
/// produto escolhido (ou `null`). Pesquisa por nome, marca, categoria e
/// função (classificação).
Future<ProdutoComCategoria?> escolherProduto(
  BuildContext context, {
  String titulo = 'Escolher produto',
}) => showDialog<ProdutoComCategoria>(
  context: context,
  builder: (_) => DialogoSeletorProduto(titulo: titulo),
);

class DialogoSeletorProduto extends ConsumerStatefulWidget {
  const DialogoSeletorProduto({super.key, required this.titulo});

  final String titulo;

  @override
  ConsumerState<DialogoSeletorProduto> createState() =>
      _DialogoSeletorProdutoState();
}

class _DialogoSeletorProdutoState extends ConsumerState<DialogoSeletorProduto> {
  final _texto = TextEditingController();
  String? _marca;
  String? _categoriaId;
  List<String> _marcas = const [];
  List<CategoriaProdutoRow> _categorias = const [];
  PaginaProdutos? _pagina;
  Timer? _espera;
  int _consulta = 0;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoProdutos get _servico => ref.read(servicoProdutosProvider);

  @override
  void initState() {
    super.initState();
    _carregarFiltros();
    _pesquisar();
  }

  @override
  void dispose() {
    _espera?.cancel();
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregarFiltros() async {
    final marcas = await _servico.marcas(_executor);
    final categorias = await _servico.categorias(_executor);
    if (!mounted) return;
    setState(() {
      _marcas = marcas;
      _categorias = categorias;
    });
  }

  Future<void> _pesquisar() async {
    final n = ++_consulta;
    final pagina = await _servico.pesquisar(
      _executor,
      FiltroProdutos(
        texto: _texto.text,
        marca: _marca,
        categoriaId: _categoriaId,
        limite: 200,
      ),
    );
    if (!mounted || n != _consulta) return;
    setState(() => _pagina = pagina);
  }

  void _aoDigitar(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 200), _pesquisar);
  }

  @override
  Widget build(BuildContext context) {
    final pagina = _pagina;
    return AlertDialog(
      title: Text(widget.titulo),
      content: SizedBox(
        width: 720,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('seletor.pesquisa'),
                    controller: _texto,
                    autofocus: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search, size: 18),
                      hintText: 'Nome, marca, categoria ou função',
                    ),
                    onChanged: _aoDigitar,
                  ),
                ),
                const SizedBox(width: 8),
                DropdownMenu<String?>(
                  key: ValueKey('seletor.marca.${_marcas.length}'),
                  width: 160,
                  label: const Text('Marca'),
                  initialSelection: _marca,
                  onSelected: (m) {
                    _marca = m;
                    _pesquisar();
                  },
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todas'),
                    for (final m in _marcas)
                      DropdownMenuEntry(value: m, label: m),
                  ],
                ),
                const SizedBox(width: 8),
                DropdownMenu<String?>(
                  key: ValueKey('seletor.categoria.${_categorias.length}'),
                  width: 180,
                  label: const Text('Categoria'),
                  initialSelection: _categoriaId,
                  onSelected: (c) {
                    _categoriaId = c;
                    _pesquisar();
                  },
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todas'),
                    for (final c in _categorias)
                      DropdownMenuEntry(value: c.id, label: c.nome),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: pagina == null
                  ? const Center(child: CircularProgressIndicator())
                  : pagina.itens.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum produto encontrado. Produtos novos são '
                        'cadastrados pelo administrador em Produtos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: CoresAquaplin.textoSecundario),
                      ),
                    )
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: CoresAquaplin.borda),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: ListView.separated(
                        itemCount: pagina.itens.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: CoresAquaplin.borda,
                        ),
                        itemBuilder: (context, i) {
                          final p = pagina.itens[i];
                          return InkWell(
                            key: ValueKey('seletor.item.${p.produto.chave}'),
                            onTap: () => Navigator.of(context).pop(p),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      p.produto.nome,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(p.produto.marca),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(p.categoria.nome),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      p.produto.funcao ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: CoresAquaplin.textoSecundario,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 36,
                                    child: Text(
                                      p.produto.unidadeMedida ?? '',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            if (pagina != null && pagina.total > pagina.itens.length)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Mostrando ${pagina.itens.length} de ${pagina.total}. '
                  'Digite para refinar a pesquisa.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
