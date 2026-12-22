import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../tema.dart';
import '../ui/formatos.dart';
import '../ui/painel.dart';
import 'comum_financeiro.dart';
import 'dialogo_conciliar_faturas.dart';

/// Abre a janela "Abrir arquivo" para escolher o extrato (OFX ou CSV). Os
/// testes substituem por um arquivo fixo.
final escolherExtratoProvider =
    Provider<Future<({String nome, List<int> bytes})?> Function()>(
      (ref) => () async {
        final arquivo = await FilePicker.pickFile(
          dialogTitle: 'Escolha o extrato do banco (OFX ou CSV)',
          type: FileType.custom,
          allowedExtensions: ['ofx', 'qfx', 'csv', 'txt'],
        );
        final caminho = arquivo?.path;
        if (caminho == null) return null;
        return (
          nome: caminho.split(RegExp(r'[\\/]')).last,
          bytes: await File(caminho).readAsBytes(),
        );
      },
    );

(String, Color) corSituacaoTransacao(
  SituacaoTransacao s,
  int diferenca,
) => switch (s) {
  SituacaoTransacao.conciliada when diferenca != 0 => (
    'Conciliada · diferença',
    CoresAquaplin.alerta,
  ),
  SituacaoTransacao.conciliada => ('Conciliada', CoresAquaplin.sucesso),
  SituacaoTransacao.pendente => ('Sugestão a conferir', CoresAquaplin.medio),
  SituacaoTransacao.naoIdentificada => ('Não identificada', CoresAquaplin.erro),
  SituacaoTransacao.semEfeito => ('Sem efeito', CoresAquaplin.textoSecundario),
};

/// Escolhe o arquivo, mostra a prévia e importa. Devolve o primeiro dia do
/// extrato, ou `null` se nada foi importado.
Future<DateTime?> importarExtratoComPrevia(
  BuildContext context,
  WidgetRef ref,
  ContaFinanceiraRow conta,
) async {
  final fin = ref.read(servicoFinanceiroProvider);
  final u = ref.read(sessaoProvider)!.usuarioId;
  final alterou = ref.read(versaoFinanceiroProvider.notifier).alterou;
  final arquivo = await ref.read(escolherExtratoProvider)();
  if (arquivo == null || !context.mounted) return null;
  try {
    final previa = await fin.previaExtrato(
      u,
      conta.id,
      arquivo.nome,
      arquivo.bytes,
    );
    if (!context.mounted) return null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _DialogoPrevia(nome: arquivo.nome, conta: conta.nome, previa: previa),
    );
    if (ok != true) return null;
    final r = await fin.importarExtrato(
      u,
      conta.id,
      arquivo.nome,
      arquivo.bytes,
    );
    alterou();
    if (context.mounted) {
      mostrarAviso(
        context,
        '${r.novas} movimentação(ões) importada(s)'
        '${r.repetidas > 0 ? ', ${r.repetidas} já existia(m)' : ''}. '
        '${r.comSugestao} com sugestão para conferir.',
      );
    }
    return previa.lido.inicio;
  } on Object catch (e) {
    if (context.mounted) mostrarErro(context, e);
    return null;
  }
}

/// Financeiro › Extratos e conciliação: importa o extrato do banco,
/// mostra entradas e saídas em colunas e liga cada movimentação ao
/// lançamento correspondente.
class TelaExtratos extends ConsumerStatefulWidget {
  const TelaExtratos({super.key});

  @override
  ConsumerState<TelaExtratos> createState() => _TelaExtratosState();
}

class _TelaExtratosState extends ConsumerState<TelaExtratos> {
  List<ContaFinanceiraRow> _contas = const [];
  String? _conta;
  DateTime _mes = inicioDoMes(DateTime.now());
  SituacaoTransacao? _situacao;
  bool? _soEntradas;
  final _texto = TextEditingController();
  ExtratoDaConta? _dados;
  SaldoConferido? _saldo;
  Object? _erro;
  int _versaoCarregada = -1;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final contas = (await _fin.contas(_u))
          .where((c) => c.tipo != TipoConta.caixa.codigo)
          .toList();
      final conta = contas.any((c) => c.id == _conta)
          ? _conta
          : contas.firstOrNull?.id;
      ExtratoDaConta? dados;
      SaldoConferido? saldo;
      if (conta != null) {
        dados = await _fin.extratoDaConta(
          _u,
          conta,
          _mes,
          DateTime(_mes.year, _mes.month + 1),
          situacao: _situacao,
          soEntradas: _soEntradas,
          texto: _texto.text,
        );
        saldo = (await _fin.saldosConferidos(_u))
            .where((s) => s.conta.id == conta)
            .firstOrNull;
      }
      if (!mounted) return;
      setState(() {
        _contas = contas;
        _conta = conta;
        _dados = dados;
        _saldo = saldo;
        _erro = null;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _alterou() => ref.read(versaoFinanceiroProvider.notifier).alterou();

  Future<void> _importar() async {
    final conta = _contas.where((c) => c.id == _conta).firstOrNull;
    if (conta == null) return;
    final inicio = await importarExtratoComPrevia(context, ref, conta);
    if (inicio == null || !mounted) return;
    setState(() => _mes = inicioDoMes(inicio));
    await _carregar();
  }

  Future<void> _confirmarSeguras() async {
    final conta = _conta;
    if (conta == null) return;
    try {
      final n = await _fin.conciliarSugestoesSeguras(
        _u,
        conta,
        _mes,
        DateTime(_mes.year, _mes.month + 1),
      );
      _alterou();
      if (mounted) {
        mostrarAviso(
          context,
          n == 0
              ? 'Nenhuma sugestão segura para confirmar: confira uma a uma.'
              : '$n movimentação(ões) conciliada(s).',
        );
      }
    } on Object catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _abrir(LinhaExtratoConta l) async {
    final mudou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoConciliar(linha: l),
    );
    if (mudou == true) _alterou();
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoFinanceiroProvider);
    if (versao != _versaoCarregada) {
      _versaoCarregada = versao;
      WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
    }
    final d = _dados;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Painel(
        titulo: 'Extratos e conciliação',
        icone: Icons.account_balance_outlined,
        preencher: true,
        acoes: [
          TextButton.icon(
            key: const ValueKey('extratos.importar'),
            onPressed: _conta == null ? null : _importar,
            icon: const Icon(Icons.upload_file, color: Colors.white),
            label: const Text(
              'Importar extrato (OFX ou CSV)',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        child: _erro != null
            ? Text('Não foi possível carregar: $_erro')
            : _contas.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Cadastre a conta do banco em Financeiro › Contas, '
                  'categorias e formas de pagamento para importar o extrato.',
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _barra(),
                  const SizedBox(height: 8),
                  if (d != null) _resumo(d.resumo),
                  const SizedBox(height: 8),
                  _filtros(),
                  const SizedBox(height: 6),
                  if (d != null) Expanded(child: _tabela(d.linhas)),
                ],
              ),
      ),
    );
  }

  Widget _barra() {
    return Wrap(
      spacing: 10,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 260,
          child: DropdownButtonFormField<String>(
            key: const ValueKey('extratos.conta'),
            initialValue: _conta,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Conta'),
            items: [
              for (final c in _contas)
                DropdownMenuItem(value: c.id, child: Text(c.nome)),
            ],
            onChanged: (v) {
              setState(() => _conta = v);
              _carregar();
            },
          ),
        ),
        SeletorMes(
          mes: _mes,
          aoMudar: (m) {
            setState(() => _mes = m);
            _carregar();
          },
        ),
        OutlinedButton.icon(
          key: const ValueKey('extratos.seguras'),
          onPressed: (_dados?.resumo.pendentes ?? 0) == 0
              ? null
              : _confirmarSeguras,
          icon: const Icon(Icons.done_all, size: 18),
          label: const Text('Confirmar sugestões seguras'),
        ),
        if (_saldo case final s?)
          Tooltip(
            message:
                'Saldo informado pelo banco no último extrato importado e o '
                'saldo registrado no sistema na mesma data.',
            child: Text(
              'Banco em ${formatarData(s.em)}: ${formatarDinheiro(s.saldoBanco)}'
              ' · sistema: ${formatarDinheiro(s.saldoSistema)}'
              '${s.diferenca == 0 ? ' · conferido' : ' · diferença ${formatarDinheiro(s.diferenca)}'}',
              key: const ValueKey('extratos.saldoConferido'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: s.diferenca == 0
                    ? CoresAquaplin.sucesso
                    : CoresAquaplin.alerta,
              ),
            ),
          ),
      ],
    );
  }

  Widget _resumo(ResumoExtrato r) {
    Widget cartao(String rotulo, String valor, Color cor, String chave) =>
        Container(
          width: 150,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(left: BorderSide(color: cor, width: 4)),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 3),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 11,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
              Text(
                valor,
                key: ValueKey(chave),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cor,
                ),
              ),
            ],
          ),
        );
    String din(int? v) => v == null ? '—' : formatarDinheiro(v);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        cartao(
          'Saldo inicial',
          din(r.saldoInicial),
          CoresAquaplin.marinho,
          'extratos.saldoInicial',
        ),
        cartao(
          'Entradas',
          din(r.entradas),
          CoresAquaplin.sucesso,
          'extratos.entradas',
        ),
        cartao('Saídas', din(r.saidas), CoresAquaplin.erro, 'extratos.saidas'),
        cartao(
          'Saldo final',
          din(r.saldoFinal),
          CoresAquaplin.marinho,
          'extratos.saldoFinal',
        ),
        cartao(
          'Transações',
          '${r.quantidade}',
          CoresAquaplin.medio,
          'extratos.quantidade',
        ),
        cartao(
          'Conciliadas',
          '${r.conciliadas}',
          CoresAquaplin.sucesso,
          'extratos.conciliadas',
        ),
        cartao(
          'Pendentes (sugestão)',
          '${r.pendentes}',
          CoresAquaplin.medio,
          'extratos.pendentes',
        ),
        cartao(
          'Não identificadas',
          '${r.naoIdentificadas}',
          CoresAquaplin.erro,
          'extratos.naoIdentificadas',
        ),
        if (r.semEfeito > 0)
          cartao(
            'Sem efeito',
            '${r.semEfeito}',
            CoresAquaplin.textoSecundario,
            'extratos.semEfeito',
          ),
        if (r.comDivergencia > 0)
          cartao(
            'Com diferença',
            '${r.comDivergencia}',
            CoresAquaplin.alerta,
            'extratos.divergencias',
          ),
      ],
    );
  }

  Widget _filtros() {
    return Wrap(
      spacing: 10,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<SituacaoTransacao?>(
            key: const ValueKey('extratos.filtro.situacao'),
            initialValue: _situacao,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Situação'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todas')),
              for (final s in SituacaoTransacao.values)
                DropdownMenuItem(value: s, child: Text(s.nome)),
            ],
            onChanged: (v) {
              setState(() => _situacao = v);
              _carregar();
            },
          ),
        ),
        SizedBox(
          width: 210,
          child: DropdownButtonFormField<bool?>(
            key: const ValueKey('extratos.filtro.tipo'),
            initialValue: _soEntradas,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Movimentação'),
            items: const [
              DropdownMenuItem(value: null, child: Text('Entradas e saídas')),
              DropdownMenuItem(value: true, child: Text('Só entradas')),
              DropdownMenuItem(value: false, child: Text('Só saídas')),
            ],
            onChanged: (v) {
              setState(() => _soEntradas = v);
              _carregar();
            },
          ),
        ),
        SizedBox(
          width: 260,
          child: TextField(
            key: const ValueKey('extratos.filtro.texto'),
            controller: _texto,
            decoration: const InputDecoration(
              labelText: 'Procurar (descrição, documento, lançamento)',
              suffixIcon: Icon(Icons.search, size: 18),
            ),
            onSubmitted: (_) => _carregar(),
          ),
        ),
      ],
    );
  }

  Widget _tabela(List<LinhaExtratoConta> linhas) {
    const cab = TextStyle(fontWeight: FontWeight.w700, fontSize: 12);
    Widget celula(String t, double w, {TextAlign a = TextAlign.left}) =>
        SizedBox(
          width: w,
          child: Text(t, textAlign: a, style: cab),
        );
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CoresAquaplin.borda),
      ),
      child: Column(
        children: [
          Container(
            color: const Color(0xFFDCE7F5),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                celula('Data', 70),
                const Expanded(child: Text('Descrição', style: cab)),
                celula('Identificação', 120),
                celula('Entradas (R\$)', 110, a: TextAlign.right),
                celula('Saídas (R\$)', 110, a: TextAlign.right),
                celula('Saldo (R\$)', 110, a: TextAlign.right),
                const SizedBox(width: 12),
                celula('Situação', 170),
              ],
            ),
          ),
          Expanded(
            child: linhas.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma movimentação neste mês. Use "Importar extrato".',
                      style: TextStyle(color: CoresAquaplin.textoSecundario),
                    ),
                  )
                : ListView.separated(
                    itemCount: linhas.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) => _linha(linhas[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _linha(LinhaExtratoConta l) {
    final t = l.transacao;
    final (texto, cor) = corSituacaoTransacao(l.situacao, l.diferenca);
    const fonte = TextStyle(fontSize: 12);
    return InkWell(
      key: ValueKey('extratos.linha.${t.descricao}'),
      onTap: () => _abrir(l),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 70,
              child: Text(formatarData(t.data).substring(0, 5), style: fonte),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.descricao, style: fonte),
                  if (l.ligadoA != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.link,
                          size: 12,
                          color: CoresAquaplin.textoSecundario,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            l.ligadoA!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: CoresAquaplin.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            SizedBox(
              width: 120,
              child: Text(
                t.identificacao ?? '—',
                overflow: TextOverflow.ellipsis,
                style: fonte,
              ),
            ),
            SizedBox(
              width: 110,
              child: Text(
                l.entrada ? formatarDinheiro(t.valor) : '—',
                textAlign: TextAlign.right,
                style: fonte.copyWith(
                  color: l.entrada ? CoresAquaplin.sucesso : null,
                  fontWeight: l.entrada ? FontWeight.w600 : null,
                ),
              ),
            ),
            SizedBox(
              width: 110,
              child: Text(
                l.entrada ? '—' : formatarDinheiro(t.valor),
                textAlign: TextAlign.right,
                style: fonte.copyWith(
                  color: l.entrada ? null : CoresAquaplin.erro,
                  fontWeight: l.entrada ? null : FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              width: 110,
              child: Text(
                l.saldo == null ? '—' : formatarDinheiro(l.saldo!),
                textAlign: TextAlign.right,
                style: fonte,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 170,
              child: Align(
                alignment: Alignment.centerLeft,
                child: EtiquetaSituacao(texto, cor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogoPrevia extends StatelessWidget {
  const _DialogoPrevia({
    required this.nome,
    required this.conta,
    required this.previa,
  });

  final String nome;
  final String conta;
  final PreviaExtrato previa;

  @override
  Widget build(BuildContext context) {
    final l = previa.lido;
    return AlertDialog(
      title: const Text('Importar extrato'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinhaInfo('Arquivo', '$nome (${l.formato})'),
            LinhaInfo('Conta', conta),
            if (l.inicio != null && l.fim != null)
              LinhaInfo(
                'Período',
                '${formatarData(l.inicio!)} a ${formatarData(l.fim!)}',
              ),
            LinhaInfo('Entradas', formatarDinheiro(l.totalEntradas)),
            LinhaInfo('Saídas', formatarDinheiro(l.totalSaidas)),
            if (l.saldoFinal != null)
              LinhaInfo('Saldo final (banco)', formatarDinheiro(l.saldoFinal!)),
            LinhaInfo(
              'Movimentações',
              '${previa.novas} nova(s)'
                  '${previa.repetidas > 0 ? ' · ${previa.repetidas} já importada(s), não serão repetidas' : ''}',
            ),
            if (previa.avisoConta != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  previa.avisoConta!,
                  style: const TextStyle(color: CoresAquaplin.alerta),
                ),
              ),
            if (previa.arquivoJaImportado)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Este arquivo já foi importado. Nada será repetido.',
                  style: TextStyle(color: CoresAquaplin.erro),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('extrato.importar.confirmar'),
          onPressed: previa.arquivoJaImportado || previa.novas == 0
              ? null
              : () => Navigator.pop(context, true),
          child: Text('Importar ${previa.novas} movimentação(ões)'),
        ),
      ],
    );
  }
}

/// Conferir uma movimentação: sugestões, lançar, sem efeito ou desfazer.
class DialogoConciliar extends ConsumerStatefulWidget {
  const DialogoConciliar({super.key, required this.linha});

  final LinhaExtratoConta linha;

  @override
  ConsumerState<DialogoConciliar> createState() => _DialogoConciliarState();
}

class _DialogoConciliarState extends ConsumerState<DialogoConciliar> {
  List<CandidatoConciliacao>? _candidatos;
  bool _ocupado = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;
  ServicoFinanceiro get _fin => ref.read(servicoFinanceiroProvider);
  ExtratoTransacaoRow get _t => widget.linha.transacao;

  @override
  void initState() {
    super.initState();
    if (widget.linha.situacao == SituacaoTransacao.pendente ||
        widget.linha.situacao == SituacaoTransacao.naoIdentificada) {
      _fin
          .candidatosConciliacao(_u, _t.id)
          .then((c) => mounted ? setState(() => _candidatos = c) : null);
    } else {
      _candidatos = const [];
    }
  }

  Future<void> _fazer(Future<void> Function() acao, String aviso) async {
    setState(() => _ocupado = true);
    try {
      await acao();
      if (!mounted) return;
      mostrarAviso(context, aviso);
      Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _ocupado = false);
        mostrarErro(context, e);
      }
    }
  }

  Future<void> _lancar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoLancarDoExtrato(transacao: _t),
    );
    if (ok == true && mounted) Navigator.pop(context, true);
  }

  Future<void> _escolherFatura() async {
    final aviso = await showDialog<String>(
      context: context,
      builder: (_) => DialogoConciliarFaturas(transacao: _t),
    );
    if (aviso == null || !mounted) return;
    mostrarAviso(context, aviso);
    Navigator.pop(context, true);
  }

  Future<void> _semEfeito() async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Marcar como sem efeito',
      rotulo: 'Motivo *',
      explicacao:
          'Use para o que não é receita nem despesa, como transferência '
          'entre contas da empresa.',
    );
    if (motivo == null) return;
    await _fazer(
      () => _fin.marcarSemEfeito(_u, _t.id, motivo),
      'Movimentação marcada como sem efeito.',
    );
  }

  Future<void> _desfazer() async {
    final motivo = await pedirMotivo(
      context,
      titulo: 'Desfazer a conciliação',
      rotulo: 'Motivo *',
      explicacao: explicacaoDesfazerConciliacao,
      confirmar: 'Desfazer',
    );
    if (motivo == null) return;
    await _fazer(
      () => _fin.desfazerConciliacao(_u, _t.id, motivo),
      'Conciliação desfeita.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.linha;
    final cs = _candidatos;
    final entrada = l.entrada;
    return AlertDialog(
      title: Text(entrada ? 'Entrada no banco' : 'Saída do banco'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinhaInfo('Data', formatarData(_t.data)),
              LinhaInfo('Descrição', _t.descricao),
              if (_t.identificacao != null)
                LinhaInfo('Identificação', _t.identificacao!),
              LinhaInfo('Valor', formatarDinheiro(_t.valor)),
              LinhaInfo('Situação', l.situacao.nome),
              if (l.ligadoA != null) LinhaInfo('Conciliada com', l.ligadoA!),
              if (l.diferenca != 0)
                LinhaInfo(
                  'Diferença',
                  '${formatarDinheiro(l.diferenca)} (extrato − sistema)',
                ),
              if ((_t.observacoes ?? '').isNotEmpty)
                LinhaInfo('Observações', _t.observacoes!),
              const SizedBox(height: 10),
              if (cs == null)
                const Center(child: CircularProgressIndicator())
              else if (l.situacao == SituacaoTransacao.pendente ||
                  l.situacao == SituacaoTransacao.naoIdentificada) ...[
                Text(
                  cs.isEmpty
                      ? 'Nenhum lançamento do sistema corresponde a este '
                            'valor. Lance agora com a classificação certa, ou '
                            'marque como sem efeito.'
                      : 'Possíveis correspondências (mesmo valor). Confira e '
                            'confirme a certa:',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                for (final (i, c) in cs.indexed)
                  Card(
                    margin: const EdgeInsets.only(top: 6),
                    child: ListTile(
                      dense: true,
                      title: Text(c.descricao),
                      subtitle: Text(
                        [
                          '${switch (c.tipo) {
                            TipoCandidato.baixa => entrada ? 'Recebido em' : 'Pago em',
                            TipoCandidato.parcela => 'Em aberto, vence em',
                            TipoCandidato.fatura => 'Fatura paga em',
                          }} ${formatarData(c.data)}',
                          formatarDinheiro(c.valor),
                          ?c.detalhe,
                          if (c.segura) 'sugestão segura',
                        ].join(' · '),
                      ),
                      trailing: FilledButton(
                        key: ValueKey('conciliar.confirmar.$i'),
                        onPressed: _ocupado
                            ? null
                            : () => _fazer(
                                () => _fin.conciliar(_u, _t.id, c),
                                c.tipo == TipoCandidato.parcela
                                    ? (entrada
                                          ? 'Conciliado: recebimento registrado.'
                                          : 'Conciliado: pagamento registrado.')
                                    : 'Conciliado.',
                              ),
                        child: const Text('Confirmar'),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (l.situacao == SituacaoTransacao.conciliada)
          TextButton(
            key: const ValueKey('conciliar.desfazer'),
            onPressed: _ocupado ? null : _desfazer,
            child: const Text('Desfazer conciliação'),
          ),
        if (l.situacao == SituacaoTransacao.semEfeito)
          TextButton(
            key: const ValueKey('conciliar.voltar'),
            onPressed: _ocupado
                ? null
                : () => _fazer(
                    () => _fin.voltarParaConferencia(_u, _t.id),
                    'A movimentação voltou para a conferência.',
                  ),
            child: const Text('Voltar para conferência'),
          ),
        if (l.situacao == SituacaoTransacao.pendente ||
            l.situacao == SituacaoTransacao.naoIdentificada) ...[
          TextButton(
            key: const ValueKey('conciliar.semEfeito'),
            onPressed: _ocupado ? null : _semEfeito,
            child: const Text('Sem efeito'),
          ),
          if (entrada)
            TextButton(
              key: const ValueKey('conciliar.fatura'),
              onPressed: _ocupado ? null : _escolherFatura,
              child: const Text('Escolher fatura'),
            ),
          OutlinedButton(
            key: const ValueKey('conciliar.lancar'),
            onPressed: _ocupado ? null : _lancar,
            child: Text(entrada ? 'Lançar receita' : 'Lançar despesa'),
          ),
        ],
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

/// Lança a receita/despesa de uma movimentação que não estava no sistema.
/// Valor, data e conta vêm do extrato; a classificação é do administrador.
class DialogoLancarDoExtrato extends ConsumerStatefulWidget {
  const DialogoLancarDoExtrato({super.key, required this.transacao});

  final ExtratoTransacaoRow transacao;

  @override
  ConsumerState<DialogoLancarDoExtrato> createState() =>
      _DialogoLancarDoExtratoState();
}

class _DialogoLancarDoExtratoState
    extends ConsumerState<DialogoLancarDoExtrato> {
  late final _descricao = TextEditingController(
    text: widget.transacao.descricao,
  );
  final _finalidade = TextEditingController();
  List<CategoriaFinanceiraRow> _categorias = const [];
  String? _categoria;
  String? _subcategoria;
  ClassificacaoDespesa? _classificacao;
  Escolha? _cliente;
  Escolha? _fornecedor;
  String? _erro;
  bool _salvando = false;

  bool get _entrada => widget.transacao.tipo == 'ENTRADA';
  TipoLancamento get _tipo =>
      _entrada ? TipoLancamento.receita : TipoLancamento.despesa;

  @override
  void initState() {
    super.initState();
    ref
        .read(servicoFinanceiroProvider)
        .categorias(ref.read(sessaoProvider)!.usuarioId, _tipo)
        .then((c) => mounted ? setState(() => _categorias = c) : null);
  }

  @override
  void dispose() {
    _descricao.dispose();
    _finalidade.dispose();
    super.dispose();
  }

  Future<void> _salvar({bool mesmoComFatura = false}) async {
    if (_categoria == null) {
      setState(() => _erro = 'Escolha a categoria.');
      return;
    }
    if (!_entrada && _classificacao == null) {
      setState(() => _erro = 'Escolha a classificação da despesa.');
      return;
    }
    setState(() => _salvando = true);
    try {
      await ref
          .read(servicoFinanceiroProvider)
          .lancarDaTransacao(
            ref.read(sessaoProvider)!.usuarioId,
            widget.transacao.id,
            DadosLancamento(
              tipo: _tipo,
              descricao: _descricao.text.trim(),
              categoriaId: _categoria!,
              subcategoriaId: _subcategoria,
              classificacao: _classificacao,
              valorTotal: widget.transacao.valor,
              dataOperacao: widget.transacao.data,
              clienteId: _cliente?.id,
              fornecedorId: _fornecedor?.id,
              finalidade: _finalidade.text.trim().isEmpty
                  ? null
                  : _finalidade.text.trim(),
            ),
            mesmoComFatura: mesmoComFatura,
          );
      if (!mounted) return;
      mostrarAviso(
        context,
        _entrada
            ? 'Receita lançada e conciliada.'
            : 'Despesa lançada e conciliada.',
      );
      Navigator.pop(context, true);
    } on FaturaEmAberto catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      final mesmo = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Há fatura em aberto com este valor'),
          content: Text(e.mensagem),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Lançar outra receita mesmo assim'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Voltar'),
            ),
          ],
        ),
      );
      if (mesmo == true && mounted) await _salvar(mesmoComFatura: true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _salvando = false;
          _erro = e is ErroRegra ? e.mensagem : '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final principais = _categorias.where((c) => c.paiId == null).toList();
    final subs = _categorias.where((c) => c.paiId == _categoria).toList();
    final t = widget.transacao;
    return AlertDialog(
      title: Text(_entrada ? 'Lançar receita' : 'Lançar despesa'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${formatarData(t.data)} · ${formatarDinheiro(t.valor)} · já '
                '${_entrada ? 'recebido' : 'pago'} nesta conta (do extrato)',
                style: const TextStyle(color: CoresAquaplin.textoSecundario),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('lancarExtrato.descricao'),
                controller: _descricao,
                decoration: const InputDecoration(labelText: 'Descrição *'),
              ),
              DropdownButtonFormField<String>(
                key: const ValueKey('lancarExtrato.categoria'),
                initialValue: _categoria,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoria *'),
                items: [
                  for (final c in principais)
                    DropdownMenuItem(value: c.id, child: Text(c.nome)),
                ],
                onChanged: (v) => setState(() {
                  _categoria = v;
                  _subcategoria = null;
                  final cat = principais.where((c) => c.id == v).firstOrNull;
                  _classificacao =
                      ClassificacaoDespesa.doCodigo(cat?.classificacaoPadrao) ??
                      _classificacao;
                }),
              ),
              if (subs.isNotEmpty)
                DropdownButtonFormField<String?>(
                  key: ValueKey('lancarExtrato.sub.$_categoria'),
                  initialValue: _subcategoria,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Subcategoria'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('—')),
                    for (final c in subs)
                      DropdownMenuItem(value: c.id, child: Text(c.nome)),
                  ],
                  onChanged: (v) => setState(() => _subcategoria = v),
                ),
              if (!_entrada)
                DropdownButtonFormField<ClassificacaoDespesa>(
                  key: ValueKey('lancarExtrato.classificacao.$_classificacao'),
                  initialValue: _classificacao,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Classificação *',
                  ),
                  items: [
                    for (final c in ClassificacaoDespesa.values)
                      DropdownMenuItem(value: c, child: Text(c.nome)),
                  ],
                  onChanged: (v) => setState(() => _classificacao = v),
                ),
              if (_entrada)
                CampoBusca(
                  rotulo: 'Cliente',
                  buscar: (t) => buscarClientes(ref, t),
                  valor: _cliente,
                  aoEscolher: (e) => setState(() => _cliente = e),
                )
              else
                CampoBusca(
                  rotulo: 'Fornecedor',
                  buscar: (t) => buscarFornecedores(ref, t),
                  valor: _fornecedor,
                  aoEscolher: (e) => setState(() => _fornecedor = e),
                ),
              TextField(
                controller: _finalidade,
                decoration: const InputDecoration(labelText: 'Finalidade'),
              ),
              if (_erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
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
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('lancarExtrato.salvar'),
          onPressed: _salvando ? null : _salvar,
          child: const Text('Lançar e conciliar'),
        ),
      ],
    );
  }
}
