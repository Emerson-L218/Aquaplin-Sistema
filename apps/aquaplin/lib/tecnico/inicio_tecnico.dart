import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../dados/sincronizacao.dart';
import '../tema.dart';
import 'tela_principal_tecnico.dart';

/// Aplicativo do técnico (Android): conectar ao PC → entrar → trabalhar.
class InicioTecnico extends ConsumerWidget {
  const InicioTecnico({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(estadoCelularProvider);
    final sessao = ref.watch(sessaoProvider);
    return estado.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Erro: $e'))),
      data: (e) {
        if (!e.pareado) return const TelaConectarCelular();
        if (sessao == null) return const TelaLoginCelular();
        return const TelaPrincipalTecnico();
      },
    );
  }
}

/// Moldura das telas de entrada do celular.
class _MolduraCelular extends StatelessWidget {
  const _MolduraCelular({required this.titulo, required this.children});

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresAquaplin.fundo,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: CoresAquaplin.borda),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/marca/logo_azul.png', height: 50),
                    const SizedBox(height: 16),
                    Text(
                      titulo,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: CoresAquaplin.marinho,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...children,
                    const SizedBox(height: 14),
                    const Text(
                      'AquaPlin Técnico · v$versaoSistema',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: CoresAquaplin.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primeira vez: liga o celular ao computador do escritório.
class TelaConectarCelular extends ConsumerStatefulWidget {
  const TelaConectarCelular({super.key});

  @override
  ConsumerState<TelaConectarCelular> createState() =>
      _TelaConectarCelularState();
}

class _TelaConectarCelularState extends ConsumerState<TelaConectarCelular> {
  final _endereco = TextEditingController();
  final _codigo = TextEditingController();
  final _nome = TextEditingController();
  bool _conectando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    // Endereço da última conexão (ex.: depois de ser desconectado).
    ref.read(estadoCelularProvider.future).then((e) {
      final antigo = e.endereco;
      if (antigo != null && mounted && _endereco.text.isEmpty) {
        _endereco.text = Uri.parse(antigo).host;
      }
    });
  }

  @override
  void dispose() {
    _endereco.dispose();
    _codigo.dispose();
    _nome.dispose();
    super.dispose();
  }

  Future<void> _conectar() async {
    if (_endereco.text.trim().isEmpty || _codigo.text.trim().isEmpty) {
      setState(() => _erro = 'Preencha o endereço e o código.');
      return;
    }
    setState(() {
      _conectando = true;
      _erro = null;
    });
    try {
      await ref
          .read(clienteSincronizacaoProvider)
          .parear(
            _endereco.text,
            _codigo.text,
            _nome.text.trim().isEmpty ? 'Celular' : _nome.text.trim(),
          );
      ref.read(versaoCelularProvider.notifier).alterou();
    } on FalhaSincronizacao catch (e) {
      setState(() => _erro = e.mensagem);
    } on FormatException {
      setState(() => _erro = 'Endereço inválido. Ex.: 192.168.0.10');
    } on ChaveInvalida {
      setState(() => _erro = 'Código incorreto. Confira no computador.');
    } finally {
      if (mounted) setState(() => _conectando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _MolduraCelular(
      titulo: 'Conectar ao computador do escritório',
      children: [
        const Text(
          'No computador, abra Configurações › Dispositivos e sincronização '
          'e clique em "Conectar um celular". Use o Wi-Fi do escritório.',
          style: TextStyle(color: CoresAquaplin.textoSecundario),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('cel.endereco'),
          controller: _endereco,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Endereço do computador',
            hintText: 'Ex.: 192.168.0.10',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('cel.codigo'),
          controller: _codigo,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Código',
            hintText: 'Ex.: ABCDE-23456',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('cel.nome'),
          controller: _nome,
          decoration: const InputDecoration(
            labelText: 'Nome deste celular (opcional)',
            hintText: 'Ex.: Celular do Carlos',
          ),
        ),
        if (_erro != null) ...[
          const SizedBox(height: 10),
          Text(
            _erro!,
            key: const ValueKey('cel.erro'),
            style: const TextStyle(color: CoresAquaplin.erro),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('cel.conectar'),
          onPressed: _conectando ? null : _conectar,
          icon: _conectando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.link),
          label: Text(_conectando ? 'Baixando os dados…' : 'Conectar'),
        ),
      ],
    );
  }
}

/// Entrada do técnico (funciona sem rede: a senha veio do PC).
class TelaLoginCelular extends ConsumerStatefulWidget {
  const TelaLoginCelular({super.key});

  @override
  ConsumerState<TelaLoginCelular> createState() => _TelaLoginCelularState();
}

class _TelaLoginCelularState extends ConsumerState<TelaLoginCelular> {
  final _login = TextEditingController();
  final _senha = TextEditingController();
  bool _entrando = false;
  String? _erro;

  @override
  void dispose() {
    _login.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() {
      _entrando = true;
      _erro = null;
    });
    final sessao = ref.read(sessaoProvider.notifier);
    try {
      await sessao.entrar(_login.text.trim(), _senha.text);
      final s = ref.read(sessaoProvider)!;
      final dono = await ref
          .read(clienteSincronizacaoProvider)
          .usuarioDoCelular();
      if (s.usuarioId != dono) {
        await sessao.sair();
        setState(
          () => _erro =
              'Este celular foi conectado para outro técnico. Use o login '
              'do técnico dono do celular.',
        );
      } else if (s.trocarSenha) {
        await sessao.sair();
        setState(
          () => _erro =
              'Sua senha é provisória. Entre uma vez com este usuário no '
              'computador do escritório para criar a sua senha. Depois, aqui, '
              'toque em "Atualizar dados do computador" e entre com a senha nova.',
        );
      }
    } on LoginRecusado catch (e) {
      setState(() => _erro = e.motivo.mensagem);
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  Future<void> _atualizar() async {
    setState(() {
      _entrando = true;
      _erro = null;
    });
    final cliente = ref.read(clienteSincronizacaoProvider);
    try {
      await cliente.sincronizar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados atualizados. Agora entre.')),
        );
      }
    } on FalhaSincronizacao catch (e) {
      if (e.revogado) {
        await cliente.desconectar();
        ref.read(versaoCelularProvider.notifier).alterou();
      }
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _MolduraCelular(
      titulo: 'Entrar',
      children: [
        TextField(
          key: const ValueKey('cel.login'),
          controller: _login,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Usuário'),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('cel.senha'),
          controller: _senha,
          obscureText: true,
          onSubmitted: (_) => _entrar(),
          decoration: const InputDecoration(labelText: 'Senha'),
        ),
        if (_erro != null) ...[
          const SizedBox(height: 10),
          Text(_erro!, style: const TextStyle(color: CoresAquaplin.erro)),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('cel.entrar'),
          onPressed: _entrando ? null : _entrar,
          child: const Text('Entrar'),
        ),
        const SizedBox(height: 8),
        // Senha nova ou técnico criado depois da conexão: baixa os dados do
        // computador antes de entrar (não envia nada, só atualiza).
        OutlinedButton.icon(
          key: const ValueKey('cel.atualizarAntes'),
          onPressed: _entrando ? null : _atualizar,
          icon: const Icon(Icons.sync, size: 18),
          label: const Text('Atualizar dados do computador'),
        ),
        const SizedBox(height: 4),
        const Text(
          'Trocou a senha ou cadastrou o técnico agora? Toque em "Atualizar" '
          'no Wi-Fi do escritório, com o programa aberto no computador.',
          style: TextStyle(fontSize: 12, color: CoresAquaplin.textoSecundario),
        ),
      ],
    );
  }
}
