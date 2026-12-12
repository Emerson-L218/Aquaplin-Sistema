/// Cálculos puros do Financeiro (sem banco): dinheiro em centavos, divisão
/// de parcelas e datas mensais.
library;

/// Divide [total] centavos em [n] parcelas iguais. A diferença de centavos
/// fica na **última** parcela, e a soma é sempre igual ao total.
///
/// Ex.: 100000 em 3 → 33333, 33333, 33334.
List<int> dividirEmParcelas(int total, int n) {
  if (n < 1) throw ArgumentError('Quantidade de parcelas inválida: $n');
  final base = total ~/ n;
  return [
    for (var i = 0; i < n; i++) i == n - 1 ? total - base * (n - 1) : base,
  ];
}

/// Primeiro dia do mês de [d].
DateTime inicioDoMes(DateTime d) => DateTime(d.year, d.month);

/// Só a data (meia-noite).
DateTime soData(DateTime d) => DateTime(d.year, d.month, d.day);

/// Soma [meses] a [d], mantendo o dia quando possível (31/01 + 1 → 28/02).
/// Com [dia], usa esse dia do mês (limitado ao último dia).
DateTime somarMeses(DateTime d, int meses, {int? dia}) {
  final alvo = DateTime(d.year, d.month + meses);
  final ultimo = DateTime(alvo.year, alvo.month + 1, 0).day;
  final diaDesejado = dia ?? d.day;
  return DateTime(
    alvo.year,
    alvo.month,
    diaDesejado > ultimo ? ultimo : diaDesejado,
  );
}

/// Vencimentos mensais a partir de [primeiro], mantendo o dia.
List<DateTime> vencimentosMensais(DateTime primeiro, int n) => [
  for (var i = 0; i < n; i++)
    somarMeses(soData(primeiro), i, dia: primeiro.day),
];

/// Converte "1.234,56", "1234,5", "R$ 10" ou "10.5" em centavos.
/// Vazio ou inválido → `null`.
int? lerReais(String? texto) {
  var t = (texto ?? '').trim().replaceAll(RegExp(r'[R$\s]'), '');
  if (t.isEmpty) return null;
  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(t)) {
    // "1.234" é mil duzentos e trinta e quatro.
    t = t.replaceAll('.', '');
  }
  final v = double.tryParse(t);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return (v * 100).round();
}

/// 123456 → "1.234,56" (sem o símbolo).
String formatarCentavos(int centavos) {
  final negativo = centavos < 0;
  final abs = centavos.abs();
  final reais = (abs ~/ 100).toString();
  final cent = (abs % 100).toString().padLeft(2, '0');
  final grupos = <String>[];
  for (var i = reais.length; i > 0; i -= 3) {
    grupos.insert(0, reais.substring(i - 3 < 0 ? 0 : i - 3, i));
  }
  return '${negativo ? '-' : ''}${grupos.join('.')},$cent';
}

/// 123456 → "R$ 1.234,56".
String formatarDinheiro(int centavos) => 'R\$ ${formatarCentavos(centavos)}';

const _nomesMeses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// "dezembro/2026".
String nomeMes(DateTime d) => '${_nomesMeses[d.month - 1]}/${d.year}';

/// "12/2026".
String mesAno(DateTime d) => '${d.month.toString().padLeft(2, '0')}/${d.year}';
