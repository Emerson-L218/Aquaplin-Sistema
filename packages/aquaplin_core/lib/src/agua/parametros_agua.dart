/// Parâmetros da água: definições, faixas e cores (Entrega T1).
library;

/// Faixa de um parâmetro: verde dentro do ideal, amarelo dentro do
/// aceitável, vermelho fora.
class FaixaAgua {
  const FaixaAgua({
    required this.minIdeal,
    required this.maxIdeal,
    required this.minAceitavel,
    required this.maxAceitavel,
  });

  final double minIdeal;
  final double maxIdeal;
  final double minAceitavel;
  final double maxAceitavel;

  /// Meio da faixa ideal: alvo das sugestões de correção.
  double get alvo => (minIdeal + maxIdeal) / 2;

  SituacaoAgua avaliar(double valor) {
    if (valor >= minIdeal - _folga && valor <= maxIdeal + _folga) {
      return SituacaoAgua.ideal;
    }
    if (valor >= minAceitavel - _folga && valor <= maxAceitavel + _folga) {
      return SituacaoAgua.atencao;
    }
    return SituacaoAgua.fora;
  }

  /// Problemas da faixa (vazio = válida).
  List<String> problemas() => [
    if (minIdeal >= maxIdeal) 'O mínimo ideal deve ser menor que o máximo.',
    if (minAceitavel > minIdeal)
      'O mínimo aceitável não pode passar do mínimo ideal.',
    if (maxAceitavel < maxIdeal)
      'O máximo aceitável não pode ficar abaixo do máximo ideal.',
    if (minAceitavel < 0) 'Os valores não podem ser negativos.',
  ];

  // Evita que 7,6 lido como 7,6000000001 vire amarelo.
  static const _folga = 1e-9;
}

/// Cor do valor medido.
enum SituacaoAgua {
  ideal('Ideal'),
  atencao('Atenção'),
  fora('Fora da faixa');

  const SituacaoAgua(this.nome);
  final String nome;
}

/// Parâmetros medidos pelo técnico.
enum ParametroAgua {
  ph(
    'PH',
    'pH',
    '',
    casas: 1,
    passo: 0.1,
    obrigatorio: true,
    limite: 14,
    faixaPadrao: FaixaAgua(
      minIdeal: 7.2,
      maxIdeal: 7.6,
      minAceitavel: 7.0,
      maxAceitavel: 7.8,
    ),
  ),
  cloroLivre(
    'CLORO_LIVRE',
    'Cloro livre',
    'ppm',
    casas: 1,
    passo: 0.5,
    obrigatorio: true,
    limite: 50,
    faixaPadrao: FaixaAgua(
      minIdeal: 1,
      maxIdeal: 3,
      minAceitavel: 0.5,
      maxAceitavel: 5,
    ),
  ),
  cloroTotal(
    'CLORO_TOTAL',
    'Cloro total',
    'ppm',
    casas: 1,
    passo: 0.5,
    obrigatorio: false,
    limite: 50,
    faixaPadrao: FaixaAgua(
      minIdeal: 1,
      maxIdeal: 3,
      minAceitavel: 0.5,
      maxAceitavel: 5,
    ),
  ),
  alcalinidade(
    'ALCALINIDADE',
    'Alcalinidade total',
    'ppm',
    casas: 0,
    passo: 10,
    obrigatorio: false,
    limite: 1000,
    faixaPadrao: FaixaAgua(
      minIdeal: 80,
      maxIdeal: 120,
      minAceitavel: 60,
      maxAceitavel: 150,
    ),
  );

  const ParametroAgua(
    this.codigo,
    this.nome,
    this.unidade, {
    required this.casas,
    required this.passo,
    required this.obrigatorio,
    required this.limite,
    required this.faixaPadrao,
  });

  final String codigo;
  final String nome;

  /// `ppm` (miligramas por litro) ou vazio (pH).
  final String unidade;

  /// Casas decimais mostradas.
  final int casas;

  /// Quanto os botões + e − somam ou tiram.
  final double passo;
  final bool obrigatorio;

  /// Maior valor que faz sentido (evita erro de digitação).
  final double limite;
  final FaixaAgua faixaPadrao;

  /// Parâmetros que um produto pode corrigir (o cloro total não: ele
  /// acompanha o cloro livre).
  bool get corrigivel => this != cloroTotal;

  static ParametroAgua doCodigo(String codigo) =>
      values.firstWhere((p) => p.codigo == codigo);

  static ParametroAgua? doCodigoOuNulo(String? codigo) =>
      values.where((p) => p.codigo == codigo).firstOrNull;
}

/// Aspecto visual da água.
enum AspectoAgua {
  cristalina('CRISTALINA', 'Cristalina'),
  turva('TURVA', 'Turva'),
  leitosa('LEITOSA', 'Leitosa'),
  verde('VERDE', 'Verde');

  const AspectoAgua(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static AspectoAgua? doCodigo(String? codigo) =>
      values.where((a) => a.codigo == codigo).firstOrNull;
}

/// Cloro combinado (cloramina) = cloro total − cloro livre. Acima de
/// [cloroCombinadoAtencao] ppm pede supercloração.
double? cloroCombinado(double? livre, double? total) {
  if (livre == null || total == null) return null;
  final c = total - livre;
  return c < 0 ? 0 : c;
}

const cloroCombinadoAtencao = 0.2;
const cloroCombinadoFora = 0.5;

SituacaoAgua situacaoCloroCombinado(double combinado) =>
    combinado <= cloroCombinadoAtencao + 1e-9
    ? SituacaoAgua.ideal
    : combinado <= cloroCombinadoFora + 1e-9
    ? SituacaoAgua.atencao
    : SituacaoAgua.fora;

/// Quantidade de produto para levar o parâmetro de [atual] até [alvo]
/// numa piscina de [volumeM3], sabendo que [dosePorM3] muda o parâmetro em
/// [efeito] (positivo sobe, negativo baixa). `null` se o produto mexe no
/// sentido errado ou se não há o que corrigir.
double? quantidadeParaCorrigir({
  required double atual,
  required double alvo,
  required double volumeM3,
  required double dosePorM3,
  required double efeito,
}) {
  final diferenca = alvo - atual;
  if (diferenca == 0 || efeito == 0 || volumeM3 <= 0 || dosePorM3 <= 0) {
    return null;
  }
  if (diferenca.sign != efeito.sign) return null;
  return diferenca / efeito * dosePorM3 * volumeM3;
}
