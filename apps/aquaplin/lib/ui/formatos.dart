import 'package:aquaplin_core/aquaplin_core.dart';

String _dois(int n) => n.toString().padLeft(2, '0');

/// 24/11/2026 19:30
String formatarDataHora(DateTime d) {
  final l = d.toLocal();
  return '${_dois(l.day)}/${_dois(l.month)}/${l.year} '
      '${_dois(l.hour)}:${_dois(l.minute)}';
}

/// 1,2 MB
String formatarTamanho(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1).replaceAll('.', ',')} KB';
  }
  return '${(bytes / 1024 / 1024).toStringAsFixed(1).replaceAll('.', ',')} MB';
}

/// 24/11/2026
String formatarData(DateTime d) {
  final l = d.toLocal();
  return '${_dois(l.day)}/${_dois(l.month)}/${l.year}';
}

/// Lê "24/11/2026" (ou "24/11/26"). Vazio ou inválido → `null`.
DateTime? lerData(String? texto) {
  final m = RegExp(r'^\s*(\d{1,2})/(\d{1,2})/(\d{2}|\d{4})\s*$')
      .firstMatch(texto ?? '');
  if (m == null) return null;
  final dia = int.parse(m[1]!);
  final mes = int.parse(m[2]!);
  var ano = int.parse(m[3]!);
  if (ano < 100) ano += 2000;
  final d = DateTime(ano, mes, dia);
  if (d.day != dia || d.month != mes) return null;
  return d;
}

/// 12 → "12"; 2.5 → "2,5"; 0.125 → "0,125"; com [unidade]: "12 kg".
String formatarQuantidade(double v, [String? unidade]) {
  var t = formatarNumero(v, casas: 3);
  if (t.contains(',')) {
    t = t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r',$'), '');
  }
  return unidade == null || unidade.isEmpty ? t : '$t $unidade';
}

/// R$ 1.234,50
String formatarReais(double v) => 'R\$ ${formatarNumero(v)}';
