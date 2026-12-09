import 'package:drift/drift.dart';

import '../banco/banco.dart';

/// Tabelas que o PC envia ao celular, na ordem em que podem ser gravadas
/// (as "mães" antes das "filhas"). Ficam de fora: auditoria, sessões,
/// dispositivos (chaves), configurações, sequências e importações.
const tabelasDaFoto = [
  'perfis',
  'permissoes',
  'perfil_permissoes',
  'usuarios',
  'usuario_permissoes',
  'temporadas',
  'clientes',
  'enderecos',
  'cliente_temporadas',
  'piscinas',
  'categorias_equipamento',
  'equipamentos',
  'regimes_funcionamento',
  'tarifas_energia',
  'categorias_produto',
  'produtos',
  'itens_estoque',
  'compras',
  'compra_itens',
  'lotes_estoque',
  'movimentacoes_estoque',
  'movimentacao_lotes',
  'pendencias_estoque',
  'tipos_servico',
  'servicos',
  'servico_equipamentos',
  'servico_materiais',
  'aplicacoes_produto',
  'manutencoes',
  'anexos',
];

/// Colunas com dados restritos que nunca vão para o celular (valores de
/// compra só o administrador vê no PC).
const _colunasOcultas = {
  'compras': {'valor_total'},
  'compra_itens': {'valor_unitario'},
};

/// Retrato dos dados que o técnico [usuarioId] pode ter no celular.
/// Senhas: só a do próprio técnico (para entrar sem internet).
Future<Map<String, List<Map<String, Object?>>>> tirarFoto(
  AquaplinDb db,
  String usuarioId,
) async {
  final foto = <String, List<Map<String, Object?>>>{};
  for (final t in tabelasDaFoto) {
    final linhas = await db.customSelect('SELECT * FROM $t').get();
    final ocultas = _colunasOcultas[t] ?? const <String>{};
    foto[t] = [
      for (final l in linhas)
        {
          for (final MapEntry(:key, :value) in l.data.entries)
            key:
                ocultas.contains(key) ||
                    (t == 'usuarios' &&
                        key == 'hash_senha' &&
                        l.data['id'] != usuarioId)
                ? (t == 'usuarios' ? '' : null)
                : value,
        },
    ];
  }
  return foto;
}

/// Troca os dados do celular pelo retrato recebido do PC (tudo ou nada).
/// Deve ser chamado dentro de uma transação.
Future<void> aplicarFoto(AquaplinDb db, Map<String, Object?> foto) async {
  await db.customStatement('PRAGMA defer_foreign_keys = ON');
  for (final t in tabelasDaFoto.reversed) {
    if (foto.containsKey(t)) await db.customStatement('DELETE FROM $t');
  }
  for (final t in tabelasDaFoto) {
    final linhas = foto[t] as List?;
    if (linhas == null) continue;
    for (final l in linhas.cast<Map>()) {
      final colunas = l.keys.cast<String>().toList();
      await db.customInsert(
        'INSERT INTO $t (${colunas.join(', ')}) '
        'VALUES (${List.filled(colunas.length, '?').join(', ')})',
        variables: [for (final c in colunas) _variavel(l[c])],
      );
    }
  }
  db.notifyUpdates({
    for (final t in db.allTables)
      if (tabelasDaFoto.contains(t.actualTableName)) TableUpdate.onTable(t),
  });
}

Variable<Object> _variavel(Object? v) => switch (v) {
  null => const Variable(null),
  final int i => Variable.withInt(i),
  final double d => Variable.withReal(d),
  final String s => Variable.withString(s),
  final bool b => Variable.withBool(b),
  _ => Variable(v),
};
