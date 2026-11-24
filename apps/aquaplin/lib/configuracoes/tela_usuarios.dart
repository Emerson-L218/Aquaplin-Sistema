import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

final _usuariosProvider = FutureProvider.autoDispose<List<UsuarioRow>>((ref) {
  final sessao = ref.watch(sessaoProvider)!;
  return ref.watch(servicoUsuariosProvider).listar(sessao.usuarioId);
});

final _permissoesProvider = FutureProvider.autoDispose
    .family<List<PermissaoDoUsuario>, String>((ref, usuarioId) {
      final sessao = ref.watch(sessaoProvider)!;
      return ref
          .watch(servicoUsuariosProvider)
          .permissoesDetalhadas(sessao.usuarioId, usuarioId);
    });

/// Configurações → Usuários e permissões (somente administrador).
class TelaUsuarios extends ConsumerStatefulWidget {
  const TelaUsuarios({super.key});

  @override
  ConsumerState<TelaUsuarios> createState() => _TelaUsuariosState();
}

class _TelaUsuariosState extends ConsumerState<TelaUsuarios> {
  String? _selecionado;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;

  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      ref.invalidate(_usuariosProvider);
      if (_selecionado != null) {
        ref.invalidate(_permissoesProvider(_selecionado!));
      }
      await ref.read(sessaoProvider.notifier).recarregar();
      if (mounted) _avisar(sucesso);
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  void _avisar(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? CoresAquaplin.erro : null,
      ),
    );
  }

  Future<void> _novo() async {
    final dados = await showDialog<_DadosUsuario>(
      context: context,
      builder: (_) => const _DialogoUsuario(),
    );
    if (dados == null) return;
    await _executar(
      () async {
        _selecionado = await ref
            .read(servicoUsuariosProvider)
            .criar(
              executorId: _executor,
              nome: dados.nome,
              login: dados.login,
              perfil: dados.perfil,
              senhaProvisoria: dados.senha!,
            );
      },
      'Usuário criado. Informe a senha provisória a ele; '
      'no primeiro acesso ele criará a própria senha.',
    );
  }

  Future<void> _editar(UsuarioRow u) async {
    final dados = await showDialog<_DadosUsuario>(
      context: context,
      builder: (_) => _DialogoUsuario(existente: u),
    );
    if (dados == null) return;
    await _executar(
      () => ref
          .read(servicoUsuariosProvider)
          .alterar(
            executorId: _executor,
            usuarioId: u.id,
            nome: dados.nome,
            perfil: dados.perfil,
          ),
      'Usuário atualizado.',
    );
  }

  Future<void> _redefinirSenha(UsuarioRow u) async {
    final senha = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoSenhaProvisoria(nome: u.nome),
    );
    if (senha == null) return;
    await _executar(
      () => ref
          .read(servicoUsuariosProvider)
          .redefinirSenha(
            executorId: _executor,
            usuarioId: u.id,
            senhaProvisoria: senha,
          ),
      'Senha provisória definida. ${u.nome} criará uma nova no próximo acesso.',
    );
  }

  Future<void> _alternarAtivo(UsuarioRow u) async {
    final ok = await confirmar(
      context,
      titulo: u.ativo ? 'Desativar usuário' : 'Reativar usuário',
      mensagem: u.ativo
          ? '${u.nome} não poderá mais entrar no sistema. O cadastro e o '
                'histórico continuam guardados e ele pode ser reativado.'
          : '${u.nome} voltará a poder entrar no sistema.',
      acao: u.ativo ? 'Desativar' : 'Reativar',
    );
    if (!ok) return;
    await _executar(
      () => ref
          .read(servicoUsuariosProvider)
          .alterar(executorId: _executor, usuarioId: u.id, ativo: !u.ativo),
      u.ativo ? 'Usuário desativado.' : 'Usuário reativado.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuarios = ref.watch(_usuariosProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Usuários e permissões',
        icone: Icons.manage_accounts_outlined,
        preencher: true,
        acoes: [
          FilledButton.icon(
            key: const ValueKey('usuarios.novo'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: CoresAquaplin.marinho,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _novo,
            icon: const Icon(Icons.person_add_alt_1, size: 18),
            label: const Text('Novo usuário'),
          ),
        ],
        child: usuarios.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('$e'),
          data: (lista) {
            final sel = lista.where((u) => u.id == _selecionado).firstOrNull;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: _tabela(lista)),
                const SizedBox(width: 12),
                Expanded(
                  flex: 5,
                  child: sel == null
                      ? const Center(
                          child: Text(
                            'Selecione um usuário na lista.',
                            style: TextStyle(
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                        )
                      : _detalhe(sel),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tabela(List<UsuarioRow> lista) {
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: CoresAquaplin.borda)),
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            showCheckboxColumn: false,
            headingRowHeight: 34,
            dataRowMinHeight: 34,
            dataRowMaxHeight: 38,
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFE6EEF9)),
            columns: const [
              DataColumn(label: Text('Nome')),
              DataColumn(label: Text('Login')),
              DataColumn(label: Text('Perfil')),
              DataColumn(label: Text('Situação')),
              DataColumn(label: Text('Último acesso')),
            ],
            rows: [
              for (final u in lista)
                DataRow(
                  key: ValueKey('usuario.${u.login}'),
                  selected: u.id == _selecionado,
                  onSelectChanged: (_) => setState(() => _selecionado = u.id),
                  cells: [
                    DataCell(Text(u.nome)),
                    DataCell(Text(u.login)),
                    DataCell(Text(Perfil.porCodigo(u.perfil).nome)),
                    DataCell(_situacao(u)),
                    DataCell(
                      Text(
                        u.ultimoAcesso == null
                            ? 'Nunca'
                            : formatarDataHora(u.ultimoAcesso!),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _situacao(UsuarioRow u) {
    final bloqueado =
        u.bloqueadoAte != null && u.bloqueadoAte!.isAfter(DateTime.now());
    final (texto, cor) = !u.ativo
        ? ('Inativo', CoresAquaplin.textoSecundario)
        : bloqueado
        ? ('Bloqueado', CoresAquaplin.erro)
        : u.trocarSenha
        ? ('Senha provisória', CoresAquaplin.alerta)
        : ('Ativo', CoresAquaplin.sucesso);
    return Text(
      texto,
      style: TextStyle(color: cor, fontWeight: FontWeight.w600),
    );
  }

  Widget _detalhe(UsuarioRow u) {
    final souEu = u.id == ref.read(sessaoProvider)!.usuarioId;
    return ListView(
      children: [
        Secao(
          titulo: 'Dados do usuário',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinhaInfo('Nome', u.nome, larguraRotulo: 110),
              LinhaInfo('Login', u.login, larguraRotulo: 110),
              LinhaInfo(
                'Perfil',
                Perfil.porCodigo(u.perfil).nome,
                larguraRotulo: 110,
              ),
              LinhaInfo(
                'Cadastrado em',
                formatarDataHora(u.criadoEm),
                larguraRotulo: 110,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _editar(u),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Editar'),
                  ),
                  OutlinedButton.icon(
                    onPressed: souEu ? null : () => _redefinirSenha(u),
                    icon: const Icon(Icons.key_outlined, size: 16),
                    label: const Text('Redefinir senha'),
                  ),
                  OutlinedButton.icon(
                    onPressed: souEu ? null : () => _alternarAtivo(u),
                    icon: Icon(
                      u.ativo ? Icons.block : Icons.check_circle_outline,
                      size: 16,
                    ),
                    label: Text(u.ativo ? 'Desativar' : 'Reativar'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Secao(
          titulo: 'Permissões',
          child: _Permissoes(usuario: u, tela: this),
        ),
      ],
    );
  }
}

class _Permissoes extends ConsumerWidget {
  const _Permissoes({required this.usuario, required this.tela});

  final UsuarioRow usuario;
  final _TelaUsuariosState tela;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perms = ref.watch(_permissoesProvider(usuario.id));
    return perms.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (lista) {
        String? moduloAnterior;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Por padrão vale o perfil. Use "Conceder" ou "Negar" para '
              'ajustar só este usuário. O bloqueio vale também no banco de '
              'dados, não apenas na tela.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
            for (final p in lista) ...[
              if (p.definicao.modulo != moduloAnterior) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 2),
                  child: Text(
                    _nomeModulo(moduloAnterior = p.definicao.modulo),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                ),
              ],
              Row(
                children: [
                  Icon(
                    p.efetiva
                        ? Icons.check_circle
                        : Icons.remove_circle_outline,
                    size: 16,
                    color: p.efetiva
                        ? CoresAquaplin.sucesso
                        : CoresAquaplin.textoSecundario,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.definicao.descricao,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  DropdownButton<String>(
                    key: ValueKey('perm.${p.definicao.codigo}'),
                    isDense: true,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                    value: switch (p.origem) {
                      OrigemPermissao.concedida => 'conceder',
                      OrigemPermissao.negada => 'negar',
                      _ => 'padrao',
                    },
                    items: [
                      DropdownMenuItem(
                        value: 'padrao',
                        child: Text(
                          p.origem == OrigemPermissao.perfil ||
                                  p.origem == OrigemPermissao.negada
                              ? 'Perfil (sim)'
                              : 'Perfil (não)',
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'conceder',
                        child: Text('Conceder'),
                      ),
                      const DropdownMenuItem(
                        value: 'negar',
                        child: Text('Negar'),
                      ),
                    ],
                    onChanged: (v) => tela._executar(
                      () => ref
                          .read(servicoUsuariosProvider)
                          .definirPermissao(
                            executorId: tela._executor,
                            usuarioId: usuario.id,
                            codigo: p.definicao.codigo,
                            concedida: switch (v) {
                              'conceder' => true,
                              'negar' => false,
                              _ => null,
                            },
                          ),
                      'Permissão atualizada.',
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  static String _nomeModulo(String codigo) =>
      modulosRegistrados
          .where((m) => m.codigo == codigo)
          .map((m) => m.nome)
          .firstOrNull ??
      codigo;
}

// ---------------------------------------------------------------------------
// Diálogos
// ---------------------------------------------------------------------------

class _DadosUsuario {
  _DadosUsuario(this.nome, this.login, this.perfil, this.senha);
  final String nome;
  final String login;
  final Perfil perfil;
  final String? senha;
}

class _DialogoUsuario extends StatefulWidget {
  const _DialogoUsuario({this.existente});

  final UsuarioRow? existente;

  @override
  State<_DialogoUsuario> createState() => _DialogoUsuarioState();
}

class _DialogoUsuarioState extends State<_DialogoUsuario> {
  late final _nome = TextEditingController(text: widget.existente?.nome);
  late final _login = TextEditingController(text: widget.existente?.login);
  final _senha = TextEditingController();
  final _confirma = TextEditingController();
  late Perfil _perfil = widget.existente == null
      ? Perfil.tecnico
      : Perfil.porCodigo(widget.existente!.perfil);
  String? _erro;

  bool get _novo => widget.existente == null;

  void _ok() {
    if (_nome.text.trim().isEmpty) {
      setState(() => _erro = 'Informe o nome.');
      return;
    }
    if (_novo) {
      final problema = validarPoliticaSenha(_senha.text);
      if (problema != null) {
        setState(() => _erro = problema);
        return;
      }
      if (_senha.text != _confirma.text) {
        setState(() => _erro = 'As senhas não conferem.');
        return;
      }
    }
    Navigator.of(context).pop(
      _DadosUsuario(
        _nome.text,
        _login.text,
        _perfil,
        _novo ? _senha.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_novo ? 'Novo usuário' : 'Editar usuário'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _erro!,
                  style: const TextStyle(color: CoresAquaplin.erro),
                ),
              ),
            TextField(
              key: const ValueKey('novo.nome'),
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome completo'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('novo.login'),
              controller: _login,
              enabled: _novo,
              decoration: const InputDecoration(
                labelText: 'Login (não pode ser alterado depois)',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Perfil>(
              key: const ValueKey('novo.perfil'),
              initialValue: _perfil,
              decoration: const InputDecoration(labelText: 'Perfil'),
              items: [
                for (final p in Perfil.values)
                  DropdownMenuItem(value: p, child: Text(p.nome)),
              ],
              onChanged: (p) => setState(() => _perfil = p!),
            ),
            if (_novo) ...[
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('novo.senha'),
                controller: _senha,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha provisória (mín. 8, letras e números)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('novo.confirma'),
                controller: _confirma,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirme a senha',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('novo.salvar'),
          onPressed: _ok,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _DialogoSenhaProvisoria extends StatefulWidget {
  const _DialogoSenhaProvisoria({required this.nome});
  final String nome;

  @override
  State<_DialogoSenhaProvisoria> createState() =>
      _DialogoSenhaProvisoriaState();
}

class _DialogoSenhaProvisoriaState extends State<_DialogoSenhaProvisoria> {
  final _senha = TextEditingController();
  String? _erro;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Redefinir senha de ${widget.nome}'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_erro != null)
              Text(_erro!, style: const TextStyle(color: CoresAquaplin.erro)),
            TextField(
              controller: _senha,
              decoration: const InputDecoration(
                labelText: 'Senha provisória (mín. 8, letras e números)',
              ),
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
          onPressed: () {
            final problema = validarPoliticaSenha(_senha.text);
            if (problema != null) {
              setState(() => _erro = problema);
            } else {
              Navigator.of(context).pop(_senha.text);
            }
          },
          child: const Text('Redefinir'),
        ),
      ],
    );
  }
}

/// Diálogo de confirmação padrão.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  required String acao,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: SizedBox(width: 400, child: Text(mensagem)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('confirmar.ok'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return r ?? false;
}
