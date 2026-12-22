import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../estoque/avisos_reposicao.dart';
import '../acesso/portao_acesso.dart';
import '../agenda/tela_agenda.dart';
import '../clientes/tela_clientes.dart';
import '../configuracoes/tela_atualizacao.dart';
import '../configuracoes/tela_backup.dart';
import '../configuracoes/tela_sincronizacao.dart';
import '../configuracoes/tela_usuarios.dart';
import '../dados/atualizacao.dart';
import '../dados/banco_local.dart';
import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../estoque/tela_pendencias.dart';
import '../financeiro/tela_cadastros_financeiros.dart';
import '../financeiro/tela_cartoes.dart';
import '../financeiro/tela_conciliacao.dart';
import '../financeiro/tela_extratos.dart';
import '../estoque/tela_estoque_empresa.dart';
import '../orcamentos/pagina_orcamentos.dart';
import '../financeiro/tela_fornecedores.dart';
import '../financeiro/tela_lancamentos.dart';
import '../financeiro/tela_faturas_clientes.dart';
import '../financeiro/tela_painel_financeiro.dart';
import '../relatorios/tela_relatorios.dart';
import '../relatorios/tela_relatorios_financeiros.dart';
import '../produtos/tela_importacao_produtos.dart';
import '../produtos/tela_produtos.dart';
import '../plataforma.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/rolagem.dart';
import 'estado_shell.dart';
import 'pagina_ajuda.dart';
import 'pagina_inicio.dart';
import 'pagina_sobre.dart';

/// Janela principal da central (Windows), no layout aprovado:
/// barra de título, barra de menus, barra lateral (sem a foto da piscina),
/// área de trabalho e barra de status.
/// Foco da pesquisa rápida da barra lateral (atalhos F3 e Ctrl+F).
final _focarPesquisa = FocusNode(debugLabel: 'pesquisaRapida');

class JanelaPrincipal extends ConsumerWidget {
  const JanelaPrincipal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pagina = ref.watch(paginaAtivaProvider);
    final sessao = ref.watch(sessaoProvider);
    return CallbackShortcuts(
      bindings: {
        // F1: ajuda do App Sistema, no assunto da tela aberta.
        const SingleActivator(LogicalKeyboardKey.f1): () => abrirAjuda(ref),
        // F2: cadastrar cliente novo.
        if (sessao?.pode(P.clientesEditar) ?? false)
          const SingleActivator(LogicalKeyboardKey.f2): () {
            ref.read(paginaAtivaProvider.notifier).abrir(Paginas.clientes);
            ref.read(paginaAtivaProvider.notifier).abrirCliente(novoCliente);
          },
        // F3 ou Ctrl+F: pesquisa rápida de clientes.
        const SingleActivator(LogicalKeyboardKey.f3):
            _focarPesquisa.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _focarPesquisa.requestFocus,
        // F4: lista de clientes.
        const SingleActivator(LogicalKeyboardKey.f4): () =>
            ref.read(paginaAtivaProvider.notifier).abrir(Paginas.clientes),
      },
      child: FocusScope(autofocus: true, child: _scaffold(pagina)),
    );
  }

  Widget _scaffold(String pagina) {
    return Scaffold(
      body: Column(
        children: [
          const BarraTitulo(),
          const BarraMenus(),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BarraLateral(),
                Expanded(
                  child: ColoredBox(
                    color: CoresAquaplin.fundo,
                    child: switch (pagina) {
                      Paginas.sobre => const PaginaSobre(),
                      Paginas.ajudaApp => const PaginaAjuda(),
                      Paginas.clientes => const TelaClientes(),
                      Paginas.historico => const TelaClientes(historico: true),
                      Paginas.usuarios => const TelaUsuarios(),
                      Paginas.backup => const TelaBackup(),
                      Paginas.sincronizacao => const TelaSincronizacao(),
                      Paginas.atualizacao => const TelaAtualizacao(),
                      Paginas.produtos => const TelaProdutos(),
                      Paginas.importarProdutos =>
                        const TelaImportacaoProdutos(),
                      Paginas.relatoriosConsumo =>
                        const TelaRelatoriosConsumo(),
                      Paginas.pendenciasEstoque =>
                        const TelaPendenciasEstoque(),
                      Paginas.financeiroPainel => const TelaPainelFinanceiro(),
                      Paginas.relatoriosFinanceiro =>
                        const TelaRelatoriosFinanceiros(),
                      Paginas.financeiroLancamentos => const TelaLancamentos(),
                      Paginas.financeiroMensalidades =>
                        const TelaFaturasClientes(),
                      Paginas.fornecedores => const TelaFornecedores(),
                      Paginas.financeiroCartoes => const TelaCartoes(),
                      Paginas.financeiroExtratos => const TelaExtratos(),
                      Paginas.financeiroConciliacao => const TelaConciliacao(),
                      Paginas.estoqueEmpresa => const TelaEstoqueEmpresa(),
                      Paginas.agenda => const TelaAgenda(),
                      Paginas.orcamentos => const PaginaOrcamentos(),
                      Paginas.financeiroCadastros =>
                        const TelaCadastrosFinanceiros(),
                      _ => const PaginaInicio(),
                    },
                  ),
                ),
              ],
            ),
          ),
          const BarraStatus(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Barra de título
// ---------------------------------------------------------------------------

class BarraTitulo extends StatelessWidget {
  const BarraTitulo({super.key});

  @override
  Widget build(BuildContext context) {
    final conteudo = Container(
      height: 40,
      decoration: const BoxDecoration(gradient: CoresAquaplin.degradeCabecalho),
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          Image.asset('assets/marca/logo_branco.png', height: 26),
          const SizedBox(width: 10),
          const Text(
            'SISTEMAS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              fontSize: 15,
            ),
          ),
          const Expanded(
            child: Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Cuidando da sua piscina ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: 'o ano todo!'),
                  ],
                ),
                style: TextStyle(
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (ehDesktop) const _BotoesJanela(),
        ],
      ),
    );
    return ehDesktop ? DragToMoveArea(child: conteudo) : conteudo;
  }
}

class _BotoesJanela extends StatelessWidget {
  const _BotoesJanela();

  @override
  Widget build(BuildContext context) {
    Widget botao(
      IconData icone,
      String dica,
      VoidCallback acao, {
      bool fechar = false,
    }) => Tooltip(
      message: dica,
      child: InkWell(
        onTap: acao,
        hoverColor: fechar ? const Color(0xFFE81123) : Colors.white24,
        child: SizedBox(
          width: 46,
          height: 40,
          child: Icon(icone, color: Colors.white, size: 18),
        ),
      ),
    );

    return Row(
      children: [
        botao(Icons.minimize, 'Minimizar', windowManager.minimize),
        botao(Icons.crop_square, 'Maximizar/Restaurar', () async {
          if (await windowManager.isMaximized()) {
            await windowManager.unmaximize();
          } else {
            await windowManager.maximize();
          }
        }),
        botao(Icons.close, 'Fechar', windowManager.close, fechar: true),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Barra de menus (montada a partir do registro de módulos)
// ---------------------------------------------------------------------------

IconData iconeModulo(String codigo) => switch (codigo) {
  'cadastro' => Icons.groups_rounded,
  'produtos' => Icons.inventory_2_outlined,
  'financeiro' => Icons.account_balance_wallet_outlined,
  'agenda' => Icons.calendar_month,
  'relatorios' => Icons.bar_chart_rounded,
  'configuracoes' => Icons.settings_outlined,
  _ => Icons.extension_outlined,
};

class BarraMenus extends ConsumerWidget {
  const BarraMenus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 38,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF4F8FD), Color(0xFFDCE7F5)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          // Rola na horizontal se a janela ficar estreita para os menus.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _BotaoInicio(),
                  for (final modulo in modulosDoMenu)
                    if (_itensVisiveis(modulo, ref).isNotEmpty)
                      _MenuModulo(
                        modulo: modulo,
                        itens: _itensVisiveis(modulo, ref),
                      ),
                  const _MenuAjuda(),
                ],
              ),
            ),
          ),
          const _Notificacoes(),
        ],
      ),
    );
  }
}

class _BotaoInicio extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ativo = ref.watch(paginaAtivaProvider) == Paginas.inicio;
    return _BotaoBarra(
      icone: Icons.home_outlined,
      rotulo: 'Início',
      ativo: ativo,
      onPressed: () =>
          ref.read(paginaAtivaProvider.notifier).abrir(Paginas.inicio),
    );
  }
}

class _BotaoBarra extends StatelessWidget {
  const _BotaoBarra({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.onPressed,
    this.ativo = false,
    this.seta = false,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback onPressed;
  final bool ativo;
  final bool seta;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? Colors.white : CoresAquaplin.marinho;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Material(
        color: ativo ? CoresAquaplin.marinho : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Row(
              children: [
                Icon(icone, size: 18, color: cor),
                const SizedBox(width: 4),
                Text(
                  rotulo,
                  style: TextStyle(
                    color: cor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (seta) Icon(Icons.arrow_drop_down, size: 18, color: cor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Itens de menu que o usuário conectado tem permissão de ver.
List<ItemMenu> _itensVisiveis(DescritorModulo modulo, WidgetRef ref) {
  final sessao = ref.watch(sessaoProvider);
  return [
    for (final item in modulo.itens)
      if (sessao == null || sessao.pode(item.permissao)) item,
  ];
}

class _MenuModulo extends ConsumerWidget {
  const _MenuModulo({required this.modulo, required this.itens});

  final DescritorModulo modulo;
  final List<ItemMenu> itens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuAnchor(
      alignmentOffset: const Offset(2, 0),
      menuChildren: [
        for (final item in itens)
          MenuItemButton(
            key: ValueKey('menu.${item.codigo}'),
            leadingIcon: const Icon(Icons.chevron_right, size: 16),
            onPressed: item.situacao == SituacaoModulo.disponivel
                ? () =>
                      ref.read(paginaAtivaProvider.notifier).abrir(item.codigo)
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.rotulo),
                if (item.situacao != SituacaoModulo.disponivel &&
                    item.entregaPrevista != null) ...[
                  const SizedBox(width: 12),
                  _Etiqueta('Entrega ${item.entregaPrevista}'),
                ],
              ],
            ),
          ),
      ],
      builder: (context, controle, _) => _BotaoBarra(
        key: ValueKey('menu.${modulo.codigo}'),
        icone: iconeModulo(modulo.codigo),
        rotulo: modulo.nome,
        ativo: controle.isOpen,
        seta: true,
        onPressed: () => controle.isOpen ? controle.close() : controle.open(),
      ),
    );
  }
}

class _MenuAjuda extends ConsumerWidget {
  const _MenuAjuda();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const ValueKey('menu.ajuda.app'),
          leadingIcon: const Icon(Icons.menu_book_outlined, size: 16),
          trailingIcon: const Text(
            'F1',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          ),
          onPressed: () => abrirAjuda(ref),
          child: const Text('App Sistema (como usar cada tela)'),
        ),
        MenuItemButton(
          key: const ValueKey('menu.ajuda.sobre'),
          leadingIcon: const Icon(Icons.info_outline, size: 16),
          onPressed: () =>
              ref.read(paginaAtivaProvider.notifier).abrir(Paginas.sobre),
          child: const Text('Sobre o AquaPlin Sistemas'),
        ),
        MenuItemButton(
          key: const ValueKey('menu.ajuda.atalhos'),
          leadingIcon: const Icon(Icons.keyboard_outlined, size: 16),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Atalhos do teclado'),
              content: const SizedBox(
                width: 380,
                child: Text(
                  'F1 — ajuda da tela aberta (App Sistema)\n'
                  'F2 — cadastrar cliente novo\n'
                  'F3 ou Ctrl+F — pesquisar cliente\n'
                  'F4 — lista de clientes\n'
                  'F7 / F8 — lançar receita / despesa (telas do Financeiro)\n'
                  'Ctrl+S — salvar o cadastro do cliente\n'
                  'Enter — passar para o próximo campo\n'
                  'Tab / Shift+Tab — próximo / campo anterior',
                ),
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Fechar'),
                ),
              ],
            ),
          ),
          child: const Text('Atalhos do teclado'),
        ),
        if (ref.watch(sessaoProvider)?.pode(P.configuracoesGerais) ?? false)
          MenuItemButton(
            key: const ValueKey('menu.ajuda.atualizacao'),
            leadingIcon: const Icon(Icons.system_update_alt, size: 16),
            onPressed: () => ref
                .read(paginaAtivaProvider.notifier)
                .abrir(Paginas.atualizacao),
            child: const Text('Verificar atualização'),
          ),
      ],
      builder: (context, controle, _) => _BotaoBarra(
        key: const ValueKey('menu.ajuda'),
        icone: Icons.help_outline,
        rotulo: 'Ajuda',
        ativo: controle.isOpen,
        seta: true,
        onPressed: () => controle.isOpen ? controle.close() : controle.open(),
      ),
    );
  }
}

class _Notificacoes extends ConsumerWidget {
  const _Notificacoes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pendências de estoque e conflitos de sincronização entram aqui nas
    // Entregas 7 e 10.
    final avisos = ref.watch(avisosProvider);
    final sessao = ref.watch(sessaoProvider);
    final aEncerrar =
        ref.watch(contagemClientesProvider).value?.temporariosAEncerrar ?? 0;
    final temporada =
        aEncerrar > 0 && (sessao?.pode(P.clientesArquivar) ?? false);
    final novaVersao =
        (sessao?.pode(P.configuracoesGerais) ?? false) &&
        ref.watch(atualizacaoPcProvider).temNova;
    final reposicao =
        ref.watch(avisosReposicaoAbertosProvider).value ?? const [];
    final total =
        avisos.length +
        (temporada ? 1 : 0) +
        (novaVersao ? 1 : 0) +
        (reposicao.isEmpty ? 0 : 1);
    return MenuAnchor(
      menuChildren: [
        if (reposicao.isNotEmpty)
          MenuItemButton(
            key: const ValueKey('notificacoes.reposicao'),
            leadingIcon: const Icon(
              Icons.inventory_2_outlined,
              color: CoresAquaplin.alerta,
            ),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const DialogoAvisosReposicao(),
            ),
            child: SizedBox(
              width: 330,
              child: Text(
                reposicao.length == 1
                    ? 'O técnico avisou: ${reposicao.single.produtoNome} '
                          'acabando na casa de ${reposicao.single.clienteNome}.'
                    : '${reposicao.length} avisos de produto acabando na '
                          'casa dos clientes.',
              ),
            ),
          ),
        if (temporada)
          MenuItemButton(
            key: const ValueKey('notificacoes.temporada'),
            leadingIcon: const Icon(
              Icons.event_busy,
              color: CoresAquaplin.alerta,
            ),
            onPressed: () =>
                ref.read(paginaAtivaProvider.notifier).abrir(Paginas.clientes),
            child: SizedBox(
              width: 330,
              child: Text(
                'Fim da temporada: $aEncerrar cliente(s) temporário(s) '
                'aguardam sua confirmação para arquivar.',
              ),
            ),
          ),
        if (novaVersao)
          MenuItemButton(
            key: const ValueKey('notificacoes.atualizacao'),
            leadingIcon: const Icon(
              Icons.system_update_alt,
              color: CoresAquaplin.marinho,
            ),
            onPressed: () => ref
                .read(paginaAtivaProvider.notifier)
                .abrir(Paginas.atualizacao),
            child: SizedBox(
              width: 330,
              child: Text(
                'Nova versão disponível: '
                'v${ref.watch(atualizacaoPcProvider).versao!.versao}. '
                'Clique para atualizar.',
              ),
            ),
          ),
        if (total == 0)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Nenhuma notificação.'),
          )
        else if (avisos.isNotEmpty) ...[
          for (final a in avisos)
            Container(
              width: 380,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: CoresAquaplin.alerta),
                  const SizedBox(width: 8),
                  Expanded(child: Text(a)),
                ],
              ),
            ),
          MenuItemButton(
            onPressed: () => ref.read(avisosProvider.notifier).limpar(),
            child: const Text('Limpar notificações'),
          ),
        ],
      ],
      builder: (context, controle, _) => IconButton(
        key: const ValueKey('notificacoes'),
        tooltip: 'Notificações',
        icon: Badge(
          isLabelVisible: total > 0,
          label: Text('$total'),
          child: const Icon(
            Icons.notifications_none,
            color: CoresAquaplin.marinho,
          ),
        ),
        onPressed: () => controle.isOpen ? controle.close() : controle.open(),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: CoresAquaplin.fundoLateral,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 11,
        color: CoresAquaplin.textoSecundario,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Usuário conectado
// ---------------------------------------------------------------------------

class _CartaoUsuario extends ConsumerWidget {
  const _CartaoUsuario();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessao = ref.watch(sessaoProvider);
    if (sessao == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: CoresAquaplin.marinho,
                child: Text(
                  sessao.nome.trim().isEmpty
                      ? '?'
                      : sessao.nome.trim()[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sessao.nome,
                      key: const ValueKey('usuario.nome'),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: CoresAquaplin.marinho,
                      ),
                    ),
                    Text(
                      sessao.perfil.nome,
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
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              TextButton(
                onPressed: () => mostrarDialogoTrocaSenha(context),
                child: const Text(
                  'Alterar senha',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              TextButton(
                key: const ValueKey('usuario.sair'),
                onPressed: () {
                  ref.read(paginaAtivaProvider.notifier).abrir(Paginas.inicio);
                  ref.read(sessaoProvider.notifier).sair();
                },
                child: const Text(
                  'Trocar usuário',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Barra lateral (sem a foto da piscina, para ganhar espaço)
// ---------------------------------------------------------------------------

class BarraLateral extends ConsumerWidget {
  const BarraLateral({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 232,
      decoration: const BoxDecoration(
        color: CoresAquaplin.fundoLateral,
        border: Border(right: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Image.asset('assets/marca/logo_azul.png', height: 46),
          ),
          const _PesquisaRapida(),
          const SizedBox(height: 10),
          // Parte rolável: em telas baixas, nada fica cortado.
          Expanded(
            child: ScrollConfiguration(
              behavior: const ComportamentoRolagem(reservarEspaco: false),
              child: ListView(
                padding: EdgeInsets.zero,
                children: const [
                  _ResultadosPesquisa(),
                  _CartaoClientesAtivos(),
                ],
              ),
            ),
          ),
          const _CartaoUsuario(),
          const _CartaoSincronizacao(),
          const _RodapeLateral(),
        ],
      ),
    );
  }
}

/// Situação da sincronização com os celulares dos técnicos.
class _CartaoSincronizacao extends ConsumerWidget {
  const _CartaoSincronizacao();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servidor = ref.watch(servidorSyncProvider);
    final resumo = ref.watch(resumoSyncPcProvider).value;
    final n = resumo?.conectados ?? 0;
    final ultima = resumo?.ultima;
    return _CartaoLateral(
      icone: servidor.ligado ? Icons.sync : Icons.sync_disabled,
      titulo: 'Sincronização',
      valor: !servidor.ligado
          ? 'Desligada'
          : n == 0
          ? 'Nenhum celular'
          : n == 1
          ? '1 celular conectado'
          : '$n celulares conectados',
      detalhe: ultima == null
          ? 'Wi-Fi do escritório'
          : 'Última: ${formatarDataHora(ultima)}',
      pequeno: true,
    );
  }
}

class _CartaoLateral extends StatelessWidget {
  const _CartaoLateral({
    super.key,
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.detalhe,
    this.pequeno = false,
  });

  final IconData icone;
  final String titulo;
  final String valor;
  final String detalhe;
  final bool pequeno;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(icone, color: CoresAquaplin.marinho, size: pequeno ? 20 : 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: pequeno ? 13 : 22,
                    fontWeight: FontWeight.w700,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                Text(
                  detalhe,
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
    );
  }
}

class _RodapeLateral extends ConsumerWidget {
  const _RodapeLateral();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(infoBancoProvider);
    final ok = info.hasValue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.circle,
            size: 10,
            color: info.hasError
                ? CoresAquaplin.erro
                : ok
                ? CoresAquaplin.sucesso
                : CoresAquaplin.alerta,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              info.hasError
                  ? 'Banco com erro'
                  : ok
                  ? 'Banco de dados OK'
                  : 'Abrindo banco…',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const Text(
            'v$versaoSistema',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Barra de status
// ---------------------------------------------------------------------------

class BarraStatus extends ConsumerWidget {
  const BarraStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const estilo = TextStyle(fontSize: 12, color: Colors.white);
    final ultima = ref.watch(resumoSyncPcProvider).value?.ultima;
    return Container(
      height: 24,
      color: CoresAquaplin.marinho,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Text('Pronto', style: estilo),
          const Spacer(),
          Text(
            'Última sincronização: '
            '${ultima == null ? 'nunca' : formatarDataHora(ultima)}',
            style: estilo,
          ),
          const SizedBox(width: 24),
          const Text(
            'AquaPlin Sistemas v$versaoSistema · Entrega $entregaAtual',
            style: estilo,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pesquisa rápida e indicadores de clientes
// ---------------------------------------------------------------------------

/// Texto digitado na pesquisa rápida da barra lateral.
class _TextoPesquisaRapida extends Notifier<String> {
  @override
  String build() => '';

  void definir(String texto) => state = texto;
}

final _textoPesquisaRapidaProvider =
    NotifierProvider<_TextoPesquisaRapida, String>(_TextoPesquisaRapida.new);

final _resultadosRapidosProvider = FutureProvider.autoDispose<PaginaClientes?>((
  ref,
) {
  ref.watch(versaoClientesProvider);
  final texto = ref.watch(_textoPesquisaRapidaProvider).trim();
  final sessao = ref.watch(sessaoProvider);
  if (texto.isEmpty || sessao == null || !sessao.pode(P.clientesVer)) {
    return null;
  }
  return ref
      .watch(servicoClientesProvider)
      .pesquisar(
        sessao.usuarioId,
        FiltroClientes(texto: texto, situacao: SituacaoFiltro.todos, limite: 8),
      );
});

class _PesquisaRapida extends ConsumerStatefulWidget {
  const _PesquisaRapida();

  @override
  ConsumerState<_PesquisaRapida> createState() => _PesquisaRapidaState();
}

class _PesquisaRapidaState extends ConsumerState<_PesquisaRapida> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider);
    final pode = sessao?.pode(P.clientesVer) ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextField(
        key: const ValueKey('lateral.pesquisa'),
        controller: _texto,
        focusNode: _focarPesquisa,
        enabled: pode,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 18),
          hintText: 'Pesquisar cliente… (F3)',
          suffixIcon: _texto.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar',
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: () {
                    _texto.clear();
                    ref.read(_textoPesquisaRapidaProvider.notifier).definir('');
                  },
                ),
        ),
        onChanged: (t) {
          setState(() {});
          ref.read(_textoPesquisaRapidaProvider.notifier).definir(t);
        },
        onSubmitted: (t) {
          // Enter: abre a lista completa de clientes com esta pesquisa.
          ref
              .read(filtroClientesProvider.notifier)
              .definir(
                FiltroClientes(texto: t, situacao: SituacaoFiltro.todos),
              );
          ref.read(paginaAtivaProvider.notifier).abrir(Paginas.clientes);
        },
      ),
    );
  }
}

class _ResultadosPesquisa extends ConsumerWidget {
  const _ResultadosPesquisa();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultado = ref.watch(_resultadosRapidosProvider).value;
    if (resultado == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: CoresAquaplin.borda),
          borderRadius: BorderRadius.circular(4),
        ),
        clipBehavior: Clip.antiAlias,
        child: resultado.itens.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: Text(
                  'Nenhum cliente encontrado.',
                  style: TextStyle(fontSize: 12),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final c in resultado.itens)
                    ListTile(
                      key: ValueKey('lateral.resultado.${c.codigo}'),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      title: Text(
                        c.cliente.nome,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: c.arquivado
                              ? CoresAquaplin.textoSecundario
                              : CoresAquaplin.marinho,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${c.codigo} · ${c.tipo.nome}'
                        '${c.arquivado ? ' · arquivado' : ''}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () => ref
                          .read(paginaAtivaProvider.notifier)
                          .abrirCliente(c.id),
                    ),
                  if (resultado.total > resultado.itens.length)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        '+${resultado.total - resultado.itens.length} — '
                        'tecle Enter para ver todos',
                        style: const TextStyle(
                          fontSize: 11,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _CartaoClientesAtivos extends ConsumerWidget {
  const _CartaoClientesAtivos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contagemClientesProvider).value;
    final temporada = c?.temporadaVigente;
    return _CartaoLateral(
      key: const ValueKey('lateral.ativos'),
      icone: Icons.groups_rounded,
      titulo: 'Clientes ativos',
      valor: c == null ? '—' : '${c.ativos}',
      detalhe: c == null
          ? 'Fixos + temporários em temporada'
          : 'Fixos ${c.fixos} · Temporários ${c.temporariosNaTemporada}\n'
                'Avulsos ${c.avulsos} (fora da contagem)\n'
                '${temporada == null ? 'Fora da temporada de verão' : 'Temporada ${temporada.nome}'}',
    );
  }
}
