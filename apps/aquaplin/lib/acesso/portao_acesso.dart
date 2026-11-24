import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../shell/janela_principal.dart';
import '../tema.dart';

/// Decide o que mostrar: criação do administrador (banco novo), login,
/// troca obrigatória de senha ou a janela principal.
class PortaoAcesso extends ConsumerWidget {
  const PortaoAcesso({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inicial = ref.watch(precisaConfiguracaoInicialProvider);
    final sessao = ref.watch(sessaoProvider);
    return inicial.when(
      loading: () => const _LayoutAcesso(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _LayoutAcesso(child: Text('Erro ao abrir o banco: $e')),
      data: (precisa) {
        if (precisa) return const TelaConfiguracaoInicial();
        if (sessao == null) return const TelaLogin();
        if (sessao.trocarSenha) return const TelaTrocaSenhaObrigatoria();
        return const JanelaPrincipal();
      },
    );
  }
}

/// Moldura das telas de acesso: barra de título + cartão central.
class _LayoutAcesso extends StatelessWidget {
  const _LayoutAcesso({required this.child, this.titulo});

  final Widget child;
  final String? titulo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const BarraTitulo(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 420,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: CoresAquaplin.borda),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/marca/logo_azul.png', height: 54),
                      if (titulo != null) ...[
                        const SizedBox(height: 18),
                        Text(
                          titulo!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: CoresAquaplin.marinho,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 24,
            color: CoresAquaplin.marinho,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: const Text(
              'AquaPlin Sistemas v$versaoSistema',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _MensagemErro extends StatelessWidget {
  const _MensagemErro(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFDECEA),
      border: Border.all(color: const Color(0xFFF5C2C0)),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: CoresAquaplin.erro, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            key: const ValueKey('acesso.erro'),
            style: const TextStyle(color: CoresAquaplin.erro),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Primeiro acesso
// ---------------------------------------------------------------------------

class TelaConfiguracaoInicial extends ConsumerStatefulWidget {
  const TelaConfiguracaoInicial({super.key});

  @override
  ConsumerState<TelaConfiguracaoInicial> createState() =>
      _TelaConfiguracaoInicialState();
}

class _TelaConfiguracaoInicialState
    extends ConsumerState<TelaConfiguracaoInicial> {
  final _nome = TextEditingController();
  final _login = TextEditingController();
  final _senha = TextEditingController();
  final _confirma = TextEditingController();
  String? _erro;
  bool _salvando = false;

  Future<void> _criar() async {
    setState(() => _erro = null);
    if (_senha.text != _confirma.text) {
      setState(() => _erro = 'As senhas não conferem.');
      return;
    }
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoAutenticacaoProvider)
          .criarAdministradorInicial(
            nome: _nome.text,
            login: _login.text,
            senha: _senha.text,
          );
      await ref.read(sessaoProvider.notifier).entrar(_login.text, _senha.text);
      ref.invalidate(precisaConfiguracaoInicialProvider);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _LayoutAcesso(
      titulo: 'Bem-vindo! Crie o administrador do sistema',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Este é o primeiro acesso. O administrador tem acesso total e '
            'cadastra os demais usuários (gestor e técnico).',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          ),
          const SizedBox(height: 16),
          if (_erro != null) _MensagemErro(_erro!),
          _Campo(
            rotulo: 'Nome completo',
            controle: _nome,
            chave: 'inicial.nome',
          ),
          _Campo(rotulo: 'Login', controle: _login, chave: 'inicial.login'),
          _Campo(
            rotulo: 'Senha (mín. 8, com letras e números)',
            controle: _senha,
            senha: true,
            chave: 'inicial.senha',
          ),
          _Campo(
            rotulo: 'Confirme a senha',
            controle: _confirma,
            senha: true,
            chave: 'inicial.confirma',
            aoEnviar: _criar,
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('inicial.criar'),
            onPressed: _salvando ? null : _criar,
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Criar administrador e entrar'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Login
// ---------------------------------------------------------------------------

class TelaLogin extends ConsumerStatefulWidget {
  const TelaLogin({super.key});

  @override
  ConsumerState<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends ConsumerState<TelaLogin> {
  final _login = TextEditingController();
  final _senha = TextEditingController();
  String? _erro;
  bool _entrando = false;

  Future<void> _entrar() async {
    setState(() {
      _erro = null;
      _entrando = true;
    });
    try {
      await ref.read(sessaoProvider.notifier).entrar(_login.text, _senha.text);
    } on LoginRecusado catch (e) {
      final ate = e.bloqueadoAte;
      setState(() {
        _erro = ate == null
            ? e.motivo.mensagem
            : '${e.motivo.mensagem} Tente novamente às '
                  '${ate.hour.toString().padLeft(2, '0')}:'
                  '${ate.minute.toString().padLeft(2, '0')}.';
        _senha.clear();
      });
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _LayoutAcesso(
      titulo: 'Entrar no AquaPlin Sistemas',
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_erro != null) _MensagemErro(_erro!),
            _Campo(
              rotulo: 'Login',
              controle: _login,
              chave: 'login.usuario',
              autofocus: true,
            ),
            _Campo(
              rotulo: 'Senha',
              controle: _senha,
              senha: true,
              chave: 'login.senha',
              aoEnviar: _entrar,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('login.entrar'),
              onPressed: _entrando ? null : _entrar,
              icon: _entrando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login),
              label: const Text('Entrar'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Esqueceu a senha? Peça ao administrador para redefini-la.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Troca de senha
// ---------------------------------------------------------------------------

class TelaTrocaSenhaObrigatoria extends ConsumerWidget {
  const TelaTrocaSenhaObrigatoria({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessao = ref.watch(sessaoProvider)!;
    return _LayoutAcesso(
      titulo: 'Defina sua senha pessoal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Olá, ${sessao.nome}. Você entrou com uma senha provisória. '
            'Crie agora a sua senha pessoal.',
            style: const TextStyle(color: CoresAquaplin.textoSecundario),
          ),
          const SizedBox(height: 16),
          const FormularioTrocaSenha(),
          TextButton(
            onPressed: () => ref.read(sessaoProvider.notifier).sair(),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

/// Formulário de troca de senha (tela obrigatória e diálogo "Alterar senha").
class FormularioTrocaSenha extends ConsumerStatefulWidget {
  const FormularioTrocaSenha({super.key, this.aoConcluir});

  final VoidCallback? aoConcluir;

  @override
  ConsumerState<FormularioTrocaSenha> createState() =>
      _FormularioTrocaSenhaState();
}

class _FormularioTrocaSenhaState extends ConsumerState<FormularioTrocaSenha> {
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _confirma = TextEditingController();
  String? _erro;
  bool _salvando = false;

  Future<void> _salvar() async {
    setState(() => _erro = null);
    if (_nova.text != _confirma.text) {
      setState(() => _erro = 'A confirmação não confere com a nova senha.');
      return;
    }
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoAutenticacaoProvider)
          .trocarSenha(
            usuarioId: ref.read(sessaoProvider)!.usuarioId,
            senhaAtual: _atual.text,
            novaSenha: _nova.text,
          );
      await ref.read(sessaoProvider.notifier).recarregar();
      widget.aoConcluir?.call();
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_erro != null) _MensagemErro(_erro!),
        _Campo(
          rotulo: 'Senha atual',
          controle: _atual,
          senha: true,
          chave: 'senha.atual',
        ),
        _Campo(
          rotulo: 'Nova senha (mín. 8, com letras e números)',
          controle: _nova,
          senha: true,
          chave: 'senha.nova',
        ),
        _Campo(
          rotulo: 'Confirme a nova senha',
          controle: _confirma,
          senha: true,
          chave: 'senha.confirma',
          aoEnviar: _salvar,
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey('senha.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Salvar nova senha'),
        ),
      ],
    );
  }
}

Future<void> mostrarDialogoTrocaSenha(BuildContext context) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: const Text('Alterar minha senha'),
    content: SizedBox(
      width: 380,
      child: FormularioTrocaSenha(
        aoConcluir: () {
          Navigator.of(ctx).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Senha alterada com sucesso.')),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(ctx).pop(),
        child: const Text('Cancelar'),
      ),
    ],
  ),
);

class _Campo extends StatelessWidget {
  const _Campo({
    required this.rotulo,
    required this.controle,
    required this.chave,
    this.senha = false,
    this.autofocus = false,
    this.aoEnviar,
  });

  final String rotulo;
  final TextEditingController controle;
  final String chave;
  final bool senha;
  final bool autofocus;
  final VoidCallback? aoEnviar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: ValueKey(chave),
        controller: controle,
        obscureText: senha,
        autofocus: autofocus,
        enableSuggestions: !senha,
        autocorrect: false,
        inputFormatters: [LengthLimitingTextInputFormatter(120)],
        decoration: InputDecoration(labelText: rotulo),
        onSubmitted: aoEnviar == null ? null : (_) => aoEnviar!(),
      ),
    );
  }
}
