import 'package:material_ui/material_ui.dart';

/// Cores institucionais da AquaPlin (extraídas do logotipo oficial).
abstract final class CoresAquaplin {
  /// Azul-marinho do logotipo — barra de título, títulos e ações principais.
  static const marinho = Color(0xFF183769);

  /// Azul-claro da onda do logotipo — destaques e seleção.
  static const claro = Color(0xFFA9C1E8);

  /// Azul intermediário usado nos cabeçalhos de painéis (degradê).
  static const medio = Color(0xFF2B5797);

  /// Fundo da área de trabalho e da barra lateral.
  static const fundo = Color(0xFFEEF3FA);
  static const fundoLateral = Color(0xFFE3EBF6);
  static const borda = Color(0xFFC9D6EA);

  static const sucesso = Color(0xFF2E7D32);
  static const alerta = Color(0xFFB26A00);
  static const erro = Color(0xFFC62828);
  static const textoSecundario = Color(0xFF5B6B82);

  /// Degradê dos cabeçalhos de painel (como "Cadastro de Cliente" no print).
  static const degradeCabecalho = LinearGradient(
    colors: [marinho, medio],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

ThemeData temaAquaplin() {
  final esquema = ColorScheme.fromSeed(
    seedColor: CoresAquaplin.marinho,
    primary: CoresAquaplin.marinho,
    secondary: CoresAquaplin.medio,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: CoresAquaplin.fundo,
    visualDensity: VisualDensity.compact,
    fontFamily: 'Segoe UI',
    dividerColor: CoresAquaplin.borda,
    scrollbarTheme: const ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Color(0xFF8FA6C8)),
      trackColor: WidgetStatePropertyAll(CoresAquaplin.fundoLateral),
      trackBorderColor: WidgetStatePropertyAll(Colors.transparent),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderSide: BorderSide(color: CoresAquaplin.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: CoresAquaplin.borda),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    ),
  );
}
