import 'package:drift/drift.dart';

import '../banco/banco.dart';

/// Campos que oferecem sugestões a partir do que já foi digitado antes.
enum CampoSugestao {
  cidade('enderecos', 'cidade'),
  bairro('enderecos', 'bairro'),
  fornecedor('compras', 'fornecedor'),
  marcaEquipamento('equipamentos', 'marca');

  const CampoSugestao(this.tabela, this.coluna);
  final String tabela;
  final String coluna;
}

/// Valores já usados num campo, os mais usados primeiro (para completar
/// enquanto se digita).
class ServicoSugestoes {
  ServicoSugestoes(this._db);

  final AquaplinDb _db;

  Future<List<String>> valores(CampoSugestao campo, {int limite = 300}) async {
    // Nomes de tabela e coluna vêm do enum acima (nunca do usuário).
    final c = campo.coluna, t = campo.tabela;
    final linhas = await _db
        .customSelect(
          'SELECT TRIM($c) AS v, COUNT(*) AS n FROM $t '
          'WHERE excluido_em IS NULL AND $c IS NOT NULL AND TRIM($c) <> \'\' '
          'GROUP BY TRIM($c) COLLATE NOCASE ORDER BY n DESC, v LIMIT ?',
          variables: [Variable.withInt(limite)],
          readsFrom: {},
        )
        .get();
    return [for (final l in linhas) l.read<String>('v')];
  }
}
