import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import '../ui/rolagem.dart';
import 'comum_financeiro.dart';
import 'detalhe_fatura_cliente.dart';
import 'dialogo_conciliar_faturas.dart';
import 'lembrar_pagamento.dart';
import 'tela_extratos.dart';
import 'tela_faturas_clientes.dart' show corSituacaoFatura, textoAjustes;

Color _corResultado(ResultadoConciliacao r) => switch (r) {
  ResultadoConciliacao.conciliado => CoresAquaplin.sucesso,
  ResultadoConciliacao.parcial => CoresAquaplin.alerta,
  ResultadoConciliacao.sugestao => CoresAquaplin.medio,
  ResultadoConciliacao.pendente => CoresAquaplin.textoSecundario,
  _ => CoresAquaplin.erro,
};

/// Financeiro › Conciliação de faturas: a fatura (valor final) ao lado do
/// que entrou no banco e do resultado da comparação.
class TelaConciliacao extends ConsumerStatefulWidget {
  const TelaConciliacao({super.key});

  @override
  ConsumerState<TelaConciliacao> createState() => _TelaConciliacaoState();
}

class _TelaConciliacaoState extends ConsumerState<TelaConciliacao> {
  DateTime _mes = inicioDoMes(DateTime.now());
  bool _anoInteiro = false;
  String? _conta;
  ResultadoConciliacao? _resultado;
  final _texto = TextEditingController();

  List<ContaFinanceiraRow> _contas = const [];
  QuadroConciliacao? _quadro;
  Object? _erro;
  bool _ocupado = false;
  int _versaoCarregada = -1;
  int _pedido = 0;

  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  String get _u => ref.read(sessaoProvider)!.usuarioId;
  DateTime get _inicio => _anoInteiro ? DateTime(_mes.year) : _mes;
  DateTime get _fim => _anoInteiro
      ? DateTime(_mes.year + 1)
      : DateTime(_mes.year, _mes.month + 1);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final pedido = ++_pedido;
    try {
      final contas = (await _fin.contas(_u))
          .where((c) => c.tipo != TipoConta.caixa.codigo)
          .toList();
      final q = await _fin.quadroConciliacao(
        _u,
        _inicio,
        _fim,
        contaId: _conta,
        texto: _texto.text,
      );
      if (mounted && pedido == _pedido) {
        setState(() {
          _contas = contas;
          _quadro = q;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted && pedido == _pedido) setState(() => _erro = e);
    }
  }

  void _mudou(VoidCallback f) {
    setState(f);
    _carregar();
  }

  Future<void> _acao(Future<String?> Function() f) async {
    setState(() => _ocupado = true);
    try {
      final aviso = await f();
      ref.read(versaoFinanceiroProvider.notifier).alterou();
      if (mounted && aviso != null) mostrarAviso(context, aviso);
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _importar() async {
    var conta = _contas.where((c) => c.id == _conta).firstOrNull;
    if (conta == null && _contas.length == 1) conta = _contas.single;
    conta ??= await showDialog<ContaFinanceiraRow>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('De qual conta é o extrato?'),
        children: [
          for (final c in _contas)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, c),
              child: Text(c.nome),
            ),
        ],
      ),
    );
    if (conta == null || !mounted) return;
    final inicio = await importarExtratoComPrevia(context, ref, conta);
    if (inicio != null && mounted && !_anoInteiro) {
      _mudou(() => _mes = inicioDoMes(inicio));
    }
  }

  Future<void> _confirmar(LinhaConciliacao l) async {
    if (!l.identificada) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confira quem pagou'),
          content: Text(
            'O extrato diz "${l.transacao!.descricao}" e só o valor é igual à '
            'fatura de ${l.fatura!.cliente.nome}. É esta mesmo? Se for, o '
            'programa passa a reconhecer este pagador.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Voltar'),
            ),
            FilledButton(
              key: const ValueKey('conciliacao.confirmar.sim'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sim, é esta'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    await _acao(() async {
      final t = l.transacao!;
      if (l.baixaId != null) {
        await _fin.conciliarComRecebimento(_u, t.id, l.baixaId!);
      } else {
        await _fin.conciliarComFaturas(_u, t.id, {
          for (final f in [l.fatura!, ...l.outrasFaturas]) f.fatura.id: f.saldo,
        });
      }
      return 'Conciliado.';
    });
  }

  Future<void> _escolher(LinhaConciliacao l) async {
    final aviso = await showDialog<String>(
      context: context,
      builder: (_) => DialogoConciliarFaturas(
        transacao: l.transacao!,
        sugeridas: [?l.fatura, ...l.outrasFaturas],
      ),
    );
    if (aviso == null) return;
    ref.read(versaoFinanceiroProvider.notifier).alterou();
    if (mounted) mostrarAviso(context, aviso);
  }

  Future<void> _desfazer(LinhaConciliacao l) async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Desfazer a conciliação',
      rotulo: 'Motivo *',
      explicacao: explicacaoDesfazerConciliacao,
      confirmar: 'Desfazer',
    );
    if (motivo == null) return;
    await _acao(() async {
      await _fin.desfazerConciliacao(_u, l.transacao!.id, motivo);
      return 'Conciliação desfeita.';
    });
  }

  Future<void> _duplicidade(LinhaConciliacao l) async {
    final repetida = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Esta linha é repetida?'),
        content: Text(
          'Já existe outra entrada de ${formatarDinheiro(l.transacao!.valor)} '
          'em ${formatarData(l.transacao!.data)}, de outro arquivo. Confira no '
          'aplicativo do banco se foram dois recebimentos ou um só.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('São dois recebimentos'),
          ),
          FilledButton(
            key: const ValueKey('conciliacao.repetida'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('É repetida'),
          ),
        ],
      ),
    );
    if (repetida == null) return;
    await _acao(() async {
      await _fin.resolverDuplicidade(_u, l.transacao!.id, repetida: repetida);
      return repetida ? 'Linha deixada sem efeito.' : 'Voltou à conferência.';
    });
  }

  Future<void> _lembrar(FaturaCompleta f) => _acao(() async {
    final m = await _fin.mensalidadeEmAbertoDoLancamento(
      _u,
      f.fatura.lancamentoId!,
    );
    if (m == null) return null;
    await lembrarPagamento(ref, m);
    return 'Conversa aberta com a mensagem pronta. Envie pelo WhatsApp.';
  });

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final q = _quadro;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Conciliação de faturas',
        icone: Icons.compare_arrows,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('conciliacao.importar'),
            onPressed: _contas.isEmpty ? null : _importar,
            icon: const Icon(Icons.upload_file, color: Colors.white),
            label: const Text(
              'Importar extrato (OFX ou CSV)',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _filtros(q),
            const SizedBox(height: 8),
            if (q != null) _Resumo(q.resumo),
            const SizedBox(height: 8),
            Expanded(
              child: _erro != null
                  ? Text('Não foi possível carregar: $_erro')
                  : q == null
                  ? const Center(child: CircularProgressIndicator())
                  : _tabela([
                      for (final l in q.linhas)
                        if (_resultado == null || l.resultado == _resultado) l,
                    ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filtros(QuadroConciliacao? q) => Wrap(
    spacing: 10,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (_anoInteiro)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Ano anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  _mudou(() => _mes = DateTime(_mes.year - 1, _mes.month)),
            ),
            Text(
              '${_mes.year}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            IconButton(
              tooltip: 'Próximo ano',
              icon: const Icon(Icons.chevron_right),
              onPressed: () =>
                  _mudou(() => _mes = DateTime(_mes.year + 1, _mes.month)),
            ),
          ],
        )
      else
        SeletorMes(mes: _mes, aoMudar: (m) => _mudou(() => _mes = m)),
      FilterChip(
        key: const ValueKey('conciliacao.ano'),
        label: const Text('Ano inteiro'),
        selected: _anoInteiro,
        onSelected: (v) => _mudou(() => _anoInteiro = v),
      ),
      SizedBox(
        width: 170,
        child: TextField(
          key: const ValueKey('conciliacao.texto'),
          controller: _texto,
          decoration: const InputDecoration(
            labelText: 'Cliente ou pagador',
            suffixIcon: Icon(Icons.search, size: 18),
          ),
          onChanged: (_) => _carregar(),
        ),
      ),
      SizedBox(
        width: 190,
        child: DropdownButtonFormField<ResultadoConciliacao?>(
          key: const ValueKey('conciliacao.situacao'),
          initialValue: _resultado,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Situação'),
          items: [
            const DropdownMenuItem<ResultadoConciliacao?>(
              value: null,
              child: Text('Todas'),
            ),
            for (final r in ResultadoConciliacao.values)
              DropdownMenuItem(
                value: r,
                child: Text(r.nome, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => _resultado = v),
        ),
      ),
      if (_contas.length > 1)
        SizedBox(
          width: 170,
          child: DropdownButtonFormField<String?>(
            key: const ValueKey('conciliacao.conta'),
            initialValue: _conta,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Conta'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Todas'),
              ),
              for (final c in _contas)
                DropdownMenuItem(value: c.id, child: Text(c.nome)),
            ],
            onChanged: (v) => _mudou(() => _conta = v),
          ),
        ),
      Tooltip(
        message:
            'Confirma só as que têm o valor final da fatura e o nome ou '
            'CPF/CNPJ de quem paga, sem outra possibilidade.',
        child: FilledButton.icon(
          key: const ValueKey('conciliacao.seguras'),
          onPressed: _ocupado || (q?.seguras ?? 0) == 0
              ? null
              : () => _acao(() async {
                  final n = await _fin.conciliarFaturasSeguras(
                    _u,
                    _inicio,
                    _fim,
                    contaId: _conta,
                  );
                  return n == 1
                      ? '1 recebimento conciliado.'
                      : '$n recebimentos conciliados.';
                }),
          icon: const Icon(Icons.done_all, size: 18),
          label: Text('Confirmar sugestões seguras (${q?.seguras ?? 0})'),
        ),
      ),
    ],
  );

  Widget _tabela(List<LinhaConciliacao> linhas) {
    if (linhas.isEmpty) {
      return const Center(
        child: Text(
          'Nada neste filtro. Gere e emita as faturas do mês e importe o '
          'extrato do banco.',
          style: TextStyle(color: CoresAquaplin.textoSecundario),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final largo = c.maxWidth >= 1000;
        const cab = TextStyle(fontWeight: FontWeight.w700, fontSize: 13);
        Widget titulo(String t, int flex, [String? nota]) => Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              children: [
                Expanded(child: Text(t, style: cab)),
                if (nota != null)
                  Text(nota, style: const TextStyle(fontSize: 11.5)),
              ],
            ),
          ),
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: CoresAquaplin.borda),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: const Color(0xFFDCE7F5),
                child: Row(
                  children: [
                    titulo(
                      '1. Faturas',
                      46,
                      largo ? 'original · ajustes · valor final' : null,
                    ),
                    titulo('2. Extrato do banco', 34),
                    titulo('3. Resultado', 24),
                    if (comMouse(context))
                      const SizedBox(width: larguraBarraRolagem),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  key: const ValueKey('conciliacao.lista'),
                  itemCount: linhas.length,
                  itemBuilder: (_, i) => _linha(linhas[i], i, largo),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _linha(LinhaConciliacao l, int i, bool largo) => Material(
    type: MaterialType.transparency,
    child: Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 46, child: _fatura(l, largo)),
            const VerticalDivider(width: 1, color: CoresAquaplin.borda),
            Expanded(flex: 34, child: _extrato(l)),
            const VerticalDivider(width: 1, color: CoresAquaplin.borda),
            Expanded(flex: 24, child: _coluna3(l, i)),
          ],
        ),
      ),
    ),
  );

  static const _celula = EdgeInsets.symmetric(horizontal: 10, vertical: 7);
  static const _pequeno = TextStyle(
    fontSize: 12,
    color: CoresAquaplin.textoSecundario,
  );

  Widget _vazio(String t) => Padding(
    padding: _celula,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        t,
        style: const TextStyle(
          fontStyle: FontStyle.italic,
          color: CoresAquaplin.textoSecundario,
        ),
      ),
    ),
  );

  Widget _fatura(LinhaConciliacao l, bool largo) {
    final f = l.fatura;
    if (f == null) return _vazio('Nenhuma fatura ligada');
    Widget valor(String t, double w, [TextStyle? s]) => SizedBox(
      width: w,
      child: Text(t, textAlign: TextAlign.right, style: s),
    );
    const forte = TextStyle(fontWeight: FontWeight.w700);
    return InkWell(
      onTap: () => abrirFaturaCliente(context, f.fatura.id),
      child: Padding(
        padding: _celula,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.cliente.nome,
                    style: forte,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${mesAno(f.fatura.competencia)} · vence '
                    '${formatarData(f.fatura.vencimento).substring(0, 5)}',
                    style: _pequeno,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!largo)
                    Text(
                      '${formatarCentavos(f.fatura.valorOriginal)} · '
                      '${textoAjustes(f.ajustes)}',
                      style: _pequeno,
                    ),
                  if (l.outrasFaturas.isNotEmpty)
                    Text(
                      'e ${[for (final o in l.outrasFaturas) mesAno(o.fatura.competencia)].join(', ')}',
                      style: _pequeno,
                    ),
                ],
              ),
            ),
            if (largo) ...[
              valor(formatarCentavos(f.fatura.valorOriginal), 62),
              valor(
                textoAjustes(f.ajustes),
                60,
                const TextStyle(color: CoresAquaplin.alerta),
              ),
            ],
            valor(formatarCentavos(f.fatura.valorFinal), 68, forte),
            const SizedBox(width: 8),
            SizedBox(
              width: 98,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: EtiquetaSituacao(f.situacao.nome, corSituacaoFatura(f)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _extrato(LinhaConciliacao l) {
    final t = l.transacao;
    if (t == null) return _vazio('Ainda não apareceu no extrato');
    return Padding(
      padding: _celula,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.descricao,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  [
                    formatarData(t.data),
                    ?textoOuNulo(t.identificacao),
                    ?codigoDaTransacao(t),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _pequeno,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatarDinheiro(t.valor),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: CoresAquaplin.sucesso,
            ),
          ),
        ],
      ),
    );
  }

  Widget _coluna3(LinhaConciliacao l, int i) {
    final f = l.fatura;
    final nota =
        l.observacao ??
        (l.resultado == ResultadoConciliacao.parcial
            ? 'Falta ${formatarDinheiro(f!.saldo)}'
            : null);
    final (String, VoidCallback)? acao = switch (l.resultado) {
      ResultadoConciliacao.conciliado ||
      ResultadoConciliacao.parcial => ('Desfazer', () => _desfazer(l)),
      ResultadoConciliacao.sugestao => ('Confirmar', () => _confirmar(l)),
      ResultadoConciliacao.divergente => ('Resolver', () => _escolher(l)),
      ResultadoConciliacao.naoIdentificado => (
        'Escolher fatura',
        () => _escolher(l),
      ),
      ResultadoConciliacao.duplicidade => ('Conferir', () => _duplicidade(l)),
      ResultadoConciliacao.pendente =>
        f != null && f.saldo > 0 ? ('Lembrar', () => _lembrar(f)) : null,
    };
    Widget botao(String chave, String t, VoidCallback f) => TextButton(
      key: ValueKey('conciliacao.$chave.$i'),
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 28),
      ),
      onPressed: _ocupado ? null : f,
      child: Text(t),
    );
    return Padding(
      padding: _celula,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: EtiquetaSituacao(
              l.resultado.nome,
              _corResultado(l.resultado),
            ),
          ),
          if (nota != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(nota, style: _pequeno),
            ),
          if (acao != null)
            Wrap(
              children: [
                botao('acao', acao.$1, acao.$2),
                if (l.resultado == ResultadoConciliacao.sugestao)
                  botao('outra', 'Outra fatura', () => _escolher(l)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Código da movimentação no banco (FITID), encurtado.
String? codigoDaTransacao(ExtratoTransacaoRow t) {
  final p = t.chave.split('|');
  if (p.length < 3 || p[1] != 'B') return null;
  final c = p[2];
  return c.length <= 14
      ? 'nº $c'
      : 'nº ${c.substring(0, 6)}…${c.substring(c.length - 6)}';
}

class _Resumo extends StatelessWidget {
  const _Resumo(this.r);
  final ResumoConciliacao r;

  @override
  Widget build(BuildContext context) {
    Widget item(String chave, String rotulo, String valor, Color cor) =>
        Container(
          padding: const EdgeInsets.only(left: 8, right: 14),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: cor, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              Text(
                valor,
                key: ValueKey('conciliacao.resumo.$chave'),
                style: TextStyle(fontWeight: FontWeight.w700, color: cor),
              ),
            ],
          ),
        );
    Color aviso(int n) => n > 0 ? CoresAquaplin.erro : CoresAquaplin.medio;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        item(
          'faturas',
          'Faturas emitidas',
          '${r.faturas}',
          CoresAquaplin.medio,
        ),
        item(
          'faturado',
          'Total faturado',
          formatarDinheiro(r.faturado),
          CoresAquaplin.marinho,
        ),
        item(
          'recebido',
          'Recebido no banco',
          formatarDinheiro(r.recebidoNoBanco),
          CoresAquaplin.sucesso,
        ),
        item(
          'conciliado',
          'Conciliado',
          formatarDinheiro(r.conciliado),
          CoresAquaplin.sucesso,
        ),
        item(
          'pendente',
          'Pendente',
          formatarDinheiro(r.pendente),
          CoresAquaplin.alerta,
        ),
        item('parciais', 'Parciais', '${r.parciais}', CoresAquaplin.alerta),
        item(
          'divergencias',
          'Divergências',
          '${r.divergencias}',
          aviso(r.divergencias),
        ),
        item(
          'naoIdentificados',
          'Não identificados',
          '${r.naoIdentificados}',
          aviso(r.naoIdentificados),
        ),
        if (r.duplicidades > 0)
          item(
            'duplicidades',
            'Possíveis repetições',
            '${r.duplicidades}',
            CoresAquaplin.erro,
          ),
      ],
    );
  }
}
