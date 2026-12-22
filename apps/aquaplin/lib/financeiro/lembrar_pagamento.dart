import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/contato.dart';
import '../ui/formatos.dart';
import 'comum_financeiro.dart';

/// Abre a conversa do WhatsApp. Os testes substituem.
final abrirConversaProvider = Provider<Future<bool> Function(Uri conversa)>(
  (ref) =>
      (conversa) => launchUrl(conversa, mode: LaunchMode.externalApplication),
);

/// Conversa do cliente sem a mensagem: o primeiro número que serve entre
/// WhatsApp, telefone 1 e telefone 2. Nulo quando não há nenhum.
Uri? conversaDoCliente(ClienteRow c) =>
    uriWhatsApp(c.whatsapp) ??
    uriWhatsApp(c.telefone1) ??
    uriWhatsApp(c.telefone2);

/// Abre o WhatsApp do cliente com o lembrete pronto e guarda no histórico
/// do lançamento. Quem envia é a pessoa, no WhatsApp.
Future<void> lembrarPagamento(WidgetRef ref, MensalidadeEmAberto m) async {
  final conversa = conversaDoCliente(m.cliente);
  if (conversa == null) {
    throw ErroRegra(
      'O cliente não tem WhatsApp nem telefone cadastrado. Preencha na '
      'ficha do cliente.',
    );
  }
  final usuarioId = ref.read(sessaoProvider)!.usuarioId;
  final fin = ref.read(servicoFinanceiroProvider);
  final abrir = ref.read(abrirConversaProvider);
  final empresa = await ref.read(servicoOrcamentosProvider).dadosEmpresa();
  final texto = mensagemLembretePagamento(
    cliente: m.cliente.nome,
    pessoaJuridica: m.cliente.documento?.length == 14,
    valor: m.emAberto,
    pagaEmParte: m.pagaEmParte,
    mes: m.lancamento.competencia,
    vencimento: m.parcela.vencimento,
    hoje: DateTime.now(),
    empresa: empresa.nome,
    chavePix: await fin.chavePix(usuarioId),
  );
  var abriu = false;
  try {
    // %20 nos espaços (o WhatsApp não entende o "+" de formulário).
    abriu = await abrir(
      Uri.parse('$conversa?text=${Uri.encodeComponent(texto)}'),
    );
  } on Object {
    abriu = false;
  }
  if (!abriu) throw ErroRegra('Não foi possível abrir o WhatsApp.');
  await fin.registrarLembrete(usuarioId, m.lancamento.id);
}

/// Mensalidades do mês em aberto, para lembrar um cliente ou todos os
/// atrasados, um depois do outro.
class DialogoLembrarPagamentos extends ConsumerStatefulWidget {
  const DialogoLembrarPagamentos({super.key, required this.mes});

  final DateTime mes;

  @override
  ConsumerState<DialogoLembrarPagamentos> createState() =>
      _DialogoLembrarPagamentosState();
}

class _DialogoLembrarPagamentosState
    extends ConsumerState<DialogoLembrarPagamentos> {
  late DateTime _mes = inicioDoMes(widget.mes);
  List<MensalidadeEmAberto>? _todas;
  String? _pix;
  bool _soAtrasadas = true;
  bool _abrindo = false;
  Object? _erro;

  /// Lançamentos já lembrados com esta janela aberta.
  final Set<String> _lembrados = {};

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final mes = _mes;
    try {
      final fin = ref.read(servicoFinanceiroProvider);
      final usuarioId = ref.read(sessaoProvider)!.usuarioId;
      final r = await fin.mensalidadesEmAberto(usuarioId, mes);
      final pix = await fin.chavePix(usuarioId);
      if (mounted && mes == _mes) {
        setState(() {
          _todas = r;
          _pix = pix;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _mudarPix() async {
    final mudou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoChavePix(atual: _pix),
    );
    if (mudou == true) await _carregar();
  }

  Future<void> _lembrar(MensalidadeEmAberto m) async {
    setState(() => _abrindo = true);
    try {
      await lembrarPagamento(ref, m);
      _lembrados.add(m.lancamento.id);
      await _carregar();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _abrindo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final todas = _todas;
    final lista = [
      for (final m in todas ?? const <MensalidadeEmAberto>[])
        if (!_soAtrasadas || m.atrasada) m,
    ];
    final comNumero = [
      for (final m in lista)
        if (m.atrasada && conversaDoCliente(m.cliente) != null) m,
    ];
    final faltam = [
      for (final m in comNumero)
        if (!_lembrados.contains(m.lancamento.id)) m,
    ];
    final feitos = comNumero.length - faltam.length;
    return AlertDialog(
      title: const Text('Lembrar pagamentos por WhatsApp'),
      content: SizedBox(
        width: 760,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SeletorMes(
                  mes: _mes,
                  aoMudar: (m) {
                    setState(() {
                      _mes = m;
                      _todas = null;
                    });
                    _carregar();
                  },
                ),
                const SizedBox(width: 12),
                FilterChip(
                  key: const ValueKey('lembrar.soAtrasadas'),
                  label: const Text('Só atrasadas'),
                  selected: _soAtrasadas,
                  onSelected: (v) => setState(() => _soAtrasadas = v),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'O programa abre a conversa com a mensagem pronta; confira e '
                'clique em enviar no WhatsApp. Depois volte aqui para o '
                'próximo cliente.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.pix, size: 18, color: CoresAquaplin.marinho),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _pix == null
                        ? 'Chave Pix não informada: a mensagem vai sem ela.'
                        : 'Chave Pix na mensagem: $_pix',
                    key: const ValueKey('lembrar.pix'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (ref.read(sessaoProvider)!.pode(P.configuracoesGerais))
                  TextButton(
                    key: const ValueKey('lembrar.mudarPix'),
                    onPressed: _mudarPix,
                    child: Text(_pix == null ? 'Informar' : 'Mudar'),
                  ),
              ],
            ),
            Expanded(
              child: _erro != null
                  ? Text('Não foi possível carregar: $_erro')
                  : todas == null
                  ? const Center(child: CircularProgressIndicator())
                  : lista.isEmpty
                  ? Center(
                      child: Text(
                        _soAtrasadas
                            ? 'Nenhuma mensalidade atrasada neste mês.'
                            : 'Nenhuma mensalidade em aberto neste mês. '
                                  'Se ainda não gerou, gere e emita as '
                                  'faturas do mês.',
                      ),
                    )
                  : Material(
                      type: MaterialType.transparency,
                      child: ListView(
                        children: [for (final m in lista) _linha(m)],
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('lembrar.fechar'),
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        FilledButton.icon(
          key: const ValueKey('lembrar.proximo'),
          onPressed: _abrindo || faltam.isEmpty
              ? null
              : () => _lembrar(faltam.first),
          icon: const Icon(Icons.chat, size: 18),
          label: Text(
            comNumero.isEmpty
                ? 'Lembrar todos os atrasados'
                : faltam.isEmpty
                ? 'Todos os atrasados lembrados'
                : feitos == 0
                ? 'Lembrar todos os atrasados (${comNumero.length})'
                : 'Lembrar o próximo (${feitos + 1} de ${comNumero.length})',
          ),
        ),
      ],
    );
  }

  Widget _linha(MensalidadeEmAberto m) {
    final semNumero = conversaDoCliente(m.cliente) == null;
    final ultimo = m.ultimoLembrete;
    return ListTile(
      key: ValueKey('lembrar.linha.${m.cliente.codigo}'),
      dense: true,
      leading: Icon(
        ultimo == null ? Icons.schedule : Icons.mark_chat_read_outlined,
        color: ultimo == null
            ? CoresAquaplin.textoSecundario
            : CoresAquaplin.sucesso,
      ),
      title: Text(m.cliente.nome),
      subtitle: Text(
        [
          '${m.atrasada ? 'Venceu' : 'Vence'} '
              '${formatarData(m.parcela.vencimento)}',
          if (m.pagaEmParte) 'paga em parte',
          if (semNumero) 'sem telefone na ficha',
          if (ultimo != null) 'lembrado em ${formatarDataHora(ultimo)}',
        ].join(' · '),
        style: TextStyle(
          color: m.atrasada
              ? CoresAquaplin.erro
              : CoresAquaplin.textoSecundario,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatarDinheiro(m.emAberto),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            key: ValueKey('lembrar.${m.cliente.codigo}'),
            onPressed: _abrindo || semNumero ? null : () => _lembrar(m),
            icon: const Icon(Icons.chat, size: 16),
            label: const Text('Lembrar'),
          ),
        ],
      ),
    );
  }
}

/// Informa a chave Pix da empresa (só o administrador).
class DialogoChavePix extends ConsumerStatefulWidget {
  const DialogoChavePix({super.key, this.atual});

  final String? atual;

  @override
  ConsumerState<DialogoChavePix> createState() => _DialogoChavePixState();
}

class _DialogoChavePixState extends ConsumerState<DialogoChavePix> {
  late final _chave = TextEditingController(text: widget.atual);

  @override
  void dispose() {
    _chave.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .salvarChavePix(ref.read(sessaoProvider)!.usuarioId, _chave.text);
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chave Pix da empresa'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Vai na mensagem dos lembretes de pagamento. Confira com '
              'atenção: é para esta chave que o cliente vai pagar.',
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('pix.chave'),
              controller: _chave,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Chave Pix',
                helperText:
                    'CNPJ, CPF, celular, e-mail ou chave aleatória. '
                    'Em branco, a mensagem vai sem Pix.',
                helperMaxLines: 2,
              ),
              onSubmitted: (_) => _salvar(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          key: const ValueKey('pix.salvar'),
          onPressed: _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
