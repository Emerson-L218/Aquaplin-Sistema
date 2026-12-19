import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/painel.dart';
import 'conteudo_ajuda.dart';
import 'estado_shell.dart';

/// Abre a ajuda do App Sistema no assunto da tela atual (tecla F1 e
/// menu Ajuda › App Sistema).
void abrirAjuda(WidgetRef ref) {
  final pagina = ref.read(paginaAtivaProvider);
  if (pagina == Paginas.ajudaApp) return;
  final cliente = ref.read(clienteAbertoProvider);
  ref.read(estadoAjudaProvider.notifier).abrirDe(
    topicoDaPagina(pagina, fichaAberta: cliente != null),
    (pagina: pagina, cliente: cliente),
  );
  ref.read(paginaAtivaProvider.notifier).abrir(Paginas.ajudaApp);
}

/// Ajuda do App Sistema: assuntos à esquerda (com pesquisa) e a explicação
/// à direita.
class PaginaAjuda extends ConsumerStatefulWidget {
  const PaginaAjuda({super.key});

  @override
  ConsumerState<PaginaAjuda> createState() => _PaginaAjudaState();
}

class _PaginaAjudaState extends ConsumerState<PaginaAjuda> {
  final _pesquisa = TextEditingController();
  String _filtro = '';

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  List<TopicoAjuda> get _visiveis {
    final palavras = semAcentos(_filtro.trim())
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (palavras.isEmpty) return topicosAjuda;
    return [
      for (final t in topicosAjuda)
        if (palavras.every(t.textoPesquisa.contains)) t,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(estadoAjudaProvider);
    final topico = topicosAjuda.firstWhere(
      (t) => t.id == estado.topico,
      orElse: () => topicosAjuda.first,
    );
    final visiveis = _visiveis;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Ajuda do App Sistema',
        icone: Icons.menu_book_outlined,
        preencher: true,
        acoes: [
          if (estado.anterior case final anterior?)
            TextButton.icon(
              key: const ValueKey('ajuda.voltar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () {
                ref.read(paginaAtivaProvider.notifier).abrir(anterior.pagina);
                if (anterior.cliente case final id?) {
                  ref.read(paginaAtivaProvider.notifier).abrirCliente(id);
                }
              },
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Voltar'),
            ),
        ],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 290,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('ajuda.pesquisa'),
                    controller: _pesquisa,
                    autofocus: true,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: 'Pesquisar na ajuda',
                      border: const OutlineInputBorder(),
                      suffixIcon: _filtro.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar',
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                _pesquisa.clear();
                                setState(() => _filtro = '');
                              },
                            ),
                    ),
                    onChanged: (v) => setState(() => _filtro = v),
                    onSubmitted: (_) {
                      if (visiveis.isNotEmpty) {
                        ref
                            .read(estadoAjudaProvider.notifier)
                            .escolher(visiveis.first.id);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: CoresAquaplin.borda),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: visiveis.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                'Nada encontrado. Tente outra palavra.',
                                style: TextStyle(
                                  color: CoresAquaplin.textoSecundario,
                                ),
                              ),
                            )
                          : _ListaTopicos(
                              topicos: visiveis,
                              selecionado: topico.id,
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: _ConteudoTopico(topico: topico)),
          ],
        ),
      ),
    );
  }
}

class _ListaTopicos extends ConsumerWidget {
  const _ListaTopicos({required this.topicos, required this.selecionado});

  final List<TopicoAjuda> topicos;
  final String selecionado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linhas = <Widget>[];
    for (final grupo in gruposAjuda) {
      final doGrupo = [
        for (final t in topicos)
          if (t.grupo == grupo) t,
      ];
      if (doGrupo.isEmpty) continue;
      linhas.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
          child: Text(
            grupo.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ),
      );
      for (final t in doGrupo) {
        final ativo = t.id == selecionado;
        linhas.add(
          Material(
            color: ativo ? CoresAquaplin.marinho : Colors.transparent,
            child: InkWell(
              key: ValueKey('ajuda.topico.${t.id}'),
              onTap: () =>
                  ref.read(estadoAjudaProvider.notifier).escolher(t.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Row(
                  children: [
                    Icon(
                      t.icone,
                      size: 17,
                      color: ativo ? Colors.white : CoresAquaplin.medio,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.titulo,
                        style: TextStyle(
                          fontSize: 13,
                          color: ativo ? Colors.white : CoresAquaplin.marinho,
                          fontWeight: ativo
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }
    return ListView(padding: EdgeInsets.zero, children: linhas);
  }
}

class _ConteudoTopico extends ConsumerWidget {
  const _ConteudoTopico({required this.topico});

  final TopicoAjuda topico;

  /// Primeira tela do assunto que o usuário conectado pode abrir.
  String? _telaPermitida(WidgetRef ref) {
    final sessao = ref.watch(sessaoProvider);
    for (final pagina in topico.paginas) {
      if (pagina == Paginas.inicio) return pagina;
      for (final modulo in modulosDoMenu) {
        for (final item in modulo.itens) {
          if (item.codigo == pagina &&
              item.situacao == SituacaoModulo.disponivel &&
              (sessao == null || sessao.pode(item.permissao))) {
            return pagina;
          }
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tela = _telaPermitida(ref);
    return SingleChildScrollView(
      key: ValueKey('ajuda.conteudo.${topico.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(topico.icone, size: 28, color: CoresAquaplin.medio),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    topico.titulo,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                ),
                if (tela != null)
                  FilledButton.icon(
                    key: const ValueKey('ajuda.abrirTela'),
                    onPressed: () =>
                        ref.read(paginaAtivaProvider.notifier).abrir(tela),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Abrir esta tela'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            _TextoRico(
              'Onde fica: ${topico.ondeFica}',
              estilo: const TextStyle(color: CoresAquaplin.textoSecundario),
            ),
            if (topico.quemPode case final quem?)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _TextoRico(
                  'Quem pode usar: $quem',
                  estilo: const TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              ),
            const SizedBox(height: 14),
            _Titulo('Para que serve'),
            _TextoRico(topico.paraQueServe),
            if (topico.passos.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Titulo('Passo a passo'),
              for (final (i, passo) in topico.passos.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: CoresAquaplin.marinho,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _TextoRico(passo)),
                    ],
                  ),
                ),
            ],
            if (topico.dicas.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  border: Border.all(color: const Color(0xFFFFE082)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: CoresAquaplin.alerta,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Dicas',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: CoresAquaplin.alerta,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final dica in topico.dicas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  '),
                            Expanded(child: _TextoRico(dica)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: CoresAquaplin.marinho,
      ),
    ),
  );
}

/// Texto com trechos em **negrito**.
class _TextoRico extends StatelessWidget {
  const _TextoRico(this.texto, {this.estilo});

  final String texto;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) {
    final partes = texto.split('**');
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, parte) in partes.indexed)
            TextSpan(
              text: parte,
              style: i.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w700)
                  : null,
            ),
        ],
      ),
      style: (estilo ?? const TextStyle()).copyWith(fontSize: 14, height: 1.4),
    );
  }
}
