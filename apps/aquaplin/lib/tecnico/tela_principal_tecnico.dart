import 'dart:async';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/atualizacao.dart';
import '../dados/banco_local.dart' show bancoCifradoProvider;
import '../dados/servicos.dart';
import '../agua/agua.dart' show medirAgua;
import '../dados/sincronizacao.dart';
import '../servicos/servicos_cliente.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import 'agenda_tecnico.dart';
import 'cliente_tecnico.dart';
import 'despesas_tecnico.dart';

String _fotos(int n) => n == 0
    ? ''
    : n == 1
    ? ' 1 foto da agenda baixada.'
    : ' $n fotos da agenda baixadas.';

/// Fotos do escritório guardadas no celular: espaço usado e a opção de
/// baixar sozinho as fotos dos clientes da agenda de hoje e amanhã.
Future<void> mostrarFotosDoEscritorio(BuildContext context, WidgetRef ref) =>
    showDialog<void>(
      context: context,
      builder: (_) => _DialogoFotosEscritorio(
        cliente: ref.read(clienteSincronizacaoProvider),
      ),
    );

class _DialogoFotosEscritorio extends StatefulWidget {
  const _DialogoFotosEscritorio({required this.cliente});

  final ClienteSincronizacao cliente;

  @override
  State<_DialogoFotosEscritorio> createState() =>
      _DialogoFotosEscritorioState();
}

class _DialogoFotosEscritorioState extends State<_DialogoFotosEscritorio> {
  bool? _ligado;
  int _bytes = 0;

  @override
  void initState() {
    super.initState();
    () async {
      final ligado = await widget.cliente.fotosDaAgendaLigado();
      final bytes = await widget.cliente.espacoFotosBaixadas();
      if (mounted) {
        setState(() {
          _ligado = ligado;
          _bytes = bytes;
        });
      }
    }();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Fotos do escritório'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            key: const ValueKey('cel.fotosAgenda'),
            contentPadding: EdgeInsets.zero,
            value: _ligado ?? true,
            title: const Text('Baixar fotos dos clientes da agenda'),
            subtitle: const Text(
              'Ao sincronizar, já traz as fotos dos clientes de hoje e '
              'amanhã.',
            ),
            onChanged: _ligado == null
                ? null
                : (v) async {
                    await widget.cliente.definirFotosDaAgenda(v);
                    if (mounted) setState(() => _ligado = v);
                  },
          ),
          const SizedBox(height: 8),
          Text(
            'Guardadas no celular: ${formatarTamanho(_bytes)} de '
            '${limiteFotosBaixadas ~/ (1024 * 1024)} MB. Quando passa do '
            'limite, o celular apaga as que você abriu há mais tempo (no '
            'computador nada é apagado).',
            key: const ValueKey('cel.fotosEspaco'),
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

/// Envia o que foi feito no celular e baixa os dados do PC.
Future<void> sincronizarAgora(BuildContext context, WidgetRef ref) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final cliente = ref.read(clienteSincronizacaoProvider);
  try {
    final r = await cliente.sincronizar();
    _recarregarTudo(ref);
    // Aproveita a conexão com o PC para ver se há app novo.
    unawaited(ref.read(atualizacaoCelularProvider.notifier).verificar());
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(
          r.rejeitadas.isNotEmpty
              ? 'Sincronizado, mas ${r.rejeitadas.length} registro(s) foram '
                    'recusados pelo computador. Veja na tela inicial.'
              : r.pendentes > 0
              ? 'Sincronizado em parte: ${r.pendentes} registro(s) ainda '
                    'aguardam envio. Tente de novo.'
              : r.enviadas == 0
              ? 'Dados atualizados.${_fotos(r.fotosBaixadas)}'
              : 'Pronto! ${r.confirmadas} registro(s) enviados ao '
                    'escritório.${_fotos(r.fotosBaixadas)}',
        ),
        backgroundColor: r.rejeitadas.isNotEmpty ? CoresAquaplin.alerta : null,
      ),
    );
  } on FalhaSincronizacao catch (e) {
    if (e.revogado) {
      await cliente.desconectar();
      await ref.read(sessaoProvider.notifier).sair();
      _recarregarTudo(ref);
    }
    mensageiro.showSnackBar(
      SnackBar(content: Text(e.mensagem), backgroundColor: CoresAquaplin.erro),
    );
  }
}

void _recarregarTudo(WidgetRef ref) {
  ref.read(versaoCelularProvider.notifier).alterou();
  ref.read(versaoClientesProvider.notifier).alterou();
  ref.read(versaoEstoqueProvider.notifier).alterou();
  ref.read(versaoAgendaProvider.notifier).alterou();
}

/// Clientes que já têm serviço registrado hoje (rota do dia).
final atendidosHojeProvider = FutureProvider.autoDispose<Set<String>>((ref) {
  ref.watch(versaoClientesProvider);
  ref.watch(versaoCelularProvider);
  final sessao = ref.watch(sessaoProvider);
  if (sessao == null) return const <String>{};
  return ref
      .watch(servicoAtendimentosProvider)
      .atendidosNoDia(sessao.usuarioId, DateTime.now());
});

/// Tela inicial do técnico: sincronização e lista de clientes.
class TelaPrincipalTecnico extends ConsumerStatefulWidget {
  const TelaPrincipalTecnico({super.key});

  @override
  ConsumerState<TelaPrincipalTecnico> createState() =>
      _TelaPrincipalTecnicoState();
}

class _TelaPrincipalTecnicoState extends ConsumerState<TelaPrincipalTecnico> {
  final _busca = TextEditingController();
  String _texto = '';
  bool _soHoje = false;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  /// Botão "Atendido" da rota do dia: abre o registro já preenchido com o
  /// último serviço do cliente; é só conferir e salvar.
  Future<void> _marcarAtendido(String clienteId, {ItemAgenda? visita}) async {
    final r = await showDialog<ResultadoServico>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoServico(
        clienteId: clienteId,
        natureza: NaturezaServico.rotina,
        repetirUltimo: true,
        visita: visita,
        aoMedirAgua: (id) async {
          if (await medirAgua(context, clienteId: clienteId, servicoId: id)) {
            _recarregarTudo(ref);
          }
        },
      ),
    );
    if (r == null || !mounted) return;
    _recarregarTudo(ref);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          r.pendencias > 0
              ? 'Atendimento guardado. Algum produto passou do saldo: o '
                    'escritório vai conferir.'
              : 'Atendimento guardado no celular. Sincronize no escritório.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    ref.watch(versaoClientesProvider);
    final hoje = DiaSemana.daData(DateTime.now());
    final atendidos = ref.watch(atendidosHojeProvider).value ?? const {};
    final podeRegistrar = sessao.pode(P.servicosRegistrar);
    final clientes = ref
        .watch(servicoClientesProvider)
        .pesquisar(
          sessao.usuarioId,
          FiltroClientes(
            texto: _texto,
            limite: 200,
            data: _soHoje ? DateTime.now() : null,
          ),
        );
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      appBar: AppBar(
        backgroundColor: CoresAquaplin.marinho,
        foregroundColor: Colors.white,
        title: Image.asset('assets/marca/logo_branco.png', height: 26),
        actions: [
          PopupMenuButton<String>(
            key: const ValueKey('cel.menu'),
            icon: const Icon(Icons.more_vert),
            onSelected: (v) async {
              if (v == 'sair') await ref.read(sessaoProvider.notifier).sair();
              if (v == 'fotos' && context.mounted) {
                await mostrarFotosDoEscritorio(context, ref);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Text('${sessao.nome} · v$versaoSistema'),
              ),
              if (ref.read(bancoCifradoProvider))
                const PopupMenuItem(
                  key: ValueKey('cel.protegido'),
                  enabled: false,
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline, size: 18),
                      SizedBox(width: 8),
                      Text('Dados do celular protegidos'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                key: ValueKey('cel.menuFotos'),
                value: 'fotos',
                child: Text('Fotos do escritório'),
              ),
              const PopupMenuItem(
                key: ValueKey('cel.sair'),
                value: 'sair',
                child: Text('Sair'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const CartaoSincronizacao(),
            for (final aviso in ref.watch(avisosProvider))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Card(
                  key: const ValueKey('cel.aviso'),
                  color: CoresAquaplin.alerta.withValues(alpha: 0.12),
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(
                      Icons.info_outline,
                      color: CoresAquaplin.alerta,
                    ),
                    title: Text(aviso),
                    trailing: TextButton(
                      onPressed: () =>
                          ref.read(avisosProvider.notifier).limpar(),
                      child: const Text('OK'),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            AgendaDeHoje(
              aoConcluir: (v) => _marcarAtendido(v.cliente.id, visita: v),
            ),
            if (sessao.pode(P.despesasProprias)) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('cel.despesas'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TelaMinhasDespesas(),
                  ),
                ),
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Minhas despesas (lançar gasto)'),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('cel.busca'),
              controller: _busca,
              onChanged: (t) => setState(() => _texto = t),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Procurar cliente (nome, código, telefone…)',
                filled: true,
                fillColor: Colors.white,
                suffixIcon: _texto.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busca.clear();
                          setState(() => _texto = '');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                key: const ValueKey('cel.soHoje'),
                avatar: const Icon(Icons.today, size: 18),
                label: Text('Atendimento de hoje (${hoje.nome})'),
                selected: _soHoje,
                onSelected: (v) => setState(() => _soHoje = v),
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<PaginaClientes>(
              future: clientes,
              builder: (context, snap) {
                final pagina = snap.data;
                if (pagina == null) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (pagina.itens.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _soHoje
                          ? 'Nenhum cliente marcado para ${hoje.nome.toLowerCase()}. '
                                'Os dias de atendimento são definidos no '
                                'escritório, na ficha do cliente.'
                          : 'Nenhum cliente encontrado. Os clientes são '
                                'cadastrados no escritório e chegam aqui ao '
                                'sincronizar.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final c in pagina.itens) ...[
                        ListTile(
                          key: ValueKey('cel.cliente.${c.cliente.nome}'),
                          leading: CircleAvatar(
                            backgroundColor: CoresAquaplin.claro,
                            foregroundColor: CoresAquaplin.marinho,
                            child: Text(
                              c.cliente.nome.characters.first.toUpperCase(),
                            ),
                          ),
                          title: Text(c.cliente.nome),
                          subtitle: Text(
                            [
                              c.codigo,
                              if (c.endereco case final e?)
                                [
                                  e.bairro,
                                  e.cidade,
                                ].whereType<String>().join(', '),
                              if (c.diasAtendimento.isNotEmpty)
                                DiaSemana.descrever(c.diasAtendimento),
                            ].where((t) => t.isNotEmpty).join(' · '),
                          ),
                          trailing: atendidos.contains(c.id)
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: CoresAquaplin.sucesso,
                                      size: 20,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Atendido',
                                      style: TextStyle(
                                        color: CoresAquaplin.sucesso,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : _soHoje && podeRegistrar && !c.arquivado
                              ? FilledButton.tonal(
                                  key: ValueKey(
                                    'cel.atendido.${c.cliente.nome}',
                                  ),
                                  onPressed: () => _marcarAtendido(c.id),
                                  child: const Text('Atendido'),
                                )
                              : const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TelaClienteTecnico(clienteId: c.id),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Situação da sincronização e botão grande "Sincronizar".
class CartaoSincronizacao extends ConsumerStatefulWidget {
  const CartaoSincronizacao({super.key});

  @override
  ConsumerState<CartaoSincronizacao> createState() =>
      _CartaoSincronizacaoState();
}

class _CartaoSincronizacaoState extends ConsumerState<CartaoSincronizacao> {
  bool _sincronizando = false;

  Future<void> _sincronizar() async {
    setState(() => _sincronizando = true);
    try {
      await sincronizarAgora(context, ref);
    } finally {
      if (mounted) setState(() => _sincronizando = false);
    }
  }

  Future<void> _verRecusados() async {
    final lista = await ref
        .read(clienteSincronizacaoProvider)
        .fila
        .rejeitadas();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Registros recusados'),
        content: SizedBox(
          width: 400,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                'O computador não aceitou estes registros. Eles não estão '
                'no escritório: avise o administrador.',
              ),
              const SizedBox(height: 8),
              for (final f in lista)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.block, color: CoresAquaplin.erro),
                  title: Text(_nomeOperacao(f.tipo)),
                  subtitle: Text(
                    '${formatarDataHora(f.criadaEm)} · ${f.erro ?? ''}',
                  ),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(estadoCelularProvider).value;
    final pendentes = estado?.pendentes ?? 0;
    final ultima = estado?.ultima;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  pendentes == 0 ? Icons.cloud_done : Icons.cloud_upload,
                  color: pendentes == 0
                      ? CoresAquaplin.sucesso
                      : CoresAquaplin.alerta,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    pendentes == 0
                        ? 'Tudo enviado ao escritório'
                        : '$pendentes registro(s) aguardando envio',
                    key: const ValueKey('cel.pendentes'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              ultima == null
                  ? 'Ainda não sincronizado.'
                  : 'Última sincronização: ${formatarDataHora(ultima)}',
              style: const TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
            if ((estado?.rejeitadas ?? 0) > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('cel.recusados'),
                  onPressed: _verRecusados,
                  icon: const Icon(
                    Icons.warning_amber,
                    color: CoresAquaplin.erro,
                    size: 18,
                  ),
                  label: Text(
                    '${estado!.rejeitadas} registro(s) recusado(s)',
                    style: const TextStyle(color: CoresAquaplin.erro),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                key: const ValueKey('cel.sincronizar'),
                onPressed: _sincronizando ? null : _sincronizar,
                icon: _sincronizando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  _sincronizando ? 'Sincronizando…' : 'Sincronizar',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const _AvisoAtualizacaoApp(),
            const SizedBox(height: 6),
            const Text(
              'Use no Wi-Fi do escritório, com o programa aberto no '
              'computador. Sem rede, continue trabalhando: tudo fica guardado '
              'no celular.',
              style: TextStyle(
                fontSize: 11,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _nomeOperacao(String tipo) => switch (tipo) {
  TipoOperacao.registrarServico => 'Serviço registrado',
  TipoOperacao.situacaoServico => 'Mudança de situação de serviço',
  TipoOperacao.registrarManutencao => 'Manutenção de equipamento',
  TipoOperacao.saidaEstoque => 'Aplicação de produto',
  TipoOperacao.adicionarAnexo => 'Foto',
  _ => tipo,
};

/// Aparece quando o PC tem uma versão mais nova do app do técnico.
class _AvisoAtualizacaoApp extends ConsumerWidget {
  const _AvisoAtualizacaoApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(atualizacaoCelularProvider);
    final nova = e.disponivel;
    if (nova == null) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('cel.atualizacao'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CoresAquaplin.claro.withValues(alpha: 0.35),
        border: Border.all(color: CoresAquaplin.marinho),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.system_update, color: CoresAquaplin.marinho),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Nova versão do app: v${nova.versao} '
                  '(você tem a v$versaoSistema)',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (e.baixando) ...[
            const SizedBox(height: 8),
            const Text('Baixando do computador…'),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: e.progresso),
          ] else ...[
            if (e.erro case final erro?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  erro,
                  style: const TextStyle(color: CoresAquaplin.erro),
                ),
              ),
            if (e.aviso case final aviso?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(aviso),
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: FilledButton.icon(
                key: const ValueKey('cel.atualizarApp'),
                onPressed: () => ref
                    .read(atualizacaoCelularProvider.notifier)
                    .baixarEInstalar(),
                icon: const Icon(Icons.download),
                label: const Text('Atualizar app'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
