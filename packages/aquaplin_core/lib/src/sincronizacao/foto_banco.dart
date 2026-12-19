import 'package:drift/drift.dart';

import '../banco/banco.dart';

/// Tabelas que o PC envia ao celular, na ordem em que podem ser gravadas
/// (as "mães" antes das "filhas"). Ficam de fora: auditoria, sessões,
/// dispositivos (chaves), configurações, sequências e importações.
/// `mensalidades` também fica de fora: valores só no PC (admin/gestor).
/// Do Financeiro só vão as categorias, as formas de pagamento e as
/// despesas do **próprio** técnico (filtro em [_filtros]).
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
  'faixas_agua',
  'medicoes_agua',
  'avisos_reposicao',
  'categorias_financeiras',
  'formas_pagamento',
  'lancamentos',
  'lancamento_parcelas',
  'comprovantes_financeiros',
];

/// Só as linhas do próprio técnico (`?` = o técnico do celular).
const _filtros = {
  'lancamentos': "WHERE origem = 'TECNICO' AND responsavel_id = ?",
  'lancamento_parcelas':
      'WHERE lancamento_id IN (SELECT id FROM lancamentos '
      "WHERE origem = 'TECNICO' AND responsavel_id = ?)",
  'comprovantes_financeiros':
      'WHERE lancamento_id IN (SELECT id FROM lancamentos '
      "WHERE origem = 'TECNICO' AND responsavel_id = ?)",
};

/// Colunas com dados restritos que nunca vão para o celular (valores de
/// compra só o administrador vê no PC).
const _colunasOcultas = {
  'compras': {'valor_total', 'lancamento_id', 'pago_por'},
  'compra_itens': {'valor_unitario'},
  // Ligações com o que não vai ao celular (contas, cartões, fornecedores).
  'lancamentos': {'conta_id', 'cartao_id', 'fornecedor_id'},
  'lancamento_parcelas': {'fatura_id'},
};

/// Retrato dos dados que o técnico [usuarioId] pode ter no celular.
/// Senhas: só a do próprio técnico (para entrar sem internet).
Future<Map<String, List<Map<String, Object?>>>> tirarFoto(
  AquaplinDb db,
  String usuarioId,
) async {
  final foto = <String, List<Map<String, Object?>>>{};
  for (final t in tabelasDaFoto) {
    final filtro = _filtros[t];
    final linhas = await db
        .customSelect(
          filtro == null ? 'SELECT * FROM $t' : 'SELECT * FROM $t $filtro',
          variables: [if (filtro != null) Variable.withString(usuarioId)],
        )
        .get();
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
    // Só as colunas que este banco conhece: um celular com versão mais
    // antiga que a do PC continua recebendo os dados que entende.
    final conhecidas = {
      for (final c
          in db.allTables.firstWhere((x) => x.actualTableName == t).$columns)
        c.name,
    };
    for (final l in linhas.cast<Map>()) {
      final colunas = l.keys.cast<String>().where(conhecidas.contains).toList();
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
