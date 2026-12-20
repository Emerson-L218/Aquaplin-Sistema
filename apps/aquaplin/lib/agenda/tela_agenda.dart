import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart'
    show
        CampoBusca,
        Escolha,
        buscarClientes,
        mostrarAviso,
        mostrarErro,
        pedirMotivo;
import '../servicos/servicos_cliente.dart' show DialogoServicoDetalhe;
import '../shell/estado_shell.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String _hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

DateTime _soDia(DateTime d) => DateTime(d.year, d.month, d.day);

/// Segunda-feira da semana de [d].
DateTime _segunda(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));

Color corSituacao(SituacaoServico s) => switch (s) {
  SituacaoServico.agendado => CoresAquaplin.medio,
  SituacaoServico.emAndamento => CoresAquaplin.alerta,
  SituacaoServico.concluido => CoresAquaplin.sucesso,
  SituacaoServico.cancelado => CoresAquaplin.textoSecundario,
};

enum _Visao { mes, semana }

/// Agenda › Agenda de serviços: visitas do mês ou da semana, por técnico e
/// situação. As visitas são os próprios serviços (com número de OS).
class TelaAgenda extends ConsumerStatefulWidget {
  const TelaAgenda({super.key});

  @override
  ConsumerState<TelaAgenda> createState() => _TelaAgendaState();
}

class _TelaAgendaState extends ConsumerState<TelaAgenda> {
  _Visao _visao = _Visao.mes;
  DateTime _ref = _soDia(DateTime.now());
  DateTime _dia = _soDia(DateTime.now());
  String? _tecnico; // null = todos; '' = sem técnico
  SituacaoServico? _situacao;
  List<ItemAgenda>? _itens;
  List<UsuarioRow> _usuarios = const [];
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  (DateTime, DateTime) get _intervalo {
    if (_visao == _Visao.semana) {
      final ini = _segunda(_ref);
      return (ini, ini.add(const Duration(days: 7)));
    }
    // Mês inteiro em semanas completas (segunda a domingo).
    final ini = _segunda(DateTime(_ref.year, _ref.month));
    final ultimo = DateTime(_ref.year, _ref.month + 1, 0);
    final fim = _segunda(ultimo).add(const Duration(days: 7));
    return (ini, fim);
  }

  Future<void> _carregar() async {
    final (ini, fim) = _intervalo;
    try {
      final agenda = ref.read(servicoAgendaProvider);
      final itens = await agenda.periodo(
        _u,
        ini,
        fim,
        tecnicoId: _tecnico,
        situacoes: _situacao == null ? null : {_situacao!},
      );
      final usuarios = await agenda.atendimentos.responsaveis(_u);
      if (mounted) {
        setState(() {
          _itens = itens;
          _usuarios = usuarios;
        });
      }
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  void _alterou() => ref.read(versaoAgendaProvider.notifier).alterou();

  void _mover(int passo) {
    setState(() {
      _ref = _visao == _Visao.mes
          ? DateTime(_ref.year, _ref.month + passo)
          : _ref.add(Duration(days: 7 * passo));
      _dia = _visao == _Visao.mes ? _ref : _segunda(_ref);
    });
    _carregar();
  }

  Future<void> _agendar([DateTime? dia]) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoAgendar(dia: dia ?? _dia, usuarios: _usuarios),
    );
    if (ok == true) {
      _alterou();
      if (mounted) mostrarAviso(context, 'Visita agendada.');
    }
  }

  Future<void> _gerarRotina() async {
    final n = await showDialog<int>(
      context: context,
      builder: (_) => DialogoGerarRotina(
        mes: DateTime(_ref.year, _ref.month),
        usuarios: _usuarios,
      ),
    );
    if (n != null) {
      _alterou();
      if (mounted) {
        mostrarAviso(
          context,
          n == 0 ? 'Nenhuma visita nova.' : '$n visita(s) agendada(s).',
        );
      }
    }
  }

  Future<void> _abrir(ItemAgenda i) async {
    final alterou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoServicoDetalhe(
        servicoId: i.servico.id,
        clienteId: i.cliente.id,
        clienteArquivado: i.cliente.arquivadoEm != null,
      ),
    );
    if (alterou == true) _alterou();
  }

  Future<void> _reagendar(ItemAgenda i) async {
    final data = await showDatePicker(
      context: context,
      initialDate: i.servico.data,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 3),
      helpText: 'Nova data da visita',
    );
    if (data == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(i.servico.data),
      helpText: 'Nova hora',
    );
    if (hora == null) return;
    try {
      await ref
          .read(servicoAgendaProvider)
          .reagendar(
            _u,
            i.servico.id,
            DateTime(data.year, data.month, data.day, hora.hour, hora.minute),
          );
      _alterou();
      if (mounted) mostrarAviso(context, 'Visita reagendada.');
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  /// Arrastar e soltar: muda a visita de dia mantendo a hora.
  Future<void> _moverPara(ItemAgenda i, DateTime dia) async {
    final antes = i.servico.data;
    final nova = DateTime(
      dia.year,
      dia.month,
      dia.day,
      antes.hour,
      antes.minute,
    );
    final agenda = ref.read(servicoAgendaProvider);
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await agenda.reagendar(_u, i.servico.id, nova);
      setState(() => _dia = _soDia(nova));
      _alterou();
      mensageiro.hideCurrentSnackBar();
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            'Visita de ${i.cliente.nome} passou para '
            '${formatarData(nova)}.',
          ),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () async {
              try {
                await agenda.reagendar(_u, i.servico.id, antes);
                _alterou();
              } on Object catch (e) {
                if (mounted) mostrarErro(context, e);
              }
            },
          ),
        ),
      );
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  bool get _podeArrastar => ref.read(sessaoProvider)!.pode(P.agendaGerenciar);

  /// Torna a visita arrastável (só as ainda agendadas, e só para quem
  /// gerencia a agenda).
  Widget _arrastavel(ItemAgenda i, Widget child) {
    if (!_podeArrastar || i.situacao != SituacaoServico.agendado) {
      return child;
    }
    return Draggable<ItemAgenda>(
      data: i,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            '${_hora(i.servico.data)} ${i.cliente.nome}',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: child),
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: child),
    );
  }

  /// Dia que aceita uma visita solta em cima dele.
  Widget _alvo(DateTime dia, Widget Function(bool destaque) construir) {
    return DragTarget<ItemAgenda>(
      onWillAcceptWithDetails: (d) => _soDia(d.data.servico.data) != dia,
      onAcceptWithDetails: (d) => _moverPara(d.data, dia),
      builder: (context, candidatos, _) => construir(candidatos.isNotEmpty),
    );
  }

  Future<void> _cancelar(ItemAgenda i) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Cancelar a visita de ${i.cliente.nome}',
      rotulo: 'Motivo *',
      confirmar: 'Cancelar visita',
    );
    if (motivo == null) return;
    try {
      await ref.read(servicoAgendaProvider).cancelar(_u, i.servico.id, motivo);
      _alterou();
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoAgendaProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final sessao = ref.watch(sessaoProvider)!;
    final gerencia = sessao.pode(P.agendaGerenciar);
    final itens = _itens;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Agenda de serviços',
        icone: Icons.calendar_month,
        preencher: true,
        acoes: [
          if (gerencia) ...[
            TextButton.icon(
              key: const ValueKey('agenda.gerar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: _gerarRotina,
              icon: const Icon(Icons.event_repeat, size: 18),
              label: const Text('Gerar visitas do mês'),
            ),
            TextButton.icon(
              key: const ValueKey('agenda.agendar'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: _agendar,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Agendar visita'),
            ),
          ],
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _barra(),
            const SizedBox(height: 8),
            Expanded(
              child: itens == null
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _visao == _Visao.mes
                              ? _grade(itens)
                              : _semana(itens),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 340,
                          child: _listaDoDia(itens, gerencia),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barra() {
    final titulo = _visao == _Visao.mes
        ? '${_meses[_ref.month - 1]} de ${_ref.year}'
        : 'Semana de ${formatarData(_segunda(_ref))}';
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          key: const ValueKey('agenda.anterior'),
          onPressed: () => _mover(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        SizedBox(
          width: 190,
          child: Text(
            titulo,
            key: const ValueKey('agenda.titulo'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          key: const ValueKey('agenda.proximo'),
          onPressed: () => _mover(1),
          icon: const Icon(Icons.chevron_right),
        ),
        OutlinedButton(
          onPressed: () {
            setState(() {
              _ref = _soDia(DateTime.now());
              _dia = _ref;
            });
            _carregar();
          },
          child: const Text('Hoje'),
        ),
        SegmentedButton<_Visao>(
          segments: const [
            ButtonSegment(value: _Visao.mes, label: Text('Mês')),
            ButtonSegment(value: _Visao.semana, label: Text('Semana')),
          ],
          selected: {_visao},
          onSelectionChanged: (v) {
            setState(() {
              _visao = v.first;
              _ref = _dia;
            });
            _carregar();
          },
        ),
        SizedBox(
          width: 200,
          child: DropdownButtonFormField<String?>(
            key: const ValueKey('agenda.tecnico'),
            initialValue: _tecnico,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Técnico',
              isDense: true,
            ),
            items: [
              const DropdownMenuItem<String?>(child: Text('Todos')),
              const DropdownMenuItem<String?>(
                value: '',
                child: Text('Sem técnico'),
              ),
              for (final u in _usuarios)
                DropdownMenuItem<String?>(value: u.id, child: Text(u.nome)),
            ],
            onChanged: (v) {
              setState(() => _tecnico = v);
              _carregar();
            },
          ),
        ),
        SizedBox(
          width: 180,
          child: DropdownButtonFormField<SituacaoServico?>(
            key: const ValueKey('agenda.situacao'),
            initialValue: _situacao,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Situação',
              isDense: true,
            ),
            items: [
              const DropdownMenuItem<SituacaoServico?>(child: Text('Todas')),
              for (final s in SituacaoServico.values)
                DropdownMenuItem<SituacaoServico?>(
                  value: s,
                  child: Text(s.nome),
                ),
            ],
            onChanged: (v) {
              setState(() => _situacao = v);
              _carregar();
            },
          ),
        ),
      ],
    );
  }

  Map<DateTime, List<ItemAgenda>> _porDia(List<ItemAgenda> itens) {
    final m = <DateTime, List<ItemAgenda>>{};
    for (final i in itens) {
      m.putIfAbsent(_soDia(i.servico.data), () => []).add(i);
    }
    return m;
  }

  Widget _cabecalhoSemana() => Row(
    children: [
      for (final d in DiaSemana.values)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              d.curto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: CoresAquaplin.marinho,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _grade(List<ItemAgenda> itens) {
    final porDia = _porDia(itens);
    final (ini, fim) = _intervalo;
    final semanas = fim.difference(ini).inDays ~/ 7;
    final hoje = _soDia(DateTime.now());
    return Column(
      children: [
        _cabecalhoSemana(),
        for (var w = 0; w < semanas; w++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: _celula(
                      DateTime(ini.year, ini.month, ini.day + w * 7 + d),
                      porDia,
                      hoje,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _celula(
    DateTime dia,
    Map<DateTime, List<ItemAgenda>> porDia,
    DateTime hoje,
  ) {
    final doDia = porDia[dia] ?? const [];
    final foraDoMes = dia.month != _ref.month;
    final selecionado = dia == _dia;
    final ativos = doDia
        .where((i) => i.situacao != SituacaoServico.cancelado)
        .toList();
    return _alvo(
      dia,
      (destaque) => InkWell(
        key: ValueKey('agenda.dia.${formatarData(dia)}'),
        onTap: () => setState(() => _dia = dia),
        onDoubleTap: ref.read(sessaoProvider)!.pode(P.agendaGerenciar)
            ? () => _agendar(dia)
            : null,
        child: Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: destaque
                ? const Color(0xFFC9DCF3)
                : selecionado
                ? const Color(0xFFDCE7F5)
                : foraDoMes
                ? const Color(0xFFF6F8FB)
                : Colors.white,
            border: Border.all(
              color: dia == hoje ? CoresAquaplin.medio : CoresAquaplin.borda,
              width: dia == hoje ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${dia.day}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: foraDoMes ? CoresAquaplin.textoSecundario : null,
                ),
              ),
              for (final i in ativos.take(3))
                _arrastavel(
                  i,
                  Text(
                    '${i.temHora ? '${_hora(i.servico.data)} ' : ''}${i.cliente.nome}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: corSituacao(i.situacao),
                    ),
                  ),
                ),
              if (ativos.length > 3)
                Text(
                  '+${ativos.length - 3}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _semana(List<ItemAgenda> itens) {
    final porDia = _porDia(itens);
    final ini = _segunda(_ref);
    return Column(
      children: [
        _cabecalhoSemana(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var d = 0; d < 7; d++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final dia = DateTime(ini.year, ini.month, ini.day + d);
                      final lista = porDia[dia] ?? const [];
                      return _alvo(
                        dia,
                        (destaque) => InkWell(
                          onTap: () => setState(() => _dia = dia),
                          child: Container(
                            margin: const EdgeInsets.all(1),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: destaque
                                  ? const Color(0xFFC9DCF3)
                                  : dia == _dia
                                  ? const Color(0xFFDCE7F5)
                                  : Colors.white,
                              border: Border.all(color: CoresAquaplin.borda),
                            ),
                            child: ListView(
                              children: [
                                Text(
                                  formatarData(dia).substring(0, 5),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                for (final i in lista)
                                  _arrastavel(
                                    i,
                                    Card(
                                      margin: const EdgeInsets.only(top: 4),
                                      child: InkWell(
                                        onTap: () => _abrir(i),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: Text(
                                            '${i.temHora ? _hora(i.servico.data) : ''}\n'
                                            '${i.cliente.nome}\n${i.tipo}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: corSituacao(i.situacao),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _listaDoDia(List<ItemAgenda> itens, bool gerencia) {
    final lista = itens.where((i) => _soDia(i.servico.data) == _dia).toList();
    return Secao(
      titulo:
          '${DiaSemana.daData(_dia).nome}, ${formatarData(_dia)} · '
          '${lista.length} serviço(s)',
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (lista.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Nada marcado neste dia.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              ),
            for (final i in lista)
              _arrastavel(
                i,
                ListTile(
                  key: ValueKey('agenda.item.${i.cliente.nome}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => _abrir(i),
                  leading: Icon(
                    Icons.circle,
                    size: 12,
                    color: corSituacao(i.situacao),
                  ),
                  title: Text(
                    '${i.temHora ? '${_hora(i.servico.data)} · ' : ''}${i.cliente.nome}',
                  ),
                  subtitle: Text(
                    [
                      formatarNumeroOs(i.servico.numeroOs),
                      i.tipo,
                      i.tecnico ?? 'sem técnico',
                      i.situacao.nome,
                      if (i.servico.checkinEm != null)
                        'chegou ${_hora(i.servico.checkinEm!)}',
                      if (i.servico.checkoutEm != null)
                        'saiu ${_hora(i.servico.checkoutEm!)}',
                    ].join(' · '),
                  ),
                  trailing: PopupMenuButton<String>(
                    key: ValueKey('agenda.menu.${i.cliente.nome}'),
                    onSelected: (v) => switch (v) {
                      'reagendar' => _reagendar(i),
                      'cancelar' => _cancelar(i),
                      _ =>
                        ref
                            .read(paginaAtivaProvider.notifier)
                            .abrirCliente(i.cliente.id),
                    },
                    itemBuilder: (_) => [
                      if (gerencia && i.situacao == SituacaoServico.agendado)
                        const PopupMenuItem(
                          value: 'reagendar',
                          child: Text('Reagendar'),
                        ),
                      if (gerencia &&
                          (i.situacao == SituacaoServico.agendado ||
                              i.situacao == SituacaoServico.emAndamento))
                        const PopupMenuItem(
                          value: 'cancelar',
                          child: Text('Cancelar visita'),
                        ),
                      const PopupMenuItem(
                        value: 'ficha',
                        child: Text('Abrir ficha do cliente'),
                      ),
                    ],
                  ),
                ),
              ),
            if (gerencia)
              TextButton.icon(
                onPressed: () => _agendar(_dia),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Agendar neste dia'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Agendar uma visita (cliente, tipo, data, hora, técnico, duração).
class DialogoAgendar extends ConsumerStatefulWidget {
  const DialogoAgendar({
    super.key,
    required this.dia,
    required this.usuarios,
    this.cliente,
  });

  final DateTime dia;
  final List<UsuarioRow> usuarios;
  final Escolha? cliente;

  @override
  ConsumerState<DialogoAgendar> createState() => _DialogoAgendarState();
}

class _DialogoAgendarState extends ConsumerState<DialogoAgendar> {
  Escolha? _cliente;
  List<TipoServicoRow> _tipos = const [];
  String? _tipoId;
  late DateTime _data = widget.dia;
  TimeOfDay _hora = const TimeOfDay(hour: 8, minute: 0);
  String? _tecnicoId;
  NaturezaServico _natureza = NaturezaServico.rotina;
  final _duracao = TextEditingController(text: '60');
  final _descricao = TextEditingController();
  String? _erro;
  bool _salvando = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    _cliente = widget.cliente;
    // Agilidade: se só há um técnico, ele já vem escolhido.
    final tecnicos = widget.usuarios.where((u) => u.perfil == 'TECNICO');
    if (tecnicos.length == 1) _tecnicoId = tecnicos.single.id;
    _carregar();
  }

  @override
  void dispose() {
    _duracao.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final tipos = await ref.read(servicoAtendimentosProvider).tipos(_u);
    if (!mounted) return;
    setState(() {
      _tipos = tipos;
      _tipoId =
          tipos.where((t) => t.nome == 'Limpeza').firstOrNull?.id ??
          tipos.firstOrNull?.id;
    });
  }

  Future<void> _salvar() async {
    if (_cliente == null || _tipoId == null) {
      setState(() => _erro = 'Escolha o cliente e o tipo de serviço.');
      return;
    }
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await ref
          .read(servicoAgendaProvider)
          .agendar(
            _u,
            _cliente!.id,
            DadosAgendamento(
              tipoId: _tipoId!,
              dataHora: DateTime(
                _data.year,
                _data.month,
                _data.day,
                _hora.hour,
                _hora.minute,
              ),
              natureza: _natureza,
              tecnicoId: _tecnicoId,
              duracaoMin: int.tryParse(_duracao.text.trim()),
              descricao: _descricao.text,
            ),
          );
      if (mounted) Navigator.pop(context, true);
    } on ErroRegra catch (e) {
      setState(() => _erro = e.mensagem);
    } on AcessoNegado {
      setState(() => _erro = 'Você não tem permissão para agendar.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const espaco = SizedBox(height: 10);
    return AlertDialog(
      title: const Text('Agendar visita'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoBusca(
                key: const ValueKey('agendar.cliente'),
                rotulo: 'Cliente *',
                valor: _cliente,
                buscar: (t) => buscarClientes(ref, t),
                aoEscolher: (e) => setState(() => _cliente = e),
              ),
              espaco,
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('agendar.tipo.$_tipoId'),
                      initialValue: _tipoId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de serviço *',
                      ),
                      items: [
                        for (final t in _tipos)
                          DropdownMenuItem(value: t.id, child: Text(t.nome)),
                      ],
                      onChanged: (v) => setState(() => _tipoId = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SegmentedButton<NaturezaServico>(
                    segments: const [
                      ButtonSegment(
                        value: NaturezaServico.rotina,
                        label: Text('Rotina'),
                      ),
                      ButtonSegment(
                        value: NaturezaServico.extra,
                        label: Text('Extra'),
                      ),
                    ],
                    selected: {_natureza},
                    onSelectionChanged: (v) =>
                        setState(() => _natureza = v.first),
                  ),
                ],
              ),
              espaco,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('agendar.data'),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _data,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(DateTime.now().year + 3),
                        );
                        if (d != null) setState(() => _data = d);
                      },
                      icon: const Icon(Icons.event, size: 18),
                      label: Text(
                        '${DiaSemana.daData(_data).nome}, ${formatarData(_data)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    key: const ValueKey('agendar.hora'),
                    onPressed: () async {
                      final h = await showTimePicker(
                        context: context,
                        initialTime: _hora,
                      );
                      if (h != null) setState(() => _hora = h);
                    },
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(
                      '${_hora.hour.toString().padLeft(2, '0')}:'
                      '${_hora.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      key: const ValueKey('agendar.duracao'),
                      controller: _duracao,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duração (min)',
                      ),
                    ),
                  ),
                ],
              ),
              espaco,
              DropdownButtonFormField<String?>(
                key: const ValueKey('agendar.tecnico'),
                initialValue: _tecnicoId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Técnico'),
                items: [
                  const DropdownMenuItem<String?>(child: Text('Sem técnico')),
                  for (final u in widget.usuarios)
                    DropdownMenuItem<String?>(value: u.id, child: Text(u.nome)),
                ],
                onChanged: (v) => setState(() => _tecnicoId = v),
              ),
              espaco,
              TextField(
                controller: _descricao,
                decoration: const InputDecoration(
                  labelText: 'O que fazer (opcional)',
                ),
              ),
              if (_erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _erro!,
                    style: const TextStyle(color: CoresAquaplin.erro),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('agendar.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Agendar'),
        ),
      ],
    );
  }
}

/// Escolhe os meses do inverno (de qual mês a qual mês).
class DialogoPeriodoInverno extends StatefulWidget {
  const DialogoPeriodoInverno({super.key, required this.atual});

  final PeriodoInverno atual;

  @override
  State<DialogoPeriodoInverno> createState() => _DialogoPeriodoInvernoState();
}

class _DialogoPeriodoInvernoState extends State<DialogoPeriodoInverno> {
  late int _inicio = widget.atual.inicio;
  late int _fim = widget.atual.fim;

  Widget _mes(String rotulo, int valor, ValueChanged<int> mudar, String k) =>
      Expanded(
        child: DropdownButtonFormField<int>(
          key: ValueKey(k),
          initialValue: valor,
          isExpanded: true,
          decoration: InputDecoration(labelText: rotulo, isDense: true),
          items: [
            for (var m = 1; m <= 12; m++)
              DropdownMenuItem(value: m, child: Text(_meses[m - 1])),
          ],
          onChanged: (v) => setState(() => mudar(v ?? valor)),
        ),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Meses do inverno'),
    content: SizedBox(
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Nestes meses, os clientes com frequência de inverno na ficha '
            '(ex.: quinzenal) têm as visitas geradas nessa frequência, e a '
            'mensalidade de inverno, se informada, é a cobrada.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _mes('Do mês', _inicio, (v) => _inicio = v, 'inverno.inicio'),
              const SizedBox(width: 10),
              _mes('Até o mês', _fim, (v) => _fim = v, 'inverno.fim'),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const ValueKey('inverno.salvar'),
        onPressed: () => Navigator.pop(context, PeriodoInverno(_inicio, _fim)),
        child: const Text('Salvar'),
      ),
    ],
  );
}

/// Prévia e geração das visitas do mês pelos dias de atendimento e pela
/// frequência de cada cliente.
class DialogoGerarRotina extends ConsumerStatefulWidget {
  const DialogoGerarRotina({
    super.key,
    required this.mes,
    required this.usuarios,
  });

  final DateTime mes;
  final List<UsuarioRow> usuarios;

  @override
  ConsumerState<DialogoGerarRotina> createState() => _DialogoGerarRotinaState();
}

class _DialogoGerarRotinaState extends ConsumerState<DialogoGerarRotina> {
  List<VisitaPrevista>? _previa;
  PeriodoInverno _inverno = PeriodoInverno.padrao;
  List<TipoServicoRow> _tipos = const [];
  String? _tipoId;
  String? _tecnicoId;
  int _hora = ServicoAgenda.horaPadrao;
  bool _gerando = false;
  Object? _erro;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  @override
  void initState() {
    super.initState();
    final tecnicos = widget.usuarios.where((u) => u.perfil == 'TECNICO');
    if (tecnicos.length == 1) _tecnicoId = tecnicos.single.id;
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final previa = await ref
          .read(servicoAgendaProvider)
          .previaRotina(_u, widget.mes);
      final inverno = await ref.read(servicoAgendaProvider).periodoInverno();
      final tipos = await ref.read(servicoAtendimentosProvider).tipos(_u);
      if (!mounted) return;
      setState(() {
        _previa = previa;
        _inverno = inverno;
        _tipos = tipos;
        _tipoId =
            tipos.where((t) => t.nome == 'Limpeza').firstOrNull?.id ??
            tipos.firstOrNull?.id;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  /// Frequência que vale para o cliente neste mês (a de inverno, se for o
  /// caso).
  FrequenciaVisita _frequenciaNoMes(ClienteRow c) => FrequenciaVisita.doCodigo(
    _inverno.contem(widget.mes) && c.frequenciaInverno != null
        ? c.frequenciaInverno
        : c.frequenciaVisita,
  );

  Future<void> _mudarInverno() async {
    final novo = await showDialog<PeriodoInverno>(
      context: context,
      builder: (_) => DialogoPeriodoInverno(atual: _inverno),
    );
    if (novo == null || novo == _inverno) return;
    try {
      await ref.read(servicoAgendaProvider).definirPeriodoInverno(_u, novo);
      setState(() => _previa = null);
      await _carregar();
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  Future<void> _gerar() async {
    setState(() => _gerando = true);
    try {
      final n = await ref
          .read(servicoAgendaProvider)
          .gerarRotina(
            _u,
            widget.mes,
            tipoId: _tipoId!,
            tecnicoId: _tecnicoId,
            hora: _hora,
          );
      if (mounted) Navigator.pop(context, n);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _gerando = false;
          _erro = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final previa = _previa;
    final porCliente = <String, List<VisitaPrevista>>{};
    for (final v in previa ?? const <VisitaPrevista>[]) {
      porCliente.putIfAbsent(v.cliente.nome, () => []).add(v);
    }
    return AlertDialog(
      title: Text(
        'Gerar visitas de ${_meses[widget.mes.month - 1]} de ${widget.mes.year}',
      ),
      content: SizedBox(
        width: 620,
        height: 440,
        child: _erro != null
            ? Text('Não foi possível: $_erro')
            : previa == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pelos dias de atendimento e a frequência (semanal, '
                    'quinzenal ou mensal) de cada cliente fixo ou temporário. '
                    'Dias que já passaram e dias em que o cliente já tem '
                    'serviço ficam de fora. Gerar de novo não duplica.',
                    style: TextStyle(color: CoresAquaplin.textoSecundario),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.ac_unit,
                        size: 16,
                        color: CoresAquaplin.marinho,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Inverno: ${_inverno.texto}'
                          '${_inverno.contem(widget.mes) ? ' (este mês usa a frequência de inverno de cada cliente)' : ''}',
                          key: const ValueKey('rotina.inverno'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('rotina.mudarInverno'),
                        onPressed: _mudarInverno,
                        child: const Text('Alterar meses'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _tipoId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de serviço',
                            isDense: true,
                          ),
                          items: [
                            for (final t in _tipos)
                              DropdownMenuItem(
                                value: t.id,
                                child: Text(t.nome),
                              ),
                          ],
                          onChanged: (v) => setState(() => _tipoId = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          key: const ValueKey('rotina.tecnico'),
                          initialValue: _tecnicoId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Técnico',
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              child: Text('Sem técnico'),
                            ),
                            for (final u in widget.usuarios)
                              DropdownMenuItem<String?>(
                                value: u.id,
                                child: Text(u.nome),
                              ),
                          ],
                          onChanged: (v) => setState(() => _tecnicoId = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 110,
                        child: DropdownButtonFormField<int>(
                          initialValue: _hora,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Hora',
                            isDense: true,
                          ),
                          items: [
                            for (var h = 6; h <= 18; h++)
                              DropdownMenuItem(
                                value: h,
                                child: Text(
                                  '${h.toString().padLeft(2, '0')}:00',
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() => _hora = v ?? 8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${previa.length} visita(s) para ${porCliente.length} '
                    'cliente(s):',
                    key: const ValueKey('rotina.total'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final e in porCliente.entries)
                          ListTile(
                            dense: true,
                            title: Text(e.key),
                            subtitle: Text(
                              '${_frequenciaNoMes(e.value.first.cliente).nome}: '
                              '${e.value.map((v) => '${DiaSemana.daData(v.data).curto} ${v.data.day}').join(', ')}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _gerando ? null : () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        FilledButton(
          key: const ValueKey('rotina.gerar'),
          onPressed:
              _gerando || previa == null || previa.isEmpty || _tipoId == null
              ? null
              : _gerar,
          child: Text('Gerar ${previa?.length ?? 0} visita(s)'),
        ),
      ],
    );
  }
}
