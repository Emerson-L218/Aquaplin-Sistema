import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';
import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'tela_usuarios.dart' show confirmar;

class _EstadoBackup {
  _EstadoBackup(this.ultimo, this.pastaExtra, this.arquivos);
  final DateTime? ultimo;
  final String? pastaExtra;
  final List<ArquivoBackup> arquivos;
}

final _estadoBackupProvider = FutureProvider.autoDispose<_EstadoBackup>((
  ref,
) async {
  final s = ref.watch(servicoBackupProvider);
  return _EstadoBackup(
    await s.ultimoBackup(),
    await s.pastaExtra(),
    await s.listar(),
  );
});

/// Configurações → Backup e restauração.
class TelaBackup extends ConsumerStatefulWidget {
  const TelaBackup({super.key});

  @override
  ConsumerState<TelaBackup> createState() => _TelaBackupState();
}

class _TelaBackupState extends ConsumerState<TelaBackup> {
  bool _ocupado = false;

  SessaoAtiva get _sessao => ref.read(sessaoProvider)!;

  void _avisar(String texto, {bool erro = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texto),
          backgroundColor: erro ? CoresAquaplin.erro : null,
        ),
      );

  Future<void> _fazerBackup() async {
    setState(() => _ocupado = true);
    try {
      final servico = ref.read(servicoBackupProvider);
      final b = await servico.fazerBackup(executorId: _sessao.usuarioId);
      ref.invalidate(_estadoBackupProvider);
      _avisar(
        'Backup concluído e verificado: ${b.nome} '
        '(${formatarTamanho(b.tamanho)}).',
      );
      if (servico.erroPastaExtra != null) {
        _avisar(servico.erroPastaExtra!, erro: true);
      }
    } on Object catch (e) {
      _avisar('Falha no backup: $e', erro: true);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _escolherPastaExtra() async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: 'Pasta para cópia dos backups (pen drive, OneDrive…)',
    );
    if (uri == null || uri.scheme != 'file') return;
    final pasta = uri.toFilePath();
    await _salvarPastaExtra(pasta);
  }

  Future<void> _salvarPastaExtra(String? pasta) async {
    try {
      await ref
          .read(servicoBackupProvider)
          .definirPastaExtra(_sessao.usuarioId, pasta);
      ref.invalidate(_estadoBackupProvider);
      _avisar(
        pasta == null
            ? 'Cópia extra desativada.'
            : 'Os próximos backups também serão copiados para $pasta.',
      );
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  Future<void> _restaurarDeArquivo() async {
    final arquivo = await FilePicker.pickFile(
      dialogTitle: 'Escolha o arquivo de backup',
      type: FileType.custom,
      allowedExtensions: ['sqlite'],
    );
    final caminho = arquivo?.path;
    if (caminho != null) await _restaurar(caminho);
  }

  Future<void> _restaurar(String arquivo) async {
    try {
      await ref
          .read(servicoBackupProvider)
          .autorizarRestauracao(_sessao.usuarioId);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
      return;
    }
    final v = ServicoBackup.validarArquivo(arquivo);
    if (!mounted) return;
    if (!v.valido) {
      _avisar(
        'Este arquivo não pode ser restaurado: ${v.problema}',
        erro: true,
      );
      return;
    }
    final idAtual = await ref
        .read(bancoProvider)
        .lerConfiguracao(ChavesConfig.idInstalacao);
    if (!mounted) return;
    final outraInstalacao = v.idInstalacao != null && v.idInstalacao != idAtual;
    final ok = await confirmar(
      context,
      titulo: 'Restaurar backup',
      mensagem:
          'Arquivo: ${File(arquivo).uri.pathSegments.last}\n'
          'Arquivo verificado: íntegro, ${v.usuarios} usuário(s).\n'
          '${outraInstalacao ? '\nATENÇÃO: este backup veio de outra instalação do programa.\n' : ''}'
          '\nTodos os dados atuais serão substituídos pelos dados do backup. '
          'Antes disso, o banco atual será guardado como cópia de segurança '
          '("antes-restauracao-…"), então nada será perdido.\n\n'
          'Depois da restauração o programa será fechado e deverá ser '
          'aberto novamente.',
      acao: 'Restaurar',
    );
    if (!ok || !mounted) return;

    final caminhoBanco = ref.read(caminhoBancoProvider);
    final pastaBackups = ref.read(pastaBackupsProvider);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Restaurando o backup…'),
          ],
        ),
      ),
    );
    String mensagem;
    try {
      await ref.read(bancoProvider).close();
      final copia = await ServicoBackup.restaurarArquivo(
        arquivoBackup: arquivo,
        caminhoBanco: caminhoBanco,
        pastaBackups: pastaBackups,
      );
      mensagem =
          'Restauração concluída.\n\nO banco anterior foi guardado em:\n'
          '${copia ?? '(não havia banco anterior)'}\n\n'
          'O programa será fechado agora. Abra-o novamente para continuar.';
    } on Object catch (e) {
      mensagem =
          'A restauração falhou: $e\n\nO banco atual não foi '
          'substituído. O programa será fechado; abra-o novamente.';
    }
    if (!mounted) exit(0);
    Navigator.of(context).pop();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Restauração de backup'),
        content: SizedBox(width: 420, child: Text(mensagem)),
        actions: [
          FilledButton(
            onPressed: () => exit(0),
            child: const Text('Fechar o programa'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(_estadoBackupProvider);
    final sessao = ref.watch(sessaoProvider)!;
    final podeRestaurar = sessao.pode(P.backupRestaurar);
    final podeConfigurar = sessao.pode(P.configuracoesGerais);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Backup e restauração',
        icone: Icons.backup_outlined,
        preencher: true,
        child: estado.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('$e'),
          data: (e) => ListView(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Secao(
                      titulo: 'Situação',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LinhaInfo(
                            'Último backup',
                            e.ultimo == null
                                ? 'Nenhum backup feito ainda'
                                : formatarDataHora(e.ultimo!),
                          ),
                          const LinhaInfo(
                            'Backup automático',
                            'Diário, ao abrir o programa (se o último tiver mais de 24 h)',
                          ),
                          LinhaInfo(
                            'Pasta dos backups',
                            ref.watch(pastaBackupsProvider),
                          ),
                          const LinhaInfo(
                            'Guardados',
                            '1 por dia (7 dias), 1 por semana (4 semanas), 1 por mês (12 meses)',
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            key: const ValueKey('backup.agora'),
                            onPressed: _ocupado ? null : _fazerBackup,
                            icon: _ocupado
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: const Text('Fazer backup agora'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Secao(
                      titulo: 'Cópia extra (pen drive, OneDrive, Google Drive)',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Guarde uma cópia de cada backup fora do computador. '
                            'Se o computador estragar, os dados continuam salvos.',
                            style: TextStyle(
                              fontSize: 12,
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinhaInfo(
                            'Pasta',
                            e.pastaExtra ?? 'Não configurada',
                            larguraRotulo: 60,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: podeConfigurar
                                    ? _escolherPastaExtra
                                    : null,
                                icon: const Icon(Icons.folder_open, size: 16),
                                label: const Text('Escolher pasta…'),
                              ),
                              if (e.pastaExtra != null)
                                TextButton(
                                  onPressed: podeConfigurar
                                      ? () => _salvarPastaExtra(null)
                                      : null,
                                  child: const Text('Desativar'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Secao(
                titulo: 'Backups disponíveis',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (podeRestaurar)
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: _restaurarDeArquivo,
                          icon: const Icon(Icons.file_open_outlined, size: 16),
                          label: const Text('Restaurar de outro arquivo…'),
                        ),
                      ),
                    if (e.arquivos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('Nenhum backup na pasta.'),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowHeight: 32,
                          dataRowMinHeight: 32,
                          dataRowMaxHeight: 36,
                          headingRowColor: const WidgetStatePropertyAll(
                            Color(0xFFE6EEF9),
                          ),
                          columns: const [
                            DataColumn(label: Text('Data')),
                            DataColumn(label: Text('Tipo')),
                            DataColumn(label: Text('Tamanho')),
                            DataColumn(label: Text('Arquivo')),
                            DataColumn(label: Text('')),
                          ],
                          rows: [
                            for (final b in e.arquivos)
                              DataRow(
                                cells: [
                                  DataCell(Text(formatarDataHora(b.data))),
                                  DataCell(
                                    Text(switch (b.tipo) {
                                      TipoBackup.regular => 'Backup',
                                      TipoBackup.preMigracao =>
                                        'Antes de atualização',
                                      TipoBackup.antesRestauracao =>
                                        'Antes de restauração',
                                    }),
                                  ),
                                  DataCell(Text(formatarTamanho(b.tamanho))),
                                  DataCell(Text(b.nome)),
                                  DataCell(
                                    podeRestaurar
                                        ? TextButton(
                                            onPressed: () =>
                                                _restaurar(b.caminho),
                                            child: const Text('Restaurar'),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                          ],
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
