import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/servicos.dart';
import '../financeiro/comum_financeiro.dart';
import '../tema.dart';
import 'campos_precos.dart';
import 'tela_composicoes.dart';
import 'tela_custos_empresa.dart';
import 'tela_orcamentos.dart';

/// As 3 abas da página Orçamentos.
enum AbaOrcamento { orcamentos, composicoes, custos }

/// Página Orçamentos com as abas Orçamentos, Composições de preço e
/// Custos da empresa. Guarda a planilha (modelo) em edição: as duas abas
/// novas mexem no mesmo modelo e salvam juntas, com a prévia (ideia d).
class PaginaOrcamentos extends ConsumerStatefulWidget {
  const PaginaOrcamentos({
    super.key,
    this.abaInicial = AbaOrcamento.orcamentos,
  });

  final AbaOrcamento abaInicial;

  @override
  ConsumerState<PaginaOrcamentos> createState() => _PaginaOrcamentosState();
}

class _PaginaOrcamentosState extends ConsumerState<PaginaOrcamentos> {
  late AbaOrcamento _aba = widget.abaInicial;
  ModeloPrecos? _salvo;
  ModeloPrecos? _modelo;
  Object? _erro;
  bool _salvando = false;

  String get _u => ref.read(sessaoProvider)!.usuarioId;

  bool get _alterado =>
      _modelo != null &&
      _salvo != null &&
      _modelo!.paraTexto() != _salvo!.paraTexto();

  Future<void> _carregar() async {
    try {
      final m = await ref.read(servicoPrecosProvider).carregar(_u);
      if (mounted) {
        setState(() {
          _salvo = m;
          _modelo = m;
          _erro = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _erro = e);
    }
  }

  void _mudar(ModeloPrecos m) => setState(() => _modelo = m);

  /// Salva com a prévia de quanto muda cada preço. Devolve `true` se
  /// ficou salvo (ou não havia nada para salvar).
  Future<bool> _salvar({String titulo = 'Conferir antes de salvar'}) async {
    final m = _modelo;
    if (m == null || !_alterado) return true;
    try {
      ServicoPrecos.validarModelo(m);
    } on Object catch (e) {
      mostrarErro(context, e);
      return false;
    }
    final ok = await mostrarPreviaPrecos(
      context,
      compararPrecos(_salvo!, m),
      titulo: titulo,
    );
    if (!ok || !mounted) return false;
    setState(() => _salvando = true);
    try {
      await ref.read(servicoPrecosProvider).salvar(_u, m);
      if (!mounted) return false;
      setState(() {
        _salvo = m;
        _salvando = false;
      });
      mostrarAviso(context, 'Composições de preço salvas.');
      return true;
    } on Object catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        mostrarErro(context, e);
      }
      return false;
    }
  }

  void _desfazer() => setState(() => _modelo = _salvo);

  Widget _abas() {
    Widget aba(AbaOrcamento a, String nome, {bool novo = false}) {
      final on = a == _aba;
      return InkWell(
        key: ValueKey('orcamentos.aba.${a.name}'),
        onTap: () {
          setState(() => _aba = a);
          if (a != AbaOrcamento.orcamentos && _modelo == null) _carregar();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: on ? CoresAquaplin.marinho : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                nome,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: on
                      ? CoresAquaplin.marinho
                      : CoresAquaplin.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF7F9FC),
        border: Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  aba(AbaOrcamento.orcamentos, 'Orçamentos'),
                  aba(AbaOrcamento.composicoes, 'Composições de preço'),
                  aba(AbaOrcamento.custos, 'Custos da empresa'),
                ],
              ),
            ),
          ),
          if (_alterado && _aba != AbaOrcamento.orcamentos) ...[
            const Text(
              'Não salvo',
              key: ValueKey('precos.naoSalvo'),
              style: TextStyle(
                color: CoresAquaplin.alerta,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(onPressed: _desfazer, child: const Text('Desfazer')),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (_aba != AbaOrcamento.orcamentos) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final abas = _abas();
    if (_aba == AbaOrcamento.orcamentos) return TelaOrcamentos(abas: abas);
    final botaoSalvar = TextButton.icon(
      key: const ValueKey('precos.salvar'),
      onPressed: _salvando || !_alterado ? null : _salvar,
      icon: Icon(
        Icons.save_outlined,
        color: _alterado ? Colors.white : Colors.white54,
      ),
      label: Text(
        'Salvar',
        style: TextStyle(color: _alterado ? Colors.white : Colors.white54),
      ),
    );
    final m = _modelo;
    if (m == null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            abas,
            const SizedBox(height: 12),
            Center(
              child: _erro == null
                  ? const CircularProgressIndicator()
                  : Text('Não foi possível carregar: $_erro'),
            ),
          ],
        ),
      );
    }
    return switch (_aba) {
      AbaOrcamento.custos => TelaCustosEmpresa(
        abas: abas,
        modelo: m,
        aoMudar: _mudar,
        botaoSalvar: botaoSalvar,
      ),
      _ => TelaComposicoes(
        abas: abas,
        modelo: m,
        aoMudar: _mudar,
        botaoSalvar: botaoSalvar,
        salvarAntes: () =>
            _salvar(titulo: 'Salvar as composições antes de usar no orçamento'),
        irParaOrcamentos: () => setState(() => _aba = AbaOrcamento.orcamentos),
      ),
    };
  }
}
