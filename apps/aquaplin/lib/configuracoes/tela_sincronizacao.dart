import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'tela_usuarios.dart' show confirmar;

final _dispositivosProvider =
    FutureProvider.autoDispose<List<DispositivoTecnico>>((ref) {
      ref.watch(versaoSyncPcProvider);
      final sessao = ref.watch(sessaoProvider)!;
      return ref
          .watch(sincronizacaoCentralProvider)
          .dispositivos(sessao.usuarioId);
    });

/// Configurações → Dispositivos e sincronização (no PC).
class TelaSincronizacao extends ConsumerWidget {
  const TelaSincronizacao({super.key});

  Future<void> _conectar(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DialogoConectarCelular(),
    );
    if (ok ?? false) ref.invalidate(_dispositivosProvider);
  }

  Future<void> _desconectar(
    BuildContext context,
    WidgetRef ref,
    DispositivoTecnico d,
  ) async {
    final ok = await confirmar(
      context,
      titulo: 'Desconectar celular',
      mensagem:
          'O celular "${d.dispositivo.nome}" não vai mais conseguir '
          'sincronizar com este computador.\n\nO que ele já enviou continua '
          'guardado aqui. Use isto se o celular foi perdido, trocado ou se o '
          'técnico saiu da empresa. Para usá-lo de novo, conecte outra vez.',
      acao: 'Desconectar',
    );
    if (!ok) return;
    await ref
        .read(sincronizacaoCentralProvider)
        .revogar(ref.read(sessaoProvider)!.usuarioId, d.dispositivo.id);
    ref.read(versaoSyncPcProvider.notifier).alterou();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servidor = ref.watch(servidorSyncProvider);
    final lista = ref.watch(_dispositivosProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Dispositivos e sincronização',
        icone: Icons.phonelink_ring_outlined,
        preencher: true,
        child: ListView(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Secao(
                    titulo: 'Este computador',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              servidor.ligado
                                  ? Icons.check_circle
                                  : Icons.error_outline,
                              color: servidor.ligado
                                  ? CoresAquaplin.sucesso
                                  : CoresAquaplin.erro,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                servidor.ligado
                                    ? 'Pronto para receber os celulares'
                                    : servidor.erro ??
                                          'Sincronização desligada',
                                key: const ValueKey('sync.situacao'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinhaInfo(
                          'Endereço',
                          servidor.enderecos.isEmpty
                              ? '—'
                              : servidor.enderecos.join('  ou  '),
                        ),
                        LinhaInfo('Porta', '${servidor.porta}'),
                        const SizedBox(height: 6),
                        const Text(
                          'Os celulares sincronizam só pelo Wi-Fi do escritório, '
                          'com este programa aberto. Nada passa pela internet: '
                          'os dados vão direto do celular para este computador, '
                          'protegidos por uma chave própria de cada celular.',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoresAquaplin.textoSecundario,
                          ),
                        ),
                        if (!servidor.ligado) ...[
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ref.read(servidorSyncProvider.notifier).ligar(),
                            icon: const Icon(Icons.power_settings_new),
                            label: const Text('Tentar ligar de novo'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Secao(
                    titulo: 'Como conectar o celular do técnico',
                    child: const Text(
                      '1. Instale o aplicativo "AquaPlin Técnico" no celular.\n'
                      '2. Clique em "Conectar um celular" e escolha o técnico.\n'
                      '3. No celular, digite o endereço e o código que '
                      'aparecerem aqui.\n'
                      '4. Pronto: o celular baixa os clientes e o técnico entra '
                      'com o login e a senha dele.',
                      style: TextStyle(height: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Secao(
              titulo: 'Celulares',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      key: const ValueKey('sync.conectar'),
                      onPressed: servidor.ligado
                          ? () => _conectar(context, ref)
                          : null,
                      icon: const Icon(Icons.add_to_home_screen),
                      label: const Text('Conectar um celular'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  lista.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('$e'),
                    data: (ds) => ds.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Nenhum celular conectado ainda.'),
                          )
                        : _TabelaCelulares(
                            itens: ds,
                            aoDesconectar: (d) => _desconectar(context, ref, d),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabelaCelulares extends StatelessWidget {
  const _TabelaCelulares({required this.itens, required this.aoDesconectar});

  final List<DispositivoTecnico> itens;
  final ValueChanged<DispositivoTecnico> aoDesconectar;

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 32,
        dataRowMinHeight: 34,
        dataRowMaxHeight: 40,
        headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
        columns: const [
          DataColumn(label: Text('Celular')),
          DataColumn(label: Text('Técnico')),
          DataColumn(label: Text('Situação')),
          DataColumn(label: Text('Última sincronização')),
          DataColumn(label: Text('')),
        ],
        rows: [
          for (final d in itens)
            DataRow(
              cells: [
                DataCell(Text(d.dispositivo.nome)),
                DataCell(Text(d.tecnicoNome ?? '—')),
                DataCell(
                  Text(
                    d.dispositivo.revogadoEm != null
                        ? 'Desconectado em ${formatarData(d.dispositivo.revogadoEm!)}'
                        : d.aguardando(agora)
                        ? 'Aguardando o código no celular'
                        : 'Conectado',
                    style: TextStyle(
                      color: d.dispositivo.revogadoEm != null
                          ? CoresAquaplin.textoSecundario
                          : d.aguardando(agora)
                          ? CoresAquaplin.alerta
                          : CoresAquaplin.sucesso,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    d.dispositivo.ultimaSincronizacao == null
                        ? '—'
                        : formatarDataHora(d.dispositivo.ultimaSincronizacao!),
                  ),
                ),
                DataCell(
                  d.dispositivo.revogadoEm == null
                      ? TextButton(
                          key: ValueKey(
                            'sync.desconectar.${d.dispositivo.nome}',
                          ),
                          onPressed: () => aoDesconectar(d),
                          child: const Text('Desconectar'),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Escolhe o técnico e mostra o código para digitar no celular.
class DialogoConectarCelular extends ConsumerStatefulWidget {
  const DialogoConectarCelular({super.key});

  @override
  ConsumerState<DialogoConectarCelular> createState() =>
      _DialogoConectarCelularState();
}

class _DialogoConectarCelularState
    extends ConsumerState<DialogoConectarCelular> {
  List<UsuarioRow>? _tecnicos;
  String? _tecnicoId;
  PareamentoIniciado? _pareamento;
  String? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    ref.read(sincronizacaoCentralProvider).tecnicos(_executor).then((t) {
      if (mounted) {
        setState(() {
          _tecnicos = t;
          if (t.length == 1) _tecnicoId = t.single.id;
        });
      }
    });
  }

  Future<void> _gerar() async {
    final id = _tecnicoId;
    if (id == null) {
      setState(() => _erro = 'Escolha o técnico.');
      return;
    }
    try {
      final p = await ref
          .read(sincronizacaoCentralProvider)
          .iniciarPareamento(_executor, id, '');
      setState(() {
        _pareamento = p;
        _erro = null;
      });
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _pareamento;
    final servidor = ref.watch(servidorSyncProvider);
    final tecnicos = _tecnicos;
    return AlertDialog(
      title: const Text('Conectar um celular'),
      content: SizedBox(
        width: 460,
        child: tecnicos == null
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : p == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (tecnicos.isEmpty)
                    const Text(
                      'Nenhum usuário com perfil Técnico. Cadastre o técnico '
                      'em Configurações › Usuários e permissões.',
                    )
                  else
                    DropdownButtonFormField<String>(
                      key: const ValueKey('sync.tecnico'),
                      initialValue: _tecnicoId,
                      decoration: const InputDecoration(
                        labelText: 'Técnico que vai usar o celular',
                      ),
                      items: [
                        for (final t in tecnicos)
                          DropdownMenuItem(value: t.id, child: Text(t.nome)),
                      ],
                      onChanged: (v) => setState(() => _tecnicoId = v),
                    ),
                  if (_erro != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _erro!,
                      style: const TextStyle(color: CoresAquaplin.erro),
                    ),
                  ],
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('No celular, abra o AquaPlin Técnico e digite:'),
                  const SizedBox(height: 12),
                  _Destaque(
                    rotulo: 'Endereço do computador',
                    valor: servidor.enderecos.isEmpty
                        ? '(sem rede)'
                        : servidor.enderecos.first,
                    chave: 'sync.endereco',
                  ),
                  if (servidor.enderecos.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Se não funcionar, tente: '
                        '${servidor.enderecos.skip(1).join(', ')}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  _Destaque(
                    rotulo: 'Código',
                    valor: p.codigo,
                    chave: 'sync.codigo',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'O código vale até ${formatarDataHora(p.expiraEm)} e só '
                    'pode ser usado uma vez.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        if (p == null) ...[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const ValueKey('sync.gerarCodigo'),
            onPressed: tecnicos == null || tecnicos.isEmpty ? null : _gerar,
            child: const Text('Gerar código'),
          ),
        ] else
          FilledButton(
            key: const ValueKey('sync.pronto'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pronto'),
          ),
      ],
    );
  }
}

class _Destaque extends StatelessWidget {
  const _Destaque({
    required this.rotulo,
    required this.valor,
    required this.chave,
  });

  final String rotulo;
  final String valor;
  final String chave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EEF9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rotulo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
                SelectableText(
                  valor,
                  key: ValueKey(chave),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: CoresAquaplin.marinho,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copiar',
            onPressed: () => Clipboard.setData(ClipboardData(text: valor)),
            icon: const Icon(Icons.copy, size: 18),
          ),
        ],
      ),
    );
  }
}
