import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Páginas da área de trabalho conhecidas nesta entrega.
abstract final class Paginas {
  static const inicio = 'inicio';
  static const sobre = 'ajuda.sobre';
  static const usuarios = 'config.usuarios';
  static const backup = 'config.backup';
}

/// Página aberta na área central de trabalho.
class PaginaAtiva extends Notifier<String> {
  @override
  String build() => Paginas.inicio;

  void abrir(String codigo) => state = codigo;
}

final paginaAtivaProvider = NotifierProvider<PaginaAtiva, String>(
  PaginaAtiva.new,
);
