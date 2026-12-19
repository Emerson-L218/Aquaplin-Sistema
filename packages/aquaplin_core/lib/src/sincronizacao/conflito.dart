import '../seguranca/servico_autenticacao.dart' show ErroRegra;

/// O registro mudou no escritório depois que o celular o leu: a correção
/// feita no celular não é aplicada e vale o que está no computador.
class ErroConflito extends ErroRegra {
  ErroConflito([String? mensagem])
    : super(
        mensagem ??
            'O escritório também alterou este registro. Vale o que está no '
                'computador: confira e corrija de novo, se precisar.',
      );
}

/// Confere se o registro ainda está na [versaoBase] lida pelo celular.
/// Sem [versaoBase] (correção feita no próprio PC) não confere nada.
void conferirVersao(int versaoAtual, int? versaoBase, {bool excluido = false}) {
  if (versaoBase == null) return;
  if (excluido) {
    throw ErroConflito(
      'O escritório excluiu este registro; a correção não foi aplicada.',
    );
  }
  if (versaoAtual != versaoBase) throw ErroConflito();
}
