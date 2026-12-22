import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import '../ui/contato.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'tela_composicoes.dart';

/// Salva o PDF (janela "Salvar como") e o abre. Devolve onde ficou, ou
/// `null` se cancelou. Os testes substituem.
final salvarPdfProvider =
    Provider<Future<String?> Function(String nome, Uint8List bytes)>(
      (ref) => (nome, bytes) async {
        final uri = await FilePicker.saveFile(
          dialogTitle: 'Salvar o PDF',
          fileName: nome,
          bytes: bytes,
          mimeType: 'application/pdf',
        );
        if (uri == null) return null;
        await launchUrl(uri);
        return uri.toFilePath();
      },
    );

/// Onde fica a imagem da assinatura (pasta de dados › marca). `null` nos
/// testes. Fica fora do programa e do repositório: é pessoal.
final arquivoAssinaturaProvider = Provider<String?>((ref) {
  final anexos = ref.watch(pastaAnexosProvider);
  return anexos.isEmpty
      ? null
      : p.join(p.dirname(anexos), 'marca', 'assinatura.png');
});

/// Lê a assinatura guardada (ou `null`).
Future<Uint8List?> lerAssinatura(WidgetRef ref) async {
  final caminho = ref.read(arquivoAssinaturaProvider);
  if (caminho == null) return null;
  final f = File(caminho);
  return await f.exists() ? f.readAsBytes() : null;
}

/// Envia pelo WhatsApp: guarda o PDF em uma pasta dos dados (orcamentos ou
/// faturas),
/// mostra o arquivo no Explorador (para arrastar para a conversa) e abre
/// a conversa do cliente com a mensagem pronta. Os testes substituem.
final enviarWhatsAppProvider =
    Provider<
      Future<String?> Function(
        String nome,
        Uint8List bytes,
        Uri conversa, {
        String subpasta,
      })
    >(
      (ref) => (nome, bytes, conversa, {subpasta = 'orcamentos'}) async {
        final anexos = ref.read(pastaAnexosProvider);
        final pasta = Directory(
          p.join(
            anexos.isEmpty ? Directory.systemTemp.path : p.dirname(anexos),
            subpasta,
          ),
        );
        await pasta.create(recursive: true);
        final arquivo = File(p.join(pasta.path, nome));
        await arquivo.writeAsBytes(bytes, flush: true);
        if (Platform.isWindows) {
          await Process.run('explorer', ['/select,', arquivo.path]);
        }
        await launchUrl(conversa, mode: LaunchMode.externalApplication);
        return arquivo.path;
      },
    );

/// Logo, fonte Space Grotesk e a assinatura (se cadastrada) dos PDFs.
Future<({Uint8List? logo, FontesPdf? fontes, Uint8List? assinatura})> marcaPdf(
  WidgetRef ref,
) async {
  Uint8List? logo;
  FontesPdf? fontes;
  try {
    logo = (await rootBundle.load('assets/marca/icone_ap.png')).buffer
        .asUint8List();
    fontes = FontesPdf(
      normal: await rootBundle.load('assets/fontes/SpaceGrotesk-Regular.ttf'),
      media: await rootBundle.load('assets/fontes/SpaceGrotesk-Medium.ttf'),
      negrito: await rootBundle.load('assets/fontes/SpaceGrotesk-Bold.ttf'),
    );
  } on Object {
    // Sem os arquivos (não deve acontecer): PDF sem logo, fonte padrão.
  }
  Uint8List? assinatura;
  try {
    assinatura = await lerAssinatura(ref);
  } on Object {
    assinatura = null;
  }
  return (logo: logo, fontes: fontes, assinatura: assinatura);
}

/// Gera o PDF do orçamento no modelo da AquaPlin.
Future<Uint8List> pdfDoOrcamento(WidgetRef ref, OrcamentoDetalhe d) async {
  final empresa = await ref.read(servicoOrcamentosProvider).dadosEmpresa();
  final m = await marcaPdf(ref);
  return gerarPdfOrcamento(
    d,
    empresa,
    logo: m.logo,
    assinatura: m.assinatura,
    fontes: m.fontes,
  );
}

(String, Color) corSituacaoOrcamento(OrcamentoDetalhe d, DateTime hoje) {
  if (d.vencido(hoje)) return ('Vencido', CoresAquaplin.alerta);
  return switch (d.situacao) {
    SituacaoOrcamento.rascunho => ('Rascunho', CoresAquaplin.textoSecundario),
    SituacaoOrcamento.enviado => ('Enviado', CoresAquaplin.medio),
    SituacaoOrcamento.aprovado => ('Aprovado', CoresAquaplin.sucesso),
    SituacaoOrcamento.recusado => ('Recusado', CoresAquaplin.erro),
    SituacaoOrcamento.cancelado => ('Cancelado', CoresAquaplin.textoSecundario),
  };
}

/// Orçamentos: lista, novo, detalhe (PDF, aprovar, recusar, duplicar).
class TelaOrcamentos extends ConsumerStatefulWidget {
  const TelaOrcamentos({super.key, this.abas});

  /// Abas da página (Orçamentos, Composições, Custos), acima da lista.
  final Widget? abas;

  @override
  ConsumerState<TelaOrcamentos> createState() => _TelaOrcamentosState();
}

class _TelaOrcamentosState extends ConsumerState<TelaOrcamentos> {
  List<OrcamentoDetalhe> _lista = const [];
  List<OrcamentoDetalhe> _vencendo = const [];
  SituacaoOrcamento? _situacao;
  bool _soVencendo = false;
  final _texto = TextEditingController();
  Object? _erro;
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final orc = ref.read(servicoOrcamentosProvider);
      final lista = await orc.pesquisar(
        _u,
        situacao: _situacao,
        texto: _texto.text,
      );
      final vencendo = await orc.vencendo(_u);
      if (mounted) {
        setState(() {
          _vencendo = vencendo;
          _lista = _soVencendo
              ? [
                  for (final d in lista)
                    if (vencendo.any((v) => v.orcamento.id == d.orcamento.id))
                      d,
                ]
              : lista;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _alterou() => ref.read(versaoFinanceiroProvider.notifier).alterou();

  Future<void> _novo() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DialogoEditarOrcamento(),
    );
    if (id == null) return;
    _alterou();
    if (mounted) await _abrir(id);
  }

  Future<void> _abrir(String id) async {
    await showDialog<void>(
      context: context,
      builder: (_) => DialogoDetalheOrcamento(id: id),
    );
    _alterou();
  }

  Future<void> _empresa() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const DialogoDadosEmpresa(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final hoje = DateTime.now();
    final abertos = _lista.where((d) => d.situacao.editavel);
    final totalAbertos = abertos.fold<int>(0, (s, d) => s + d.total);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Orçamentos',
        icone: Icons.request_quote_outlined,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('orcamentos.empresa'),
            onPressed: _empresa,
            icon: const Icon(Icons.business_outlined, color: Colors.white),
            label: const Text(
              'Dados da empresa no PDF',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('orcamentos.novo'),
            onPressed: _novo,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Novo orçamento',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: _erro != null
            ? Text('Não foi possível carregar: $_erro')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.abas != null) ...[
                    widget.abas!,
                    const SizedBox(height: 10),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 260,
                        child: TextField(
                          controller: _texto,
                          decoration: const InputDecoration(
                            labelText: 'Procurar (número, cliente, título)',
                            suffixIcon: Icon(Icons.search, size: 18),
                          ),
                          onSubmitted: (_) => _carregar(),
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Todos'),
                        selected: _situacao == null && !_soVencendo,
                        onSelected: (_) {
                          setState(() {
                            _situacao = null;
                            _soVencendo = false;
                          });
                          _carregar();
                        },
                      ),
                      ChoiceChip(
                        key: const ValueKey('orcamentos.filtro.vencendo'),
                        label: Text('Vencendo (${_vencendo.length})'),
                        selected: _soVencendo,
                        onSelected: (_) {
                          setState(() {
                            _situacao = null;
                            _soVencendo = true;
                          });
                          _carregar();
                        },
                      ),
                      for (final s in SituacaoOrcamento.values)
                        ChoiceChip(
                          key: ValueKey('orcamentos.filtro.${s.codigo}'),
                          label: Text(s.nome),
                          selected: _situacao == s && !_soVencendo,
                          onSelected: (_) {
                            setState(() {
                              _situacao = s;
                              _soVencendo = false;
                            });
                            _carregar();
                          },
                        ),
                      Text(
                        'Em aberto: ${abertos.length} · '
                        '${formatarDinheiro(totalAbertos)}',
                        key: const ValueKey('orcamentos.abertos'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: CoresAquaplin.marinho,
                        ),
                      ),
                    ],
                  ),
                  if (_vencendo.isNotEmpty && !_soVencendo) ...[
                    const SizedBox(height: 8),
                    _AvisoVencendo(
                      vencendo: _vencendo,
                      hoje: hoje,
                      onVer: () {
                        setState(() {
                          _situacao = null;
                          _soVencendo = true;
                        });
                        _carregar();
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  Expanded(
                    child: _lista.isEmpty
                        ? const Center(
                            child: Text(
                              'Nenhum orçamento. Clique em "Novo orçamento".',
                            ),
                          )
                        : Material(
                            type: MaterialType.transparency,
                            child: ListView.separated(
                              itemCount: _lista.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final d = _lista[i];
                                final (rotulo, cor) = corSituacaoOrcamento(
                                  d,
                                  hoje,
                                );
                                return ListTile(
                                  key: ValueKey('orcamento.${d.numero}'),
                                  dense: true,
                                  onTap: () => _abrir(d.orcamento.id),
                                  leading: Text(
                                    d.numero,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: CoresAquaplin.marinho,
                                    ),
                                  ),
                                  title: Text(
                                    '${d.cliente.nome} · ${d.orcamento.titulo}',
                                  ),
                                  subtitle: Text(
                                    [
                                      formatarData(d.orcamento.data),
                                      d.tipo.nome,
                                      if (d.orcamento.validoAte != null)
                                        'válido até ${formatarData(d.orcamento.validoAte!)}',
                                      if (d.numeroOs != null) d.numeroOs!,
                                    ].join(' · '),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      EtiquetaSituacao(rotulo, cor),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 110,
                                        child: Text(
                                          formatarDinheiro(d.total),
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Aviso: orçamentos sem resposta que vencem nos próximos dias.
class _AvisoVencendo extends StatelessWidget {
  const _AvisoVencendo({
    required this.vencendo,
    required this.hoje,
    required this.onVer,
  });

  final List<OrcamentoDetalhe> vencendo;
  final DateTime hoje;
  final VoidCallback onVer;

  String _quando(OrcamentoDetalhe d) => switch (d.diasParaVencer(hoje)) {
    0 => 'vence hoje',
    1 => 'vence amanhã',
    final n => 'vence em $n dias',
  };

  @override
  Widget build(BuildContext context) {
    final n = vencendo.length;
    return Container(
      key: const ValueKey('orcamentos.aviso_vencendo'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CoresAquaplin.alerta.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: CoresAquaplin.alerta.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: CoresAquaplin.alerta),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${n == 1 ? '1 orçamento vence' : '$n orçamentos vencem'} '
              'nos próximos dias sem resposta do cliente: '
              '${vencendo.take(3).map((d) => '${d.numero} ${d.cliente.nome} (${_quando(d)})').join('; ')}'
              '${n > 3 ? '…' : '.'} Vale mandar uma mensagem.',
            ),
          ),
          TextButton(onPressed: onVer, child: const Text('Ver')),
        ],
      ),
    );
  }
}

/// Detalhe: itens, totais (com custo e resultado previstos, que não vão
/// no PDF) e as ações.
class DialogoDetalheOrcamento extends ConsumerStatefulWidget {
  const DialogoDetalheOrcamento({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DialogoDetalheOrcamento> createState() =>
      _DialogoDetalheOrcamentoState();
}

class _DialogoDetalheOrcamentoState
    extends ConsumerState<DialogoDetalheOrcamento> {
  OrcamentoDetalhe? _d;
  bool _ocupado = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoOrcamentos get _orc => ref.read(servicoOrcamentosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final d = await _orc.detalhe(_u, widget.id);
    if (mounted) setState(() => _d = d);
  }

  Future<void> _acao(Future<void> Function() f) async {
    setState(() => _ocupado = true);
    try {
      await f();
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _pdf() => _acao(() async {
    final d = _d!;
    final bytes = await pdfDoOrcamento(ref, d);
    final caminho = await ref.read(salvarPdfProvider)(d.nomeArquivoPdf, bytes);
    if (caminho == null) return;
    await _orc.marcarEnviado(_u, d.orcamento.id);
    if (mounted) mostrarAviso(context, 'PDF salvo em $caminho');
  });

  Future<void> _whatsApp() => _acao(() async {
    final d = _d!;
    final numero = d.cliente.whatsapp ?? d.cliente.telefone1;
    final base = uriWhatsApp(numero);
    if (base == null) {
      throw ErroRegra(
        'O cliente não tem WhatsApp nem telefone cadastrado. Preencha na '
        'ficha do cliente.',
      );
    }
    final empresa = await _orc.dadosEmpresa();
    // %20 nos espaços (o WhatsApp não entende o "+" de formulário).
    final conversa = Uri.parse(
      '$base?text=${Uri.encodeComponent(mensagemWhatsAppOrcamento(d, empresa))}',
    );
    final bytes = await pdfDoOrcamento(ref, d);
    final caminho = await ref.read(enviarWhatsAppProvider)(
      d.nomeArquivoPdf,
      bytes,
      conversa,
    );
    if (caminho == null) return;
    await _orc.marcarEnviado(_u, d.orcamento.id);
    if (mounted) {
      mostrarAviso(
        context,
        'Conversa aberta com a mensagem pronta. Arraste o PDF (já '
        'selecionado na pasta) para a conversa: $caminho',
      );
    }
  });

  Future<void> _salvarModelo() async {
    final nome = await pedirMotivo(
      context,
      titulo: 'Salvar como modelo',
      rotulo: 'Nome do modelo',
      explicacao:
          'Guarda o título, os itens com os preços e os textos. No próximo '
          'orçamento, escolha o modelo e ele vem preenchido. Mesmo nome '
          'atualiza o modelo.',
      confirmar: 'Salvar modelo',
      inicial: _d!.orcamento.titulo,
    );
    if (nome == null) return;
    await _acao(() async {
      await _orc.salvarComoModelo(_u, widget.id, nome);
      if (mounted) mostrarAviso(context, 'Modelo "$nome" salvo.');
    });
  }

  Future<void> _editar() async {
    final id = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoEditarOrcamento(atual: _d),
    );
    if (id != null) await _carregar();
  }

  Future<void> _aprovar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoAprovarOrcamento(detalhe: _d!),
    );
    if (ok == true) await _carregar();
  }

  Future<void> _recusar({bool cancelar = false}) async {
    final motivo = await pedirMotivo(
      context,
      titulo: cancelar ? 'Cancelar orçamento' : 'Cliente recusou',
      rotulo: 'Motivo',
      explicacao: cancelar
          ? 'Use para orçamento feito por engano. Fica no histórico.'
          : 'O motivo ajuda a melhorar os próximos orçamentos.',
      confirmar: cancelar ? 'Cancelar orçamento' : 'Registrar recusa',
    );
    if (motivo == null) return;
    await _acao(
      () => cancelar
          ? _orc.cancelar(_u, widget.id, motivo)
          : _orc.recusar(_u, widget.id, motivo),
    );
  }

  Future<void> _duplicar() async {
    final id = await _orc.duplicar(_u, widget.id);
    if (!mounted) return;
    Navigator.pop(context);
    await showDialog<void>(
      context: context,
      builder: (_) => DialogoDetalheOrcamento(id: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    if (d == null) {
      return const AlertDialog(content: LinearProgressIndicator());
    }
    final o = d.orcamento;
    final (rotulo, cor) = corSituacaoOrcamento(d, DateTime.now());
    final editavel = d.situacao.editavel;
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text('${d.numero} · ${o.titulo}')),
          EtiquetaSituacao(rotulo, cor),
        ],
      ),
      content: SizedBox(
        width: 820,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  d.cliente.nome,
                  d.tipo.nome,
                  formatarData(o.data),
                  if (o.validoAte != null)
                    'válido até ${formatarData(o.validoAte!)}',
                ].join(' · '),
              ),
              const SizedBox(height: 8),
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(4),
                  1: FlexColumnWidth(1.2),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.4),
                  4: FlexColumnWidth(1.4),
                },
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Color(0xFFE6EEF9)),
                    children: [
                      _Celula('Item', negrito: true),
                      _Celula('Qtd.', negrito: true, direita: true),
                      _Celula('Valor unit.', negrito: true, direita: true),
                      _Celula('Total', negrito: true, direita: true),
                      _Celula('Custo previsto', negrito: true, direita: true),
                    ],
                  ),
                  for (final i in d.itens)
                    TableRow(
                      children: [
                        _Celula(
                          '${i.descricao} (${TipoItemOrcamento.doCodigo(i.tipo).nome.toLowerCase()})',
                        ),
                        _Celula(
                          formatarQuantidade(i.quantidade, i.unidade),
                          direita: true,
                        ),
                        _Celula(
                          formatarDinheiro(i.valorUnitario),
                          direita: true,
                        ),
                        _Celula(
                          formatarDinheiro(
                            (i.quantidade * i.valorUnitario).round(),
                          ),
                          direita: true,
                        ),
                        _Celula(
                          i.custoUnitario == null
                              ? '–'
                              : formatarDinheiro(
                                  (i.quantidade * i.custoUnitario!).round(),
                                ),
                          direita: true,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  if (o.desconto > 0)
                    Text('Desconto: ${formatarDinheiro(o.desconto)}'),
                  Text(
                    'Total ao cliente: ${formatarDinheiro(d.total)}',
                    key: const ValueKey('orcamento.total'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text('Custo previsto: ${formatarDinheiro(d.custoPrevisto)}'),
                  Text(
                    'Resultado previsto: ${formatarDinheiro(d.resultadoPrevisto)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: d.resultadoPrevisto < 0
                          ? CoresAquaplin.erro
                          : CoresAquaplin.sucesso,
                    ),
                  ),
                ],
              ),
              const Text(
                'Custo e resultado previstos são só para a AquaPlin: não '
                'aparecem no PDF.',
                style: TextStyle(
                  fontSize: 11,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              if (o.condicoesPagamento != null)
                LinhaInfo('Pagamento', o.condicoesPagamento!),
              if (o.prazoExecucao != null) LinhaInfo('Prazo', o.prazoExecucao!),
              if (o.observacoes != null)
                LinhaInfo('Observações', o.observacoes!),
              if (o.motivoRecusa != null) LinhaInfo('Motivo', o.motivoRecusa!),
              if (d.numeroOs != null)
                LinhaInfo(
                  'Virou',
                  [
                    d.numeroOs!,
                    for (final l in d.receitas)
                      'receita ${formatarNumeroLancamento(l.numero)}',
                  ].join(' · '),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        TextButton(
          key: const ValueKey('orcamento.duplicar'),
          onPressed: _ocupado ? null : _duplicar,
          child: const Text('Duplicar'),
        ),
        TextButton(
          key: const ValueKey('orcamento.modelo'),
          onPressed: _ocupado ? null : _salvarModelo,
          child: const Text('Salvar como modelo'),
        ),
        if (editavel) ...[
          TextButton(
            key: const ValueKey('orcamento.cancelar'),
            onPressed: _ocupado ? null : () => _recusar(cancelar: true),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const ValueKey('orcamento.recusar'),
            onPressed: _ocupado ? null : _recusar,
            child: const Text('Cliente recusou'),
          ),
          OutlinedButton(
            key: const ValueKey('orcamento.editar'),
            onPressed: _ocupado ? null : _editar,
            child: const Text('Editar'),
          ),
        ],
        OutlinedButton.icon(
          key: const ValueKey('orcamento.pdf'),
          onPressed: _ocupado ? null : _pdf,
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Gerar PDF'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('orcamento.whatsapp'),
          onPressed: _ocupado ? null : _whatsApp,
          icon: const Icon(Icons.chat_outlined, size: 18),
          label: const Text('WhatsApp'),
        ),
        if (editavel)
          FilledButton(
            key: const ValueKey('orcamento.aprovar'),
            onPressed: _ocupado ? null : _aprovar,
            child: const Text('Cliente aprovou'),
          ),
      ],
    );
  }
}

class _Celula extends StatelessWidget {
  const _Celula(this.texto, {this.negrito = false, this.direita = false});
  final String texto;
  final bool negrito;
  final bool direita;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    child: Text(
      texto,
      textAlign: direita ? TextAlign.right : TextAlign.left,
      style: TextStyle(
        fontSize: 13,
        fontWeight: negrito ? FontWeight.w700 : null,
      ),
    ),
  );
}

const _unidadesItem = [
  'un',
  'visita',
  'serviço',
  'h',
  'm',
  'm²',
  'm³',
  'kg',
  'g',
  'L',
  'mL',
];

class _ItemTela {
  _ItemTela({
    this.tipo = TipoItemOrcamento.servico,
    String descricao = '',
    String quantidade = '1',
    this.unidade,
    String valor = '',
    String custo = '',
    this.composicaoId,
  }) : descricao = TextEditingController(text: descricao),
       qtd = TextEditingController(text: quantidade),
       valor = TextEditingController(text: valor),
       custo = TextEditingController(text: custo);

  TipoItemOrcamento tipo;
  final TextEditingController descricao;
  final TextEditingController qtd;
  final TextEditingController valor;
  final TextEditingController custo;
  String? unidade;

  /// Composição de preço de onde veio (ou `null`).
  String? composicaoId;

  bool get vazio => descricao.text.trim().isEmpty && valor.text.trim().isEmpty;

  int get total =>
      ((lerDecimal(qtd.text) ?? 0) * (lerReais(valor.text) ?? 0)).round();

  int get custoTotal =>
      ((lerDecimal(qtd.text) ?? 0) * (lerReais(custo.text) ?? 0)).round();

  static _ItemTela de(ItemOrcamentoDados i) => _ItemTela(
    tipo: i.tipo,
    descricao: i.descricao,
    quantidade: formatarQuantidade(i.quantidade),
    unidade: i.unidade,
    valor: formatarCentavos(i.valorUnitario),
    custo: i.custoUnitario == null ? '' : formatarCentavos(i.custoUnitario!),
    composicaoId: i.composicaoId,
  );

  void dispose() {
    descricao.dispose();
    qtd.dispose();
    valor.dispose();
    custo.dispose();
  }
}

/// Novo orçamento ou edição (antes da decisão).
class DialogoEditarOrcamento extends ConsumerStatefulWidget {
  const DialogoEditarOrcamento({
    super.key,
    this.atual,
    this.itensIniciais = const [],
    this.clienteInicial,
    this.tituloInicial,
  });

  final OrcamentoDetalhe? atual;

  /// Orçamento novo já com itens (ex.: vindos de uma composição).
  final List<ItemOrcamentoDados> itensIniciais;
  final Escolha? clienteInicial;
  final String? tituloInicial;

  @override
  ConsumerState<DialogoEditarOrcamento> createState() =>
      _DialogoEditarOrcamentoState();
}

class _DialogoEditarOrcamentoState
    extends ConsumerState<DialogoEditarOrcamento> {
  final _form = GlobalKey<FormState>();
  Escolha? _cliente;
  TipoOrcamento _tipo = TipoOrcamento.manutencao;
  final _titulo = TextEditingController();
  final _data = TextEditingController(text: formatarData(DateTime.now()));
  final _validade = TextEditingController(
    text: formatarData(
      DateTime.now().add(const Duration(days: DadosEmpresa.validadePadrao)),
    ),
  );
  final _desconto = TextEditingController();
  final _condicoes = TextEditingController();
  final _prazo = TextEditingController();
  final _obs = TextEditingController();
  final _itens = <_ItemTela>[];
  bool _salvando = false;

  /// Muda quando um modelo troca os itens (recria as linhas).
  int _geracao = 0;
  List<ModeloOrcamento> _modelos = const [];
  List<FichaPiscina> _piscinas = const [];
  String? _piscinaId;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoOrcamentos get _orc => ref.read(servicoOrcamentosProvider);

  @override
  void initState() {
    super.initState();
    final a = widget.atual;
    if (a == null) {
      if (widget.itensIniciais.isEmpty) {
        _itens.add(_ItemTela());
      } else {
        _itens.addAll(widget.itensIniciais.map(_ItemTela.de));
      }
      _cliente = widget.clienteInicial;
      if (_cliente != null) _carregarPiscinas(_cliente!.id);
      _titulo.text = widget.tituloInicial ?? '';
      _carregarPadroes();
      return;
    }
    final o = a.orcamento;
    _cliente = Escolha(a.cliente.id, a.cliente.nome);
    _piscinaId = o.piscinaId;
    _carregarPiscinas(a.cliente.id, manter: true);
    _tipo = a.tipo;
    _titulo.text = o.titulo;
    _data.text = formatarData(o.data);
    _validade.text = o.validoAte == null ? '' : formatarData(o.validoAte!);
    _desconto.text = o.desconto == 0 ? '' : formatarCentavos(o.desconto);
    _condicoes.text = o.condicoesPagamento ?? '';
    _prazo.text = o.prazoExecucao ?? '';
    _obs.text = o.observacoes ?? '';
    for (final i in a.itens) {
      _itens.add(
        _ItemTela(
          tipo: TipoItemOrcamento.doCodigo(i.tipo),
          descricao: i.descricao,
          quantidade: formatarQuantidade(i.quantidade),
          unidade: i.unidade,
          valor: formatarCentavos(i.valorUnitario),
          custo: i.custoUnitario == null
              ? ''
              : formatarCentavos(i.custoUnitario!),
          composicaoId: i.composicaoId,
        ),
      );
    }
  }

  /// Orçamento novo: textos e validade padrão (Dados da empresa no PDF)
  /// e a lista de modelos prontos.
  Future<void> _carregarPadroes() async {
    final e = await _orc.dadosEmpresa();
    final modelos = await _orc.modelos(_u);
    if (!mounted) return;
    setState(() {
      _modelos = modelos;
      final data = lerData(_data.text) ?? DateTime.now();
      _validade.text = formatarData(data.add(Duration(days: e.validadeDias)));
      _condicoes.text = e.condicoesPadrao ?? '';
      _prazo.text = e.prazoPadrao ?? '';
      _obs.text = e.observacoesPadrao ?? '';
    });
  }

  Future<void> _carregarPiscinas(
    String clienteId, {
    bool manter = false,
  }) async {
    final lista = await ref
        .read(servicoPiscinasProvider)
        .listar(_u, clienteId, incluirDesativadas: false);
    if (!mounted) return;
    setState(() {
      _piscinas = lista;
      if (!manter || !lista.any((p) => p.id == _piscinaId)) {
        _piscinaId = lista.length == 1 ? lista.single.id : null;
      }
    });
  }

  void _usarModelo(ModeloOrcamento m) {
    setState(() {
      _tipo = m.tipo;
      _titulo.text = m.titulo;
      _desconto.text = m.desconto == 0 ? '' : formatarCentavos(m.desconto);
      if (m.condicoesPagamento != null) {
        _condicoes.text = m.condicoesPagamento!;
      }
      if (m.prazoExecucao != null) _prazo.text = m.prazoExecucao!;
      if (m.observacoes != null) _obs.text = m.observacoes!;
      for (final i in _itens) {
        i.dispose();
      }
      _itens
        ..clear()
        ..addAll(m.itens.map(_ItemTela.de));
      if (_itens.isEmpty) _itens.add(_ItemTela());
      _geracao++;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _data,
      _validade,
      _desconto,
      _condicoes,
      _prazo,
      _obs,
    ]) {
      c.dispose();
    }
    for (final i in _itens) {
      i.dispose();
    }
    super.dispose();
  }

  int get _subtotal => _itens.fold(0, (s, i) => s + i.total);
  int get _custo => _itens.fold(0, (s, i) => s + i.custoTotal);

  /// "Inserir da composição de preço": a visita sai ajustada para a
  /// piscina do cliente escolhido.
  Future<void> _inserirComposicao() async {
    final item = await showDialog<ItemOrcamentoDados>(
      context: context,
      builder: (_) => DialogoInserirComposicao(
        clienteId: _cliente?.id,
        piscinaId: _piscinaId,
      ),
    );
    if (item == null || !mounted) return;
    setState(() {
      if (_itens.length == 1 && _itens.single.vazio) {
        _itens.single.dispose();
        _itens.clear();
      }
      _itens.add(_ItemTela.de(item));
      if (_titulo.text.trim().isEmpty) {
        _titulo.text = item.unidade == 'visita'
            ? 'Manutenção e limpeza de piscina'
            : item.descricao;
      }
      _geracao++;
    });
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_cliente == null) {
      mostrarErro(context, ErroRegra('Escolha o cliente.'));
      return;
    }
    final dados = DadosOrcamento(
      clienteId: _cliente!.id,
      piscinaId: _piscinaId,
      tipo: _tipo,
      titulo: _titulo.text,
      data: lerData(_data.text)!,
      validoAte: lerData(_validade.text),
      desconto: lerReais(_desconto.text) ?? 0,
      condicoesPagamento: _condicoes.text,
      prazoExecucao: _prazo.text,
      observacoes: _obs.text,
      itens: [
        for (final i in _itens)
          ItemOrcamentoDados(
            tipo: i.tipo,
            descricao: i.descricao.text,
            quantidade: lerDecimal(i.qtd.text) ?? 0,
            unidade: i.unidade,
            valorUnitario: lerReais(i.valor.text) ?? 0,
            custoUnitario: lerReais(i.custo.text),
            composicaoId: i.composicaoId,
          ),
      ],
    );
    setState(() => _salvando = true);
    try {
      final a = widget.atual;
      final String id;
      if (a == null) {
        id = await _orc.criar(_u, dados);
      } else {
        await _orc.alterar(_u, a.orcamento.id, dados);
        id = a.orcamento.id;
      }
      if (mounted) Navigator.pop(context, id);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desconto = lerReais(_desconto.text) ?? 0;
    return AlertDialog(
      title: Text(
        widget.atual == null
            ? 'Novo orçamento'
            : 'Editar ${widget.atual!.numero}',
      ),
      content: SizedBox(
        width: 980,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.atual == null && _modelos.isNotEmpty) ...[
                  DropdownButtonFormField<ModeloOrcamento>(
                    key: const ValueKey('orc.modelo'),
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Começar de um modelo pronto (opcional)',
                      prefixIcon: Icon(Icons.auto_awesome_outlined, size: 18),
                    ),
                    items: [
                      for (final m in _modelos)
                        DropdownMenuItem(
                          value: m,
                          child: Text(
                            '${m.nome} · ${m.itens.length} '
                            '${m.itens.length == 1 ? 'item' : 'itens'} · '
                            '${formatarDinheiro(m.total)}',
                          ),
                        ),
                    ],
                    onChanged: (m) {
                      if (m != null) _usarModelo(m);
                    },
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CampoBusca(
                        key: const ValueKey('orc.cliente'),
                        rotulo: 'Cliente *',
                        buscar: (t) => buscarClientes(ref, t),
                        valor: _cliente,
                        aoEscolher: (e) {
                          setState(() => _cliente = e);
                          if (e != null) _carregarPiscinas(e.id);
                        },
                      ),
                    ),
                    if (_piscinas.length > 1) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String?>(
                          key: ValueKey('orc.piscina.${_cliente?.id}'),
                          isExpanded: true,
                          initialValue: _piscinaId,
                          decoration: const InputDecoration(
                            labelText: 'Piscina',
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Não informar'),
                            ),
                            for (final p in _piscinas)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(p.piscina.identificacao),
                              ),
                          ],
                          onChanged: (v) => setState(() => _piscinaId = v),
                        ),
                      ),
                    ],
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<TipoOrcamento>(
                        key: const ValueKey('orc.tipo'),
                        isExpanded: true,
                        initialValue: _tipo,
                        decoration: const InputDecoration(labelText: 'Tipo'),
                        items: [
                          for (final t in TipoOrcamento.values)
                            DropdownMenuItem(value: t, child: Text(t.nome)),
                        ],
                        onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(controller: _data, rotulo: 'Data'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _validade,
                        rotulo: 'Válido até',
                        obrigatorio: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('orc.titulo'),
                  controller: _titulo,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    hintText: 'Ex.: Troca da bomba e do filtro',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Informe o título' : null,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Itens (o custo previsto não aparece no PDF)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                for (final (n, item) in _itens.indexed)
                  KeyedSubtree(
                    key: ValueKey('orc.linha.$_geracao.$n'),
                    child: _linha(n, item),
                  ),
                Row(
                  children: [
                    TextButton.icon(
                      key: const ValueKey('orc.maisItem'),
                      onPressed: () => setState(() => _itens.add(_ItemTela())),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Mais um item'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.tonalIcon(
                      key: const ValueKey('orc.inserirComposicao'),
                      onPressed: _inserirComposicao,
                      icon: const Icon(Icons.calculate_outlined, size: 18),
                      label: const Text('Inserir da composição de preço'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Subtotal ${formatarDinheiro(_subtotal)} · Total '
                        '${formatarDinheiro(_subtotal - desconto)}',
                        key: const ValueKey('orc.totalTela'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (_custo > 0)
                      Builder(
                        builder: (context) {
                          final total = _subtotal - desconto;
                          final lucro = total - _custo;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Text(
                              'Lucro previsto: ${formatarDinheiro(lucro)}'
                              '${total > 0 ? ' (${formatarNumero(lucro * 100 / total, casas: 1)}%)' : ''}',
                              key: const ValueKey('orc.lucroPrevisto'),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: lucro >= 0
                                    ? CoresAquaplin.sucesso
                                    : CoresAquaplin.erro,
                              ),
                            ),
                          );
                        },
                      ),
                    SizedBox(
                      width: 180,
                      child: TextFormField(
                        key: const ValueKey('orc.desconto'),
                        controller: _desconto,
                        decoration: const InputDecoration(
                          labelText: 'Desconto',
                          prefixText: 'R\$ ',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => validarReais(v, obrigatorio: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('orc.condicoes'),
                        controller: _condicoes,
                        minLines: 1,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Condições de pagamento',
                          hintText: 'Ex.: Forma de pagamento: Pix',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _prazo,
                        decoration: const InputDecoration(
                          labelText: 'Prazo de execução',
                          hintText: 'Ex.: 3 dias úteis',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('orc.obs'),
                  controller: _obs,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Observações'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('orc.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar orçamento'),
        ),
      ],
    );
  }

  Widget _linha(int n, _ItemTela item) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: DropdownButtonFormField<TipoItemOrcamento>(
              isExpanded: true,
              initialValue: item.tipo,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final t in TipoItemOrcamento.values)
                  DropdownMenuItem(value: t, child: Text(t.nome)),
              ],
              onChanged: (v) => setState(() => item.tipo = v ?? item.tipo),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Autocomplete<OrcamentoItemRow>(
              displayStringForOption: (i) => i.descricao,
              optionsBuilder: (t) async {
                if (t.text.trim().length < 2) return const [];
                return _orc.itensUsados(_u, texto: t.text);
              },
              onSelected: (i) => setState(() {
                // Agilidade: o último preço e custo deste item.
                item.descricao.text = i.descricao;
                item.tipo = TipoItemOrcamento.doCodigo(i.tipo);
                item.unidade = i.unidade;
                item.valor.text = formatarCentavos(i.valorUnitario);
                item.custo.text = i.custoUnitario == null
                    ? ''
                    : formatarCentavos(i.custoUnitario!);
              }),
              fieldViewBuilder: (context, controller, foco, enviar) {
                if (controller.text.isEmpty && item.descricao.text.isNotEmpty) {
                  controller.text = item.descricao.text;
                }
                return TextFormField(
                  key: ValueKey('orc.descricao.$n'),
                  controller: controller,
                  focusNode: foco,
                  decoration: const InputDecoration(labelText: 'Descrição *'),
                  onChanged: (v) => item.descricao.text = v,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Descreva o item' : null,
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 66,
            child: TextFormField(
              key: ValueKey('orc.qtd.$n'),
              controller: item.qtd,
              decoration: const InputDecoration(labelText: 'Qtd. *'),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final q = lerDecimal(v);
                return q == null || q <= 0 ? 'Informe' : null;
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 104,
            child: DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: item.unidade,
              decoration: const InputDecoration(labelText: 'Unid.'),
              items: [
                const DropdownMenuItem(value: null, child: Text('–')),
                for (final u in _unidadesItem)
                  DropdownMenuItem(value: u, child: Text(u)),
              ],
              onChanged: (v) => setState(() => item.unidade = v),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: TextFormField(
              key: ValueKey('orc.valor.$n'),
              controller: item.valor,
              decoration: const InputDecoration(
                labelText: 'Valor unit. *',
                prefixText: 'R\$ ',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if ((v ?? '').trim() == '0' || (v ?? '').trim() == '0,00') {
                  return null;
                }
                return validarReais(v);
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: TextFormField(
              key: ValueKey('orc.custo.$n'),
              controller: item.custo,
              decoration: const InputDecoration(
                labelText: 'Custo unit.',
                prefixText: 'R\$ ',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) => validarReais(v, obrigatorio: false),
            ),
          ),
          SizedBox(
            width: 100,
            child: Padding(
              padding: const EdgeInsets.only(top: 14, left: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatarDinheiro(item.total),
                    textAlign: TextAlign.right,
                  ),
                  if (item.composicaoId != null)
                    const Text(
                      'da composição',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: CoresAquaplin.medio,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tirar este item',
            icon: const Icon(Icons.close, size: 18),
            onPressed: _itens.length == 1
                ? null
                : () => setState(() {
                    _itens.remove(item);
                    item.dispose();
                  }),
          ),
        ],
      ),
    );
  }
}

/// O cliente aprovou: data do serviço (entra na Agenda), tipo e técnico,
/// e a receita a receber.
class DialogoAprovarOrcamento extends ConsumerStatefulWidget {
  const DialogoAprovarOrcamento({super.key, required this.detalhe});

  final OrcamentoDetalhe detalhe;

  @override
  ConsumerState<DialogoAprovarOrcamento> createState() =>
      _DialogoAprovarOrcamentoState();
}

class _DialogoAprovarOrcamentoState
    extends ConsumerState<DialogoAprovarOrcamento> {
  final _form = GlobalKey<FormState>();
  final _data = TextEditingController(
    text: formatarData(DateTime.now().add(const Duration(days: 1))),
  );
  final _hora = TextEditingController(text: '08:00');
  final _parcelas = TextEditingController(text: '1');
  final _vencimento = TextEditingController();
  List<TipoServicoRow> _tipos = const [];
  List<UsuarioRow> _usuarios = const [];
  String? _tipoId;
  String? _tecnicoId;
  bool _receita = true;
  bool _salvando = false;

  /// Ideia (e): mensalidade que sai das visitas de manutenção do
  /// orçamento e a atual do cliente.
  double? _mensalidadeNova;
  double? _mensalidadeAtual;
  bool _atualizarMensalidade = true;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  /// Com a mensalidade atualizada, as visitas mensais entram por ela:
  /// a receita do orçamento fica só com o resto (sem cobrar 2 vezes).
  int? get _valorReceita {
    final nova = _mensalidadeNova;
    if (nova == null || !_atualizarMensalidade) return null;
    final resto = widget.detalhe.total - (nova * 100).round();
    return resto < 0 ? 0 : resto;
  }

  @override
  void initState() {
    super.initState();
    _preparar();
    _prepararMensalidade();
  }

  Future<void> _prepararMensalidade() async {
    try {
      final m = await ref.read(servicoPrecosProvider).carregar(_u);
      final nova = ServicoPrecos.mensalidadeDoOrcamento(widget.detalhe, m);
      if (nova == null) return;
      final s = await ref
          .read(servicoClientesProvider)
          .mensalidade(_u, widget.detalhe.cliente.id);
      final atual = s.atual?.valor;
      if (!mounted) return;
      if (atual != null && (atual - nova).abs() < 0.01) return;
      setState(() {
        _mensalidadeNova = nova;
        _mensalidadeAtual = atual;
      });
    } on Object {
      // Sem permissão ou sem composição: não oferece.
    }
  }

  Future<void> _preparar() async {
    final tipos = await ref.read(servicoAtendimentosProvider).tipos(_u);
    var usuarios = <UsuarioRow>[];
    try {
      usuarios = await ref.read(servicoFinanceiroProvider).responsaveis(_u);
    } on AcessoNegado {
      usuarios = [];
    }
    if (!mounted) return;
    final sugerido = chaveTipoServico(widget.detalhe.tipo.tipoServicoSugerido);
    setState(() {
      _tipos = tipos;
      _usuarios = usuarios;
      _tipoId = tipos
          .where((t) => chaveTipoServico(t.nome) == sugerido)
          .firstOrNull
          ?.id;
    });
  }

  @override
  void dispose() {
    for (final c in [_data, _hora, _parcelas, _vencimento]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final dia = lerData(_data.text)!;
    final hm = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(_hora.text.trim());
    final quando = DateTime(
      dia.year,
      dia.month,
      dia.day,
      int.tryParse(hm?.group(1) ?? '') ?? 8,
      int.tryParse(hm?.group(2) ?? '') ?? 0,
    );
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoOrcamentosProvider)
          .aprovar(
            _u,
            widget.detalhe.orcamento.id,
            DadosAprovacao(
              dataServico: quando,
              tipoServicoId: _tipoId,
              tecnicoId: _tecnicoId,
              gerarReceita: _receita,
              parcelas: int.tryParse(_parcelas.text) ?? 1,
              primeiroVencimento: lerData(_vencimento.text),
              valorReceita: _valorReceita,
            ),
          );
      final nova = _mensalidadeNova;
      if (nova != null && _atualizarMensalidade) {
        await ref
            .read(servicoClientesProvider)
            .reajustarMensalidade(
              _u,
              widget.detalhe.cliente.id,
              valor: nova,
              vigenteDesde: dia,
              motivo: 'Orçamento ${widget.detalhe.numero} aprovado',
            );
      }
      if (mounted) {
        mostrarAviso(
          context,
          'Aprovado: a OS foi agendada'
          '${_receita && (_valorReceita ?? 1) > 0 ? ' e a receita lançada' : ''}.',
        );
        Navigator.pop(context, true);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detalhe;
    return AlertDialog(
      title: Text('Cliente aprovou ${d.numero}'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${d.cliente.nome} · ${formatarDinheiro(d.total)}. Vira uma '
                'Ordem de Serviço agendada (aparece na Agenda).',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CampoData(
                      controller: _data,
                      rotulo: 'Dia do serviço',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('aprovar.hora'),
                      controller: _hora,
                      decoration: const InputDecoration(labelText: 'Hora'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: const ValueKey('aprovar.tipo'),
                      isExpanded: true,
                      initialValue: _tipoId,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de serviço',
                      ),
                      items: [
                        for (final t in _tipos)
                          DropdownMenuItem(value: t.id, child: Text(t.nome)),
                      ],
                      onChanged: (v) => setState(() => _tipoId = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: _tecnicoId,
                      decoration: const InputDecoration(labelText: 'Técnico'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('A definir'),
                        ),
                        for (final u in _usuarios)
                          DropdownMenuItem(value: u.id, child: Text(u.nome)),
                      ],
                      onChanged: (v) => setState(() => _tecnicoId = v),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                key: const ValueKey('aprovar.receita'),
                contentPadding: EdgeInsets.zero,
                value: _receita,
                onChanged: (v) => setState(() => _receita = v ?? true),
                title: const Text('Lançar a receita a receber no Financeiro'),
                subtitle: _valorReceita == null
                    ? null
                    : Text(
                        _valorReceita! == 0
                            ? 'Nada a lançar agora: as visitas entram pela '
                                  'mensalidade.'
                            : 'Só ${formatarDinheiro(_valorReceita!)}: as '
                                  'visitas mensais entram pela mensalidade.',
                      ),
              ),
              if (_mensalidadeNova != null)
                CheckboxListTile(
                  key: const ValueKey('aprovar.mensalidade'),
                  contentPadding: EdgeInsets.zero,
                  value: _atualizarMensalidade,
                  onChanged: (v) =>
                      setState(() => _atualizarMensalidade = v ?? false),
                  title: Text(
                    _mensalidadeAtual == null
                        ? 'Cadastrar a mensalidade do cliente: '
                              '${formatarReais(_mensalidadeNova!)}'
                        : 'Atualizar a mensalidade do cliente de '
                              '${formatarReais(_mensalidadeAtual!)} para '
                              '${formatarReais(_mensalidadeNova!)}',
                  ),
                  subtitle: const Text(
                    'Pelas visitas de manutenção do orçamento, a partir do '
                    'dia do serviço. O valor anterior fica no histórico.',
                  ),
                ),
              if (_receita && (_valorReceita ?? 1) > 0)
                Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: TextFormField(
                        controller: _parcelas,
                        decoration: const InputDecoration(
                          labelText: 'Parcelas',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoData(
                        controller: _vencimento,
                        rotulo: '1º vencimento (vazio = dia do serviço)',
                        obrigatorio: false,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('aprovar.confirmar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Aprovar e criar a OS'),
        ),
      ],
    );
  }
}

/// Nome, CNPJ, telefone, e-mail e endereço que saem no PDF.
class DialogoDadosEmpresa extends ConsumerStatefulWidget {
  const DialogoDadosEmpresa({super.key});

  @override
  ConsumerState<DialogoDadosEmpresa> createState() =>
      _DialogoDadosEmpresaState();
}

/// Escolhe a imagem da assinatura (PNG ou JPG). Os testes substituem.
final escolherAssinaturaProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final r = await FilePicker.pickFiles(
      dialogTitle: 'Imagem da assinatura',
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
    );
    final caminho = r.firstOrNull?.path;
    return caminho == null ? null : File(caminho).readAsBytes();
  },
);

class _DialogoDadosEmpresaState extends ConsumerState<DialogoDadosEmpresa> {
  final _nome = TextEditingController();
  final _doc = TextEditingController();
  final _tel = TextEditingController();
  final _whats = TextEditingController();
  final _email = TextEditingController();
  final _insta = TextEditingController();
  final _end = TextEditingController();
  final _responsavel = TextEditingController();
  final _validade = TextEditingController();
  final _numero = TextEditingController();
  final _condicoes = TextEditingController();
  final _prazo = TextEditingController();
  final _obs = TextEditingController();
  int _numeroLido = 1;
  Uint8List? _assinatura;
  bool _assinaturaMudou = false;
  List<ModeloOrcamento> _modelos = const [];

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoOrcamentos get _orc => ref.read(servicoOrcamentosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final d = await _orc.dadosEmpresa();
    final numero = await _orc.proximoNumero();
    final modelos = await _orc.modelos(_u);
    Uint8List? assinatura;
    try {
      assinatura = await lerAssinatura(ref);
    } on Object {
      assinatura = null;
    }
    if (!mounted) return;
    setState(() {
      _nome.text = d.nome;
      _doc.text = d.documento ?? '';
      _tel.text = d.telefone ?? '';
      _whats.text = d.whatsapp ?? '';
      _email.text = d.email ?? '';
      _insta.text = d.instagram ?? '';
      _end.text = d.endereco ?? '';
      _responsavel.text = d.responsavel ?? '';
      _validade.text = '${d.validadeDias}';
      _numeroLido = numero;
      _numero.text = '$numero';
      _condicoes.text = d.condicoesPadrao ?? '';
      _prazo.text = d.prazoPadrao ?? '';
      _obs.text = d.observacoesPadrao ?? '';
      _assinatura = assinatura;
      _modelos = modelos;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _nome,
      _doc,
      _tel,
      _whats,
      _email,
      _insta,
      _end,
      _responsavel,
      _validade,
      _numero,
      _condicoes,
      _prazo,
      _obs,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _escolherAssinatura() async {
    final bytes = await ref.read(escolherAssinaturaProvider)();
    if (bytes == null) return;
    setState(() {
      _assinatura = bytes;
      _assinaturaMudou = true;
    });
  }

  Future<void> _excluirModelo(ModeloOrcamento m) async {
    try {
      await _orc.excluirModelo(_u, m.id);
      final modelos = await _orc.modelos(_u);
      if (mounted) setState(() => _modelos = modelos);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _salvar() async {
    try {
      final dias = int.tryParse(_validade.text.trim());
      if (dias == null) throw ErroRegra('Informe a validade em dias.');
      final numero = int.tryParse(_numero.text.trim());
      if (numero == null) {
        throw ErroRegra('Informe o próximo número do orçamento.');
      }
      await _orc.salvarDadosEmpresa(
        _u,
        DadosEmpresa(
          nome: _nome.text,
          documento: _doc.text,
          telefone: _tel.text,
          whatsapp: _whats.text,
          email: _email.text,
          instagram: _insta.text,
          endereco: _end.text,
          responsavel: _responsavel.text,
          validadeDias: dias,
          condicoesPadrao: _condicoes.text,
          prazoPadrao: _prazo.text,
          observacoesPadrao: _obs.text,
        ),
      );
      if (numero != _numeroLido) {
        await _orc.definirProximoNumero(_u, numero);
      }
      final caminho = ref.read(arquivoAssinaturaProvider);
      if (_assinaturaMudou && caminho != null) {
        final f = File(caminho);
        if (_assinatura == null) {
          if (await f.exists()) await f.delete();
        } else {
          await f.parent.create(recursive: true);
          await f.writeAsBytes(_assinatura!, flush: true);
        }
      }
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(
      TextEditingController c,
      String rotulo,
      String chave, {
      String? dica,
      int linhas = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        key: ValueKey('empresa.$chave'),
        controller: c,
        minLines: linhas,
        maxLines: linhas == 1 ? 1 : linhas + 2,
        decoration: InputDecoration(labelText: rotulo, hintText: dica),
      ),
    );
    const titulo = TextStyle(
      fontWeight: FontWeight.w700,
      color: CoresAquaplin.marinho,
    );
    return AlertDialog(
      title: const Text('Dados da empresa no PDF'),
      content: SizedBox(
        width: 820,
        child: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Cabeçalho', style: titulo),
                    const SizedBox(height: 6),
                    campo(_nome, 'Nome *', 'nome'),
                    campo(_doc, 'CNPJ', 'documento'),
                    Row(
                      children: [
                        Expanded(child: campo(_tel, 'Telefone', 'telefone')),
                        const SizedBox(width: 8),
                        Expanded(child: campo(_whats, 'WhatsApp', 'whatsapp')),
                      ],
                    ),
                    campo(_email, 'E-mail', 'email'),
                    campo(
                      _insta,
                      'Instagram',
                      'instagram',
                      dica: '@aquaplin.piscinas',
                    ),
                    campo(_end, 'Endereço', 'endereco'),
                    const SizedBox(height: 6),
                    const Text('Assinatura', style: titulo),
                    const SizedBox(height: 6),
                    campo(_responsavel, 'Nome de quem assina', 'responsavel'),
                    Row(
                      children: [
                        Container(
                          width: 150,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: CoresAquaplin.borda),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: _assinatura == null
                              ? const Text(
                                  'Sem imagem',
                                  style: TextStyle(
                                    color: CoresAquaplin.textoSecundario,
                                  ),
                                )
                              : Image.memory(_assinatura!, fit: BoxFit.contain),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              OutlinedButton(
                                key: const ValueKey('empresa.assinatura'),
                                onPressed: _escolherAssinatura,
                                child: const Text('Escolher imagem'),
                              ),
                              if (_assinatura != null)
                                TextButton(
                                  onPressed: () => setState(() {
                                    _assinatura = null;
                                    _assinaturaMudou = true;
                                  }),
                                  child: const Text('Tirar'),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'A imagem fica só neste computador (pasta de dados).',
                        style: TextStyle(
                          fontSize: 11,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Orçamento novo já vem com', style: titulo),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: campo(
                            _validade,
                            'Validade (dias)',
                            'validade',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: campo(
                            _numero,
                            'Próximo número',
                            'numero',
                            dica: 'Ex.: 18',
                          ),
                        ),
                      ],
                    ),
                    campo(
                      _condicoes,
                      'Condições de pagamento',
                      'condicoes',
                      dica: 'Forma de pagamento: Pix\nChave Pix: ...',
                      linhas: 3,
                    ),
                    campo(_prazo, 'Prazo / execução', 'prazo'),
                    campo(_obs, 'Observações', 'observacoes', linhas: 3),
                    const SizedBox(height: 6),
                    const Text('Modelos prontos', style: titulo),
                    if (_modelos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Nenhum ainda. Abra um orçamento e clique em '
                          '"Salvar como modelo".',
                          style: TextStyle(
                            color: CoresAquaplin.textoSecundario,
                          ),
                        ),
                      ),
                    for (final m in _modelos)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${m.nome} · ${formatarDinheiro(m.total)}',
                            ),
                          ),
                          IconButton(
                            tooltip: 'Excluir modelo',
                            onPressed: () => _excluirModelo(m),
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('empresa.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
