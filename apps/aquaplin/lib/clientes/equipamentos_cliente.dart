import 'dart:math' as math;

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../servicos/manutencoes_cliente.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import '../ui/sugestoes.dart';

/// Seção "Equipamentos" da ficha do cliente (Entrega 5): equipamentos em
/// uso, os que saíram de uso, e o resumo do consumo de energia estimado.
class SecaoEquipamentos extends ConsumerStatefulWidget {
  const SecaoEquipamentos({
    super.key,
    required this.clienteId,
    required this.clienteArquivado,
    this.aoAlterar,
  });

  final String clienteId;
  final bool clienteArquivado;
  final VoidCallback? aoAlterar;

  @override
  ConsumerState<SecaoEquipamentos> createState() => _SecaoEquipamentosState();
}

class _SecaoEquipamentosState extends ConsumerState<SecaoEquipamentos> {
  List<FichaEquipamento>? _lista;
  ResumoConsumo? _resumo;
  Object? _erro;
  bool _mostrarForaDeUso = false;
  final _tarifa = TextEditingController();

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoEquipamentos get _servico => ref.read(servicoEquipamentosProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _tarifa.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final lista = await _servico.listar(_executor, widget.clienteId);
      final resumo = await _servico.resumoConsumo(_executor, widget.clienteId);
      if (!mounted) return;
      setState(() {
        _lista = lista;
        _resumo = resumo;
        final t = resumo.tarifa;
        _tarifa.text = t == null ? '' : formatarNumero(t.valorKwh, casas: 4);
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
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

  Future<void> _depoisDeGravar(String mensagem) async {
    _avisar(mensagem);
    await _carregar();
    widget.aoAlterar?.call();
  }

  Future<void> _abrir({
    FichaEquipamento? equipamento,
    bool substituir = false,
  }) async {
    final sessao = ref.read(sessaoProvider)!;
    final editavel =
        sessao.pode(P.equipamentosEditar) &&
        !widget.clienteArquivado &&
        (equipamento?.emUso ?? true);
    final gravou = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoEquipamento(
        clienteId: widget.clienteId,
        equipamento: equipamento,
        substituir: substituir,
        editavel: editavel,
      ),
    );
    if (gravou == true) {
      await _depoisDeGravar(
        substituir
            ? 'Equipamento substituído. O antigo continua no histórico.'
            : equipamento == null
            ? 'Equipamento cadastrado.'
            : 'Equipamento atualizado.',
      );
    }
  }

  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      if (!mounted) return;
      await _depoisDeGravar(sucesso);
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  Future<void> _historico(FichaEquipamento f) async {
    final alterou = await abrirHistoricoEquipamento(
      context,
      clienteId: widget.clienteId,
      equipamento: f.equipamento,
      clienteArquivado: widget.clienteArquivado,
    );
    if (alterou) widget.aoAlterar?.call();
  }

  Future<void> _retirar(FichaEquipamento f) async {
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoMotivo(
        titulo: 'Retirar de funcionamento',
        explicacao:
            'Use quando o equipamento foi retirado e nada entrou no lugar. '
            'O cadastro e todo o histórico continuam guardados. Se outro '
            'equipamento entrou no lugar, use Substituir.',
        dica: 'Ex.: retirado pelo cliente, desligado definitivamente…',
        acao: 'Retirar',
      ),
    );
    if (motivo == null) return;
    await _executar(
      () => _servico.retirar(_executor, f.id, motivo: motivo),
      'Equipamento retirado. O histórico continua guardado.',
    );
  }

  Future<void> _excluir(FichaEquipamento f) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir equipamento',
      mensagem:
          'Use a exclusão apenas para um equipamento cadastrado por engano. '
          'Se ele saiu de funcionamento, prefira Retirar ou Substituir.',
      acao: 'Excluir',
    );
    if (!ok) return;
    await _executar(
      () => _servico.excluir(_executor, f.id),
      'Equipamento excluído.',
    );
  }

  Future<void> _salvarTarifa() async {
    final double? valor;
    try {
      valor = lerDecimal(_tarifa.text);
    } on FormatException {
      _avisar('Digite a tarifa só com números, ex.: 0,85', erro: true);
      return;
    }
    if (valor == null) return;
    await _executar(
      () => _servico.definirTarifa(_executor, widget.clienteId, valor!),
      'Tarifa de energia salva.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final podeEditar =
        sessao.pode(P.equipamentosEditar) && !widget.clienteArquivado;
    final lista = _lista;
    final emUso = lista?.where((e) => e.emUso).toList() ?? const [];
    final foraDeUso = lista?.where((e) => !e.emUso).toList() ?? const [];

    return Secao(
      titulo: 'Equipamentos do cliente',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_erro != null)
            Text('$_erro', style: const TextStyle(color: CoresAquaplin.erro))
          else if (lista == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (emUso.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Nenhum equipamento em uso cadastrado. Cadastre motores, '
                  'filtros, aquecedores e outros equipamentos da instalação.',
                  style: TextStyle(color: CoresAquaplin.textoSecundario),
                ),
              )
            else
              _TabelaEquipamentos(
                itens: emUso,
                podeEditar: podeEditar,
                aoAbrir: (f) => _abrir(equipamento: f),
                aoHistorico: _historico,
                aoSubstituir: (f) => _abrir(equipamento: f, substituir: true),
                aoRetirar: _retirar,
                aoExcluir: _excluir,
              ),
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (podeEditar)
                  OutlinedButton.icon(
                    key: const ValueKey('equipamentos.adicionar'),
                    onPressed: () => _abrir(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Adicionar equipamento'),
                  ),
                if (foraDeUso.isNotEmpty)
                  TextButton.icon(
                    key: const ValueKey('equipamentos.foraDeUso'),
                    onPressed: () =>
                        setState(() => _mostrarForaDeUso = !_mostrarForaDeUso),
                    icon: Icon(
                      _mostrarForaDeUso ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                    ),
                    label: Text(
                      '${_mostrarForaDeUso ? 'Ocultar' : 'Mostrar'} '
                      'retirados e substituídos (${foraDeUso.length})',
                    ),
                  ),
              ],
            ),
            if (_mostrarForaDeUso && foraDeUso.isNotEmpty) ...[
              const SizedBox(height: 6),
              _TabelaEquipamentos(
                itens: foraDeUso,
                podeEditar: false,
                aoAbrir: (f) => _abrir(equipamento: f),
                aoHistorico: _historico,
                aoReativar: podeEditar
                    ? (f) => _executar(
                        () => _servico.reativar(_executor, f.id),
                        'Equipamento de volta em uso.',
                      )
                    : null,
              ),
            ],
            const SizedBox(height: 10),
            if (_resumo case final r?)
              _ResumoConsumoView(
                resumo: r,
                tarifa: _tarifa,
                podeEditarTarifa:
                    sessao.pode(P.clientesEditar) && !widget.clienteArquivado,
                aoSalvarTarifa: _salvarTarifa,
              ),
          ],
        ],
      ),
    );
  }
}

class _TabelaEquipamentos extends StatelessWidget {
  const _TabelaEquipamentos({
    required this.itens,
    required this.podeEditar,
    required this.aoAbrir,
    required this.aoHistorico,
    this.aoSubstituir,
    this.aoRetirar,
    this.aoExcluir,
    this.aoReativar,
  });

  final List<FichaEquipamento> itens;
  final bool podeEditar;
  final ValueChanged<FichaEquipamento> aoAbrir;
  final ValueChanged<FichaEquipamento> aoHistorico;
  final ValueChanged<FichaEquipamento>? aoSubstituir;
  final ValueChanged<FichaEquipamento>? aoRetirar;
  final ValueChanged<FichaEquipamento>? aoExcluir;
  final ValueChanged<FichaEquipamento>? aoReativar;

  static const _cabecalho = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: CoresAquaplin.marinho,
  );

  @override
  Widget build(BuildContext context) {
    Widget celula(String texto, int flex, {TextStyle? estilo}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Text(texto, style: estilo ?? const TextStyle(fontSize: 13)),
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Container(
            color: const Color(0xFFE8EEF8),
            child: Row(
              children: [
                celula('Identificação', 4, estilo: _cabecalho),
                celula('Categoria', 3, estilo: _cabecalho),
                celula('Marca / modelo', 3, estilo: _cabecalho),
                celula('Potência', 2, estilo: _cabecalho),
                celula('Funcionamento', 3, estilo: _cabecalho),
                celula('Consumo estimado', 3, estilo: _cabecalho),
                const SizedBox(width: 210),
              ],
            ),
          ),
          for (final f in itens)
            DecoratedBox(
              key: ValueKey('equipamento.${f.equipamento.identificacao}'),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: CoresAquaplin.borda)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.equipamento.identificacao,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          if (_detalhe(f) case final d?)
                            Text(
                              d,
                              style: const TextStyle(
                                fontSize: 11,
                                color: CoresAquaplin.textoSecundario,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  celula('${f.categoria.nome} (${f.grupo.nome})', 3),
                  celula(
                    [
                      ?f.equipamento.marca,
                      ?f.equipamento.modelo,
                    ].join(' ').let((s) => s.isEmpty ? '—' : s),
                    3,
                  ),
                  celula(f.potenciaTexto ?? '—', 2),
                  celula(_regime(f), 3),
                  celula(
                    f.consumo == null
                        ? '—'
                        : '${formatarNumero(f.consumo!.kwhMes)} kWh/mês',
                    3,
                    estilo: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          key: ValueKey(
                            'equipamento.historico.${f.equipamento.identificacao}',
                          ),
                          tooltip: 'Histórico, manutenções e fotos',
                          onPressed: () => aoHistorico(f),
                          icon: const Icon(Icons.history, size: 20),
                        ),
                        TextButton(
                          key: ValueKey(
                            'equipamento.abrir.${f.equipamento.identificacao}',
                          ),
                          onPressed: () => aoAbrir(f),
                          child: Text(podeEditar ? 'Editar' : 'Ver'),
                        ),
                        if (podeEditar ||
                            (aoReativar != null &&
                                f.situacao == SituacaoEquipamento.retirado))
                          PopupMenuButton<String>(
                            key: ValueKey(
                              'equipamento.mais.${f.equipamento.identificacao}',
                            ),
                            tooltip: 'Mais opções',
                            icon: const Icon(Icons.more_horiz, size: 20),
                            onSelected: (v) => switch (v) {
                              'substituir' => aoSubstituir?.call(f),
                              'retirar' => aoRetirar?.call(f),
                              'reativar' => aoReativar?.call(f),
                              _ => aoExcluir?.call(f),
                            },
                            itemBuilder: (_) => [
                              if (aoSubstituir != null)
                                const PopupMenuItem(
                                  value: 'substituir',
                                  child: Text('Substituir por outro'),
                                ),
                              if (aoRetirar != null)
                                const PopupMenuItem(
                                  value: 'retirar',
                                  child: Text('Retirar de funcionamento'),
                                ),
                              if (aoReativar != null &&
                                  f.situacao == SituacaoEquipamento.retirado)
                                const PopupMenuItem(
                                  value: 'reativar',
                                  child: Text('Voltar a usar'),
                                ),
                              if (aoExcluir != null)
                                const PopupMenuItem(
                                  value: 'excluir',
                                  child: Text('Excluir (cadastro por engano)'),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String? _detalhe(FichaEquipamento f) {
    final e = f.equipamento;
    final partes = <String>[
      if (f.piscinaNome != null) 'Piscina: ${f.piscinaNome}',
      if (!f.emUso)
        '${f.situacao.nome} em ${formatarData(e.retiradoEm!)}'
            '${f.substitutoNome == null ? '' : ' por "${f.substitutoNome}"'}'
            '${e.motivoRetirada == null ? '' : ' · ${e.motivoRetirada}'}',
    ];
    return partes.isEmpty ? null : partes.join(' · ');
  }

  static String _regime(FichaEquipamento f) {
    final r = f.dadosRegime;
    if (r == null) return '—';
    final q = r.quantidade > 1 ? '${r.quantidade} un. · ' : '';
    return '$q${_n(r.horasDia)} h/dia · ${_n(r.diasMes)} dias/mês';
  }
}

String _n(double v) =>
    v == v.roundToDouble() ? formatarNumero(v, casas: 0) : formatarNumero(v);

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

class _ResumoConsumoView extends StatelessWidget {
  const _ResumoConsumoView({
    required this.resumo,
    required this.tarifa,
    required this.podeEditarTarifa,
    required this.aoSalvarTarifa,
  });

  final ResumoConsumo resumo;
  final TextEditingController tarifa;
  final bool podeEditarTarifa;
  final VoidCallback aoSalvarTarifa;

  @override
  Widget build(BuildContext context) {
    final custo = resumo.custoTotal;
    const forte = TextStyle(
      fontWeight: FontWeight.w700,
      color: CoresAquaplin.marinho,
    );
    return Container(
      key: const ValueKey('consumo.resumo'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, color: CoresAquaplin.alerta, size: 18),
              SizedBox(width: 4),
              Text(
                'Consumo de energia estimado',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: CoresAquaplin.marinho,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (resumo.itens.isEmpty)
            const Text(
              'Informe a potência e o horário de funcionamento dos '
              'equipamentos elétricos para ver o consumo estimado.',
              style: TextStyle(color: CoresAquaplin.textoSecundario),
            )
          else ...[
            for (final i in resumo.itens)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Row(
                  children: [
                    Expanded(child: Text(i.ficha.equipamento.identificacao)),
                    SizedBox(
                      width: 110,
                      child: Text(
                        i.ficha.potenciaTexto ?? '',
                        style: const TextStyle(
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 210,
                      child: Text(
                        _TabelaEquipamentos._regime(i.ficha),
                        style: const TextStyle(
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: Text(
                        '${formatarNumero(i.calculo.kwhMes)} kWh/mês',
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text('Total estimado de todos os equipamentos'),
                ),
                Text(
                  '${formatarNumero(resumo.totalKwh)} kWh/mês',
                  key: const ValueKey('consumo.total'),
                  style: forte,
                ),
              ],
            ),
          ],
          if (resumo.semDados.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Sem dados completos (potência ou horário): '
                '${resumo.semDados.map((f) => f.equipamento.identificacao).join(', ')}.',
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.alerta,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 210,
                child: TextField(
                  key: const ValueKey('consumo.tarifa'),
                  controller: tarifa,
                  readOnly: !podeEditarTarifa,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Tarifa de energia',
                    prefixText: 'R\$ ',
                    suffixText: '/kWh',
                    hintText: '0,85',
                  ),
                  onSubmitted: (_) => aoSalvarTarifa(),
                ),
              ),
              if (podeEditarTarifa) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('consumo.salvarTarifa'),
                  onPressed: aoSalvarTarifa,
                  child: const Text('Salvar tarifa'),
                ),
              ],
              const Spacer(),
              if (custo != null && resumo.itens.isNotEmpty)
                Text(
                  'Custo mensal estimado: R\$ ${formatarNumero(custo)}',
                  key: const ValueKey('consumo.custo'),
                  style: forte.copyWith(fontSize: 15),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Valores estimados a partir da potência nominal (de placa) e do '
            'horário informado. Não são a medição da concessionária: o '
            'consumo real pode ser diferente.',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cadastro do equipamento
// ---------------------------------------------------------------------------

const _campos = [
  'identificacao',
  'nome',
  'marca',
  'modelo',
  'numeroSerie',
  'potencia',
  'tensao',
  'dataInstalacao',
  'observacoes',
  'quantidade',
  'horasDia',
  'diasMes',
  'motivo',
];

/// Janela de cadastro, edição ou substituição de um equipamento. Devolve
/// `true` se gravou.
class DialogoEquipamento extends ConsumerStatefulWidget {
  const DialogoEquipamento({
    super.key,
    required this.clienteId,
    required this.editavel,
    this.equipamento,
    this.substituir = false,
  });

  final String clienteId;
  final FichaEquipamento? equipamento;
  final bool editavel;

  /// Cadastra um novo equipamento no lugar de [equipamento].
  final bool substituir;

  @override
  ConsumerState<DialogoEquipamento> createState() => _DialogoEquipamentoState();
}

class _DialogoEquipamentoState extends ConsumerState<DialogoEquipamento> {
  final _form = GlobalKey<FormState>();
  final _c = {for (final k in _campos) k: TextEditingController()};

  List<CategoriaEquipamentoRow> _categorias = const [];
  List<FichaPiscina> _piscinas = const [];
  List<RegimeFuncionamentoRow> _regimes = const [];
  String? _categoriaId;
  String? _piscinaId;
  UnidadePotencia _unidade = UnidadePotencia.watt;
  EstadoConservacao? _estado;
  bool _temHorario = false;
  bool _carregando = true;
  bool _salvando = false;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoEquipamentos get _servico => ref.read(servicoEquipamentosProvider);
  bool get _novo => widget.equipamento == null || widget.substituir;
  bool get _editavel => widget.editavel;

  @override
  void initState() {
    super.initState();
    final e = widget.equipamento;
    if (e != null) _preencher(e);
    if (widget.substituir) {
      // O substituto começa novo: sem série nem data de instalação antigas.
      _c['numeroSerie']!.clear();
      _c['dataInstalacao']!.text = formatarData(DateTime.now());
      _estado = EstadoConservacao.novo;
    }
    _carregar();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregar() async {
    final cats = await _servico.categorias(_executor);
    final piscinas = await ref
        .read(servicoPiscinasProvider)
        .listar(_executor, widget.clienteId, incluirDesativadas: false);
    final e = widget.equipamento;
    final regimes = e == null || widget.substituir
        ? const <RegimeFuncionamentoRow>[]
        : await _servico.historicoRegimes(_executor, e.id);
    if (!mounted) return;
    setState(() {
      _categorias = cats;
      _piscinas = piscinas;
      _regimes = regimes;
      _carregando = false;
    });
  }

  void _preencher(FichaEquipamento f) {
    final e = f.equipamento;
    String n(double? v) => v == null ? '' : _n(v);
    _c['identificacao']!.text = e.identificacao;
    _c['nome']!.text = e.nome ?? '';
    _c['marca']!.text = e.marca ?? '';
    _c['modelo']!.text = e.modelo ?? '';
    _c['numeroSerie']!.text = e.numeroSerie ?? '';
    _c['potencia']!.text = n(e.potenciaValor);
    _c['tensao']!.text = e.tensao ?? '';
    _c['dataInstalacao']!.text = e.dataInstalacao == null
        ? ''
        : formatarData(e.dataInstalacao!);
    _c['observacoes']!.text = e.observacoes ?? '';
    _categoriaId = e.categoriaId;
    _piscinaId = e.piscinaId;
    _unidade = f.unidade ?? UnidadePotencia.watt;
    _estado = f.estado;
    final r = f.dadosRegime;
    _temHorario = r != null;
    if (r != null) {
      _c['quantidade']!.text = '${r.quantidade}';
      _c['horasDia']!.text = _n(r.horasDia);
      _c['diasMes']!.text = _n(r.diasMes);
    } else {
      _c['quantidade']!.text = '1';
      _c['diasMes']!.text = '30';
    }
  }

  double? _num(String k) {
    try {
      return lerDecimal(_c[k]!.text);
    } on FormatException {
      return null;
    }
  }

  DadosRegime? _regime() {
    if (!_temHorario) return null;
    return DadosRegime(
      quantidade: int.tryParse(_c['quantidade']!.text.trim()) ?? 1,
      horasDia: _num('horasDia') ?? 0,
      diasMes: _num('diasMes') ?? 0,
    );
  }

  DateTime? _data() => lerData(_c['dataInstalacao']!.text);

  DadosEquipamento _dados() {
    String t(String k) => _c[k]!.text;
    final potencia = _num('potencia');
    return DadosEquipamento(
      identificacao: t('identificacao'),
      categoriaId: _categoriaId ?? '',
      piscinaId: _piscinaId,
      nome: t('nome'),
      marca: t('marca'),
      modelo: t('modelo'),
      numeroSerie: t('numeroSerie'),
      potencia: potencia,
      unidadePotencia: potencia == null ? null : _unidade,
      tensao: t('tensao'),
      dataInstalacao: _data(),
      estado: _estado,
      observacoes: t('observacoes'),
    );
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final dados = _dados();
    final regime = _regime();
    final problemas = [
      if (_categoriaId == null) 'Escolha a categoria do equipamento.',
      ...dados.problemas(),
      ...?regime?.problemas(),
      if (_temHorario && dados.potencia == null)
        'Para calcular o consumo, informe também a potência.',
    ];
    if (problemas.isNotEmpty) {
      _avisar(problemas.join('\n'));
      return;
    }
    setState(() => _salvando = true);
    try {
      final atual = widget.equipamento;
      if (atual == null) {
        await _servico.criar(
          _executor,
          widget.clienteId,
          dados,
          regime: regime,
        );
      } else if (widget.substituir) {
        await _servico.substituir(
          _executor,
          atual.id,
          dados,
          regime: regime,
          motivo: _c['motivo']!.text,
        );
      } else {
        await _servico.alterar(_executor, atual.id, dados);
        await _servico.alterarRegime(_executor, atual.id, regime);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ErroRegra catch (e) {
      _avisar(e.mensagem);
    } on AcessoNegado catch (e) {
      _avisar(e.toString());
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  void _avisar(String texto) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confira os dados do equipamento'),
      content: SizedBox(width: 420, child: Text(texto)),
      actions: [
        FilledButton(
          key: const ValueKey('equipamento.aviso.ok'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  Future<void> _novaCategoria() async {
    final r = await showDialog<(GrupoEquipamento, String)>(
      context: context,
      builder: (_) => const _DialogoCategoria(),
    );
    if (r == null) return;
    try {
      final id = await _servico.criarCategoria(_executor, r.$1, r.$2);
      final cats = await _servico.categorias(_executor);
      if (!mounted) return;
      setState(() {
        _categorias = cats;
        _categoriaId = id;
      });
    } on ErroRegra catch (e) {
      _avisar(e.mensagem);
    } on AcessoNegado catch (e) {
      _avisar(e.toString());
    }
  }

  // -------------------------------------------------------------------------
  // Campos
  // -------------------------------------------------------------------------

  /// Marcas já usadas em outros equipamentos (os mais comuns primeiro).
  List<String> get _marcasUsadas =>
      (ref.watch(sugestoesProvider(CampoSugestao.marcaEquipamento)).value ??
              const <String>[])
          .take(15)
          .toList();

  Widget _campo(
    String chave,
    String rotulo, {
    String? dica,
    int linhas = 1,
    List<String>? sugestoes,
    String? Function(String?)? validar,
    bool numero = false,
    bool inteiro = false,
    String? sufixo,
    Widget? icone,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: ValueKey('equipamento.$chave'),
        controller: _c[chave],
        readOnly: !_editavel,
        maxLines: linhas,
        keyboardType: numero || inteiro
            ? TextInputType.numberWithOptions(decimal: !inteiro)
            : null,
        inputFormatters: inteiro
            ? [FilteringTextInputFormatter.digitsOnly]
            : numero
            ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))]
            : null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validar ?? (numero ? validarDecimal : null),
        onChanged: numero || inteiro ? (_) => setState(() {}) : null,
        decoration: InputDecoration(
          labelText: rotulo,
          hintText: dica,
          suffixText: sufixo,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 32,
            maxHeight: 30,
          ),
          suffixIcon:
              icone ??
              (sugestoes == null || !_editavel
                  ? null
                  : PopupMenuButton<String>(
                      tooltip: 'Escolher da lista',
                      padding: EdgeInsets.zero,
                      iconSize: 22,
                      icon: const Icon(Icons.arrow_drop_down),
                      onSelected: (v) => setState(() => _c[chave]!.text = v),
                      itemBuilder: (_) => [
                        for (final s in sugestoes)
                          PopupMenuItem(value: s, child: Text(s)),
                      ],
                    )),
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

  Widget _escolha<T>({
    required String chave,
    required String rotulo,
    required T? valor,
    required List<(T?, String)> opcoes,
    required ValueChanged<T?> aoMudar,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: DropdownButtonFormField<T?>(
      key: ValueKey('equipamento.$chave'),
      initialValue: valor,
      isExpanded: true,
      decoration: InputDecoration(labelText: rotulo),
      items: [
        for (final (v, t) in opcoes)
          DropdownMenuItem(
            value: v,
            child: Text(t, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _editavel ? (v) => setState(() => aoMudar(v)) : null,
    ),
  );

  Widget _secaoIdentificacao() => Secao(
    titulo: 'Identificação',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _campo(
          'identificacao',
          'Identificação *',
          dica: 'Ex.: Motor da cascata, Filtro da piscina',
          validar: (v) =>
              (v ?? '').trim().isEmpty ? 'Informe a identificação.' : null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _escolha<String>(
                chave: 'categoria',
                rotulo: 'Categoria *',
                valor: _categoriaId,
                opcoes: [
                  for (final c in _categorias)
                    (
                      c.id,
                      '${GrupoEquipamento.porCodigo(c.grupo).nome} › ${c.nome}',
                    ),
                ],
                aoMudar: (v) => _categoriaId = v,
              ),
            ),
            if (_editavel)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: IconButton(
                  key: const ValueKey('equipamento.novaCategoria'),
                  tooltip: 'Criar nova categoria',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _novaCategoria,
                ),
              ),
          ],
        ),
        _escolha<String>(
          chave: 'piscina',
          rotulo: 'Piscina',
          valor: _piscinaId,
          opcoes: [
            (null, 'Não ligado a uma piscina específica'),
            for (final p in _piscinas) (p.id, p.piscina.identificacao),
          ],
          aoMudar: (v) => _piscinaId = v,
        ),
        _campo('nome', 'Nome do equipamento', dica: 'Ex.: Motobomba 1/2 CV'),
        _linha([
          _campo(
            'marca',
            'Marca',
            sugestoes: _marcasUsadas.isEmpty ? null : _marcasUsadas,
          ),
          _campo('modelo', 'Modelo'),
        ]),
        _linha([
          _campo('numeroSerie', 'Número de série'),
          _campo(
            'dataInstalacao',
            'Data de instalação',
            dica: 'dd/mm/aaaa',
            validar: (v) => (v ?? '').trim().isEmpty || lerData(v) != null
                ? null
                : 'Use dd/mm/aaaa',
            icone: !_editavel
                ? null
                : IconButton(
                    tooltip: 'Escolher no calendário',
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _data() ?? DateTime.now(),
                        firstDate: DateTime(1980),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (d != null) {
                        setState(
                          () => _c['dataInstalacao']!.text = formatarData(d),
                        );
                      }
                    },
                  ),
          ),
        ]),
        _escolha<EstadoConservacao>(
          chave: 'estado',
          rotulo: 'Estado de conservação',
          valor: _estado,
          opcoes: [
            (null, 'Não informado'),
            for (final e in EstadoConservacao.values) (e, e.nome),
          ],
          aoMudar: (v) => _estado = v,
        ),
        _campo('observacoes', 'Observações', linhas: 2),
        if (widget.substituir)
          _campo(
            'motivo',
            'Motivo da substituição',
            dica: 'Ex.: motor queimado, troca por modelo mais econômico',
          ),
      ],
    ),
  );

  Widget _secaoEnergia() {
    final potencia = _num('potencia');
    final regime = _regime();
    CalculoConsumo? calculo;
    var problemas = <String>[];
    if (_temHorario) {
      problemas = [
        ...problemasPotencia(potencia, _unidade),
        ...regime!.problemas(),
      ];
      if (problemas.isEmpty) {
        calculo = calcularConsumo(
          potencia: potencia!,
          unidade: _unidade,
          regime: regime,
        );
      }
    }
    return Secao(
      titulo: 'Energia elétrica',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _linha(
            [
              _campo(
                'potencia',
                'Potência nominal (de placa)',
                numero: true,
                dica: 'Ex.: 750',
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SegmentedButton<UnidadePotencia>(
                  key: const ValueKey('equipamento.unidade'),
                  showSelectedIcon: false,
                  segments: [
                    for (final u in UnidadePotencia.values)
                      ButtonSegment(
                        value: u,
                        label: Text(
                          u.simbolo,
                          key: ValueKey('equipamento.unidade.${u.codigo}'),
                        ),
                      ),
                  ],
                  selected: {_unidade},
                  onSelectionChanged: _editavel
                      ? (s) => setState(() => _unidade = s.single)
                      : null,
                ),
              ),
            ],
            flex: [3, 2],
          ),
          if (potencia != null && _unidade != UnidadePotencia.quilowatt)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '= ${formatarNumero(potenciaEmKw(potencia, _unidade), casas: 3)} kW'
                '${_unidade == UnidadePotencia.cv ? ' (1 CV = 0,7355 kW)' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ),
          _campo('tensao', 'Tensão', sugestoes: tensoesComuns, dica: '220 V'),
          _Marcador(
            key: const ValueKey('equipamento.temHorario'),
            rotulo: 'Informar horário de funcionamento (calcula o consumo)',
            valor: _temHorario,
            aoMudar: _editavel
                ? (v) => setState(() {
                    _temHorario = v;
                    if (v && _c['quantidade']!.text.isEmpty) {
                      _c['quantidade']!.text = '1';
                    }
                    if (v && _c['diasMes']!.text.isEmpty) {
                      _c['diasMes']!.text = '30';
                    }
                  })
                : null,
          ),
          if (_temHorario) ...[
            const SizedBox(height: 6),
            _linha([
              _campo('quantidade', 'Quantidade', inteiro: true, sufixo: 'un.'),
              _campo('horasDia', 'Horas por dia', numero: true, sufixo: 'h'),
              _campo('diasMes', 'Dias por mês', numero: true, sufixo: 'dias'),
            ]),
            Container(
              key: const ValueKey('equipamento.consumo'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE7F7),
                border: Border.all(color: CoresAquaplin.claro),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Consumo mensal estimado',
                    style: TextStyle(
                      fontSize: 12,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                  Text(
                    calculo == null
                        ? '—'
                        : '${formatarNumero(calculo.kwhMes)} kWh/mês',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (calculo != null)
                    for (final l in calculo.linhas)
                      Text(l, style: const TextStyle(fontSize: 12))
                  else
                    for (final p in problemas)
                      Text(
                        p,
                        style: const TextStyle(
                          fontSize: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                      ),
                  const SizedBox(height: 4),
                  const Text(
                    'Estimativa pela potência de placa; não é a medição da '
                    'concessionária.',
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: CoresAquaplin.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            if (!_novo && _editavel)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Ao mudar o horário, o anterior fica guardado no '
                  'histórico abaixo.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CoresAquaplin.textoSecundario,
                  ),
                ),
              ),
          ],
          if (_regimes.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Histórico de horários',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: CoresAquaplin.marinho,
              ),
            ),
            for (final r in _regimes)
              Text(
                '${formatarData(r.vigenteDesde)} → '
                '${r.vigenteAte == null ? 'atual' : formatarData(r.vigenteAte!)}: '
                '${r.quantidade > 1 ? '${r.quantidade} un. · ' : ''}'
                '${_n(r.horasDia)} h/dia · ${_n(r.diasMes)} dias/mês',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.equipamento;
    final titulo = widget.substituir
        ? 'Substituir "${e!.equipamento.identificacao}"'
        : e == null
        ? 'Novo equipamento'
        : _editavel
        ? 'Equipamento — ${e.equipamento.identificacao}'
        : 'Equipamento — ${e.equipamento.identificacao} (somente consulta)';
    final tela = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: math.min(1000, tela.width - 32),
          maxHeight: tela.height - 32,
        ),
        child: Painel(
          titulo: titulo,
          icone: Icons.settings_input_component_outlined,
          preencher: true,
          acoes: [
            IconButton(
              tooltip: 'Fechar',
              color: Colors.white,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
          child: _carregando
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.substituir)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Preencha os dados do equipamento novo. O antigo '
                            'fica como "Substituído", com todo o histórico, e o '
                            'novo herda o horário de funcionamento.',
                            style: TextStyle(color: CoresAquaplin.marinho),
                          ),
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: LayoutBuilder(
                            builder: (context, limites) {
                              final a = _secaoIdentificacao();
                              final b = _secaoEnergia();
                              if (limites.maxWidth < 760) {
                                return Column(
                                  children: [a, const SizedBox(height: 10), b],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: a),
                                  const SizedBox(width: 10),
                                  Expanded(child: b),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            key: const ValueKey('equipamento.cancelar'),
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(_editavel ? 'Cancelar' : 'Fechar'),
                          ),
                          if (_editavel) ...[
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              key: const ValueKey('equipamento.salvar'),
                              onPressed: _salvando ? null : _salvar,
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: Text(
                                widget.substituir
                                    ? 'Substituir'
                                    : 'Salvar equipamento',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _Marcador extends StatelessWidget {
  const _Marcador({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.aoMudar,
  });

  final String rotulo;
  final bool valor;
  final ValueChanged<bool>? aoMudar;

  @override
  Widget build(BuildContext context) {
    final mudar = aoMudar;
    return InkWell(
      onTap: mudar == null ? null : () => mudar(!valor),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: valor,
            onChanged: mudar == null ? null : (v) => mudar(v ?? false),
          ),
          Flexible(child: Text(rotulo)),
        ],
      ),
    );
  }
}

class _DialogoCategoria extends StatefulWidget {
  const _DialogoCategoria();

  @override
  State<_DialogoCategoria> createState() => _DialogoCategoriaState();
}

class _DialogoCategoriaState extends State<_DialogoCategoria> {
  final _nome = TextEditingController();
  GrupoEquipamento _grupo = GrupoEquipamento.acessorio;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova categoria de equipamento'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<GrupoEquipamento>(
              showSelectedIcon: false,
              segments: [
                for (final g in GrupoEquipamento.values)
                  ButtonSegment(value: g, label: Text(g.nome)),
              ],
              selected: {_grupo},
              onSelectionChanged: (s) => setState(() => _grupo = s.single),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('categoria.nome'),
              controller: _nome,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nome da categoria',
                hintText: 'Ex.: Escadas, Capas térmicas',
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
          key: const ValueKey('categoria.ok'),
          onPressed: () => Navigator.of(context).pop((_grupo, _nome.text)),
          child: const Text('Criar'),
        ),
      ],
    );
  }
}

class _DialogoMotivo extends StatefulWidget {
  const _DialogoMotivo({
    required this.titulo,
    required this.explicacao,
    required this.dica,
    required this.acao,
  });

  final String titulo;
  final String explicacao;
  final String dica;
  final String acao;

  @override
  State<_DialogoMotivo> createState() => _DialogoMotivoState();
}

class _DialogoMotivoState extends State<_DialogoMotivo> {
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.explicacao),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('motivo.texto'),
              controller: _motivo,
              decoration: InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: widget.dica,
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
          key: const ValueKey('motivo.ok'),
          onPressed: () => Navigator.of(context).pop(_motivo.text),
          child: Text(widget.acao),
        ),
      ],
    );
  }
}
