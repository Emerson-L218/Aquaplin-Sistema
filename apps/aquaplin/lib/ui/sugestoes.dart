import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/banco_local.dart';

/// Valores já digitados antes num campo (cidade, bairro, fornecedor…).
final sugestoesProvider = FutureProvider.autoDispose
    .family<List<String>, CampoSugestao>(
      (ref, campo) => ServicoSugestoes(ref.watch(bancoProvider)).valores(campo),
    );

/// Filtra as sugestões pelo que já foi digitado (sem acento, em qualquer
/// parte do texto); as que começam igual vêm primeiro.
List<String> filtrarSugestoes(List<String> opcoes, String digitado) {
  final t = normalizarTexto(digitado);
  if (t.isEmpty) return const [];
  final comeca = <String>[], contem = <String>[];
  for (final o in opcoes) {
    final n = normalizarTexto(o);
    if (n == t) continue;
    if (n.startsWith(t)) {
      comeca.add(o);
    } else if (n.contains(t)) {
      contem.add(o);
    }
  }
  return [...comeca, ...contem].take(8).toList();
}

/// Mostra, abaixo do campo, uma lista com o que já foi digitado antes.
/// [construir] monta o campo de texto com o [FocusNode] recebido.
class ComSugestoes extends ConsumerStatefulWidget {
  const ComSugestoes({
    super.key,
    required this.campo,
    required this.controller,
    required this.construir,
    this.ativo = true,
  });

  final CampoSugestao campo;
  final TextEditingController controller;
  final Widget Function(FocusNode foco) construir;
  final bool ativo;

  @override
  ConsumerState<ComSugestoes> createState() => _ComSugestoesState();
}

class _ComSugestoesState extends ConsumerState<ComSugestoes> {
  final _foco = FocusNode();

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.ativo) return widget.construir(_foco);
    final opcoes = ref.watch(sugestoesProvider(widget.campo)).value ?? const [];
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _foco,
      optionsBuilder: (v) => filtrarSugestoes(opcoes, v.text),
      fieldViewBuilder: (context, _, foco, _) => widget.construir(foco),
      optionsViewBuilder: (context, escolher, lista) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 380),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in lista)
                  ListTile(
                    key: ValueKey('sugestao.$o'),
                    dense: true,
                    title: Text(o),
                    onTap: () => escolher(o),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
