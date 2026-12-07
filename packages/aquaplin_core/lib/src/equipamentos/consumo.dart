/// Consumo elétrico estimado dos equipamentos (Documento Principal, 7.2).
///
/// Consumo mensal (kWh) = potência em kW × quantidade × horas por dia ×
/// dias por mês. São **estimativas** a partir da potência nominal (de placa),
/// não medição da concessionária.
library;

import 'package:meta/meta.dart';

import '../piscinas/calculo_volume.dart' show formatarNumero;

/// Unidade em que a potência foi informada.
enum UnidadePotencia {
  watt('W', 'W'),
  quilowatt('KW', 'kW'),

  /// Cavalo-vapor, comum em motores de piscina: 1 CV = 0,7355 kW.
  cv('CV', 'CV');

  const UnidadePotencia(this.codigo, this.simbolo);

  final String codigo;
  final String simbolo;

  static UnidadePotencia porCodigo(String codigo) =>
      values.firstWhere((u) => u.codigo == codigo);
}

/// 1 CV em kW.
const kwPorCv = 0.7355;

/// Converte a potência para kW.
double potenciaEmKw(double valor, UnidadePotencia unidade) => switch (unidade) {
  UnidadePotencia.watt => valor / 1000,
  UnidadePotencia.quilowatt => valor,
  UnidadePotencia.cv => valor * kwPorCv,
};

/// Limite de bom senso para potência de um equipamento de piscina.
const maiorPotenciaKw = 100.0;

/// Horário de funcionamento de um equipamento elétrico.
@immutable
class DadosRegime {
  const DadosRegime({
    required this.horasDia,
    required this.diasMes,
    this.quantidade = 1,
  });

  final int quantidade;
  final double horasDia;
  final double diasMes;

  List<String> problemas() => [
    if (quantidade < 1) 'A quantidade deve ser pelo menos 1.',
    if (quantidade > 50) 'Quantidade alta demais; confira.',
    if (horasDia <= 0 || horasDia > 24)
      'As horas por dia devem estar entre 0 e 24.',
    if (diasMes <= 0 || diasMes > 31)
      'Os dias por mês devem estar entre 1 e 31.',
  ];

  bool igual(DadosRegime o) =>
      quantidade == o.quantidade &&
      horasDia == o.horasDia &&
      diasMes == o.diasMes;
}

/// Resultado do cálculo de consumo de um equipamento.
@immutable
class CalculoConsumo {
  const CalculoConsumo({
    required this.potenciaKw,
    required this.kwhMes,
    required this.linhas,
  });

  final double potenciaKw;
  final double kwhMes;
  final List<String> linhas;

  String get memoria => linhas.join('\n');

  /// Custo estimado com a [tarifa] em R$/kWh.
  double custo(double tarifa) => kwhMes * tarifa;
}

/// Problemas da potência informada (vazia se estiver certa).
List<String> problemasPotencia(double? valor, UnidadePotencia? unidade) {
  if (valor == null || unidade == null) {
    return ['Informe a potência e a unidade (W, kW ou CV).'];
  }
  if (valor <= 0) return ['A potência deve ser maior que zero.'];
  if (potenciaEmKw(valor, unidade) > maiorPotenciaKw) {
    return [
      'Potência alta demais (${formatarNumero(valor)} ${unidade.simbolo}). '
          'Confira a unidade.',
    ];
  }
  return const [];
}

/// Calcula o consumo mensal estimado. Lança [ArgumentError] se os dados
/// forem inválidos.
CalculoConsumo calcularConsumo({
  required double potencia,
  required UnidadePotencia unidade,
  required DadosRegime regime,
}) {
  final problemas = [
    ...problemasPotencia(potencia, unidade),
    ...regime.problemas(),
  ];
  if (problemas.isNotEmpty) throw ArgumentError(problemas.join(' '));
  final f = formatarNumero;
  final kw = potenciaEmKw(potencia, unidade);
  final kwh = kw * regime.quantidade * regime.horasDia * regime.diasMes;
  final linhas = <String>[
    switch (unidade) {
      UnidadePotencia.watt =>
        'Potência = ${f(potencia, casas: 0)} W ÷ 1.000 = ${f(kw, casas: 3)} kW',
      UnidadePotencia.quilowatt => 'Potência = ${f(kw, casas: 3)} kW',
      UnidadePotencia.cv =>
        'Potência = ${f(potencia)} CV × 0,7355 = ${f(kw, casas: 3)} kW',
    },
    'Consumo = ${f(kw, casas: 3)} kW'
        '${regime.quantidade > 1 ? ' × ${regime.quantidade} unidades' : ''}'
        ' × ${_n(regime.horasDia)} h/dia × ${_n(regime.diasMes)} dias'
        ' = ${f(kwh)} kWh/mês (estimativa)',
  ];
  return CalculoConsumo(potenciaKw: kw, kwhMes: kwh, linhas: linhas);
}

/// Número sem casas quando é inteiro (8 h, 30 dias), senão com vírgula.
String _n(double v) =>
    v == v.roundToDouble() ? formatarNumero(v, casas: 0) : formatarNumero(v);

// ---------------------------------------------------------------------------
// Categorias
// ---------------------------------------------------------------------------

/// Grupos de categorias de equipamento.
enum GrupoEquipamento {
  hidraulico('HIDRAULICO', 'Hidráulicos'),
  eletrico('ELETRICO', 'Elétricos'),
  tratamento('TRATAMENTO', 'Tratamento'),
  acessorio('ACESSORIO', 'Acessórios');

  const GrupoEquipamento(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static GrupoEquipamento porCodigo(String codigo) =>
      values.firstWhere((g) => g.codigo == codigo);
}

/// Categorias iniciais (Documento Principal, item 7). "Outros" de cada
/// grupo cobre o que não se encaixa; o usuário pode criar mais.
const Map<GrupoEquipamento, List<String>> categoriasPadrao = {
  GrupoEquipamento.hidraulico: [
    'Filtros',
    'Bombas',
    'Motobombas',
    'Válvulas',
    'Pré-filtros',
    'Aquecedores',
    'Trocadores de calor',
    'Tubulações',
    'Sistemas de circulação',
    'Outros',
  ],
  GrupoEquipamento.eletrico: [
    'Motores',
    'Bombas elétricas',
    'Aquecedores elétricos',
    'Geradores de cloro',
    'Geradores de ozônio',
    'Sistemas de iluminação',
    'Quadros elétricos',
    'Controladores',
    'Temporizadores',
    'Outros',
  ],
  GrupoEquipamento.tratamento: [
    'Gerador de cloro',
    'Ionizador',
    'Dosador automático',
    'Controlador de pH',
    'Controlador de ORP',
    'Equipamentos de automação',
    'Outros',
  ],
  GrupoEquipamento.acessorio: [
    'Cascatas',
    'Hidromassagem',
    'Dispositivos de retorno',
    'Robôs de limpeza',
    'Outros',
  ],
};

/// Estado de conservação.
enum EstadoConservacao {
  novo('NOVO', 'Novo'),
  bom('BOM', 'Bom'),
  regular('REGULAR', 'Regular'),
  ruim('RUIM', 'Ruim');

  const EstadoConservacao(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static EstadoConservacao porCodigo(String codigo) =>
      values.firstWhere((e) => e.codigo == codigo);
}

/// Situação do equipamento.
enum SituacaoEquipamento {
  emUso('EM_USO', 'Em uso'),
  retirado('RETIRADO', 'Retirado'),
  substituido('SUBSTITUIDO', 'Substituído');

  const SituacaoEquipamento(this.codigo, this.nome);

  final String codigo;
  final String nome;

  static SituacaoEquipamento porCodigo(String codigo) =>
      values.firstWhere((s) => s.codigo == codigo);
}

/// Tensões mais comuns (o usuário pode digitar outra).
const tensoesComuns = ['127 V', '220 V', '220 V trifásico', '380 V trifásico'];
