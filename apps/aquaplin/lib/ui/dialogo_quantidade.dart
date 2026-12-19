import 'package:aquaplin_core/aquaplin_core.dart' show lerDecimal;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'formatos.dart';

/// Pede uma quantidade já preenchida com a [inicial] (texto todo
/// selecionado: é só digitar o número certo). `null` se cancelar.
Future<double?> pedirQuantidade(
  BuildContext context, {
  required String titulo,
  String? mensagem,
  required double inicial,
  String? unidade,
  String chave = 'quantidade',
}) => showDialog<double>(
  context: context,
  builder: (_) => _DialogoQuantidade(
    titulo: titulo,
    mensagem: mensagem,
    inicial: inicial,
    unidade: unidade,
    chave: chave,
  ),
);

class _DialogoQuantidade extends StatefulWidget {
  const _DialogoQuantidade({
    required this.titulo,
    required this.mensagem,
    required this.inicial,
    required this.unidade,
    required this.chave,
  });

  final String titulo;
  final String? mensagem;
  final double inicial;
  final String? unidade;
  final String chave;

  @override
  State<_DialogoQuantidade> createState() => _DialogoQuantidadeState();
}

class _DialogoQuantidadeState extends State<_DialogoQuantidade> {
  late final _c =
      TextEditingController(text: formatarQuantidade(widget.inicial))
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: formatarQuantidade(widget.inicial).length,
        );
  String? _erro;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    double? q;
    try {
      q = lerDecimal(_c.text);
    } on FormatException {
      q = null;
    }
    if (q == null || q <= 0) {
      setState(() => _erro = 'Informe uma quantidade maior que zero.');
      return;
    }
    Navigator.of(context).pop(q);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo),
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.mensagem case final m?) ...[
            Text(m),
            const SizedBox(height: 12),
          ],
          TextField(
            key: ValueKey('${widget.chave}.campo'),
            controller: _c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'Quantidade certa',
              suffixText: widget.unidade,
              errorText: _erro,
            ),
            onSubmitted: (_) => _ok(),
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
        key: ValueKey('${widget.chave}.salvar'),
        onPressed: _ok,
        child: const Text('Corrigir'),
      ),
    ],
  );
}
