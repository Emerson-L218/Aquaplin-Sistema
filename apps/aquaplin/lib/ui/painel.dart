import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Painel com cabeçalho em degradê azul — o bloco visual básico das telas
/// (ex.: "Cadastro de Cliente", "Histórico do Cliente" no layout aprovado).
class Painel extends StatelessWidget {
  const Painel({
    super.key,
    required this.titulo,
    required this.icone,
    required this.child,
    this.acoes = const [],
    this.preencher = false,
  });

  final String titulo;
  final IconData icone;
  final Widget child;
  final List<Widget> acoes;

  /// Se verdadeiro, o conteúdo ocupa toda a altura disponível.
  final bool preencher;

  @override
  Widget build(BuildContext context) {
    final conteudo = Padding(padding: const EdgeInsets.all(12), child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: preencher ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: const BoxDecoration(
              gradient: CoresAquaplin.degradeCabecalho,
              borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
            ),
            child: Row(
              children: [
                Icon(icone, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                ...acoes,
              ],
            ),
          ),
          if (preencher) Expanded(child: conteudo) else conteudo,
        ],
      ),
    );
  }
}

/// Subpainel de seção, com título simples (ex.: "Dados do Cliente").
class Secao extends StatelessWidget {
  const Secao({super.key, required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FD),
        border: Border.all(color: CoresAquaplin.borda),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
            decoration: const BoxDecoration(
              color: Color(0xFFE6EEF9),
              border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
            ),
            child: Text(
              titulo,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: CoresAquaplin.marinho,
                fontSize: 13,
              ),
            ),
          ),
          Padding(padding: const EdgeInsets.all(10), child: child),
        ],
      ),
    );
  }
}

/// Linha "rótulo: valor" alinhada, usada em fichas e painéis informativos.
class LinhaInfo extends StatelessWidget {
  const LinhaInfo(
    this.rotulo,
    this.valor, {
    super.key,
    this.larguraRotulo = 150,
  });

  final String rotulo;
  final String valor;
  final double larguraRotulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: larguraRotulo,
            child: Text(
              '$rotulo:',
              style: const TextStyle(
                color: CoresAquaplin.textoSecundario,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(valor, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

/// Tela estreita (celular): os campos lado a lado viram uma coluna.
bool telaEstreita(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 700;

/// Linha de campos que, no celular, vira uma coluna. Os [Expanded] perdem
/// o "expandir" e os espaçadores horizontais somem.
class LinhaAdaptavel extends StatelessWidget {
  const LinhaAdaptavel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!telaEstreita(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in children)
          if (w is SizedBox && w.child == null)
            const SizedBox.shrink()
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: w is Expanded ? w.child : w,
            ),
      ],
    );
  }
}
