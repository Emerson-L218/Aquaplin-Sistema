import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/painel.dart';
import 'ficha_cliente.dart';
import 'importacao_clientes.dart';
import 'mensalidade_cliente.dart';

final _paginaClientesProvider = FutureProvider.autoDispose<PaginaClientes>((
  ref,
) {
  ref.watch(versaoClientesProvider);
  final sessao = ref.watch(sessaoProvider)!;
  return ref
      .watch(servicoClientesProvider)
      .pesquisar(sessao.usuarioId, ref.watch(filtroClientesProvider));
});

/// Cadastro → Clientes: lista com pesquisa ou a ficha do cliente aberto.
class TelaClientes extends ConsumerWidget {
  const TelaClientes({super.key, this.historico = false});

  /// Aberta pelo menu Cadastro → Histórico: escolhe o cliente e a ficha abre
  /// direto na aba de serviços realizados.
  final bool historico;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aberto = ref.watch(clienteAbertoProvider);
    if (aberto == null) return _ListaClientes(historico: historico);
    return TelaFichaCliente(
      key: ValueKey(aberto),
      clienteId: aberto == novoCliente ? null : aberto,
      abaInicial: historico && aberto != novoCliente ? 'servicos' : null,
    );
  }
}

class _ListaClientes extends ConsumerStatefulWidget {
  const _ListaClientes({required this.historico});

  final bool historico;

  @override
  ConsumerState<_ListaClientes> createState() => _ListaClientesState();
}

class _ListaClientesState extends ConsumerState<_ListaClientes> {
  late final _pesquisa = TextEditingController(
    text: ref.read(filtroClientesProvider).texto,
  );

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  FiltroClientes get _filtro => ref.read(filtroClientesProvider);

  void _filtrar({
    String? texto,
    Object? tipo = _manter,
    Object? dia = _manter,
    SituacaoFiltro? situacao,
    OrdemClientes? ordem,
    int deslocamento = 0,
  }) {
    final f = _filtro;
    ref
        .read(filtroClientesProvider.notifier)
        .definir(
          FiltroClientes(
            texto: texto ?? f.texto,
            tipo: identical(tipo, _manter) ? f.tipo : tipo as TipoCliente?,
            dia: identical(dia, _manter) ? f.dia : dia as DiaSemana?,
            situacao: situacao ?? f.situacao,
            ordem: ordem ?? f.ordem,
            limite: f.limite,
            deslocamento: deslocamento,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final filtro = ref.watch(filtroClientesProvider);
    final pagina = ref.watch(_paginaClientesProvider);
    final contagem = ref.watch(contagemClientesProvider).value;
    // A pesquisa da barra lateral pode mudar o texto com a lista aberta.
    if (_pesquisa.text != filtro.texto) _pesquisa.text = filtro.texto;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: widget.historico
            ? 'Histórico do cliente — escolha o cliente'
            : 'Clientes',
        icone: widget.historico ? Icons.history : Icons.groups_rounded,
        preencher: true,
        acoes: [
          if (sessao.pode(P.clientesEditar))
            TextButton.icon(
              key: const ValueKey('clientes.novo'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => ref
                  .read(paginaAtivaProvider.notifier)
                  .abrirCliente(novoCliente),
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('Novo cliente'),
            ),
          if (!widget.historico &&
              ServicoImportacaoClientes.permissoes.every(sessao.pode))
            TextButton.icon(
              key: const ValueKey('clientes.importar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => abrirImportacaoClientes(context),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Importar planilha'),
            ),
          if (!widget.historico && sessao.pode(P.mensalidadesGerenciar))
            TextButton.icon(
              key: const ValueKey('clientes.reajusteLote'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => abrirReajusteEmLote(context),
              icon: const Icon(Icons.trending_up, size: 18),
              label: const Text('Reajustar mensalidades'),
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (contagem != null &&
                contagem.temporariosAEncerrar > 0 &&
                sessao.pode(P.clientesArquivar))
              _AvisoFimTemporada(quantidade: contagem.temporariosAEncerrar),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 340,
                  child: TextField(
                    key: const ValueKey('clientes.pesquisa'),
                    controller: _pesquisa,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: 'Nome, código, telefone, CPF/CNPJ ou cidade',
                      suffixIcon: _pesquisa.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar pesquisa',
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () => _filtrar(texto: ''),
                            ),
                    ),
                    onChanged: (t) => _filtrar(texto: t),
                  ),
                ),
                DropdownMenu<TipoCliente?>(
                  key: const ValueKey('clientes.filtroTipo'),
                  width: 190,
                  label: const Text('Tipo'),
                  initialSelection: filtro.tipo,
                  onSelected: (t) => _filtrar(tipo: t),
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todos'),
                    for (final t in TipoCliente.values)
                      DropdownMenuEntry(value: t, label: t.nome),
                  ],
                ),
                DropdownMenu<DiaSemana?>(
                  key: const ValueKey('clientes.filtroDia'),
                  width: 190,
                  label: const Text('Dia de atendimento'),
                  initialSelection: filtro.dia,
                  onSelected: (d) => _filtrar(dia: d),
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: null, label: 'Todos'),
                    for (final d in DiaSemana.values)
                      DropdownMenuEntry(value: d, label: d.nome),
                  ],
                ),
                SegmentedButton<SituacaoFiltro>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: SituacaoFiltro.ativos,
                      label: Text('Ativos'),
                    ),
                    ButtonSegment(
                      value: SituacaoFiltro.arquivados,
                      label: Text('Arquivados'),
                    ),
                    ButtonSegment(
                      value: SituacaoFiltro.todos,
                      label: Text('Todos'),
                    ),
                  ],
                  selected: {filtro.situacao},
                  onSelectionChanged: (s) => _filtrar(situacao: s.single),
                ),
                DropdownMenu<OrdemClientes>(
                  width: 200,
                  label: const Text('Ordenar por'),
                  initialSelection: filtro.ordem,
                  onSelected: (o) => _filtrar(ordem: o),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: OrdemClientes.nome, label: 'Nome'),
                    DropdownMenuEntry(
                      value: OrdemClientes.codigo,
                      label: 'Código',
                    ),
                    DropdownMenuEntry(
                      value: OrdemClientes.maisRecentes,
                      label: 'Mais recentes',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (pagina) {
                AsyncData(:final value) => _Tabela(pagina: value),
                AsyncError(:final error) => Center(child: Text('$error')),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (pagina.value case final p?)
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
}

const _manter = Object();

class _Tabela extends ConsumerWidget {
  const _Tabela({required this.pagina});

  final PaginaClientes pagina;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pagina.itens.isEmpty) {
      final filtro = ref.watch(filtroClientesProvider);
      return Center(
        child: Text(
          filtro.texto.isEmpty && filtro.tipo == null
              ? 'Nenhum cliente cadastrado nesta situação.'
              : 'Nenhum cliente encontrado para esta pesquisa.',
          style: const TextStyle(color: CoresAquaplin.textoSecundario),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: limites.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowHeight: 34,
              dataRowMinHeight: 32,
              dataRowMaxHeight: 40,
              headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
              columns: const [
                DataColumn(label: Text('Código')),
                DataColumn(label: Text('Nome / razão social')),
                DataColumn(label: Text('Tipo')),
                DataColumn(label: Text('Telefone')),
                DataColumn(label: Text('Dias')),
                DataColumn(label: Text('Cidade')),
                DataColumn(label: Text('Situação')),
              ],
              rows: [
                for (final c in pagina.itens)
                  DataRow(
                    key: ValueKey('clientes.linha.${c.codigo}'),
                    onSelectChanged: (_) => ref
                        .read(paginaAtivaProvider.notifier)
                        .abrirCliente(c.id),
                    cells: [
                      DataCell(Text(c.codigo)),
                      DataCell(
                        Text(
                          c.cliente.nome,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(EtiquetaTipo(c.tipo)),
                      DataCell(Text(formatarTelefone(c.telefone))),
                      DataCell(
                        Text(
                          c.diasAtendimento.isEmpty
                              ? '—'
                              : DiaSemana.descrever(c.diasAtendimento),
                        ),
                      ),
                      DataCell(
                        Text(
                          [
                            c.endereco?.cidade,
                            c.endereco?.uf,
                          ].whereType<String>().join(' / '),
                        ),
                      ),
                      DataCell(
                        Text(
                          c.arquivado ? 'Arquivado' : 'Ativo',
                          style: TextStyle(
                            color: c.arquivado
                                ? CoresAquaplin.textoSecundario
                                : CoresAquaplin.sucesso,
                          ),
                        ),
                      ),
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

class _Paginacao extends StatelessWidget {
  const _Paginacao({
    required this.pagina,
    required this.filtro,
    required this.irPara,
  });

  final PaginaClientes pagina;
  final FiltroClientes filtro;
  final void Function(int deslocamento) irPara;

  @override
  Widget build(BuildContext context) {
    final inicio = pagina.total == 0 ? 0 : filtro.deslocamento + 1;
    final fim = filtro.deslocamento + pagina.itens.length;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Text(
            pagina.total == 1
                ? '1 cliente'
                : 'Mostrando $inicio–$fim de ${pagina.total} clientes',
            key: const ValueKey('clientes.total'),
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

/// Etiqueta colorida do tipo de cliente.
class EtiquetaTipo extends StatelessWidget {
  const EtiquetaTipo(this.tipo, {super.key});

  final TipoCliente tipo;

  @override
  Widget build(BuildContext context) {
    final cor = switch (tipo) {
      TipoCliente.fixo => CoresAquaplin.marinho,
      TipoCliente.temporario => const Color(0xFF00838F),
      TipoCliente.avulso => const Color(0xFF6D4C41),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: .1),
        border: Border.all(color: cor.withValues(alpha: .5)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        tipo.nome,
        style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fim da temporada
// ---------------------------------------------------------------------------

class _AvisoFimTemporada extends ConsumerWidget {
  const _AvisoFimTemporada({required this.quantidade});

  final int quantidade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        border: Border.all(color: CoresAquaplin.alerta),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_busy, color: CoresAquaplin.alerta),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              quantidade == 1
                  ? 'A temporada terminou e 1 cliente temporário ainda está '
                        'ativo. Confirme se ele deve ser arquivado.'
                  : 'A temporada terminou e $quantidade clientes temporários '
                        'ainda estão ativos. Confirme quais devem ser '
                        'arquivados.',
            ),
          ),
          FilledButton(
            key: const ValueKey('temporada.revisar'),
            onPressed: () => mostrarEncerramentoTemporada(context, ref),
            child: const Text('Revisar'),
          ),
        ],
      ),
    );
  }
}

/// Lista os temporários cuja temporada acabou e arquiva os escolhidos,
/// com confirmação do administrador.
Future<void> mostrarEncerramentoTemporada(
  BuildContext context,
  WidgetRef ref,
) async {
  final sessao = ref.read(sessaoProvider)!;
  final servico = ref.read(servicoClientesProvider);
  final pendentes = await servico.temporariosAEncerrar(sessao.usuarioId);
  if (!context.mounted || pendentes.isEmpty) return;
  final escolhidos = await showDialog<List<String>>(
    context: context,
    builder: (_) => _DialogoFimTemporada(pendentes: pendentes),
  );
  if (escolhidos == null || escolhidos.isEmpty) return;
  final n = await servico.encerrarTemporada(sessao.usuarioId, escolhidos);
  ref.read(versaoClientesProvider.notifier).alterou();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          n == 1
              ? '1 cliente arquivado. Ele pode ser reativado na próxima '
                    'temporada com o mesmo código.'
              : '$n clientes arquivados. Eles podem ser reativados na '
                    'próxima temporada com o mesmo código.',
        ),
      ),
    );
  }
}

class _DialogoFimTemporada extends StatefulWidget {
  const _DialogoFimTemporada({required this.pendentes});

  final List<ClienteRow> pendentes;

  @override
  State<_DialogoFimTemporada> createState() => _DialogoFimTemporadaState();
}

class _DialogoFimTemporadaState extends State<_DialogoFimTemporada> {
  late final _marcados = {for (final c in widget.pendentes) c.id};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Encerrar temporada'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Desmarque quem continua sendo atendido. Os marcados serão '
              'arquivados: o cadastro, o código e todo o histórico ficam '
              'guardados para a reativação na próxima temporada.',
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in widget.pendentes)
                    CheckboxListTile(
                      dense: true,
                      value: _marcados.contains(c.id),
                      title: Text(c.nome),
                      subtitle: Text(formatarCodigoCliente(c.codigo)),
                      onChanged: (v) => setState(
                        () => v == true
                            ? _marcados.add(c.id)
                            : _marcados.remove(c.id),
                      ),
                    ),
                ],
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
        FilledButton(
          key: const ValueKey('temporada.confirmar'),
          onPressed: _marcados.isEmpty
              ? null
              : () => Navigator.of(context).pop(_marcados.toList()),
          child: Text('Arquivar ${_marcados.length}'),
        ),
      ],
    );
  }
}
