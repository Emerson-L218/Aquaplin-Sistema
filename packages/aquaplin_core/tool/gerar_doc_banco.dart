// Gera docs/05-BANCO-DE-DADOS.md a partir do banco real (esquema atual).
// Uso: dart run tool/gerar_doc_banco.dart > ../../docs/05-BANCO-DE-DADOS.md
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';

/// Descrição de cada tabela (primeira linha do comentário da classe).
Map<String, String> _descricoes() {
  final r = <String, String>{};
  for (final f in Directory('lib/src/banco').listSync().whereType<File>()) {
    if (!f.path.endsWith('.dart') || f.path.endsWith('.g.dart')) continue;
    final linhas = f.readAsLinesSync();
    for (var i = 0; i < linhas.length; i++) {
      final m = RegExp(r'^class (\w+) extends Table').firstMatch(linhas[i]);
      if (m == null) continue;
      var j = i - 1;
      final doc = <String>[];
      while (j >= 0 &&
          (linhas[j].startsWith('///') || linhas[j].startsWith('@'))) {
        if (linhas[j].startsWith('///')) {
          doc.insert(0, linhas[j].substring(3).trim());
        }
        j--;
      }
      final nome = m[1]!
          .replaceAllMapped(RegExp('[A-Z]'), (x) => '_${x[0]!.toLowerCase()}')
          .substring(1);
      r[nome] = doc.join(' ');
    }
  }
  return r;
}

Future<void> main() async {
  final db = AquaplinDb(NativeDatabase.memory());
  final desc = _descricoes();
  final tabelas = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name",
      )
      .get();
  final b = StringBuffer()
    ..writeln('# Estrutura do banco de dados')
    ..writeln()
    ..writeln(
      'Gerado automaticamente a partir do banco real (esquema '
      '${db.schemaVersion}, versão $versaoSistema) com '
      '`dart run tool/gerar_doc_banco.dart`. Banco: SQLite, um único arquivo '
      '`aquaplin.sqlite` na pasta de dados do programa.',
    )
    ..writeln()
    ..writeln('## Regras comuns')
    ..writeln()
    ..writeln(
      '- Toda tabela de cadastro usa as **colunas padrão**: `id` (UUID v7, '
      'gerado no PC ou no celular, nunca repetido), `versao`, `criado_em`/'
      '`criado_por`, `atualizado_em`/`atualizado_por`, `excluido_em` '
      '(exclusão lógica: nada some do banco) e `seq_servidor`.',
    )
    ..writeln(
      '- Chaves estrangeiras ativas (`PRAGMA foreign_keys = ON`): não existe '
      'serviço sem cliente, aplicação sem produto etc.',
    )
    ..writeln(
      '- Toda alteração relevante grava a tabela `auditoria` (quem, quando, '
      'campo, valor anterior e novo).',
    )
    ..writeln(
      '- Estoque é controlado por **movimentações** (entradas e saídas com '
      'lotes), nunca por alteração direta da quantidade.',
    )
    ..writeln()
    ..writeln('## Tabelas (${tabelas.length})')
    ..writeln();
  for (final t in tabelas) {
    final nome = t.read<String>('name');
    final cols = await db.customSelect("PRAGMA table_info('$nome')").get();
    final fks = {
      for (final f
          in await db.customSelect("PRAGMA foreign_key_list('$nome')").get())
        f.read<String>('from'): f.read<String>('table'),
    };
    b
      ..writeln('### `$nome`')
      ..writeln();
    if ((desc[nome] ?? '').isNotEmpty) {
      b
        ..writeln(desc[nome])
        ..writeln();
    }
    final padrao = {
      'id',
      'versao',
      'criado_em',
      'criado_por',
      'atualizado_em',
      'atualizado_por',
      'excluido_em',
      'seq_servidor',
      'arquivado_em',
      'dispositivo_origem',
    };
    final nomes = cols.map((c) => c.read<String>('name')).toSet();
    if (nomes.containsAll(padrao)) {
      b
        ..writeln('Além das colunas padrão:')
        ..writeln();
    }
    b
      ..writeln('| Coluna | Tipo | Obrigatória | Liga com |')
      ..writeln('|---|---|---|---|');
    for (final c in cols) {
      final n = c.read<String>('name');
      if (nomes.containsAll(padrao) && padrao.contains(n)) continue;
      b.writeln(
        '| `$n` | ${c.read<String>('type')} | '
        '${c.read<int>('notnull') == 1 || c.read<int>('pk') > 0 ? 'sim' : 'não'} | '
        '${fks[n] == null ? '' : '`${fks[n]}`'} |',
      );
    }
    b.writeln();
  }
  stdout.write(b);
  await db.close();
}
