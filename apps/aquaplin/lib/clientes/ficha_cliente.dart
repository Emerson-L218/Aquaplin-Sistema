import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../agua/agua.dart';
import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../estoque/estoque_cliente.dart';
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import '../ui/sugestoes.dart';
import 'equipamentos_cliente.dart';
import 'mensalidade_cliente.dart';
import 'piscinas_cliente.dart';
import '../servicos/anexos.dart';
import '../servicos/manutencoes_cliente.dart';
import '../servicos/servicos_cliente.dart';

/// Ficha do cliente (layout "Cadastro de Cliente" do print aprovado).
/// Sem [clienteId], abre um cadastro novo.
class TelaFichaCliente extends ConsumerStatefulWidget {
  const TelaFichaCliente({super.key, this.clienteId, this.abaInicial});

  final String? clienteId;

  /// Aba aberta ao entrar (ex.: 'servicos' pelo menu Histórico).
  final String? abaInicial;

  @override
  ConsumerState<TelaFichaCliente> createState() => _FichaClienteState();
}

const _campos = [
  'nome',
  'documento',
  'telefone1',
  'telefone2',
  'whatsapp',
  'email',
  'cep',
  'logradouro',
  'numero',
  'complemento',
  'bairro',
  'cidade',
  'uf',
  'referencia',
  'observacoes',
];

class _FichaClienteState extends ConsumerState<TelaFichaCliente> {
  final _form = GlobalKey<FormState>();
  final _c = {for (final k in _campos) k: TextEditingController()};
  final _focoNumero = FocusNode();
  late String _aba = widget.abaInicial ?? _Aba.dados.id;

  FichaCliente? _ficha;
  List<ItemHistorico> _historico = const [];
  TipoCliente? _tipo;
  Set<DiaSemana> _dias = {};
  FrequenciaVisita _frequencia = FrequenciaVisita.semanal;
  DateTime? _referenciaVisita;

  /// Frequência no inverno (nulo = igual ao resto do ano).
  FrequenciaVisita? _frequenciaInverno;
  PeriodoInverno _inverno = PeriodoInverno.padrao;
  bool _tipoFaltando = false;
  bool _carregando = true;
  bool _salvando = false;
  bool _buscandoCep = false;
  String? _mensagemCep;
  String _ultimoCepBuscado = '';
  bool _buscandoCnpj = false;
  String? _mensagemCnpj;
  String _ultimoCnpjBuscado = '';
  Object? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoClientes get _servico => ref.read(servicoClientesProvider);
  bool get _novo => widget.clienteId == null;
  bool get _podeEditar => ref.read(sessaoProvider)!.pode(P.clientesEditar);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _focoNumero.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final inverno = await ref.read(servicoAgendaProvider).periodoInverno();
    if (mounted) _inverno = inverno;
    if (_novo) {
      setState(() => _carregando = false);
      return;
    }
    try {
      final ficha = await _servico.ficha(_executor, widget.clienteId!);
      final historico = await _historicoCompleto();
      if (!mounted) return;
      setState(() {
        _ficha = ficha;
        _historico = historico;
        _carregando = false;
        _preencher(ficha.dados);
      });
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _erro = e;
          _carregando = false;
        });
      }
    }
  }

  /// Histórico do cadastro, das piscinas e dos equipamentos, do mais recente ao mais antigo.
  Future<List<ItemHistorico>> _historicoCompleto() async {
    final id = widget.clienteId!;
    final itens = [
      ...await _servico.historicoAlteracoes(_executor, id),
      ...await ref
          .read(servicoPiscinasProvider)
          .historicoDoCliente(_executor, id),
      ...await ref
          .read(servicoEquipamentosProvider)
          .historicoDoCliente(_executor, id),
      ...await ref
          .read(servicoAtendimentosProvider)
          .historicoDoCliente(_executor, id),
    ]..sort((a, b) => b.registro.seq.compareTo(a.registro.seq));
    return itens;
  }

  Future<void> _recarregarHistorico() async {
    final h = await _historicoCompleto();
    if (mounted) setState(() => _historico = h);
  }

  void _preencher(DadosCliente d) {
    _tipo = d.tipo;
    _dias = {...?d.diasAtendimento};
    _frequencia = d.frequenciaVisita ?? FrequenciaVisita.semanal;
    _referenciaVisita = d.referenciaVisita;
    _frequenciaInverno = d.frequenciaInverno;
    _c['nome']!.text = d.nome;
    _c['documento']!.text = formatarDocumento(d.documento);
    _c['telefone1']!.text = formatarTelefone(d.telefone1);
    _c['telefone2']!.text = formatarTelefone(d.telefone2);
    _c['whatsapp']!.text = formatarTelefone(d.whatsapp);
    _c['email']!.text = d.email ?? '';
    _c['cep']!.text = formatarCep(d.cep);
    _c['logradouro']!.text = d.logradouro ?? '';
    _c['numero']!.text = d.numero ?? '';
    _c['complemento']!.text = d.complemento ?? '';
    _c['bairro']!.text = d.bairro ?? '';
    _c['cidade']!.text = d.cidade ?? '';
    _c['uf']!.text = d.uf ?? '';
    _c['referencia']!.text = d.referencia ?? '';
    _c['observacoes']!.text = d.observacoes ?? '';
    _ultimoCepBuscado = somenteDigitos(d.cep);
  }

  void _limpar() {
    setState(() {
      for (final c in _c.values) {
        c.clear();
      }
      _tipo = null;
      _dias = {};
      _frequencia = FrequenciaVisita.semanal;
      _referenciaVisita = null;
      _frequenciaInverno = null;
      _tipoFaltando = false;
      _mensagemCep = null;
      _ultimoCepBuscado = '';
      _form.currentState?.reset();
      final ficha = _ficha;
      if (ficha != null) _preencher(ficha.dados);
    });
  }

  DadosCliente _dados() {
    String t(String k) => _c[k]!.text;
    return DadosCliente(
      nome: t('nome'),
      tipo: _tipo!,
      documento: t('documento'),
      telefone1: t('telefone1'),
      telefone2: t('telefone2'),
      whatsapp: t('whatsapp'),
      email: t('email'),
      observacoes: t('observacoes'),
      cep: t('cep'),
      logradouro: t('logradouro'),
      numero: t('numero'),
      complemento: t('complemento'),
      bairro: t('bairro'),
      cidade: t('cidade'),
      uf: t('uf'),
      referencia: t('referencia'),
      diasAtendimento: _dias,
      frequenciaVisita: _frequencia,
      referenciaVisita: _referenciaVisita,
      frequenciaInverno: _frequenciaInverno,
    );
  }

  void _avisar(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? CoresAquaplin.erro : null,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // CEP
  // -------------------------------------------------------------------------

  Future<void> _buscarCep() async {
    final cep = somenteDigitos(_c['cep']!.text);
    if (cep.length != 8) {
      setState(() => _mensagemCep = 'Digite os 8 números do CEP.');
      return;
    }
    setState(() {
      _buscandoCep = true;
      _mensagemCep = null;
      _ultimoCepBuscado = cep;
    });
    final r = await ref.read(servicoCepProvider).consultar(cep);
    if (!mounted) return;
    setState(() {
      _buscandoCep = false;
      final e = r.endereco;
      if (e == null) {
        _mensagemCep = r.mensagem;
        return;
      }
      _c['cep']!.text = formatarCep(e.cep);
      _c['logradouro']!.text = e.logradouro ?? '';
      _c['bairro']!.text = e.bairro ?? '';
      _c['cidade']!.text = e.cidade ?? '';
      _c['uf']!.text = e.uf ?? '';
      _mensagemCep = 'Endereço preenchido pelo CEP. Informe o número.';
    });
    _focoNumero.requestFocus();
  }

  // -------------------------------------------------------------------------
  // CNPJ: preenche os campos vazios com os dados públicos da empresa
  // -------------------------------------------------------------------------

  Future<void> _buscarCnpj() async {
    final cnpj = somenteDigitos(_c['documento']!.text);
    if (cnpj.length != 14 || !cnpjValido(cnpj)) {
      setState(() => _mensagemCnpj = 'Digite um CNPJ válido (14 números).');
      return;
    }
    setState(() {
      _buscandoCnpj = true;
      _mensagemCnpj = null;
      _ultimoCnpjBuscado = cnpj;
    });
    final r = await ref.read(servicoCnpjProvider).consultar(cnpj);
    if (!mounted) return;
    final d = r.dados;
    if (d == null) {
      setState(() {
        _buscandoCnpj = false;
        _mensagemCnpj = r.mensagem;
      });
      return;
    }
    var preenchidos = 0;
    void preencher(String campo, String? valor) {
      final c = _c[campo]!;
      if (valor == null || valor.trim().isEmpty || c.text.trim().isNotEmpty) {
        return;
      }
      c.text = valor;
      preenchidos++;
    }

    setState(() {
      _buscandoCnpj = false;
      preencher('nome', d.razaoSocial);
      preencher(
        'telefone1',
        d.telefone == null ? null : formatarTelefone(d.telefone),
      );
      preencher('email', d.email);
      // O endereço só entra inteiro, se ainda não houver nenhum.
      if (_c['cep']!.text.trim().isEmpty &&
          _c['logradouro']!.text.trim().isEmpty) {
        if (d.cep != null) {
          _c['cep']!.text = formatarCep(d.cep);
          _ultimoCepBuscado = d.cep!;
          preenchidos++;
        }
        preencher('logradouro', d.logradouro);
        preencher('numero', d.numero);
        preencher('complemento', d.complemento);
        preencher('bairro', d.bairro);
        preencher('cidade', d.cidade);
        preencher('uf', d.uf);
      }
      if (d.nomeFantasia != null && _c['observacoes']!.text.trim().isEmpty) {
        _c['observacoes']!.text = 'Nome fantasia: ${d.nomeFantasia}';
        preenchidos++;
      }
      _mensagemCnpj = preenchidos == 0
          ? 'Empresa encontrada: ${d.razaoSocial}. Os campos já estavam '
                'preenchidos e não foram alterados.'
          : 'Dados de ${d.razaoSocial} preenchidos pelo CNPJ. Confira.';
    });
  }

  // -------------------------------------------------------------------------
  // Ações
  // -------------------------------------------------------------------------

  Future<void> _salvar() async {
    final valido = _form.currentState!.validate();
    setState(() => _tipoFaltando = _tipo == null);
    if (!valido || _tipo == null) {
      _avisar('Confira os campos destacados.', erro: true);
      return;
    }
    final dados = _dados();
    setState(() => _salvando = true);
    try {
      final avisos = await _servico.verificarDuplicidade(
        _executor,
        dados,
        ignorarId: widget.clienteId,
      );
      if (avisos.isNotEmpty) {
        if (!mounted) return;
        final continuar = await showDialog<bool>(
          context: context,
          builder: (_) => _DialogoDuplicidade(avisos: avisos),
        );
        if (continuar != true) return;
      }
      if (_novo) {
        final id = await _servico.criar(_executor, dados);
        ref.read(versaoClientesProvider.notifier).alterou();
        if (!mounted) return;
        _avisar('Cliente cadastrado.');
        ref.read(paginaAtivaProvider.notifier).abrirCliente(id);
      } else {
        await _servico.alterar(_executor, widget.clienteId!, dados);
        ref.read(versaoClientesProvider.notifier).alterou();
        if (!mounted) return;
        _avisar('Alterações salvas.');
        await _carregar();
      }
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      ref.read(versaoClientesProvider.notifier).alterou();
      if (!mounted) return;
      _avisar(sucesso);
      await _carregar();
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  Future<void> _arquivar() async {
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoArquivar(),
    );
    if (motivo == null) return;
    await _executar(
      () => _servico.arquivar(_executor, widget.clienteId!, motivo: motivo),
      'Cliente arquivado. O cadastro e o histórico continuam guardados.',
    );
  }

  Future<void> _reativar() async {
    final temporario = _ficha!.tipo == TipoCliente.temporario;
    final ok = await confirmar(
      context,
      titulo: 'Reativar cliente',
      mensagem: temporario
          ? 'O cliente volta a ser atendido na temporada atual (ou na '
                'próxima), com o mesmo cadastro e o mesmo código.'
          : 'O cliente volta para a lista de ativos com o mesmo cadastro e '
                'o mesmo código.',
      acao: 'Reativar',
    );
    if (!ok) return;
    await _executar(
      () => _servico.reativar(_executor, widget.clienteId!),
      'Cliente reativado.',
    );
  }

  Future<void> _excluir() async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir cadastro',
      mensagem:
          'Use a exclusão apenas para um cadastro feito por engano. Para um '
          'cliente que deixou de ser atendido, prefira Arquivar.\n\n'
          'O cadastro some das listas, mas o registro da exclusão fica no '
          'histórico do sistema.',
      acao: 'Excluir',
    );
    if (!ok) return;
    try {
      await _servico.excluir(_executor, widget.clienteId!);
      ref.read(versaoClientesProvider.notifier).alterou();
      if (!mounted) return;
      _avisar('Cadastro excluído.');
      ref.read(clienteAbertoProvider.notifier).fechar();
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  // -------------------------------------------------------------------------
  // Tela
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$_erro'),
            TextButton(
              onPressed: () =>
                  ref.read(clienteAbertoProvider.notifier).fechar(),
              child: const Text('Voltar à lista'),
            ),
          ],
        ),
      );
    }
    final sessao = ref.watch(sessaoProvider)!;
    final ficha = _ficha;
    final editavel = _podeEditar && !(ficha?.arquivado ?? false);

    final abas = ficha == null ? const <_Aba>[] : _abasVisiveis(sessao);
    final aba = abas.any((a) => a.id == _aba) ? _aba : _Aba.dados.id;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: _novo
            ? 'Cadastro de Cliente — novo'
            : 'Cadastro de Cliente — ${ficha!.codigo}',
        icone: Icons.person_outline,
        acoes: [
          TextButton.icon(
            key: const ValueKey('ficha.voltar'),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () => ref.read(clienteAbertoProvider.notifier).fechar(),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Lista de clientes'),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ficha != null) ...[
              _Cabecalho(ficha: ficha),
              _BarraAbas(
                abas: abas,
                atual: aba,
                aoEscolher: (id) {
                  setState(() => _aba = id);
                  if (id == _Aba.historico.id) _recarregarHistorico();
                },
              ),
              const SizedBox(height: 10),
            ],
            if (ficha == null || aba == _Aba.dados.id)
              _abaDados(sessao, editavel)
            else
              _conteudoAba(aba, ficha, sessao),
          ],
        ),
      ),
    );
  }

  List<_Aba> _abasVisiveis(SessaoAtiva sessao) => [
    for (final a in _Aba.values)
      if (!a.soEstoque || sessao.pode(P.estoqueVer)) a,
  ];

  Widget _abaDados(SessaoAtiva sessao, bool editavel) {
    // Ctrl+S salva o cliente (atalho de teclado do PC).
    return CallbackShortcuts(
      bindings: {
        if (editavel)
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () {
            if (!_salvando) _salvar();
          },
      },
      child: _formDados(sessao, editavel),
    );
  }

  Widget _formDados(SessaoAtiva sessao, bool editavel) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, limites) {
              final dados = _secaoDados(editavel);
              final endereco = _secaoEndereco(editavel);
              if (limites.maxWidth < 860) {
                return Column(
                  children: [dados, const SizedBox(height: 10), endereco],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: dados),
                  const SizedBox(width: 10),
                  Expanded(child: endereco),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          _secaoClassificacao(editavel),
          const SizedBox(height: 10),
          _secaoAtendimento(sessao, editavel),
          const SizedBox(height: 10),
          Secao(
            titulo: 'Observações gerais',
            child: _campo(
              'observacoes',
              '',
              editavel,
              linhas: 3,
              dica:
                  'Ex.: horário preferido, cachorro no quintal, '
                  'portão lateral…',
            ),
          ),
          const SizedBox(height: 12),
          _botoes(sessao, editavel),
          if (_novo) ...[
            const SizedBox(height: 12),
            const Secao(
              titulo: 'Piscinas, equipamentos e histórico',
              child: Text(
                'Salve o cliente para cadastrar as piscinas, os equipamentos, '
                'o estoque e os serviços.',
                style: TextStyle(color: CoresAquaplin.textoSecundario),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _conteudoAba(String aba, FichaCliente ficha, SessaoAtiva sessao) {
    final id = ficha.cliente.id;
    final arquivado = ficha.arquivado;
    return switch (aba) {
      'piscinas' => SecaoPiscinas(
        key: ValueKey('piscinas.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
        aoAlterar: _recarregarHistorico,
      ),
      'equipamentos' => SecaoEquipamentos(
        key: ValueKey('equipamentos.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
        aoAlterar: _recarregarHistorico,
      ),
      'agua' => SecaoAgua(
        key: ValueKey('agua.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
      ),
      'estoque' => SecaoEstoque(
        key: ValueKey('estoque.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
      ),
      'compras' => SecaoEstoque(
        key: ValueKey('compras.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
        compras: true,
      ),
      'servicos' => SecaoServicos(
        key: ValueKey('servicos.$id'),
        clienteId: id,
        natureza: NaturezaServico.rotina,
        clienteArquivado: arquivado,
        aoAlterar: _recarregarHistorico,
      ),
      'extras' => SecaoServicos(
        key: ValueKey('extras.$id'),
        clienteId: id,
        natureza: NaturezaServico.extra,
        clienteArquivado: arquivado,
        aoAlterar: _recarregarHistorico,
      ),
      'manutencoes' => SecaoManutencoes(
        key: ValueKey('manutencoes.$id'),
        clienteId: id,
        clienteArquivado: arquivado,
        aoAlterar: _recarregarHistorico,
      ),
      'historico' => _HistoricoAlteracoes(itens: _historico),
      _ => Secao(
        titulo: 'Documentos e fotos',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Todas as fotos e documentos do cliente: os do cadastro e os '
              'anexados em serviços, manutenções e equipamentos.',
              style: TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
            const SizedBox(height: 8),
            ListaAnexos(
              key: ValueKey('documentos.$id'),
              clienteId: id,
              podeAnexar: !arquivado,
              mostrarOrigem: true,
            ),
          ],
        ),
      ),
    };
  }

  Widget _campo(
    String chave,
    String rotulo,
    bool editavel, {
    String? Function(String?)? validar,
    TextInputType? teclado,
    int linhas = 1,
    String? dica,
    FocusNode? foco,
    List<TextInputFormatter>? formatos,
    ValueChanged<String>? aoMudar,
    Widget? sufixo,
    String? textoAjuda,
    CampoSugestao? sugestoes,
  }) {
    if (sugestoes != null && foco == null) {
      return ComSugestoes(
        campo: sugestoes,
        controller: _c[chave]!,
        ativo: editavel,
        construir: (f) => _campo(
          chave,
          rotulo,
          editavel,
          validar: validar,
          teclado: teclado,
          linhas: linhas,
          dica: dica,
          foco: f,
          formatos: formatos,
          aoMudar: aoMudar,
          sufixo: sufixo,
          textoAjuda: textoAjuda,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: ValueKey('ficha.$chave'),
        controller: _c[chave],
        readOnly: !editavel,
        focusNode: foco,
        keyboardType: teclado,
        maxLines: linhas,
        // Enter passa para o próximo campo.
        textInputAction: linhas == 1 ? TextInputAction.next : null,
        inputFormatters: formatos,
        onChanged: aoMudar,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validar,
        decoration: InputDecoration(
          labelText: rotulo.isEmpty ? null : rotulo,
          hintText: dica,
          suffixIcon: sufixo,
          helperText: textoAjuda,
          helperMaxLines: 2,
        ),
      ),
    );
  }

  Widget _linha(List<Widget> campos, {List<int>? flex}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < campos.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(flex: flex?[i] ?? 1, child: campos[i]),
      ],
    ],
  );

  static final _soDigitos = [
    FilteringTextInputFormatter.allow(RegExp(r'[\d()\-./ ]')),
  ];

  Widget _secaoDados(bool editavel) => Secao(
    titulo: 'Dados do Cliente',
    child: Column(
      children: [
        _campo(
          'nome',
          'Nome completo ou razão social *',
          editavel,
          validar: (v) => (v ?? '').trim().isEmpty ? 'Informe o nome.' : null,
        ),
        _campo(
          'documento',
          'CPF ou CNPJ',
          editavel,
          validar: validarDocumento,
          formatos: _soDigitos,
          aoMudar: (v) {
            final d = somenteDigitos(v);
            setState(() {}); // mostra/esconde o botão de busca
            if (d.length == 14 && cnpjValido(d) && d != _ultimoCnpjBuscado) {
              _buscarCnpj();
            }
          },
          sufixo:
              !editavel || somenteDigitos(_c['documento']!.text).length != 14
              ? null
              : _buscandoCnpj
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  key: const ValueKey('ficha.buscarCnpj'),
                  tooltip: 'Buscar dados da empresa pelo CNPJ',
                  icon: const Icon(Icons.travel_explore, size: 18),
                  onPressed: _buscarCnpj,
                ),
        ),
        if (_mensagemCnpj != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _mensagemCnpj!,
                key: const ValueKey('ficha.mensagemCnpj'),
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ),
          ),
        _linha([
          _campo(
            'telefone1',
            'Telefone principal',
            editavel,
            validar: validarTelefone,
            teclado: TextInputType.phone,
            formatos: _soDigitos,
            dica: '(48) 99999-0000',
          ),
          _campo(
            'telefone2',
            'Telefone secundário',
            editavel,
            validar: validarTelefone,
            teclado: TextInputType.phone,
            formatos: _soDigitos,
          ),
        ]),
        _linha([
          _campo(
            'whatsapp',
            'WhatsApp',
            editavel,
            validar: validarTelefone,
            teclado: TextInputType.phone,
            formatos: _soDigitos,
          ),
          _campo(
            'email',
            'E-mail',
            editavel,
            validar: validarEmail,
            teclado: TextInputType.emailAddress,
          ),
        ]),
      ],
    ),
  );

  Widget _secaoEndereco(bool editavel) => Secao(
    titulo: 'Endereço',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _linha(
          [
            _campo(
              'cep',
              'CEP',
              editavel,
              validar: validarCep,
              formatos: _soDigitos,
              aoMudar: (v) {
                final d = somenteDigitos(v);
                if (d.length == 8 && d != _ultimoCepBuscado) _buscarCep();
              },
              sufixo: !editavel
                  ? null
                  : _buscandoCep
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      key: const ValueKey('ficha.buscarCep'),
                      tooltip: 'Buscar endereço pelo CEP',
                      icon: const Icon(Icons.travel_explore, size: 18),
                      onPressed: _buscarCep,
                    ),
            ),
            if (_mensagemCep != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _mensagemCep!,
                  key: const ValueKey('ficha.mensagemCep'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
          ],
          flex: [2, 3],
        ),
        _campo('logradouro', 'Endereço (rua, avenida…)', editavel),
        _linha(
          [
            _campo('numero', 'Número', editavel, foco: _focoNumero),
            _campo('complemento', 'Complemento', editavel),
          ],
          flex: [1, 2],
        ),
        _linha(
          [
            _campo(
              'bairro',
              'Bairro',
              editavel,
              sugestoes: CampoSugestao.bairro,
            ),
            _campo(
              'cidade',
              'Cidade',
              editavel,
              sugestoes: CampoSugestao.cidade,
            ),
            _campo(
              'uf',
              'UF',
              editavel,
              validar: validarUf,
              formatos: [
                LengthLimitingTextInputFormatter(2),
                FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
              ],
            ),
          ],
          flex: [3, 3, 1],
        ),
        _campo(
          'referencia',
          'Referência para localização',
          editavel,
          dica: 'Ex.: casa azul ao lado da padaria',
        ),
      ],
    ),
  );

  Widget _secaoClassificacao(bool editavel) {
    final ficha = _ficha;
    final explicacao = switch (_tipo) {
      TipoCliente.fixo =>
        'Atendido o ano inteiro. Entra na contagem de clientes ativos.',
      TipoCliente.temporario =>
        'Atendido na temporada de verão (novembro a abril). Conta como ativo '
            'durante a temporada; ao final, o sistema pede sua confirmação '
            'para arquivar, e na próxima temporada ele é reativado com o '
            'mesmo código.',
      TipoCliente.avulso =>
        'Serviços extras ou pontuais. Fica guardado para consultas, mas não '
            'entra na contagem de clientes ativos.',
      null => 'Escolha o tipo do cliente.',
    };
    return Secao(
      titulo: 'Tipo de cliente *',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<TipoCliente>(
            key: const ValueKey('ficha.tipo'),
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              for (final t in TipoCliente.values)
                ButtonSegment(
                  value: t,
                  label: Text(t.nome, key: ValueKey('ficha.tipo.${t.codigo}')),
                ),
            ],
            selected: {?_tipo},
            onSelectionChanged: editavel
                ? (s) => setState(() {
                    _tipo = s.isEmpty ? _tipo : s.single;
                    _tipoFaltando = false;
                  })
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            _tipoFaltando ? 'O tipo de cliente é obrigatório.' : explicacao,
            style: TextStyle(
              fontSize: 12,
              color: _tipoFaltando
                  ? CoresAquaplin.erro
                  : CoresAquaplin.textoSecundario,
            ),
          ),
          if (ficha != null && ficha.temporadas.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Temporadas',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: CoresAquaplin.marinho,
              ),
            ),
            for (final t in ficha.temporadas)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${t.temporada.nome}: ativado em '
                  '${formatarDataHora(t.vinculo.ativadoEm)}'
                  '${t.vinculo.encerradoEm == null ? '' : ' · encerrado em ${formatarDataHora(t.vinculo.encerradoEm!)}'}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// Próximo dia (a partir de hoje) que bate com os dias marcados.
  DateTime? _proximoDiaMarcado() {
    if (_dias.isEmpty) return null;
    final hoje = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final d = DateTime(hoje.year, hoje.month, hoje.day + i);
      if (_dias.contains(DiaSemana.daData(d))) return d;
    }
    return null;
  }

  /// Dias de atendimento e mensalidade (o valor só para admin e gestor).
  Widget _secaoAtendimento(SessaoAtiva sessao, bool editavel) {
    final verValor = sessao.pode(P.mensalidadesGerenciar);
    final dias = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dias de atendimento',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: CoresAquaplin.marinho,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final d in DiaSemana.values)
              FilterChip(
                key: ValueKey('ficha.dia.${d.codigo}'),
                label: Text(d.curto),
                tooltip: d.nome,
                showCheckmark: false,
                selected: _dias.contains(d),
                selectedColor: CoresAquaplin.marinho,
                labelStyle: TextStyle(
                  color: _dias.contains(d) ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: editavel
                    ? (v) => setState(() {
                        v ? _dias.add(d) : _dias.remove(d);
                      })
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<FrequenciaVisita>(
                key: const ValueKey('ficha.frequencia'),
                initialValue: _frequencia,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Frequência da visita',
                  isDense: true,
                ),
                items: [
                  for (final f in FrequenciaVisita.values)
                    DropdownMenuItem(value: f, child: Text(f.nome)),
                ],
                onChanged: editavel
                    ? (v) => setState(() {
                        _frequencia = v ?? FrequenciaVisita.semanal;
                        if (_frequencia != FrequenciaVisita.semanal) {
                          _referenciaVisita ??= _proximoDiaMarcado();
                        }
                      })
                    : null,
              ),
            ),
            SizedBox(
              width: 380,
              child: DropdownButtonFormField<FrequenciaVisita?>(
                key: const ValueKey('ficha.frequenciaInverno'),
                initialValue: _frequenciaInverno,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'No inverno (${_inverno.texto})',
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Igual ao resto do ano'),
                  ),
                  for (final f in FrequenciaVisita.values)
                    DropdownMenuItem(value: f, child: Text(f.nome)),
                ],
                onChanged: editavel
                    ? (v) => setState(() => _frequenciaInverno = v)
                    : null,
              ),
            ),
            if (_frequencia != FrequenciaVisita.semanal ||
                (_frequenciaInverno ?? FrequenciaVisita.semanal) !=
                    FrequenciaVisita.semanal)
              OutlinedButton.icon(
                key: const ValueKey('ficha.referenciaVisita'),
                onPressed: !editavel
                    ? null
                    : () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _referenciaVisita ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(DateTime.now().year + 2),
                          helpText:
                              'Data de uma visita (a próxima ou a última)',
                        );
                        if (d != null) setState(() => _referenciaVisita = d);
                      },
                icon: const Icon(Icons.event, size: 18),
                label: Text(
                  _referenciaVisita == null
                      ? 'Informar a data de uma visita'
                      : 'Visita de referência: ${formatarData(_referenciaVisita!)}',
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          editavel
              ? 'Marque um ou mais dias e clique em "Salvar cliente". '
                    'O técnico vê os dias no celular.'
              : DiaSemana.descrever(_dias),
          style: const TextStyle(
            fontSize: 12,
            color: CoresAquaplin.textoSecundario,
          ),
        ),
      ],
    );
    final ficha = _ficha;
    final mensalidade = !verValor
        ? null
        : ficha == null
        ? const Text(
            'Salve o cliente para informar a mensalidade.',
            style: TextStyle(color: CoresAquaplin.textoSecundario),
          )
        : BlocoMensalidade(
            key: ValueKey('mensalidade.${ficha.cliente.id}'),
            clienteId: ficha.cliente.id,
            editavel: !ficha.arquivado,
          );
    return Secao(
      titulo: verValor ? 'Atendimento e mensalidade' : 'Atendimento',
      child: LayoutBuilder(
        builder: (context, limites) {
          if (mensalidade == null) return dias;
          if (limites.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [dias, const Divider(height: 24), mensalidade],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: dias),
              const SizedBox(height: 120, child: VerticalDivider(width: 32)),
              Expanded(child: mensalidade),
            ],
          );
        },
      ),
    );
  }

  Widget _botoes(SessaoAtiva sessao, bool editavel) {
    final ficha = _ficha;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (editavel)
          FilledButton.icon(
            key: const ValueKey('ficha.salvar'),
            onPressed: _salvando ? null : _salvar,
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Salvar cliente (Ctrl+S)'),
          ),
        if (editavel)
          OutlinedButton.icon(
            key: const ValueKey('ficha.limpar'),
            onPressed: _limpar,
            icon: const Icon(Icons.cleaning_services_outlined, size: 18),
            label: Text(_novo ? 'Limpar' : 'Desfazer alterações'),
          ),
        if (ficha != null && sessao.pode(P.clientesArquivar))
          ficha.arquivado
              ? FilledButton.tonalIcon(
                  key: const ValueKey('ficha.reativar'),
                  onPressed: _reativar,
                  icon: const Icon(Icons.unarchive_outlined, size: 18),
                  label: const Text('Reativar cliente'),
                )
              : OutlinedButton.icon(
                  key: const ValueKey('ficha.arquivar'),
                  onPressed: _arquivar,
                  icon: const Icon(Icons.archive_outlined, size: 18),
                  label: const Text('Arquivar'),
                ),
        if (ficha != null &&
            ficha.arquivado == false &&
            ficha.tipo == TipoCliente.temporario &&
            ficha.temporadas.every((t) => t.vinculo.encerradoEm != null) &&
            sessao.pode(P.clientesArquivar))
          FilledButton.tonal(
            onPressed: _reativar,
            child: const Text('Incluir na temporada'),
          ),
        if (ficha != null && sessao.pode(P.clientesExcluir))
          TextButton.icon(
            key: const ValueKey('ficha.excluir'),
            style: TextButton.styleFrom(foregroundColor: CoresAquaplin.erro),
            onPressed: _excluir,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Excluir (cadastro por engano)'),
          ),
      ],
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.ficha});

  final FichaCliente ficha;

  @override
  Widget build(BuildContext context) {
    final c = ficha.cliente;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(
        spacing: 24,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            ficha.codigo,
            key: const ValueKey('ficha.codigo'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.marinho,
            ),
          ),
          Text('Cadastrado em ${formatarDataHora(c.criadoEm)}'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: ficha.arquivado
                  ? const Color(0xFFECEFF1)
                  : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              ficha.arquivado
                  ? 'Arquivado em ${formatarDataHora(c.arquivadoEm!)}'
                        '${c.motivoArquivamento == null ? '' : ' · ${c.motivoArquivamento}'}'
                  : 'Ativo',
              key: const ValueKey('ficha.situacao'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ficha.arquivado
                    ? CoresAquaplin.textoSecundario
                    : CoresAquaplin.sucesso,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoricoAlteracoes extends StatelessWidget {
  const _HistoricoAlteracoes({required this.itens});

  final List<ItemHistorico> itens;

  static const _nomesCampos = {
    'nome': 'Nome',
    'frequencia_visita': 'Frequência da visita',
    'referencia_visita': 'Visita de referência',
    'documento': 'CPF/CNPJ',
    'tipo': 'Tipo',
    'telefone1': 'Telefone principal',
    'telefone2': 'Telefone secundário',
    'whatsapp': 'WhatsApp',
    'email': 'E-mail',
    'observacoes': 'Observações',
    'dias_atendimento': 'Dias de atendimento',
    'cep': 'CEP',
    'logradouro': 'Endereço',
    'numero': 'Número',
    'complemento': 'Complemento',
    'bairro': 'Bairro',
    'cidade': 'Cidade',
    'uf': 'UF',
    'referencia': 'Referência',
    // Piscinas
    'identificacao': 'Nome',
    'fabricante': 'Fabricante',
    'material': 'Material',
    'formato': 'Formato',
    'comprimento': 'Comprimento (m)',
    'largura': 'Largura (m)',
    'diametro': 'Diâmetro (m)',
    'profundidade_minima': 'Profundidade mínima (m)',
    'profundidade_maxima': 'Profundidade máxima (m)',
    'profundidade_media': 'Profundidade média (m)',
    'profundidade_media_manual': 'Média informada à mão',
    'volume_m3': 'Volume (m³)',
    'sistema_tratamento': 'Sistema de tratamento',
    'revestimento': 'Revestimento',
    'tipo_agua': 'Tipo de água',
    'filtragem': 'Filtragem',
    'cloracao': 'Cloração',
    'aquecimento': 'Aquecimento',
    'hidromassagem': 'Hidromassagem',
    'cascata': 'Cascata',
    'iluminacao': 'Iluminação',
    'gerador': 'Gerador',
    'outros_acessorios': 'Outros acessórios',
    'local': 'Local',
    // Equipamentos
    'categoria': 'Categoria',
    'piscina': 'Piscina',
    'marca': 'Marca',
    'modelo': 'Modelo',
    'numero_serie': 'Número de série',
    'potencia': 'Potência',
    'tensao': 'Tensão',
    'data_instalacao': 'Data de instalação',
    'estado_conservacao': 'Estado de conservação',
    'regime': 'Horário de funcionamento',
    'situacao': 'Situação',
    'valor_kwh': 'R\$/kWh',
    // Serviços
    'natureza': 'Natureza',
    'data': 'Data',
    'descricao': 'Descrição',
    'responsavel': 'Responsável',
    'equipamentos': 'Equipamentos',
    'materiais': 'Materiais',
  };

  static String _descricao(ItemHistorico i) {
    final r = i.registro;
    final (criado, arquivado, restaurado, excluido) = switch (r.tabela) {
      'piscinas' => ('cadastrada', 'desativada', 'reativada', 'excluída'),
      'servicos' => ('registrado', 'arquivado', 'restaurado', 'excluído'),
      'manutencoes' => ('registrada', 'arquivada', 'restaurada', 'excluída'),
      'equipamentos' => (
        'cadastrado',
        'saiu de uso',
        'voltou a ser usado',
        'excluído',
      ),
      _ => (
        'Cadastro criado',
        'Cliente arquivado',
        'Cliente reativado',
        'Cadastro excluído',
      ),
    };
    final texto = switch (r.operacao) {
      OperacaoAuditoria.criacao => criado,
      OperacaoAuditoria.arquivamento => arquivado,
      OperacaoAuditoria.restauracao => restaurado,
      OperacaoAuditoria.exclusao => excluido,
      _ when r.campo == 'dias_atendimento' =>
        'Dias de atendimento: '
            '${DiaSemana.descrever(DiaSemana.lerTexto(r.valorAnterior))} → '
            '${DiaSemana.descrever(DiaSemana.lerTexto(r.valorNovo))}',
      _ =>
        '${_nomesCampos[r.campo] ?? r.campo}: '
            '${r.valorAnterior ?? '(vazio)'} → ${r.valorNovo ?? '(vazio)'}',
    };
    final contexto = i.contexto;
    if (contexto == null) return texto;
    return r.operacao == OperacaoAuditoria.alteracao
        ? '$contexto – $texto'
        : '$contexto $texto';
  }

  @override
  Widget build(BuildContext context) {
    return Secao(
      titulo: 'Histórico de alterações',
      child: itens.isEmpty
          ? const Text('Nenhuma alteração registrada.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final i in itens)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            formatarDataHora(i.registro.registradoEm),
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _descricao(i),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        SizedBox(
                          width: 160,
                          child: Text(
                            i.usuarioNome ?? '',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CoresAquaplin.textoSecundario,
                            ),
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

class _DialogoDuplicidade extends ConsumerWidget {
  const _DialogoDuplicidade({required this.avisos});

  final List<AvisoDuplicidade> avisos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final impede = avisos.any((a) => a.impede);
    return AlertDialog(
      title: const Text('Possível cliente repetido'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              impede
                  ? 'Já existe um cliente com este CPF/CNPJ. Abra o cadastro '
                        'existente (e reative-o, se estiver arquivado) em vez '
                        'de criar outro.'
                  : 'Encontramos cadastros parecidos. Se for a mesma pessoa, '
                        'abra o cadastro existente em vez de criar outro.',
            ),
            const SizedBox(height: 10),
            for (final a in avisos)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${a.codigo} – ${a.existente.nome}'),
                subtitle: Text(a.motivo),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                    ref
                        .read(paginaAtivaProvider.notifier)
                        .abrirCliente(a.existente.id);
                  },
                  child: const Text('Abrir'),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Voltar'),
        ),
        if (!impede)
          FilledButton(
            key: const ValueKey('duplicidade.salvar'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Não é a mesma pessoa, salvar'),
          ),
      ],
    );
  }
}

class _DialogoArquivar extends StatefulWidget {
  const _DialogoArquivar();

  @override
  State<_DialogoArquivar> createState() => _DialogoArquivarState();
}

class _DialogoArquivarState extends State<_DialogoArquivar> {
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Arquivar cliente'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'O cliente sai da lista de ativos e da contagem, mas nada é '
              'apagado: cadastro, código, piscinas, produtos e histórico '
              'continuam guardados e ele pode ser reativado depois.',
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('arquivar.motivo'),
              controller: _motivo,
              decoration: const InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Ex.: encerrou o contrato, vendeu a casa…',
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
          key: const ValueKey('arquivar.ok'),
          onPressed: () => Navigator.of(context).pop(_motivo.text),
          child: const Text('Arquivar'),
        ),
      ],
    );
  }
}

/// Abas da ficha (documento, item 10).
enum _Aba {
  dados('dados', 'Dados gerais', Icons.badge_outlined),
  piscinas('piscinas', 'Piscinas', Icons.pool_outlined),
  equipamentos('equipamentos', 'Equipamentos', Icons.settings_outlined),
  agua('agua', 'Água', Icons.water_drop_outlined),
  estoque('estoque', 'Estoque', Icons.inventory_2_outlined, soEstoque: true),
  compras('compras', 'Compras', Icons.shopping_cart_outlined, soEstoque: true),
  servicos('servicos', 'Serviços realizados', Icons.cleaning_services_outlined),
  extras('extras', 'Serviços extras', Icons.handyman_outlined),
  manutencoes('manutencoes', 'Manutenções', Icons.build_outlined),
  historico('historico', 'Histórico', Icons.history),
  documentos('documentos', 'Documentos e fotos', Icons.photo_library_outlined);

  const _Aba(this.id, this.rotulo, this.icone, {this.soEstoque = false});

  final String id;
  final String rotulo;
  final IconData icone;
  final bool soEstoque;
}

class _BarraAbas extends StatelessWidget {
  const _BarraAbas({
    required this.abas,
    required this.atual,
    required this.aoEscolher,
  });

  final List<_Aba> abas;
  final String atual;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Wrap(
        children: [
          for (final a in abas)
            InkWell(
              key: ValueKey('ficha.aba.${a.id}'),
              onTap: () => aoEscolher(a.id),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: a.id == atual ? const Color(0xFFE8EEF8) : null,
                  border: Border(
                    bottom: BorderSide(
                      width: 3,
                      color: a.id == atual
                          ? CoresAquaplin.marinho
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      a.icone,
                      size: 16,
                      color: a.id == atual
                          ? CoresAquaplin.marinho
                          : CoresAquaplin.textoSecundario,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      a.rotulo,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: a.id == atual
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: a.id == atual
                            ? CoresAquaplin.marinho
                            : CoresAquaplin.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
