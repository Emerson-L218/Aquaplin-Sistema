import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import '../ui/formatos.dart';

/// Amarelo da planilha: campo que o Emerson pode alterar.
const corEntrada = Color(0xFFFFFBE0);
const corBordaEntrada = Color(0xFFE3CF6C);

/// R$ 1.234,56 (a partir de reais).
String reais(double v) => formatarReais(v);

/// 12,5% (a partir da fração).
String pct(double v, {int casas = 1}) =>
    '${formatarNumero(v * 100, casas: casas)}%';

/// Lê o que foi digitado: "3.000" e "3.000,50" são milhares; "1.5" e
/// "1,5" são decimais. Texto inválido → `null` (não muda o valor).
double? lerNumeroDigitado(String texto) {
  var t = texto.trim();
  if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) t = t.replaceAll('.', '');
  try {
    final v = lerDecimal(t);
    return v == null || v < 0 ? null : v;
  } on FormatException {
    return null;
  }
}

/// Número digitável (amarelo). Guarda o próprio texto enquanto se digita e
/// só troca o texto quando o valor muda por fora (ex.: "Usar média").
class CampoNumero extends StatefulWidget {
  const CampoNumero({
    super.key,
    required this.valor,
    required this.aoMudar,
    this.largura = 90,
    this.casas = 2,
    this.sufixo,
    this.dinheiro = false,
  });

  final double valor;
  final ValueChanged<double> aoMudar;
  final double largura;
  final int casas;

  /// Dinheiro: sempre com 2 casas (3.000,00). Os demais sem zeros à toa.
  final bool dinheiro;
  final String? sufixo;

  @override
  State<CampoNumero> createState() => _CampoNumeroState();
}

class _CampoNumeroState extends State<CampoNumero> {
  late final _c = TextEditingController(text: _texto(widget.valor));
  final _foco = FocusNode();

  String _texto(double v) {
    if (widget.dinheiro) return formatarNumero(v);
    final t = formatarNumero(v, casas: widget.casas);
    if (!t.contains(',')) return t;
    return t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r',$'), '');
  }

  @override
  void didUpdateWidget(CampoNumero antigo) {
    super.didUpdateWidget(antigo);
    final atual = lerNumeroDigitado(_c.text);
    if (atual == null || (atual - widget.valor).abs() > 1e-9) {
      if (!_foco.hasFocus) _c.text = _texto(widget.valor);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.largura,
      child: TextField(
        controller: _c,
        focusNode: _foco,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF0B3F9E),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: corEntrada,
          suffixText: widget.sufixo,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 6,
          ),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: corBordaEntrada),
          ),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: corBordaEntrada),
          ),
        ),
        onChanged: (t) {
          final v = lerNumeroDigitado(t);
          if (v != null) widget.aoMudar(v);
        },
        onSubmitted: (_) => _c.text = _texto(widget.valor),
      ),
    );
  }
}

/// Texto curto editável (nome de um item novo).
class CampoTexto extends StatefulWidget {
  const CampoTexto({super.key, required this.valor, required this.aoMudar});

  final String valor;
  final ValueChanged<String> aoMudar;

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  late final _c = TextEditingController(text: widget.valor);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    style: const TextStyle(fontSize: 13),
    decoration: const InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    ),
    onChanged: widget.aoMudar,
  );
}

/// Etiqueta Essencial / Não essencial / Condicional (cores da planilha).
class EtiquetaClassificacao extends StatelessWidget {
  const EtiquetaClassificacao(this.c, {super.key});
  final ClassificacaoItem c;

  @override
  Widget build(BuildContext context) {
    final (fundo, texto) = switch (c) {
      ClassificacaoItem.essencial => (
        const Color(0xFFC6EFCE),
        const Color(0xFF1B5E20),
      ),
      ClassificacaoItem.naoEssencial => (
        const Color(0xFFFCE4D6),
        const Color(0xFF8A3B12),
      ),
      ClassificacaoItem.condicional => (
        const Color(0xFFFFF2CC),
        const Color(0xFF7A5A00),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        c.nome,
        style: TextStyle(
          fontSize: 11,
          color: texto,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Quadro de número em destaque (custo por hora, hora técnica…).
class QuadroValor extends StatelessWidget {
  const QuadroValor(this.rotulo, this.valor, {super.key, this.chave});
  final String rotulo;
  final String valor;
  final String? chave;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F9FC),
      border: Border.all(color: CoresAquaplin.borda),
      borderRadius: BorderRadius.circular(6),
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
        const SizedBox(height: 2),
        Text(
          valor,
          key: chave == null ? null : ValueKey<String>(chave!),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: CoresAquaplin.marinho,
          ),
        ),
      ],
    ),
  );
}

/// Faixa de aviso (azul = dica, laranja = atenção, verde = ok).
class Faixa extends StatelessWidget {
  const Faixa(this.texto, {super.key, this.tipo = 0, this.acao});
  final String texto;

  /// 0 dica, 1 atenção, 2 ok.
  final int tipo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final (fundo, borda, cor) = switch (tipo) {
      1 => (
        const Color(0xFFF7E9D7),
        const Color(0xFFE2B67A),
        const Color(0xFF6B3D00),
      ),
      2 => (
        const Color(0xFFE3F3E6),
        const Color(0xFF9CCFA8),
        const Color(0xFF1B5E20),
      ),
      _ => (
        const Color(0xFFEAF2FF),
        const Color(0xFFB8CDEE),
        CoresAquaplin.marinho,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: fundo,
        border: Border.all(color: borda),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(texto, style: TextStyle(color: cor, fontSize: 12.5)),
          ),
          ?acao,
        ],
      ),
    );
  }
}

/// Cartão com título (blocos da aba Parâmetros e dos resultados).
class CartaoPreco extends StatelessWidget {
  const CartaoPreco({super.key, required this.titulo, required this.child});
  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: CoresAquaplin.borda),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: CoresAquaplin.marinho,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

/// Linha "rótulo · campo · unidade" dos cartões.
class LinhaParametro extends StatelessWidget {
  const LinhaParametro({
    super.key,
    required this.rotulo,
    required this.campo,
    this.unidade = '',
    this.extra,
    this.larguraUnidade = 110,
  });
  final String rotulo;
  final Widget campo;
  final String unidade;
  final Widget? extra;
  final double larguraUnidade;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(child: Text(rotulo)),
            campo,
            const SizedBox(width: 6),
            SizedBox(
              width: larguraUnidade,
              child: Text(
                unidade,
                style: const TextStyle(
                  fontSize: 12,
                  color: CoresAquaplin.textoSecundario,
                ),
              ),
            ),
          ],
        ),
        if (extra != null)
          Padding(padding: const EdgeInsets.only(top: 2), child: extra),
      ],
    ),
  );
}

/// Valor calculado (preto, não editável), alinhado com os campos.
class ValorCalculado extends StatelessWidget {
  const ValorCalculado(this.texto, {super.key, this.largura = 90});
  final String texto;
  final double largura;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: largura,
    child: Text(
      texto,
      textAlign: TextAlign.right,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}

/// Ideia (d): mostra quanto muda o preço de cada composição antes de
/// salvar. Devolve `true` para salvar.
Future<bool> mostrarPreviaPrecos(
  BuildContext context,
  List<MudancaPreco> mudancas, {
  String titulo = 'Conferir antes de salvar',
}) async {
  final mudou = mudancas.where((m) => m.mudou).toList();
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        width: 560,
        child: mudou.isEmpty
            ? const Text(
                'Nenhum preço de composição muda com estas alterações.',
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${mudou.length} '
                    '${mudou.length == 1 ? 'preço muda' : 'preços mudam'}:',
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: SingleChildScrollView(
                      child: Table(
                        key: const ValueKey('precos.previa'),
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FlexColumnWidth(1.2),
                          2: FlexColumnWidth(1.2),
                          3: FlexColumnWidth(1),
                        },
                        children: [
                          const TableRow(
                            children: [
                              Text(
                                'Composição',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Antes',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Depois',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Diferença',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          for (final m in mudou)
                            TableRow(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: Text(m.composicao.nome),
                                ),
                                Text(
                                  m.antes == 0 ? 'nova' : reais(m.antes),
                                  textAlign: TextAlign.right,
                                ),
                                Text(
                                  reais(m.depois),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  m.antes == 0
                                      ? ''
                                      : '${m.diferenca > 0 ? '+' : ''}'
                                            '${pct(m.percentual)}',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: m.diferenca > 0
                                        ? CoresAquaplin.sucesso
                                        : CoresAquaplin.erro,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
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
          key: const ValueKey('precos.previa.salvar'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// O item de orçamento que sai de uma composição: valor = preço, custo =
/// custo da composição (o lucro previsto aparece no orçamento). A visita
/// entra com a quantidade de visitas por mês.
ItemOrcamentoDados itemDaComposicao(ModeloPrecos m, Composicao c) {
  final p = m.calculo.preco(c);
  final visitas = c.visitasPorMes;
  return ItemOrcamentoDados(
    tipo: TipoItemOrcamento.servico,
    descricao: c.ehVisita
        ? '${c.nome.replaceAll(RegExp(r'\s*\(mensal\)\s*$'), '')} '
              '(${formatarNumero(visitas, casas: 0)} por mês)'
        : c.nome,
    quantidade: c.ehVisita ? visitas : 1,
    unidade: c.ehVisita ? 'visita' : 'serviço',
    valorUnitario: (p.preco * 100).round(),
    custoUnitario: (p.custo * 100).round(),
    composicaoId: c.id,
  );
}
