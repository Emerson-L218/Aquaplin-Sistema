import 'dart:math' as math;

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../configuracoes/tela_usuarios.dart' show confirmar;
import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/painel.dart';

/// Seção "Piscinas" da ficha do cliente (Entrega 4): lista as piscinas com
/// o volume calculado e abre o cadastro de cada uma.
class SecaoPiscinas extends ConsumerStatefulWidget {
  const SecaoPiscinas({
    super.key,
    required this.clienteId,
    required this.clienteArquivado,
    this.aoAlterar,
  });

  final String clienteId;
  final bool clienteArquivado;

  /// Chamado depois de qualquer gravação (para atualizar o histórico).
  final VoidCallback? aoAlterar;

  @override
  ConsumerState<SecaoPiscinas> createState() => _SecaoPiscinasState();
}

class _SecaoPiscinasState extends ConsumerState<SecaoPiscinas> {
  List<FichaPiscina>? _lista;
  Object? _erro;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  ServicoPiscinas get _servico => ref.read(servicoPiscinasProvider);

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final lista = await _servico.listar(_executor, widget.clienteId);
      if (mounted) setState(() => _lista = lista);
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

  Future<void> _abrir([FichaPiscina? piscina]) async {
    final sessao = ref.read(sessaoProvider)!;
    final editavel =
        sessao.pode(P.piscinasEditar) &&
        !widget.clienteArquivado &&
        !(piscina?.desativada ?? false);
    final gravou = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DialogoPiscina(
        clienteId: widget.clienteId,
        piscina: piscina,
        editavel: editavel,
        sugestaoNome: _lista == null || _lista!.isEmpty
            ? 'Piscina principal'
            : 'Piscina ${_lista!.length + 1}',
      ),
    );
    if (gravou == true) {
      _avisar(piscina == null ? 'Piscina cadastrada.' : 'Piscina atualizada.');
      await _carregar();
      widget.aoAlterar?.call();
    }
  }

  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      if (!mounted) return;
      _avisar(sucesso);
      await _carregar();
      widget.aoAlterar?.call();
    } on ErroRegra catch (e) {
      _avisar(e.mensagem, erro: true);
    } on AcessoNegado catch (e) {
      _avisar(e.toString(), erro: true);
    }
  }

  Future<void> _desativar(FichaPiscina p) async {
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoDesativar(),
    );
    if (motivo == null) return;
    await _executar(
      () => _servico.desativar(_executor, p.id, motivo: motivo),
      'Piscina desativada. Os dados continuam guardados.',
    );
  }

  Future<void> _reativar(FichaPiscina p) =>
      _executar(() => _servico.reativar(_executor, p.id), 'Piscina reativada.');

  Future<void> _excluir(FichaPiscina p) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir piscina',
      mensagem:
          'Use a exclusão apenas para uma piscina cadastrada por engano. Se '
          'a piscina deixou de existir, prefira Desativar.\n\n'
          'Ela some da ficha, mas o registro da exclusão fica no histórico.',
      acao: 'Excluir',
    );
    if (!ok) return;
    await _executar(
      () => _servico.excluir(_executor, p.id),
      'Piscina excluída.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider)!;
    final podeEditar =
        sessao.pode(P.piscinasEditar) && !widget.clienteArquivado;
    final lista = _lista;
    final ativas = lista?.where((p) => !p.desativada).toList() ?? const [];
    final total = ativas.fold<double>(0, (s, p) => s + p.piscina.volumeM3);

    return Secao(
      titulo: 'Piscinas do cliente',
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
          else if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Nenhuma piscina cadastrada. Cadastre a piscina para o sistema '
                'calcular o volume de água.',
                style: TextStyle(color: CoresAquaplin.textoSecundario),
              ),
            )
          else
            for (final p in lista)
              _CartaoPiscina(
                piscina: p,
                podeEditar: podeEditar,
                aoAbrir: () => _abrir(p),
                aoDesativar: () => _desativar(p),
                aoReativar: () => _reativar(p),
                aoExcluir: () => _excluir(p),
              ),
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (podeEditar)
                OutlinedButton.icon(
                  key: const ValueKey('piscinas.adicionar'),
                  onPressed: () => _abrir(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar piscina'),
                ),
              if (ativas.length > 1)
                Text(
                  'Volume total das ${ativas.length} piscinas ativas: '
                  '${formatarNumero(total)} m³ '
                  '(${formatarInteiro((total * 1000).round())} litros)',
                  key: const ValueKey('piscinas.total'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: CoresAquaplin.marinho,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartaoPiscina extends StatelessWidget {
  const _CartaoPiscina({
    required this.piscina,
    required this.podeEditar,
    required this.aoAbrir,
    required this.aoDesativar,
    required this.aoReativar,
    required this.aoExcluir,
  });

  final FichaPiscina piscina;
  final bool podeEditar;
  final VoidCallback aoAbrir;
  final VoidCallback aoDesativar;
  final VoidCallback aoReativar;
  final VoidCallback aoExcluir;

  @override
  Widget build(BuildContext context) {
    final p = piscina.piscina;
    final desativada = piscina.desativada;
    final local = piscina.dados.outroEndereco?.resumo;
    final detalhes = [
      piscina.formato.nome,
      ?p.material,
      ?p.revestimento,
      ?p.sistemaTratamento,
    ].join(' · ');
    final secundario = TextStyle(
      fontSize: 12,
      color: CoresAquaplin.textoSecundario,
    );
    return Opacity(
      opacity: desativada ? .6 : 1,
      child: Container(
        key: ValueKey('piscina.${p.identificacao}'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: desativada ? const Color(0xFFF4F6F9) : Colors.white,
          border: Border.all(color: CoresAquaplin.borda),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            DesenhoFormato(formato: piscina.formato, tamanho: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    desativada
                        ? '${p.identificacao} (desativada'
                              '${p.motivoArquivamento == null ? '' : ': ${p.motivoArquivamento}'})'
                        : p.identificacao,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: CoresAquaplin.marinho,
                    ),
                  ),
                  Text(detalhes, style: secundario),
                  Text(piscina.resumoMedidas, style: secundario),
                  if (local != null && local.isNotEmpty)
                    Text('Local: $local', style: secundario),
                  if (piscina.acessorios.isNotEmpty)
                    Text(
                      'Acessórios: ${piscina.acessorios.join(', ')}',
                      style: secundario,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _CaixaVolume(calculo: piscina.calculo, compacta: true),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextButton.icon(
                  key: ValueKey('piscina.abrir.${p.identificacao}'),
                  onPressed: aoAbrir,
                  icon: Icon(
                    podeEditar && !desativada
                        ? Icons.edit_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                  label: Text(podeEditar && !desativada ? 'Editar' : 'Ver'),
                ),
                if (podeEditar)
                  PopupMenuButton<String>(
                    key: ValueKey('piscina.mais.${p.identificacao}'),
                    tooltip: 'Mais opções',
                    icon: const Icon(Icons.more_horiz, size: 20),
                    onSelected: (v) => switch (v) {
                      'desativar' => aoDesativar(),
                      'reativar' => aoReativar(),
                      _ => aoExcluir(),
                    },
                    itemBuilder: (_) => [
                      if (desativada)
                        const PopupMenuItem(
                          value: 'reativar',
                          child: Text('Reativar piscina'),
                        )
                      else
                        const PopupMenuItem(
                          value: 'desativar',
                          child: Text('Desativar (não existe mais)'),
                        ),
                      const PopupMenuItem(
                        value: 'excluir',
                        child: Text('Excluir (cadastro por engano)'),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Caixa azul-clara com o volume calculado (como "Volume Calculado" no
/// print aprovado).
class _CaixaVolume extends StatelessWidget {
  const _CaixaVolume({required this.calculo, this.compacta = false});

  final CalculoVolume? calculo;
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final c = calculo;
    return Container(
      width: compacta ? 170 : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE7F7),
        border: Border.all(color: CoresAquaplin.claro),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: compacta
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          const Text(
            'Volume calculado',
            style: TextStyle(fontSize: 12, color: CoresAquaplin.marinho),
          ),
          Text(
            c == null ? '—' : '${formatarNumero(c.volumeM3)} m³',
            key: const ValueKey('piscina.volume'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.marinho,
            ),
          ),
          Text(
            c == null
                ? 'Preencha as medidas'
                : '${formatarInteiro(c.litros)} litros',
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

/// Desenho simples do formato da piscina, visto de cima.
class DesenhoFormato extends StatelessWidget {
  const DesenhoFormato({super.key, required this.formato, this.tamanho = 40});

  final FormatoPiscina formato;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: tamanho,
    height: tamanho * .7,
    child: CustomPaint(painter: _PintorFormato(formato)),
  );
}

class _PintorFormato extends CustomPainter {
  _PintorFormato(this.formato);

  final FormatoPiscina formato;

  @override
  void paint(Canvas canvas, Size size) {
    final agua = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7FB3E8), Color(0xFF2B7BC4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    final borda = Paint()
      ..color = CoresAquaplin.marinho
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final h = size.height;
    final w = size.width;
    final Rect r = switch (formato) {
      FormatoPiscina.retangular => Rect.fromLTWH(1, h * .15, w - 2, h * .7),
      FormatoPiscina.oval => Rect.fromLTWH(1, h * .1, w - 2, h * .8),
      FormatoPiscina.quadrada || FormatoPiscina.circular => Rect.fromCenter(
        center: size.center(Offset.zero),
        width: math.min(w, h) - 2,
        height: math.min(w, h) - 2,
      ),
    };
    switch (formato) {
      case FormatoPiscina.retangular:
      case FormatoPiscina.quadrada:
        final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
        canvas
          ..drawRRect(rr, agua)
          ..drawRRect(rr, borda);
      case FormatoPiscina.circular:
      case FormatoPiscina.oval:
        canvas
          ..drawOval(r, agua)
          ..drawOval(r, borda);
    }
  }

  @override
  bool shouldRepaint(_PintorFormato old) => old.formato != formato;
}

// ---------------------------------------------------------------------------
// Cadastro da piscina
// ---------------------------------------------------------------------------

const _camposTexto = [
  'identificacao',
  'tipo',
  'fabricante',
  'material',
  'revestimento',
  'comprimento',
  'largura',
  'diametro',
  'profMin',
  'profMax',
  'profMedia',
  'sistemaTratamento',
  'tipoAgua',
  'filtragem',
  'cloracao',
  'aquecimento',
  'outrosAcessorios',
  'observacoes',
  'cep',
  'logradouro',
  'numero',
  'complemento',
  'bairro',
  'cidade',
  'uf',
  'referencia',
];

/// Janela de cadastro/edição de uma piscina. Devolve `true` se gravou.
class DialogoPiscina extends ConsumerStatefulWidget {
  const DialogoPiscina({
    super.key,
    required this.clienteId,
    required this.editavel,
    this.piscina,
    this.sugestaoNome = 'Piscina principal',
  });

  final String clienteId;
  final FichaPiscina? piscina;
  final bool editavel;
  final String sugestaoNome;

  @override
  ConsumerState<DialogoPiscina> createState() => _DialogoPiscinaState();
}

class _DialogoPiscinaState extends ConsumerState<DialogoPiscina> {
  final _form = GlobalKey<FormState>();
  final _c = {for (final k in _camposTexto) k: TextEditingController()};

  FormatoPiscina _formato = FormatoPiscina.retangular;
  bool _mediaManual = false;
  bool _outroLocal = false;
  bool _hidromassagem = false;
  bool _cascata = false;
  bool _iluminacao = false;
  bool _gerador = false;
  bool _salvando = false;

  String get _executor => ref.read(sessaoProvider)!.usuarioId;
  bool get _editavel => widget.editavel;

  @override
  void initState() {
    super.initState();
    final p = widget.piscina;
    if (p == null) {
      _c['identificacao']!.text = widget.sugestaoNome;
    } else {
      _preencher(p.dados);
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _preencher(DadosPiscina d) {
    String n(double? v) => v == null ? '' : formatarNumero(v);
    final m = d.medidas;
    _formato = m.formato;
    _mediaManual = m.mediaManual;
    _c['identificacao']!.text = d.identificacao;
    _c['tipo']!.text = d.tipo ?? '';
    _c['fabricante']!.text = d.fabricante ?? '';
    _c['material']!.text = d.material ?? '';
    _c['revestimento']!.text = d.revestimento ?? '';
    _c['comprimento']!.text = n(m.comprimento);
    _c['largura']!.text = n(m.largura);
    _c['diametro']!.text = n(m.diametro);
    _c['profMin']!.text = n(m.profundidadeMinima);
    _c['profMax']!.text = n(m.profundidadeMaxima);
    _c['profMedia']!.text = n(m.profundidadeMediaInformada);
    _c['sistemaTratamento']!.text = d.sistemaTratamento ?? '';
    _c['tipoAgua']!.text = d.tipoAgua ?? '';
    _c['filtragem']!.text = d.filtragem ?? '';
    _c['cloracao']!.text = d.cloracao ?? '';
    _c['aquecimento']!.text = d.aquecimento ?? '';
    _c['outrosAcessorios']!.text = d.outrosAcessorios ?? '';
    _c['observacoes']!.text = d.observacoes ?? '';
    _hidromassagem = d.hidromassagem;
    _cascata = d.cascata;
    _iluminacao = d.iluminacao;
    _gerador = d.gerador;
    final e = d.outroEndereco;
    _outroLocal = e != null;
    if (e != null) {
      _c['cep']!.text = formatarCep(e.cep);
      _c['logradouro']!.text = e.logradouro ?? '';
      _c['numero']!.text = e.numero ?? '';
      _c['complemento']!.text = e.complemento ?? '';
      _c['bairro']!.text = e.bairro ?? '';
      _c['cidade']!.text = e.cidade ?? '';
      _c['uf']!.text = e.uf ?? '';
      _c['referencia']!.text = e.referencia ?? '';
    }
  }

  double? _num(String k) {
    try {
      return lerDecimal(_c[k]!.text);
    } on FormatException {
      return null;
    }
  }

  MedidasPiscina _medidas() => MedidasPiscina(
    formato: _formato,
    comprimento: _formato.usaComprimento ? _num('comprimento') : null,
    largura: _formato.usaLargura ? _num('largura') : null,
    diametro: _formato.usaDiametro ? _num('diametro') : null,
    profundidadeMinima: _num('profMin'),
    profundidadeMaxima: _num('profMax'),
    profundidadeMediaInformada: _mediaManual ? _num('profMedia') : null,
  );

  DadosPiscina _dados() {
    String t(String k) => _c[k]!.text;
    return DadosPiscina(
      identificacao: t('identificacao'),
      medidas: _medidas(),
      tipo: t('tipo'),
      fabricante: t('fabricante'),
      material: t('material'),
      revestimento: t('revestimento'),
      sistemaTratamento: t('sistemaTratamento'),
      tipoAgua: t('tipoAgua'),
      filtragem: t('filtragem'),
      cloracao: t('cloracao'),
      aquecimento: t('aquecimento'),
      hidromassagem: _hidromassagem,
      cascata: _cascata,
      iluminacao: _iluminacao,
      gerador: _gerador,
      outrosAcessorios: t('outrosAcessorios'),
      observacoes: t('observacoes'),
      outroEndereco: _outroLocal
          ? EnderecoPiscina(
              cep: t('cep'),
              logradouro: t('logradouro'),
              numero: t('numero'),
              complemento: t('complemento'),
              bairro: t('bairro'),
              cidade: t('cidade'),
              uf: t('uf'),
              referencia: t('referencia'),
            )
          : null,
    );
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final dados = _dados();
    final problemas = dados.problemas();
    if (problemas.isNotEmpty) {
      _avisar(problemas.join('\n'));
      return;
    }
    setState(() => _salvando = true);
    final servico = ref.read(servicoPiscinasProvider);
    try {
      final p = widget.piscina;
      if (p == null) {
        await servico.criar(_executor, widget.clienteId, dados);
      } else {
        await servico.alterar(_executor, p.id, dados);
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
      title: const Text('Confira os dados da piscina'),
      content: SizedBox(width: 420, child: Text(texto)),
      actions: [
        FilledButton(
          key: const ValueKey('piscina.aviso.ok'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  // -------------------------------------------------------------------------
  // Campos
  // -------------------------------------------------------------------------

  Widget _campo(
    String chave,
    String rotulo, {
    String? dica,
    int linhas = 1,
    List<String>? sugestoes,
    String? Function(String?)? validar,
    bool numero = false,
    String? sufixo,
    bool habilitado = true,
  }) {
    final editavel = _editavel && habilitado;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: ValueKey('piscina.$chave'),
        controller: _c[chave],
        readOnly: !editavel,
        enabled: habilitado,
        maxLines: linhas,
        keyboardType: numero
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        inputFormatters: numero
            ? [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))]
            : null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validar ?? (numero ? validarDecimal : null),
        onChanged: numero ? (_) => setState(() {}) : null,
        decoration: InputDecoration(
          labelText: rotulo,
          hintText: dica,
          suffixText: sufixo,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 32,
            maxHeight: 30,
          ),
          suffixIcon: sugestoes == null || !editavel
              ? null
              : PopupMenuButton<String>(
                  key: ValueKey('piscina.$chave.sugestoes'),
                  tooltip: 'Escolher da lista',
                  padding: EdgeInsets.zero,
                  iconSize: 22,
                  icon: const Icon(Icons.arrow_drop_down),
                  onSelected: (v) => setState(() => _c[chave]!.text = v),
                  itemBuilder: (_) => [
                    for (final s in sugestoes)
                      PopupMenuItem(value: s, child: Text(s)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _medida(String chave, String rotulo) =>
      _campo(chave, rotulo, numero: true, sufixo: 'm', dica: '0,00');

  Widget _linha(List<Widget> campos) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < campos.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: campos[i]),
      ],
    ],
  );

  Widget _marca(String rotulo, bool valor, ValueChanged<bool> mudar) =>
      _Marcador(
        key: ValueKey('piscina.marca.$rotulo'),
        rotulo: rotulo,
        valor: valor,
        aoMudar: _editavel ? (v) => setState(() => mudar(v)) : null,
      );

  Widget _secaoIdentificacao() => Secao(
    titulo: 'Identificação',
    child: Column(
      children: [
        _campo(
          'identificacao',
          'Nome da piscina *',
          dica: 'Ex.: Piscina principal, Infantil, Casa de praia',
          validar: (v) =>
              (v ?? '').trim().isEmpty ? 'Dê um nome à piscina.' : null,
        ),
        _campo('tipo', 'Tipo de piscina', sugestoes: SugestoesPiscina.tipos),
        _campo('fabricante', 'Fabricante (se conhecido)'),
        _campo(
          'material',
          'Material de construção',
          sugestoes: SugestoesPiscina.materiais,
        ),
        _campo(
          'revestimento',
          'Tipo de revestimento',
          sugestoes: SugestoesPiscina.revestimentos,
        ),
      ],
    ),
  );

  Widget _secaoMedidas() {
    final medidas = _medidas();
    final problemas = medidas.problemas();
    final calculo = problemas.isEmpty ? calcularVolume(medidas) : null;
    final pmCalculada = profundidadeMedia(
      MedidasPiscina(
        formato: _formato,
        profundidadeMinima: medidas.profundidadeMinima,
        profundidadeMaxima: medidas.profundidadeMaxima,
      ),
    );
    return Secao(
      titulo: 'Formato e medidas (em metros)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final f in FormatoPiscina.values)
                ChoiceChip(
                  key: ValueKey('piscina.formato.${f.codigo}'),
                  avatar: DesenhoFormato(formato: f, tamanho: 22),
                  label: Text(f.nome),
                  selected: _formato == f,
                  showCheckmark: false,
                  onSelected: _editavel
                      ? (_) => setState(() => _formato = f)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Fórmula: Volume = ${_formato.formula}',
            style: const TextStyle(
              fontSize: 12,
              color: CoresAquaplin.textoSecundario,
            ),
          ),
          const SizedBox(height: 10),
          switch (_formato) {
            FormatoPiscina.retangular || FormatoPiscina.oval => _linha([
              _medida('comprimento', 'Comprimento'),
              _medida('largura', 'Largura'),
            ]),
            FormatoPiscina.quadrada => _linha([
              _medida('comprimento', 'Lado'),
              const SizedBox.shrink(),
            ]),
            FormatoPiscina.circular => _linha([
              _medida('diametro', 'Diâmetro'),
              const SizedBox.shrink(),
            ]),
          },
          _linha([
            _medida('profMin', 'Profundidade mínima'),
            _medida('profMax', 'Profundidade máxima'),
          ]),
          _Marcador(
            key: const ValueKey('piscina.mediaManual'),
            rotulo: 'Informar a profundidade média manualmente',
            valor: _mediaManual,
            aoMudar: _editavel ? (v) => setState(() => _mediaManual = v) : null,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40, bottom: 6),
            child: Text(
              pmCalculada == null
                  ? 'Sem marcar, a média é (mínima + máxima) ÷ 2.'
                  : 'Média calculada: ${formatarNumero(pmCalculada)} m',
              style: const TextStyle(
                fontSize: 12,
                color: CoresAquaplin.textoSecundario,
              ),
            ),
          ),
          if (_mediaManual) _medida('profMedia', 'Profundidade média'),
          const SizedBox(height: 4),
          _CaixaVolume(calculo: calculo),
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('piscina.memoria'),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FC),
              border: Border.all(color: CoresAquaplin.borda),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Memória de cálculo',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: CoresAquaplin.marinho,
                  ),
                ),
                const SizedBox(height: 2),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _secaoTratamento() => Secao(
    titulo: 'Tratamento e acessórios',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _linha([
          _campo(
            'sistemaTratamento',
            'Sistema de tratamento',
            sugestoes: SugestoesPiscina.tratamentos,
          ),
          _campo(
            'tipoAgua',
            'Tipo de água',
            sugestoes: SugestoesPiscina.tiposAgua,
          ),
        ]),
        _linha([
          _campo(
            'filtragem',
            'Sistema de filtragem',
            sugestoes: SugestoesPiscina.filtragens,
          ),
          _campo(
            'cloracao',
            'Tipo de cloração',
            sugestoes: SugestoesPiscina.cloracoes,
          ),
        ]),
        _campo(
          'aquecimento',
          'Sistema de aquecimento',
          sugestoes: SugestoesPiscina.aquecimentos,
        ),
        Wrap(
          children: [
            for (final (rotulo, valor, mudar) in [
              ('Hidromassagem', _hidromassagem, (bool v) => _hidromassagem = v),
              ('Cascata', _cascata, (bool v) => _cascata = v),
              ('Iluminação', _iluminacao, (bool v) => _iluminacao = v),
              ('Gerador', _gerador, (bool v) => _gerador = v),
            ])
              SizedBox(width: 170, child: _marca(rotulo, valor, mudar)),
          ],
        ),
        _campo(
          'outrosAcessorios',
          'Outros acessórios',
          dica: 'Ex.: ionizador, capa térmica, escada inox',
        ),
        _campo('observacoes', 'Observações', linhas: 2),
      ],
    ),
  );

  Widget _secaoLocal() => Secao(
    titulo: 'Local da piscina',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          key: const ValueKey('piscina.local'),
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('No endereço do cliente')),
            ButtonSegment(
              value: true,
              label: Text(
                'Em outro endereço',
                key: ValueKey('piscina.local.outro'),
              ),
            ),
          ],
          selected: {_outroLocal},
          onSelectionChanged: _editavel
              ? (s) => setState(() => _outroLocal = s.single)
              : null,
        ),
        if (_outroLocal) ...[
          const SizedBox(height: 10),
          _linha([
            _campo('cep', 'CEP', validar: validarCep),
            _campo('cidade', 'Cidade'),
            _campo('uf', 'UF', validar: validarUf),
          ]),
          _linha([
            _campo('logradouro', 'Endereço (rua, avenida…)'),
            _campo('numero', 'Número'),
          ]),
          _linha([
            _campo('bairro', 'Bairro'),
            _campo('complemento', 'Complemento'),
          ]),
          _campo('referencia', 'Referência para localização'),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.piscina;
    final titulo = p == null
        ? 'Nova piscina'
        : _editavel
        ? 'Piscina — ${p.piscina.identificacao}'
        : 'Piscina — ${p.piscina.identificacao} (somente consulta)';
    final tela = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: math.min(1060, tela.width - 32),
          maxHeight: tela.height - 32,
        ),
        child: Painel(
          titulo: titulo,
          icone: Icons.pool_outlined,
          preencher: true,
          acoes: [
            IconButton(
              tooltip: 'Fechar',
              color: Colors.white,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: LayoutBuilder(
                      builder: (context, limites) {
                        final esquerda = Column(
                          children: [
                            _secaoIdentificacao(),
                            const SizedBox(height: 10),
                            _secaoTratamento(),
                          ],
                        );
                        final direita = Column(
                          children: [
                            _secaoMedidas(),
                            const SizedBox(height: 10),
                            _secaoLocal(),
                          ],
                        );
                        if (limites.maxWidth < 760) {
                          return Column(
                            children: [
                              esquerda,
                              const SizedBox(height: 10),
                              direita,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: esquerda),
                            const SizedBox(width: 10),
                            Expanded(child: direita),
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
                      key: const ValueKey('piscina.cancelar'),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(_editavel ? 'Cancelar' : 'Fechar'),
                    ),
                    if (_editavel) ...[
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        key: const ValueKey('piscina.salvar'),
                        onPressed: _salvando ? null : _salvar,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Salvar piscina'),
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

class _DialogoDesativar extends StatefulWidget {
  const _DialogoDesativar();

  @override
  State<_DialogoDesativar> createState() => _DialogoDesativarState();
}

class _DialogoDesativarState extends State<_DialogoDesativar> {
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Desativar piscina'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Use quando a piscina deixou de existir ou não é mais atendida. '
              'Nada é apagado: medidas e histórico continuam guardados e ela '
              'pode ser reativada.',
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('desativar.motivo'),
              controller: _motivo,
              decoration: const InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Ex.: piscina aterrada, reforma…',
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
          key: const ValueKey('desativar.ok'),
          onPressed: () => Navigator.of(context).pop(_motivo.text),
          child: const Text('Desativar'),
        ),
      ],
    );
  }
}

/// Caixa de marcar com rótulo clicável (sem ListTile, que não combina com o
/// fundo das seções).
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
