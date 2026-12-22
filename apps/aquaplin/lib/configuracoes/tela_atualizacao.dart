import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/atualizacao.dart';
import '../dados/banco_local.dart';
import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

/// Situação da chave de acesso do GitHub.
final _temChaveProvider = FutureProvider.autoDispose<bool>(
  (ref) async => await ref.watch(bancoProvider).tokenAtualizacao() != null,
);

/// Configurações > Atualização do sistema: verifica a versão nova no
/// GitHub e instala com um clique (os dados ficam).
class TelaAtualizacao extends ConsumerStatefulWidget {
  const TelaAtualizacao({super.key});

  @override
  ConsumerState<TelaAtualizacao> createState() => _TelaAtualizacaoState();
}

class _TelaAtualizacaoState extends ConsumerState<TelaAtualizacao> {
  final _chave = TextEditingController();
  bool _editandoChave = false;

  @override
  void dispose() {
    _chave.dispose();
    super.dispose();
  }

  Future<void> _salvarChave() async {
    await ref.read(bancoProvider).definirTokenAtualizacao(_chave.text);
    _chave.clear();
    setState(() => _editandoChave = false);
    ref.invalidate(_temChaveProvider);
    await ref.read(atualizacaoPcProvider.notifier).verificar();
  }

  Future<void> _removerChave() async {
    await ref.read(bancoProvider).definirTokenAtualizacao(null);
    ref.invalidate(_temChaveProvider);
  }

  Future<void> _instalar(VersaoPublicada v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Instalar a versão ${v.versao}?'),
        content: const SizedBox(
          width: 440,
          child: Text(
            'O programa vai:\n'
            '1. fazer um backup de segurança;\n'
            '2. baixar a versão nova;\n'
            '3. fechar, instalar e abrir sozinho de novo.\n\n'
            'Seus dados (clientes, serviços, estoque, backups) continuam '
            'no computador. O Windows vai pedir uma confirmação: clique '
            'em "Sim".',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Agora não'),
          ),
          FilledButton.icon(
            key: const ValueKey('atualizacao.confirmar'),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.system_update_alt),
            label: const Text('Atualizar agora'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final sessao = ref.read(sessaoProvider)!;
    await ref
        .read(atualizacaoPcProvider.notifier)
        .baixarEInstalar(sessao.usuarioId);
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(atualizacaoPcProvider);
    final temChave = ref.watch(_temChaveProvider).value;
    final apk = ref.watch(apkNoPcProvider).value;
    final versao = estado.versao;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Atualização do sistema',
        icone: Icons.system_update_alt,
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
                        const LinhaInfo('Versão instalada', 'v$versaoSistema'),
                        LinhaInfo(
                          'Versão mais nova',
                          versao == null
                              ? (estado.verificadoEm == null
                                    ? 'Ainda não verificado'
                                    : 'Nenhuma versão aprovada publicada')
                              : 'v${versao.versao}'
                                    '${versao.publicadaEm == null ? '' : ' (de ${formatarData(versao.publicadaEm!.toLocal())})'}',
                        ),
                        if (estado.verificadoEm != null)
                          LinhaInfo(
                            'Verificado em',
                            formatarDataHora(estado.verificadoEm!),
                          ),
                        const SizedBox(height: 10),
                        _Situacao(estado: estado),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('atualizacao.verificar'),
                              onPressed: estado.ocupado || temChave != true
                                  ? null
                                  : () => ref
                                        .read(atualizacaoPcProvider.notifier)
                                        .verificar(),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Verificar atualização'),
                            ),
                            if (estado.temNova &&
                                versao?.instaladorWindows != null)
                              FilledButton.icon(
                                key: const ValueKey('atualizacao.instalar'),
                                onPressed: estado.ocupado
                                    ? null
                                    : () => _instalar(versao!),
                                icon: const Icon(Icons.system_update_alt),
                                label: Text(
                                  'Baixar e instalar a v${versao!.versao}',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Secao(
                    titulo: 'Celulares dos técnicos',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinhaInfo(
                          'App guardado no PC',
                          apk == null ? 'Nenhum ainda' : 'v${apk.versao}',
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ao verificar a atualização, o computador já baixa '
                          'a versão nova do app do técnico. Quando o técnico '
                          'sincronizar no Wi-Fi do escritório, aparece no '
                          'celular o botão "Atualizar app".',
                          style: TextStyle(
                            fontSize: 12,
                            color: CoresAquaplin.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Secao(
              titulo: 'Chave de acesso do GitHub',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'As versões novas ficam guardadas no GitHub, em uma área '
                    'privada. A chave de acesso (só de leitura) deixa este '
                    'computador baixar essas versões. Ela fica guardada só '
                    'neste computador e não vai para os celulares.',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (temChave == true && !_editandoChave)
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: CoresAquaplin.sucesso,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        const Text('Chave cadastrada.'),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () =>
                              setState(() => _editandoChave = true),
                          child: const Text('Trocar chave'),
                        ),
                        TextButton(
                          onPressed: _removerChave,
                          child: const Text('Remover'),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: TextField(
                              key: const ValueKey('atualizacao.chave'),
                              controller: _chave,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Cole aqui a chave (começa com github_pat_)',
                                isDense: true,
                              ),
                              onSubmitted: (_) => _salvarChave(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          key: const ValueKey('atualizacao.salvarChave'),
                          onPressed: _salvarChave,
                          child: const Text('Salvar e verificar'),
                        ),
                        if (_editandoChave)
                          TextButton(
                            onPressed: () =>
                                setState(() => _editandoChave = false),
                            child: const Text('Cancelar'),
                          ),
                      ],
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

class _Situacao extends ConsumerWidget {
  const _Situacao({required this.estado});

  final EstadoAtualizacaoPc estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (estado.ocupado) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(estado.mensagem ?? 'Aguarde…'),
          const SizedBox(height: 6),
          SizedBox(
            width: 360,
            child: LinearProgressIndicator(value: estado.progresso),
          ),
          if (estado.etapa == EtapaAtualizacao.instalando)
            TextButton(
              onPressed: () =>
                  ref.read(atualizacaoPcProvider.notifier).cancelarInstalacao(),
              child: const Text('O instalador não abriu'),
            ),
        ],
      );
    }
    if (estado.erro case final erro?) {
      return _Aviso(
        icone: Icons.error_outline,
        cor: CoresAquaplin.erro,
        texto: erro,
      );
    }
    if (estado.verificadoEm == null) return const SizedBox.shrink();
    if (estado.temNova) {
      return _Aviso(
        icone: Icons.new_releases_outlined,
        cor: CoresAquaplin.alerta,
        texto: 'Há uma versão nova: v${estado.versao!.versao}.',
      );
    }
    return const _Aviso(
      icone: Icons.check_circle_outline,
      cor: CoresAquaplin.sucesso,
      texto: 'Você já está na versão mais nova.',
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.icone, required this.cor, required this.texto});

  final IconData icone;
  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, color: cor, size: 20),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            key: const ValueKey('atualizacao.situacao'),
            style: TextStyle(color: cor, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
