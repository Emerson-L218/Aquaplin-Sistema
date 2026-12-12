/// Cálculo do volume das piscinas (Documento Principal, itens 6.1 e 6.2).
///
/// Todas as medidas em metros; volume em m³ (e em litros, para conferência).
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Formatos de piscina disponíveis.
enum FormatoPiscina {
  /// Volume = Comprimento × Largura × Profundidade média.
  retangular('RETANGULAR', 'Retangular'),

  /// Volume = Lado × Lado × Profundidade média.
  quadrada('QUADRADA', 'Quadrada'),

  /// Volume = (π × Diâmetro² ÷ 4) × Profundidade média.
  circular('CIRCULAR', 'Circular'),

  /// Volume = (π × Comprimento × Largura ÷ 4) × Profundidade média.
  oval('OVAL', 'Oval');

  const FormatoPiscina(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static FormatoPiscina porCodigo(String codigo) =>
      values.firstWhere((f) => f.codigo == codigo);

  /// Fórmula exibida ao usuário.
  String get formula => switch (this) {
    retangular => 'Comprimento × Largura × Profundidade média',
    quadrada => 'Lado × Lado × Profundidade média',
    circular => '(π × Diâmetro² ÷ 4) × Profundidade média',
    oval => '(π × Comprimento × Largura ÷ 4) × Profundidade média',
  };

  bool get usaComprimento => this != circular;
  bool get usaLargura => this == retangular || this == oval;
  bool get usaDiametro => this == circular;
}

/// Limites de bom senso para evitar erro de digitação (ex.: 140 em vez
/// de 1,40).
const maiorMedidaPiscina = 100.0;
const maiorProfundidadePiscina = 10.0;

/// Medidas informadas, em metros. Na quadrada, o lado vai em [comprimento].
@immutable
class MedidasPiscina {
  const MedidasPiscina({
    required this.formato,
    this.comprimento,
    this.largura,
    this.diametro,
    this.profundidadeMinima,
    this.profundidadeMaxima,
    this.profundidadeMediaInformada,
  });

  final FormatoPiscina formato;
  final double? comprimento;
  final double? largura;
  final double? diametro;
  final double? profundidadeMinima;
  final double? profundidadeMaxima;

  /// Quando informada, substitui a média calculada (profundidade média
  /// manual).
  final double? profundidadeMediaInformada;

  bool get mediaManual => profundidadeMediaInformada != null;

  /// Lista de problemas de preenchimento (vazia se estiver tudo certo).
  List<String> problemas() {
    final p = <String>[];
    void medida(double? v, String nome, {double maximo = maiorMedidaPiscina}) {
      if (v == null) {
        p.add('Informe $nome.');
      } else if (v <= 0) {
        p.add('${_maiuscula(nome)} deve ser maior que zero.');
      } else if (v > maximo) {
        p.add(
          '${_maiuscula(nome)} parece alto demais '
          '(${formatarNumero(v)} m). Confira se está em metros.',
        );
      }
    }

    void opcional(double? v, String nome) {
      if (v == null) return;
      medida(v, nome, maximo: maiorProfundidadePiscina);
    }

    switch (formato) {
      case FormatoPiscina.retangular:
      case FormatoPiscina.oval:
        medida(comprimento, 'o comprimento');
        medida(largura, 'a largura');
      case FormatoPiscina.quadrada:
        medida(comprimento, 'o lado');
      case FormatoPiscina.circular:
        medida(diametro, 'o diâmetro');
    }

    if (mediaManual) {
      medida(
        profundidadeMediaInformada,
        'a profundidade média',
        maximo: maiorProfundidadePiscina,
      );
      opcional(profundidadeMinima, 'a profundidade mínima');
      opcional(profundidadeMaxima, 'a profundidade máxima');
    } else if (profundidadeMinima == null && profundidadeMaxima == null) {
      p.add(
        'Informe a profundidade mínima e a máxima '
        '(ou a profundidade média manual).',
      );
    } else {
      opcional(profundidadeMinima, 'a profundidade mínima');
      opcional(profundidadeMaxima, 'a profundidade máxima');
    }
    final min = profundidadeMinima;
    final max = profundidadeMaxima;
    if (min != null && max != null && max < min) {
      p.add('A profundidade máxima não pode ser menor que a mínima.');
    }
    return p;
  }
}

/// Resultado do cálculo, com a memória de cálculo para conferência.
@immutable
class CalculoVolume {
  const CalculoVolume({
    required this.profundidadeMedia,
    required this.volumeM3,
    required this.linhas,
  });

  final double profundidadeMedia;

  /// Volume exato (sem arredondar); use [volumeArredondado] para exibir.
  final double volumeM3;

  /// Linhas da memória de cálculo.
  final List<String> linhas;

  /// Volume com 2 casas decimais (como é exibido).
  double get volumeArredondado => arredondar(volumeM3, 2);

  /// Volume em litros (1 m³ = 1.000 litros).
  int get litros => (volumeM3 * 1000).round();

  String get memoria => linhas.join('\n');

  /// Ex.: "44,80 m³ (44.800 litros)".
  String get resumo =>
      '${formatarNumero(volumeM3)} m³ (${formatarInteiro(litros)} litros)';
}

/// Profundidade média: manual, se informada; senão (mínima + máxima) ÷ 2;
/// com só uma das duas, a piscina tem profundidade única.
double? profundidadeMedia(MedidasPiscina m) {
  if (m.profundidadeMediaInformada != null) return m.profundidadeMediaInformada;
  final min = m.profundidadeMinima;
  final max = m.profundidadeMaxima;
  if (min != null && max != null) return (min + max) / 2;
  return min ?? max;
}

/// Calcula o volume. Lança [ArgumentError] com a lista de problemas se as
/// medidas estiverem incompletas ou inválidas — confira antes com
/// [MedidasPiscina.problemas].
CalculoVolume calcularVolume(MedidasPiscina m) {
  final problemas = m.problemas();
  if (problemas.isNotEmpty) throw ArgumentError(problemas.join(' '));

  final pm = profundidadeMedia(m)!;
  final linhas = <String>[];
  final f = formatarNumero;

  // Profundidade média.
  final min = m.profundidadeMinima;
  final max = m.profundidadeMaxima;
  if (m.mediaManual) {
    linhas.add('Profundidade média informada manualmente = ${f(pm)} m');
  } else if (min != null && max != null) {
    linhas.add('Profundidade média = (${f(min)} + ${f(max)}) ÷ 2 = ${f(pm)} m');
  } else {
    linhas.add('Profundidade única = ${f(pm)} m');
  }

  // Volume.
  final double volume;
  final String conta;
  switch (m.formato) {
    case FormatoPiscina.retangular:
      volume = m.comprimento! * m.largura! * pm;
      conta = '${f(m.comprimento!)} m × ${f(m.largura!)} m × ${f(pm)} m';
    case FormatoPiscina.quadrada:
      volume = m.comprimento! * m.comprimento! * pm;
      conta = '${f(m.comprimento!)} m × ${f(m.comprimento!)} m × ${f(pm)} m';
    case FormatoPiscina.circular:
      volume = math.pi * m.diametro! * m.diametro! / 4 * pm;
      conta = '(π × ${f(m.diametro!)}² ÷ 4) × ${f(pm)} m';
    case FormatoPiscina.oval:
      volume = math.pi * m.comprimento! * m.largura! / 4 * pm;
      conta = '(π × ${f(m.comprimento!)} × ${f(m.largura!)} ÷ 4) × ${f(pm)} m';
  }
  final r = CalculoVolume(
    profundidadeMedia: pm,
    volumeM3: volume,
    linhas: linhas,
  );
  linhas
    ..add('${m.formato.nome}: ${m.formato.formula}')
    ..add('Volume = $conta = ${r.resumo}');
  return r;
}

// ---------------------------------------------------------------------------
// Números no formato brasileiro
// ---------------------------------------------------------------------------

double arredondar(double v, int casas) {
  final fator = math.pow(10, casas);
  return (v * fator).round() / fator;
}

/// 1234.5 → "1.234,50".
String formatarNumero(double v, {int casas = 2}) {
  final texto = arredondar(v, casas).abs().toStringAsFixed(casas);
  final partes = texto.split('.');
  final inteiro = _milhar(partes[0]);
  final sinal = v < 0 && arredondar(v, casas) != 0 ? '-' : '';
  return casas == 0 ? '$sinal$inteiro' : '$sinal$inteiro,${partes[1]}';
}

/// 44800 → "44.800".
String formatarInteiro(int v) => '${v < 0 ? '-' : ''}${_milhar('${v.abs()}')}';

String _milhar(String digitos) {
  final b = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) b.write('.');
    b.write(digitos[i]);
  }
  return b.toString();
}

/// Lê um número digitado ("8", "8,5", "8.5", "1.234,5"). Vazio → `null`.
/// Texto que não é número lança [FormatException].
double? lerDecimal(String? texto) {
  final t = (texto ?? '').trim().replaceAll(' ', '').replaceAll('m', '');
  if (t.isEmpty) return null;
  final normal = t.contains(',')
      ? t.replaceAll('.', '').replaceAll(',', '.')
      : t;
  final v = double.tryParse(normal);
  if (v == null || v.isNaN || v.isInfinite) {
    throw FormatException('Número inválido: $texto');
  }
  return v;
}

/// Mensagem de validação para campos numéricos da tela (`null` = ok).
String? validarDecimal(String? texto) {
  try {
    lerDecimal(texto);
    return null;
  } on FormatException {
    return 'Digite só números, ex.: 1,40';
  }
}

String _maiuscula(String s) {
  final sem = s.replaceFirst(RegExp('^(o|a) '), '');
  return sem[0].toUpperCase() + sem.substring(1);
}

/// Quantidade sugerida de um produto para a piscina: dose por m³ × volume,
/// arredondada em 3 casas. `null` se faltar a dose ou o volume.
double? quantidadeSugerida({double? dosePorM3, double? volumeM3}) {
  if (dosePorM3 == null || volumeM3 == null || volumeM3 <= 0) return null;
  return (dosePorM3 * volumeM3 * 1000).roundToDouble() / 1000;
}
