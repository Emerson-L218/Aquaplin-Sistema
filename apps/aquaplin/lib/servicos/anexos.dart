import 'dart:async';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../tema.dart';
import '../ui/formatos.dart';

/// Arquivo escolhido pelo usuário para anexar.
typedef ArquivoAnexo = ({String nome, List<int> bytes});

/// Abre a janela "Abrir arquivo" (várias fotos/documentos de uma vez). Os
/// testes substituem por arquivos fixos.
final escolherAnexosProvider = Provider<Future<List<ArquivoAnexo>> Function()>(
  (ref) => () async {
    final arquivos = await FilePicker.pickFiles(
      dialogTitle: 'Escolha fotos ou documentos',
    );
    return [
      for (final a in arquivos)
        if (a.path case final caminho?)
          (
            nome: caminho.split(RegExp(r'[\\/]')).last,
            bytes: await File(caminho).readAsBytes(),
          ),
    ];
  },
);

/// No celular: tira uma foto com a câmera ([camera]) ou escolhe da galeria.
final escolherFotosCelularProvider =
    Provider<Future<List<ArquivoAnexo>> Function(bool camera)>(
      (ref) => (camera) async {
        final picker = ImagePicker();
        final fotos = camera
            ? [
                ?await picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 2000,
                  maxHeight: 2000,
                  imageQuality: 80,
                ),
              ]
            : await picker.pickMultiImage(
                maxWidth: 2000,
                maxHeight: 2000,
                imageQuality: 80,
              );
        return [
          for (final f in fotos) (nome: f.name, bytes: await f.readAsBytes()),
        ];
      },
    );

/// Abre o arquivo no programa padrão do computador (visualizador de fotos,
/// leitor de PDF…).
final abrirArquivoProvider = Provider<Future<void> Function(String caminho)>(
  (ref) => (caminho) async {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', caminho]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [caminho]);
    } else {
      await Process.start('xdg-open', [caminho]);
    }
  },
);

/// Fotos e documentos de uma parte da ficha (ou do cliente inteiro, sem
/// [entidade]). Mostra miniaturas, abre no programa padrão e permite
/// anexar novos arquivos.
class ListaAnexos extends ConsumerStatefulWidget {
  const ListaAnexos({
    super.key,
    required this.clienteId,
    this.entidade,
    this.entidadeId,
    this.podeAnexar = true,
    this.mostrarOrigem = false,
  });

  final String clienteId;

  /// A que parte da ficha os novos anexos ficam ligados. Nulo lista todos
  /// os anexos do cliente (e anexa ao cadastro do cliente).
  final EntidadeAnexo? entidade;
  final String? entidadeId;
  final bool podeAnexar;
  final bool mostrarOrigem;

  @override
  ConsumerState<ListaAnexos> createState() => _ListaAnexosState();
}

class _ListaAnexosState extends ConsumerState<ListaAnexos> {
  List<AnexoRow>? _anexos;
  String? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoAnexos get _servico => ref.read(servicoAnexosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await _servico.listar(
      _executor,
      widget.clienteId,
      entidade: widget.entidade,
      entidadeId: widget.entidadeId,
    );
    if (mounted) setState(() => _anexos = lista);
  }

  Future<void> _anexar({bool? camera}) async {
    final arquivos = camera == null
        ? await ref.read(escolherAnexosProvider)()
        : await ref.read(escolherFotosCelularProvider)(camera);
    if (arquivos.isEmpty || !mounted) return;
    final legenda = await _pedirLegenda(arquivos.length);
    if (legenda == null) return;
    try {
      for (final a in arquivos) {
        await _servico.adicionar(
          _executor,
          clienteId: widget.clienteId,
          entidade: widget.entidade ?? EntidadeAnexo.cliente,
          entidadeId: widget.entidadeId ?? widget.clienteId,
          nomeArquivo: a.nome,
          bytes: a.bytes,
          legenda: legenda,
        );
      }
      setState(() => _erro = null);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado catch (e) {
      setState(() => _erro = '$e');
    }
    await _carregar();
  }

  Future<String?> _pedirLegenda(int quantidade) => pedirTexto(
    context,
    titulo: quantidade == 1 ? 'Anexar arquivo' : 'Anexar $quantidade arquivos',
    rotulo: 'Legenda (opcional)',
    dica: 'Ex.: casa de máquinas antes da limpeza',
    chaveCampo: 'anexo.legenda',
    chaveOk: 'anexo.confirmar',
    acao: 'Anexar',
  );

  Future<void> _excluir(AnexoRow a) async {
    try {
      await _servico.excluir(_executor, a.id);
      await _carregar();
    } on AcessoNegado catch (e) {
      setState(() => _erro = '$e');
    }
  }

  /// No celular: mostra a foto na tela. A foto que só existe no computador
  /// do escritório (tirada no PC ou em outro aparelho) é baixada na hora,
  /// pelo Wi-Fi do escritório, e fica guardada no celular.
  Future<void> _verNoCelular(AnexoRow a) async {
    final mensageiro = ScaffoldMessenger.of(context);
    var arquivo = _servico.arquivo(a);
    if (a.tipo != 'FOTO') {
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text(
            'Este documento está guardado no computador do escritório.',
          ),
        ),
      );
      return;
    }
    final cliente = ref.read(clienteSincronizacaoProvider);
    if (arquivo.existsSync()) {
      unawaited(cliente.marcarFotoVista(a.hash, a.extensao));
    } else {
      final baixou = await _baixando(
        () => cliente.baixarArquivo(a.hash, a.extensao),
      );
      if (!mounted) return;
      if (baixou != true) {
        mensageiro.showSnackBar(
          SnackBar(
            content: Text(
              baixou == null
                  ? 'Para ver esta foto, conecte o celular ao Wi-Fi do '
                        'escritório (com o programa aberto no computador).'
                  : 'O computador do escritório não tem mais esta foto.',
            ),
            backgroundColor: CoresAquaplin.alerta,
          ),
        );
        return;
      }
      arquivo = _servico.arquivo(a);
      setState(() {});
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        key: const ValueKey('anexo.foto'),
        insetPadding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: InteractiveViewer(child: Image.file(arquivo))),
            if (a.legenda case final l?)
              Padding(padding: const EdgeInsets.all(8), child: Text(l)),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Fechar'),
            ),
          ],
        ),
      ),
    );
  }

  /// Mostra "Baixando a foto…" enquanto [baixar] roda. `null` quando o
  /// celular não alcança o computador.
  Future<bool?> _baixando(Future<bool> Function() baixar) async {
    final navegador = Navigator.of(context);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text('Baixando a foto do escritório…')),
            ],
          ),
        ),
      ),
    );
    try {
      return await baixar();
    } on FalhaSincronizacao {
      return null;
    } on ErroRegra {
      return null;
    } finally {
      navegador.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final anexos = _anexos;
    final podeAnexar = widget.podeAnexar && sessao.pode(P.servicosRegistrar);
    final celular = ref.watch(modoCelularProvider);
    // No celular nada é excluído (só no escritório).
    final podeExcluir = sessao.pode(P.clientesEditar) && !celular;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (anexos == null)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (anexos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Nenhuma foto ou documento.',
              style: TextStyle(color: CoresAquaplin.textoSecundario),
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in anexos)
                _CartaoAnexo(
                  anexo: a,
                  arquivo: _servico.arquivo(a),
                  mostrarOrigem: widget.mostrarOrigem,
                  noEscritorio: celular,
                  aoAbrir: celular
                      ? () => _verNoCelular(a)
                      : () => ref.read(abrirArquivoProvider)(
                          _servico.arquivo(a).path,
                        ),
                  aoExcluir: podeExcluir ? () => _excluir(a) : null,
                ),
            ],
          ),
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _erro!,
              style: const TextStyle(color: CoresAquaplin.erro),
            ),
          ),
        if (podeAnexar && celular)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const ValueKey('anexos.camera'),
                  onPressed: () => _anexar(camera: true),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Tirar foto'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('anexos.galeria'),
                  onPressed: () => _anexar(camera: false),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Da galeria'),
                ),
              ],
            ),
          )
        else if (podeAnexar)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                key: ValueKey(
                  'anexos.adicionar.${widget.entidade?.codigo ?? 'TODOS'}',
                ),
                onPressed: _anexar,
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: const Text('Anexar fotos ou documentos'),
              ),
            ),
          ),
      ],
    );
  }
}

class _CartaoAnexo extends StatelessWidget {
  const _CartaoAnexo({
    required this.anexo,
    required this.arquivo,
    required this.mostrarOrigem,
    required this.aoAbrir,
    required this.aoExcluir,
    this.noEscritorio = false,
  });

  /// No celular: a foto ainda não foi baixada do computador do escritório.
  final bool noEscritorio;
  final AnexoRow anexo;
  final File arquivo;
  final bool mostrarOrigem;
  final VoidCallback aoAbrir;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    final foto = anexo.tipo == 'FOTO';
    final naoBaixada = noEscritorio && !arquivo.existsSync();
    final excluir = aoExcluir;
    return SizedBox(
      width: 150,
      child: InkWell(
        key: ValueKey('anexo.${anexo.nomeOriginal}'),
        onTap: aoAbrir,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: CoresAquaplin.borda),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (foto && naoBaixada)
                      const ColoredBox(
                        color: Color(0xFFE6EEF9),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_download_outlined,
                                size: 36,
                                color: CoresAquaplin.medio,
                              ),
                              Text(
                                'Ver foto',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: CoresAquaplin.medio,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (foto)
                      Image.file(
                        arquivo,
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.broken_image_outlined,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      )
                    else
                      ColoredBox(
                        color: const Color(0xFFE6EEF9),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.description_outlined,
                                size: 36,
                                color: CoresAquaplin.medio,
                              ),
                              Text(
                                anexo.extensao.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: CoresAquaplin.medio,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (excluir != null)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          tooltip: 'Tirar da ficha',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: .8),
                          ),
                          onPressed: excluir,
                          icon: const Icon(Icons.close, size: 16),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anexo.legenda ?? anexo.nomeOriginal,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      [
                        if (mostrarOrigem)
                          EntidadeAnexo.doCodigo(anexo.entidade).nome,
                        formatarData(anexo.criadoEm),
                        formatarTamanho(anexo.tamanho),
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 11,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Janela simples que pede um texto. Devolve null se cancelar.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  required String rotulo,
  String? dica,
  required String chaveCampo,
  required String chaveOk,
  required String acao,
  String? mensagem,
}) => showDialog<String>(
  context: context,
  builder: (_) => _DialogoTexto(
    titulo: titulo,
    mensagem: mensagem,
    rotulo: rotulo,
    dica: dica,
    chaveCampo: chaveCampo,
    chaveOk: chaveOk,
    acao: acao,
  ),
);

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({
    required this.titulo,
    this.mensagem,
    required this.rotulo,
    required this.dica,
    required this.chaveCampo,
    required this.chaveOk,
    required this.acao,
  });

  final String titulo;
  final String? mensagem;
  final String rotulo;
  final String? dica;
  final String chaveCampo;
  final String chaveOk;
  final String acao;

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.mensagem case final m?) ...[
              Text(m),
              const SizedBox(height: 12),
            ],
            TextField(
              key: ValueKey(widget.chaveCampo),
              controller: _c,
              autofocus: true,
              decoration: InputDecoration(
                labelText: widget.rotulo,
                hintText: widget.dica,
              ),
              onSubmitted: (v) => Navigator.of(context).pop(v),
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
          key: ValueKey(widget.chaveOk),
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: Text(widget.acao),
        ),
      ],
    );
  }
}
