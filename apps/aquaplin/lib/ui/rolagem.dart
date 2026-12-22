import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Largura reservada para a barra de rolagem no computador, para ela nunca
/// cobrir botões ou textos.
const larguraBarraRolagem = 14.0;

bool _comMouse(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.windows ||
  TargetPlatform.linux ||
  TargetPlatform.macOS => true,
  _ => false,
};

/// Rolagem padrão do sistema: a barra vertical fica sempre visível quando
/// há mais conteúdo do que cabe na tela (no computador e no celular).
class ComportamentoRolagem extends MaterialScrollBehavior {
  const ComportamentoRolagem({this.reservarEspaco = true});

  /// Falso quando a área já tem margem à direita para a barra.
  final bool reservarEspaco;

  @override
  bool shouldNotify(ComportamentoRolagem oldDelegate) =>
      oldDelegate.reservarEspaco != reservarEspaco;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal ||
        details.physics is NeverScrollableScrollPhysics) {
      return child;
    }
    // Campo de texto com várias linhas: sem reservar espaço.
    final emTexto =
        context.findAncestorWidgetOfExactType<EditableText>() != null;
    return Scrollbar(
      controller: details.controller,
      thumbVisibility: true,
      trackVisibility: _comMouse(context) && !emTexto,
      child: reservarEspaco && _comMouse(context) && !emTexto
          ? Padding(
              padding: const EdgeInsets.only(right: larguraBarraRolagem),
              child: child,
            )
          : child,
    );
  }
}

/// Tabela larga dentro de uma página que já rola na vertical: rola para os
/// lados, com a barra horizontal sempre visível quando necessária.
class RolagemHorizontal extends StatefulWidget {
  const RolagemHorizontal({super.key, required this.child});

  final Widget child;

  @override
  State<RolagemHorizontal> createState() => _RolagemHorizontalState();
}

class _RolagemHorizontalState extends State<RolagemHorizontal> {
  final _controle = ScrollController();

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controle,
    thumbVisibility: true,
    trackVisibility: _comMouse(context),
    child: SingleChildScrollView(
      controller: _controle,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: larguraBarraRolagem),
      child: widget.child,
    ),
  );
}

/// Tabela que ocupa a área disponível: rola nas duas direções, com as duas
/// barras sempre à vista, e o cabeçalho continua visível ao descer.
class TabelaRolavel extends StatefulWidget {
  const TabelaRolavel({super.key, required this.tabela});

  final DataTable tabela;

  @override
  State<TabelaRolavel> createState() => _TabelaRolavelState();
}

class _TabelaRolavelState extends State<TabelaRolavel> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  final _chaveTabela = GlobalKey();

  /// Início de cada coluna (e o fim da última), medidos na tabela.
  List<double>? _colunas;

  @override
  void initState() {
    super.initState();
    _vertical.addListener(_aoRolar);
  }

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  void _aoRolar() {
    final novas = _vertical.offset > 0 ? _medir() : null;
    if (!_iguais(novas, _colunas)) setState(() => _colunas = novas);
  }

  static bool _iguais(List<double>? a, List<double>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 0.5) return false;
    }
    return true;
  }

  List<double>? _medir() {
    RenderTable? tabela;
    void procurar(RenderObject o) {
      if (tabela != null) return;
      if (o is RenderTable) {
        tabela = o;
      } else {
        o.visitChildren(procurar);
      }
    }

    final raiz = _chaveTabela.currentContext?.findRenderObject();
    if (raiz == null) return null;
    procurar(raiz);
    final t = tabela;
    if (t == null || !t.hasSize || t.rows == 0) return null;
    return [
      for (final c in t.row(0)) (c.parentData! as BoxParentData).offset.dx,
      t.size.width,
    ];
  }

  Widget _cabecalho(List<double> x) {
    final t = widget.tabela;
    final altura = t.headingRowHeight ?? 56;
    final margem = t.horizontalMargin ?? 24;
    final espaco = t.columnSpacing ?? 56;
    final tema = Theme.of(context);
    return Container(
      key: const ValueKey('tabela.cabecalhoFixo'),
      width: x.last,
      height: altura,
      decoration: BoxDecoration(
        color:
            t.headingRowColor?.resolve(const {}) ??
            tema.colorScheme.surfaceContainerHighest,
        border: const Border(bottom: BorderSide(color: CoresAquaplin.borda)),
      ),
      child: DefaultTextStyle(
        style: t.headingTextStyle ?? tema.textTheme.titleSmall!,
        softWrap: false,
        child: Stack(
          children: [
            for (var i = 0; i < t.columns.length && i < x.length - 1; i++)
              Positioned(
                left: x[i],
                width: x[i + 1] - x[i],
                top: 0,
                bottom: 0,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: i == 0 ? margem : espaco / 2,
                    right: i == t.columns.length - 1 ? margem : espaco / 2,
                  ),
                  child: Align(
                    alignment: t.columns[i].numeric
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: t.columns[i].label,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // As linhas podem ter mudado (filtro, pesquisa): confere as medidas.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _vertical.hasClients) _aoRolar();
    });
    final folga = _comMouse(context) ? larguraBarraRolagem : 0.0;
    final colunas = _colunas;
    return LayoutBuilder(
      builder: (context, limites) => Scrollbar(
        controller: _horizontal,
        thumbVisibility: true,
        trackVisibility: _comMouse(context),
        notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
        child: Scrollbar(
          controller: _vertical,
          thumbVisibility: true,
          trackVisibility: _comMouse(context),
          notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
          child: Padding(
            padding: EdgeInsets.only(right: folga, bottom: folga),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                controller: _horizontal,
                scrollDirection: Axis.horizontal,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _vertical,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: math.max(0, limites.maxWidth - folga),
                        ),
                        child: KeyedSubtree(
                          key: _chaveTabela,
                          child: widget.tabela,
                        ),
                      ),
                    ),
                    if (colunas != null)
                      Positioned(top: 0, left: 0, child: _cabecalho(colunas)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page Up, Page Down, Home e End em todas as telas e janelas.
///
/// A área que se move é a última em que a pessoa clicou ou para onde levou o
/// foco; sem nenhuma, a maior área com rolagem da janela aberta. Nos campos
/// de texto, Home e End continuam movendo o cursor; nos de várias linhas,
/// Page Up e Page Down também ficam com o campo.
class RolagemPeloTeclado extends StatefulWidget {
  const RolagemPeloTeclado({super.key, required this.child});

  final Widget child;

  @override
  State<RolagemPeloTeclado> createState() => _RolagemPeloTecladoState();
}

class _RolagemPeloTecladoState extends State<RolagemPeloTeclado> {
  Offset? _clique;

  static final _teclas = {
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.home,
    LogicalKeyboardKey.end,
  };

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_tecla);
    FocusManager.instance.addListener(_focoMudou);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_tecla);
    FocusManager.instance.removeListener(_focoMudou);
    super.dispose();
  }

  void _focoMudou() {
    // O foco foi para outra área: ela passa a ser a ativa.
    final c = FocusManager.instance.primaryFocus?.context;
    if (c != null && _doFoco(c) != null) _clique = null;
  }

  KeyEventResult _tecla(KeyEvent e) {
    final tecla = e.logicalKey;
    if (e is KeyUpEvent || !_teclas.contains(tecla)) {
      return KeyEventResult.ignored;
    }
    final t = HardwareKeyboard.instance;
    if (t.isControlPressed ||
        t.isShiftPressed ||
        t.isAltPressed ||
        t.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final foco = FocusManager.instance.primaryFocus?.context;
    if (foco != null) {
      final campo = foco.widget is EditableText
          ? foco.widget as EditableText
          : foco.findAncestorWidgetOfExactType<EditableText>();
      if (campo != null) {
        final inicioOuFim =
            tecla == LogicalKeyboardKey.home || tecla == LogicalKeyboardKey.end;
        final vazio = campo.controller.text.isEmpty;
        if ((inicioOuFim && !vazio) || campo.maxLines != 1) {
          return KeyEventResult.ignored;
        }
      }
    }
    final area = _areaAtiva(foco);
    if (area == null) return KeyEventResult.ignored;
    unawaited(_rolar(area.position, tecla));
    return KeyEventResult.handled;
  }

  static Future<void> _rolar(ScrollPosition p, LogicalKeyboardKey tecla) async {
    // Quase uma tela: as últimas linhas continuam à vista.
    final tela = math.max(p.viewportDimension * 0.9, 40);
    final fim = tecla == LogicalKeyboardKey.end;
    final destino = switch (tecla) {
      LogicalKeyboardKey.pageDown => p.pixels + tela,
      LogicalKeyboardKey.pageUp => p.pixels - tela,
      LogicalKeyboardKey.home => p.minScrollExtent,
      _ => p.maxScrollExtent,
    }.clamp(p.minScrollExtent, p.maxScrollExtent);
    if (destino != p.pixels) {
      await p.animateTo(
        destino.toDouble(),
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    }
    // Listas longas só descobrem a altura total ao chegar perto do fim.
    for (var i = 0; fim && i < 20; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!p.context.storageContext.mounted || p.extentAfter < 0.5) break;
      p.jumpTo(p.maxScrollExtent);
    }
  }

  static bool _rola(ScrollableState s) {
    if (axisDirectionToAxis(s.axisDirection) != Axis.vertical) return false;
    if (s.widget.physics is NeverScrollableScrollPhysics) return false;
    if (s.context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return false;
    }
    final p = s.position;
    return p.hasContentDimensions && p.maxScrollExtent > p.minScrollExtent;
  }

  /// Área com rolagem mais próxima que contém o componente com foco.
  static ScrollableState? _doFoco(BuildContext c) {
    ScrollableState? achada;
    void ver(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final s = e.state as ScrollableState;
        if (_rola(s)) achada = s;
      }
    }

    if (c is Element && c.mounted) {
      ver(c);
      c.visitAncestorElements((e) {
        if (achada == null) ver(e);
        return achada == null;
      });
    }
    return achada;
  }

  ScrollableState? _areaAtiva(BuildContext? foco) {
    final visiveis = <(ScrollableState, Rect)>[];
    void visitar(Element e) {
      final w = e.widget;
      if (w is Offstage && w.offstage) return;
      if (e is StatefulElement && e.state is ScrollableState) {
        final s = e.state as ScrollableState;
        final caixa = e.renderObject;
        final rota = ModalRoute.of(e);
        if (rota != null && !rota.isCurrent) return;
        if (_rola(s) && caixa is RenderBox && caixa.hasSize) {
          visiveis.add((s, caixa.localToGlobal(Offset.zero) & caixa.size));
        }
      }
      e.visitChildren(visitar);
    }

    context.visitChildElements(visitar);
    if (visiveis.isEmpty) return null;
    final clique = _clique;
    if (clique != null) {
      // De fora para dentro: a última que contém o clique é a mais interna.
      final noClique = visiveis.where((v) => v.$2.contains(clique));
      if (noClique.isNotEmpty) return noClique.last.$1;
    }
    if (foco != null) {
      final f = _doFoco(foco);
      if (f != null && visiveis.any((v) => v.$1 == f)) return f;
    }
    return visiveis
        .reduce(
          (a, b) => b.$2.width * b.$2.height > a.$2.width * a.$2.height ? b : a,
        )
        .$1;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (e) => _clique = e.position,
    child: widget.child,
  );
}
