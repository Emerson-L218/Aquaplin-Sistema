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
