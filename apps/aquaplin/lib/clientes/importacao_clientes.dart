import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';
import '../dados/servicos.dart';
import '../produtos/tela_importacao_produtos.dart' show ArquivoEscolhido;
import '../tema.dart';

final servicoImportacaoClientesProvider = Provider<ServicoImportacaoClientes>(
  (ref) => ServicoImportacaoClientes(
    ref.watch(bancoProvider),
    dispositivoId: ref.watch(dispositivoIdProvider),
  ),
);

/// Abre a janela "Abrir arquivo" do Windows para escolher a planilha de
/// clientes. Os testes substituem por um arquivo fixo.
final escolherPlanilhaClientesProvider =
    Provider<Future<ArquivoEscolhido?> Function()>(
      (ref) => () async {
        final arquivo = await FilePicker.pickFile(
          dialogTitle: 'Escolha a planilha de clientes',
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

/// Abre a janela de importação de clientes por planilha.
Future<void> abrirImportacaoClientes(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => const DialogoImportacaoClientes(),
);

/// Cadastro → Clientes → Importar planilha. Lê a planilha, mostra a prévia
/// e só grava os clientes marcados depois da confirmação.
class DialogoImportacaoClientes extends ConsumerStatefulWidget {
  const DialogoImportacaoClientes({super.key});

  @override
  ConsumerState<DialogoImportacaoClientes> createState() =>
      _DialogoImportacaoClientesState();
}

class _DialogoImportacaoClientesState
    extends ConsumerState<DialogoImportacaoClientes> {
  String? _arquivo;
  AnaliseImportacaoClientes? _analise;
  ResultadoImportacaoClientes? _resultado;
  final _marcadas = <int>{};
  String? _erro;
  bool _ocupado = false;

  Future<void> _escolher() async {
    final arquivo = await ref.read(escolherPlanilhaClientesProvider)();
    if (arquivo == null) return;
    setState(() {
      _ocupado = true;
      _erro = null;
      _analise = null;
      _resultado = null;
      _marcadas.clear();
    });
    try {
      final sessao = ref.read(sessaoProvider)!;
      final analise = await ref
          .read(servicoImportacaoClientesProvider)
          .analisar(sessao.usuarioId, arquivo.bytes);
      setState(() {
        _arquivo = arquivo.nome;
        _analise = analise;
        _marcadas.addAll(analise.marcadasDeInicio);
      });
    } on ErroPlanilha catch (e) {
      setState(() => _erro = e.mensagem);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _importar() async {
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      final sessao = ref.read(sessaoProvider)!;
      final r = await ref
          .read(servicoImportacaoClientesProvider)
          .importar(sessao.usuarioId, _analise!, _marcadas);
      ref.read(versaoClientesProvider.notifier).alterou();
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

  @override
  Widget build(BuildContext context) {
    final analise = _analise;
    final resultado = _resultado;
    return Dialog(
      key: const ValueKey('importarClientes.dialogo'),
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.upload_file, color: CoresAquaplin.marinho),
                  const SizedBox(width: 8),
                  Text(
                    'Importar clientes de uma planilha',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Escolha a planilha (.xlsx) com os clientes, por exemplo a '
                'exportada do app Gestão. A primeira linha deve ter os '
                'títulos: Nome, Tipo, Situação, WhatsApp, Telefone, CEP, Rua, '
                'Número, Bairro, Cidade, UF, Tipo de piscina, Volume, '
                'Comprimento, Largura, Prof. média, Observações. Antes de '
                'gravar, o sistema mostra a prévia; nada muda até você '
                'confirmar.',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.icon(
                    key: const ValueKey('importarClientes.escolher'),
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
                  chave: 'importarClientes.erro',
                  icone: Icons.error_outline,
                  cor: CoresAquaplin.erro,
                  fundo: const Color(0xFFFDECEC),
                  texto: erro,
                ),
              if (resultado != null)
                _Faixa(
                  chave: 'importarClientes.resultado',
                  icone: Icons.check_circle_outline,
                  cor: CoresAquaplin.sucesso,
                  fundo: const Color(0xFFE8F5E9),
                  texto: [
                    'Importação concluída: ${resultado.clientes} '
                        '${resultado.clientes == 1 ? 'cliente cadastrado' : 'clientes cadastrados'}',
                    if (resultado.piscinas > 0)
                      '${resultado.piscinas} com piscina e medidas',
                    if (resultado.arquivados > 0)
                      '${resultado.arquivados} já arquivado(s) por estar(em) '
                          'inativo(s)',
                  ].join(', '),
                ),
              if (analise != null) ...[
                const SizedBox(height: 12),
                _Previa(
                  arquivo: _arquivo ?? '',
                  analise: analise,
                  marcadas: _marcadas,
                  aoMarcar: (linha, v) => setState(
                    () => v ? _marcadas.add(linha) : _marcadas.remove(linha),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: const ValueKey('importarClientes.fechar'),
                    onPressed: _ocupado
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(analise != null ? 'Cancelar' : 'Fechar'),
                  ),
                  if (analise != null) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const ValueKey('importarClientes.confirmar'),
                      onPressed: _ocupado || _marcadas.isEmpty
                          ? null
                          : _importar,
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(
                        'Importar ${_marcadas.length} '
                        '${_marcadas.length == 1 ? 'cliente' : 'clientes'}',
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Previa extends StatelessWidget {
  const _Previa({
    required this.arquivo,
    required this.analise,
    required this.marcadas,
    required this.aoMarcar,
  });

  final String arquivo;
  final AnaliseImportacaoClientes analise;
  final Set<int> marcadas;
  final void Function(int linha, bool valor) aoMarcar;

  @override
  Widget build(BuildContext context) {
    final repetidos = analise.contar(SituacaoLinhaImportacao.possivelRepetido);
    final problemas = analise.contar(SituacaoLinhaImportacao.comProblema);
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Prévia de $arquivo: ${analise.linhas.length} linha(s) — '
            '${analise.contar(SituacaoLinhaImportacao.nova)} novo(s)'
            '${repetidos > 0 ? ', $repetidos possível(is) repetido(s) '
                      '(desmarcados; marque se quiser importar mesmo assim)' : ''}'
            '${problemas > 0 ? ', $problemas com problema (não serão '
                      'importados)' : ''}.',
            key: const ValueKey('importarClientes.resumo'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: CoresAquaplin.borda),
                borderRadius: BorderRadius.circular(4),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: analise.linhas.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final l = analise.linhas[i];
                  final d = l.dados;
                  final cor = switch (l.situacao) {
                    SituacaoLinhaImportacao.nova => CoresAquaplin.sucesso,
                    SituacaoLinhaImportacao.possivelRepetido =>
                      CoresAquaplin.alerta,
                    SituacaoLinhaImportacao.comProblema => CoresAquaplin.erro,
                  };
                  final detalhes = [
                    d.tipo.nome,
                    if (l.inativo) 'Inativo (fica arquivado)',
                    ?textoOuNulo(
                      [d.bairro, d.cidade].whereType<String>().join(', '),
                    ),
                    if (d.whatsapp ?? d.telefone1 case final t?)
                      formatarTelefone(t),
                    if (l.piscina != null) 'Piscina com medidas',
                  ];
                  return CheckboxListTile(
                    key: ValueKey('importarClientes.linha${l.linha}'),
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: l.podeImportar && marcadas.contains(l.linha),
                    onChanged: l.podeImportar
                        ? (v) => aoMarcar(l.linha, v ?? false)
                        : null,
                    title: Text(
                      d.nome.isEmpty ? '(sem nome) — linha ${l.linha}' : d.nome,
                    ),
                    subtitle: Text(
                      '${detalhes.join(' · ')}\n${l.descricaoSituacao}',
                    ),
                    isThreeLine: true,
                    secondary: Icon(Icons.circle, size: 12, color: cor),
                  );
                },
              ),
            ),
          ),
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
