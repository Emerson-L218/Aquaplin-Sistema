import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Arquivo escolhido pelo usuário: nome e conteúdo.
typedef ArquivoEscolhido = ({String nome, List<int> bytes});

/// Abre a janela "Abrir arquivo" do Windows para escolher a planilha.
/// Os testes substituem por um arquivo fixo.
final escolherPlanilhaProvider = Provider<Future<ArquivoEscolhido?> Function()>(
  (ref) => () async {
    final arquivo = await FilePicker.pickFile(
      dialogTitle: 'Escolha a planilha oficial de produtos',
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    final caminho = arquivo?.path;
    if (caminho == null) return null;
    return (
      nome: caminho.split(RegExp(r'[\\/]')).last,
      bytes: await File(caminho).readAsBytes(),
    );
  },
);

final _importacoesProvider =
    FutureProvider.autoDispose<List<ImportacaoProdutosRow>>((ref) {
      ref.watch(versaoProdutosProvider);
      final sessao = ref.watch(sessaoProvider)!;
      return ref.watch(servicoProdutosProvider).importacoes(sessao.usuarioId);
    });

/// Produtos → Importar planilha. Lê a planilha oficial, mostra o que vai
/// mudar (prévia) e só grava depois da confirmação do administrador.
/// Produtos que já existem e estão diferentes só mudam se marcados.
class TelaImportacaoProdutos extends ConsumerStatefulWidget {
  const TelaImportacaoProdutos({super.key});

  @override
  ConsumerState<TelaImportacaoProdutos> createState() =>
      _TelaImportacaoProdutosState();
}

class _TelaImportacaoProdutosState
    extends ConsumerState<TelaImportacaoProdutos> {
  AnaliseImportacao? _analise;
  ResultadoImportacao? _resultado;
  final _aplicar = <int>{};
  String? _erro;
  bool _ocupado = false;

  Future<void> _escolher() async {
    final arquivo = await ref.read(escolherPlanilhaProvider)();
    if (arquivo == null) return;
    setState(() {
      _ocupado = true;
      _erro = null;
      _analise = null;
      _resultado = null;
      _aplicar.clear();
    });
    try {
      final sessao = ref.read(sessaoProvider)!;
      final analise = await ref
          .read(servicoProdutosProvider)
          .analisar(sessao.usuarioId, arquivo.bytes, arquivo: arquivo.nome);
      setState(() => _analise = analise);
    } on ErroPlanilha catch (e) {
      setState(() => _erro = e.mensagem);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _confirmar() async {
    final analise = _analise!;
    setState(() => _ocupado = true);
    try {
      final sessao = ref.read(sessaoProvider)!;
      final r = await ref
          .read(servicoProdutosProvider)
          .confirmar(sessao.usuarioId, analise, aplicarDivergencias: _aplicar);
      ref.read(versaoProdutosProvider.notifier).alterou();
      setState(() {
        _resultado = r;
        _analise = null;
      });
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _cancelar() => setState(() {
    _analise = null;
    _aplicar.clear();
  });

  @override
  Widget build(BuildContext context) {
    final analise = _analise;
    final resultado = _resultado;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Painel(
            titulo: 'Importar planilha oficial de produtos',
            icone: Icons.upload_file,
            acoes: [
              TextButton.icon(
                key: const ValueKey('importacao.verProdutos'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => ref
                    .read(paginaAtivaProvider.notifier)
                    .abrir(Paginas.produtos),
                icon: const Icon(Icons.list_alt, size: 18),
                label: const Text('Ver produtos'),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Escolha a planilha AquaPlin_Produtos_Marcas.xlsx. O sistema '
                  'lê a aba "Produtos" e usa só as colunas Marca, Categoria, '
                  'Produto e Função. Antes de gravar, mostra o que é novo, o '
                  'que já existe e o que está diferente. Nada é apagado da '
                  'base.',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('importacao.escolher'),
                      onPressed: _ocupado ? null : _escolher,
                      icon: const Icon(Icons.folder_open, size: 18),
                      label: const Text('Escolher planilha…'),
                    ),
                    if (_ocupado) ...[
                      const SizedBox(width: 12),
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ],
                  ],
                ),
                if (_erro case final erro?)
                  _Faixa(
                    chave: 'importacao.erro',
                    icone: Icons.error_outline,
                    cor: CoresAquaplin.erro,
                    fundo: const Color(0xFFFDECEC),
                    texto: erro,
                  ),
                if (resultado != null) _Resultado(resultado: resultado),
              ],
            ),
          ),
          if (analise != null) ...[
            const SizedBox(height: 12),
            _Previa(
              analise: analise,
              aplicar: _aplicar,
              ocupado: _ocupado,
              aoMarcar: (numero, v) => setState(
                () => v ? _aplicar.add(numero) : _aplicar.remove(numero),
              ),
              aoMarcarTodas: (v) => setState(() {
                _aplicar.clear();
                if (v) {
                  _aplicar.addAll(
                    analise.com(SituacaoLinha.divergente).map((l) => l.numero),
                  );
                }
              }),
              aoConfirmar: _confirmar,
              aoCancelar: _cancelar,
            ),
          ],
          const SizedBox(height: 12),
          const _Historico(),
        ],
      ),
    );
  }
}

class _Faixa extends StatelessWidget {
  const _Faixa({
    required this.chave,
    required this.icone,
    required this.cor,
    required this.fundo,
    required this.texto,
  });

  final String chave;
  final IconData icone;
  final Color cor;
  final Color fundo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(chave),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: fundo,
        border: Border.all(color: cor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado({required this.resultado});

  final ResultadoImportacao resultado;

  @override
  Widget build(BuildContext context) {
    final r = resultado;
    final partes = [
      '${r.criados} ${r.criados == 1 ? 'produto novo' : 'produtos novos'}',
      '${r.atualizados} ${r.atualizados == 1 ? 'atualizado' : 'atualizados'}',
      '${r.iguais} sem mudança',
      if (r.divergenciasMantidas > 0)
        '${r.divergenciasMantidas} diferença(s) mantida(s) como estava',
      if (r.rejeitadas > 0) '${r.rejeitadas} linha(s) rejeitada(s)',
    ];
    return _Faixa(
      chave: 'importacao.resultado',
      icone: Icons.check_circle_outline,
      cor: CoresAquaplin.sucesso,
      fundo: const Color(0xFFE8F5E9),
      texto: 'Importação concluída: ${partes.join(', ')}.',
    );
  }
}

// ---------------------------------------------------------------------------
// Prévia (análise antes de gravar)
// ---------------------------------------------------------------------------

class _Previa extends StatelessWidget {
  const _Previa({
    required this.analise,
    required this.aplicar,
    required this.ocupado,
    required this.aoMarcar,
    required this.aoMarcarTodas,
    required this.aoConfirmar,
    required this.aoCancelar,
  });

  final AnaliseImportacao analise;
  final Set<int> aplicar;
  final bool ocupado;
  final void Function(int numero, bool valor) aoMarcar;
  final ValueChanged<bool> aoMarcarTodas;
  final VoidCallback aoConfirmar;
  final VoidCallback aoCancelar;

  @override
  Widget build(BuildContext context) {
    final novos = analise.com(SituacaoLinha.novo).toList();
    final divergentes = analise.com(SituacaoLinha.divergente).toList();
    final rejeitadas = analise.com(SituacaoLinha.rejeitada).toList();
    final nada = novos.isEmpty && divergentes.isEmpty && rejeitadas.isEmpty;
    return Painel(
      key: const ValueKey('importacao.previa'),
      titulo: 'Prévia: ${analise.arquivo} (aba "${analise.aba}")',
      icone: Icons.fact_check_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _Contador(
                chave: 'importacao.novos',
                rotulo: 'Novos',
                valor: novos.length,
                cor: CoresAquaplin.sucesso,
              ),
              _Contador(
                chave: 'importacao.iguais',
                rotulo: 'Sem mudança',
                valor: analise.contar(SituacaoLinha.igual),
                cor: CoresAquaplin.textoSecundario,
              ),
              _Contador(
                chave: 'importacao.divergentes',
                rotulo: 'Diferentes da base',
                valor: divergentes.length,
                cor: CoresAquaplin.alerta,
              ),
              _Contador(
                chave: 'importacao.rejeitadas',
                rotulo: 'Rejeitadas',
                valor: rejeitadas.length,
                cor: CoresAquaplin.erro,
              ),
              if (analise.ausentes.isNotEmpty)
                _Contador(
                  chave: 'importacao.ausentes',
                  rotulo: 'Na base, fora da planilha',
                  valor: analise.ausentes.length,
                  cor: CoresAquaplin.medio,
                ),
            ],
          ),
          if (analise.jaImportado case final anterior?)
            _Faixa(
              chave: 'importacao.jaImportado',
              icone: Icons.info_outline,
              cor: CoresAquaplin.medio,
              fundo: const Color(0xFFE6EEF9),
              texto:
                  'Este mesmo arquivo já foi importado em '
                  '${formatarDataHora(anterior.criadoEm)}. Pode importar de '
                  'novo sem problema: o que já está igual não muda.',
            ),
          if (divergentes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Produtos que já existem, mas estão diferentes na '
                    'planilha. Marque os que devem ser atualizados; os '
                    'desmarcados ficam como estão.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  key: const ValueKey('importacao.marcarTodas'),
                  onPressed: () =>
                      aoMarcarTodas(aplicar.length != divergentes.length),
                  child: Text(
                    aplicar.length == divergentes.length
                        ? 'Desmarcar todas'
                        : 'Marcar todas',
                  ),
                ),
              ],
            ),
            for (final l in divergentes)
              _LinhaDivergente(
                linha: l,
                marcada: aplicar.contains(l.numero),
                aoMudar: ocupado ? null : (v) => aoMarcar(l.numero, v),
              ),
          ],
          if (rejeitadas.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Linhas rejeitadas (não serão importadas):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final l in rejeitadas)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 8),
                child: Text(
                  'Linha ${l.numero}: ${l.motivo ?? ''}',
                  style: const TextStyle(color: CoresAquaplin.erro),
                ),
              ),
          ],
          if (novos.isNotEmpty) ...[
            const SizedBox(height: 14),
            _ListaRecolhivel(
              chave: 'importacao.listaNovos',
              titulo: novos.length == 1
                  ? '1 produto novo será criado'
                  : '${novos.length} produtos novos serão criados',
              itens: [
                for (final l in novos)
                  '${l.produto} – ${l.marca} (${l.categoria})',
              ],
            ),
          ],
          if (analise.ausentes.isNotEmpty) ...[
            const SizedBox(height: 8),
            _ListaRecolhivel(
              chave: 'importacao.listaAusentes',
              titulo:
                  'Produtos da base que não estão nesta planilha '
                  '(continuam na base, só para conferência)',
              itens: [for (final p in analise.ausentes) p.descricao],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: ocupado ? null : aoCancelar,
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const ValueKey('importacao.confirmar'),
                onPressed: ocupado || (nada && aplicar.isEmpty)
                    ? null
                    : aoConfirmar,
                icon: const Icon(Icons.check, size: 18),
                label: Text(nada ? 'Nada a importar' : 'Confirmar importação'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.chave,
    required this.rotulo,
    required this.valor,
    required this.cor,
  });

  final String chave;
  final String rotulo;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: .07),
        border: Border.all(color: cor.withValues(alpha: .5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$valor',
            key: ValueKey(chave),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
          Text(rotulo, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _LinhaDivergente extends StatelessWidget {
  const _LinhaDivergente({
    required this.linha,
    required this.marcada,
    required this.aoMudar,
  });

  final LinhaImportacao linha;
  final bool marcada;
  final ValueChanged<bool>? aoMudar;

  @override
  Widget build(BuildContext context) {
    final mudar = aoMudar;
    return InkWell(
      key: ValueKey('importacao.divergente.${linha.numero}'),
      onTap: mudar == null ? null : () => mudar(!marcada),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: marcada,
              onChanged: mudar == null ? null : (v) => mudar(v ?? false),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Linha ${linha.numero}: ${linha.produto} – ${linha.marca}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    for (final d in linha.diferencas)
                      Text(
                        d,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista longa que começa fechada (ex.: os 196 produtos novos).
class _ListaRecolhivel extends StatefulWidget {
  const _ListaRecolhivel({
    required this.chave,
    required this.titulo,
    required this.itens,
  });

  final String chave;
  final String titulo;
  final List<String> itens;

  @override
  State<_ListaRecolhivel> createState() => _ListaRecolhivelState();
}

class _ListaRecolhivelState extends State<_ListaRecolhivel> {
  bool _aberta = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: ValueKey(widget.chave),
          onTap: () => setState(() => _aberta = !_aberta),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  _aberta ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: CoresAquaplin.medio,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: CoresAquaplin.medio,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_aberta)
          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            margin: const EdgeInsets.only(left: 24, top: 4),
            decoration: BoxDecoration(
              border: Border.all(color: CoresAquaplin.borda),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.all(8),
              itemCount: widget.itens.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Text(widget.itens[i]),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Histórico de importações
// ---------------------------------------------------------------------------

class _Historico extends ConsumerWidget {
  const _Historico();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(_importacoesProvider);
    return Painel(
      titulo: 'Importações anteriores',
      icone: Icons.history,
      child: switch (lista) {
        AsyncData(:final value) when value.isEmpty => const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Nenhuma importação feita ainda.',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          ),
        ),
        AsyncData(:final value) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            key: const ValueKey('importacao.historico'),
            columnSpacing: 28,
            headingRowHeight: 32,
            dataRowMinHeight: 30,
            dataRowMaxHeight: 36,
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
            columns: const [
              DataColumn(label: Text('Data')),
              DataColumn(label: Text('Arquivo')),
              DataColumn(label: Text('Linhas'), numeric: true),
              DataColumn(label: Text('Novos'), numeric: true),
              DataColumn(label: Text('Atualizados'), numeric: true),
              DataColumn(label: Text('Sem mudança'), numeric: true),
              DataColumn(label: Text('Rejeitadas'), numeric: true),
              DataColumn(label: Text('Detalhes')),
            ],
            rows: [
              for (final i in value)
                DataRow(
                  cells: [
                    DataCell(Text(formatarDataHora(i.criadoEm))),
                    DataCell(Text(i.arquivo)),
                    DataCell(Text('${i.linhasLidas}')),
                    DataCell(Text('${i.criados}')),
                    DataCell(Text('${i.atualizados}')),
                    DataCell(Text('${i.iguais}')),
                    DataCell(Text('${i.rejeitadas}')),
                    DataCell(
                      i.relatorio.trim().isEmpty
                          ? const Text('—')
                          : Tooltip(
                              message: i.relatorio,
                              child: const Icon(
                                Icons.description_outlined,
                                size: 18,
                                color: CoresAquaplin.medio,
                              ),
                            ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        AsyncError(:final error) => Text('$error'),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
