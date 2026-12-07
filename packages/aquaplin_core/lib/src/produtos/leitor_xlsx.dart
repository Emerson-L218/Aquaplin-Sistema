/// Leitor mínimo de planilhas do Excel (.xlsx), só para textos e números
/// das células. Um .xlsx é um arquivo zip com XMLs dentro; não é preciso
/// ter o Excel instalado.
library;

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Erro ao ler a planilha, com mensagem pronta para o usuário.
class ErroPlanilha implements Exception {
  ErroPlanilha(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Uma aba da planilha: nome e linhas (cada linha é a lista de valores das
/// colunas A, B, C…; célula vazia = `null`).
class AbaPlanilha {
  AbaPlanilha(this.nome, this.linhas);

  final String nome;
  final List<List<String?>> linhas;
}

/// Lê todas as abas de um arquivo .xlsx.
List<AbaPlanilha> lerXlsx(List<int> bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    throw ErroPlanilha('O arquivo não é uma planilha do Excel (.xlsx) válida.');
  }
  String? texto(String caminho) {
    final f = zip.findFile(caminho);
    if (f == null) return null;
    return utf8.decode(f.content, allowMalformed: true);
  }

  final workbook = texto('xl/workbook.xml');
  if (workbook == null) {
    throw ErroPlanilha('O arquivo não é uma planilha do Excel (.xlsx) válida.');
  }

  // Textos compartilhados (a maioria das células de texto aponta para cá).
  final compartilhados = <String>[];
  final sst = texto('xl/sharedStrings.xml');
  if (sst != null) {
    for (final si in XmlDocument.parse(sst).findAllElements('si')) {
      compartilhados.add(
        si.findAllElements('t').map((t) => t.innerText).join(),
      );
    }
  }

  // Relação aba → arquivo.
  final rels = <String, String>{};
  final relsXml = texto('xl/_rels/workbook.xml.rels');
  if (relsXml != null) {
    for (final r in XmlDocument.parse(
      relsXml,
    ).findAllElements('Relationship')) {
      final alvo = r.getAttribute('Target') ?? '';
      rels[r.getAttribute('Id') ?? ''] = alvo.startsWith('/')
          ? alvo.substring(1)
          : 'xl/$alvo';
    }
  }

  final abas = <AbaPlanilha>[];
  final sheets = XmlDocument.parse(workbook).findAllElements('sheet').toList();
  for (var i = 0; i < sheets.length; i++) {
    final s = sheets[i];
    final nome = s.getAttribute('name') ?? 'Aba ${i + 1}';
    final rid = s.attributes
        .where((a) => a.name.local == 'id')
        .map((a) => a.value)
        .firstOrNull;
    final caminho = rels[rid] ?? 'xl/worksheets/sheet${i + 1}.xml';
    final xml = texto(caminho);
    if (xml == null) continue;
    abas.add(AbaPlanilha(nome, _linhas(xml, compartilhados)));
  }
  return abas;
}

List<List<String?>> _linhas(String xml, List<String> compartilhados) {
  final linhas = <List<String?>>[];
  for (final row in XmlDocument.parse(xml).findAllElements('row')) {
    final numero = int.tryParse(row.getAttribute('r') ?? '');
    // Linhas vazias puladas no arquivo continuam contando.
    if (numero != null) {
      while (linhas.length < numero - 1) {
        linhas.add(const []);
      }
    }
    final valores = <String?>[];
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final coluna = ref == null ? valores.length : _coluna(ref);
      while (valores.length < coluna) {
        valores.add(null);
      }
      valores.add(_valor(c, compartilhados));
    }
    linhas.add(valores);
  }
  return linhas;
}

String? _valor(XmlElement c, List<String> compartilhados) {
  final tipo = c.getAttribute('t');
  if (tipo == 'inlineStr') {
    final t = c.findAllElements('t').map((e) => e.innerText).join();
    return t.isEmpty ? null : t;
  }
  final v = c.getElement('v')?.innerText;
  if (v == null || v.isEmpty) return null;
  switch (tipo) {
    case 's':
      final i = int.tryParse(v);
      return i == null || i >= compartilhados.length ? null : compartilhados[i];
    case 'b':
      return v == '1' ? 'VERDADEIRO' : 'FALSO';
    default:
      return v;
  }
}

/// "AB12" → 27 (A = 0).
int _coluna(String ref) {
  var n = 0;
  for (final ch in ref.codeUnits) {
    if (ch < 65 || ch > 90) break;
    n = n * 26 + (ch - 64);
  }
  return n - 1;
}
