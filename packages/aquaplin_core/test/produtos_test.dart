import 'dart:convert';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

/// Monta um .xlsx mínimo (textos "inline") com as abas e linhas dadas.
List<int> planilha(Map<String, List<List<String?>>> abas) {
  String esc(String s) => const HtmlEscape().convert(s);
  final zip = Archive();
  void add(String nome, String conteudo) {
    final b = utf8.encode(conteudo);
    zip.addFile(ArchiveFile(nome, b.length, b));
  }

  final nomes = abas.keys.toList();
  add(
    'xl/workbook.xml',
    '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>'
        '${[for (var i = 0; i < nomes.length; i++) '<sheet name="${esc(nomes[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
        '</sheets></workbook>',
  );
  add(
    'xl/_rels/workbook.xml.rels',
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '${[for (var i = 0; i < nomes.length; i++) '<Relationship Id="rId${i + 1}" Target="worksheets/sheet${i + 1}.xml"/>'].join()}'
        '</Relationships>',
  );
  for (var i = 0; i < nomes.length; i++) {
    final linhas = abas[nomes[i]]!;
    final b = StringBuffer('<worksheet><sheetData>');
    for (var r = 0; r < linhas.length; r++) {
      b.write('<row r="${r + 1}">');
      for (var c = 0; c < linhas[r].length; c++) {
        final v = linhas[r][c];
        if (v == null) continue;
        final ref = '${String.fromCharCode(65 + c)}${r + 1}';
        b.write('<c r="$ref" t="inlineStr"><is><t>${esc(v)}</t></is></c>');
      }
      b.write('</row>');
    }
    b.write('</sheetData></worksheet>');
    add('xl/worksheets/sheet${i + 1}.xml', b.toString());
  }
  return ZipEncoder().encode(zip);
}

const cabecalho = ['Marca', 'Categoria', 'Produto', 'Função', 'Teor'];

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late ServicoProdutos servico;

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    servico = ServicoProdutos(db);
  });
  tearDown(() => db.close());

  group('Leitor de planilha', () {
    test('lê abas, textos compartilhados e colunas puladas', () {
      final bytes = planilha({
        'Leia-me': [
          ['Instruções'],
        ],
        'Produtos': [
          cabecalho,
          ['HTH', 'Cloro', 'Cloro Granulado', null, '65%'],
        ],
      });
      final abas = lerXlsx(bytes);
      expect(abas.map((a) => a.nome), ['Leia-me', 'Produtos']);
      expect(abas[1].linhas[1], [
        'HTH',
        'Cloro',
        'Cloro Granulado',
        null,
        '65%',
      ]);
    });

    test('arquivo que não é planilha', () {
      expect(
        () => lerXlsx(utf8.encode('não sou xlsx')),
        throwsA(isA<ErroPlanilha>()),
      );
    });
  });

  group('Importação', () {
    test('cria produtos, ignora colunas extras e só o admin importa', () async {
      final bytes = planilha({
        'Produtos': [
          cabecalho,
          ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção', '65%'],
          ['Hidroall', 'Algicida', 'Algicida Manutenção', 'Previne algas'],
          ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção'],
          ['', 'Cloro', 'Sem marca', 'X'],
          [null, null, null, null],
        ],
      });
      expect(
        () => servico.analisar(gestor, bytes, arquivo: 'p.xlsx'),
        throwsA(isA<AcessoNegado>()),
      );
      final a = await servico.analisar(adm, bytes, arquivo: 'p.xlsx');
      expect(a.aba, 'Produtos');
      expect(a.contar(SituacaoLinha.novo), 2);
      expect(a.contar(SituacaoLinha.rejeitada), 2);
      expect(a.com(SituacaoLinha.rejeitada).map((l) => l.motivo), [
        'Mesma marca e produto da linha 2 da planilha.',
        'Sem marca.',
      ]);
      final r = await servico.confirmar(adm, a);
      expect(r.criados, 2);
      expect(r.rejeitadas, 2);
      final todos = await servico.pesquisar(tecnico);
      expect(todos.total, 2);
      expect(todos.itens.first.produto.marca, 'HTH');
      expect(todos.itens.first.categoria.nome, 'Cloro');
      expect(todos.itens.first.produto.funcao, 'Desinfecção');
      expect(todos.itens.first.produto.unidadeMedida, isNull);
      final imp = (await servico.importacoes(gestor)).single;
      expect(imp.criados, 2);
      expect(imp.relatorio, contains('Linha 5 rejeitada: Sem marca.'));
    });

    test('reimportar a mesma planilha não duplica nada', () async {
      final bytes = planilha({
        'Produtos': [
          cabecalho,
          ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção'],
        ],
      });
      await servico.confirmar(
        adm,
        await servico.analisar(adm, bytes, arquivo: 'p.xlsx'),
      );
      final a2 = await servico.analisar(adm, bytes, arquivo: 'p.xlsx');
      expect(a2.jaImportado, isNotNull);
      expect(a2.contar(SituacaoLinha.igual), 1);
      final r2 = await servico.confirmar(adm, a2);
      expect(r2.criados, 0);
      expect(await db.produtos.count().getSingle(), 1);
      expect(await db.categoriasProduto.count().getSingle(), 1);
      // Mesmo produto com outra grafia de maiúsculas/acentos também não
      // duplica: vira divergência para o administrador decidir.
      final b3 = planilha({
        'Produtos': [
          cabecalho,
          ['hth', 'CLORO', 'Cloro granulado', 'Desinfecção'],
        ],
      });
      final a3 = await servico.analisar(adm, b3, arquivo: 'p2.xlsx');
      expect(a3.contar(SituacaoLinha.divergente), 1);
      expect(a3.linhas.single.diferencas, hasLength(3));
      await servico.confirmar(adm, a3);
      expect(await db.produtos.count().getSingle(), 1);
      final p1 = (await servico.pesquisar(adm)).itens.single;
      expect(p1.produto.marca, 'HTH', reason: 'não muda sem confirmação');
    });

    test(
      'divergência só é aplicada com autorização e fica no histórico',
      () async {
        await servico.confirmar(
          adm,
          await servico.analisar(
            adm,
            planilha({
              'Produtos': [
                cabecalho,
                ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção'],
                ['HTH', 'Clarificante', 'Clarificante', 'Clareia'],
              ],
            }),
            arquivo: 'v1.xlsx',
          ),
        );
        final a = await servico.analisar(
          adm,
          planilha({
            'Produtos': [
              cabecalho,
              ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção diária'],
              [
                'HTH',
                'Clarificante',
                'Clarificante',
                'Deixa a água cristalina',
              ],
            ],
          }),
          arquivo: 'v2.xlsx',
        );
        expect(a.contar(SituacaoLinha.divergente), 2);
        final r = await servico.confirmar(adm, a, aplicarDivergencias: {2});
        expect(r.atualizados, 1);
        expect(r.divergenciasMantidas, 1);
        final itens = {
          for (final p in (await servico.pesquisar(adm)).itens)
            p.produto.nome: p.produto.funcao,
        };
        expect(itens['Cloro Granulado'], 'Desinfecção diária');
        expect(itens['Clarificante'], 'Clareia');
        final aud = await (db.select(
          db.auditoria,
        )..where((t) => t.campo.equals('funcao'))).getSingle();
        expect(aud.valorAnterior, 'Desinfecção');
        expect(aud.valorNovo, 'Desinfecção diária');
      },
    );

    test('produtos ausentes na nova planilha não são apagados', () async {
      await servico.confirmar(
        adm,
        await servico.analisar(
          adm,
          planilha({
            'Produtos': [
              cabecalho,
              ['HTH', 'Cloro', 'A', null],
              ['HTH', 'Cloro', 'B', null],
            ],
          }),
          arquivo: 'v1.xlsx',
        ),
      );
      final a = await servico.analisar(
        adm,
        planilha({
          'Produtos': [
            cabecalho,
            ['HTH', 'Cloro', 'A', null],
          ],
        }),
        arquivo: 'v2.xlsx',
      );
      expect(a.ausentes.single.produto.nome, 'B');
      await servico.confirmar(adm, a);
      expect((await servico.pesquisar(adm)).total, 2);
    });

    test('planilha sem as colunas certas', () async {
      expect(
        () => servico.analisar(
          adm,
          planilha({
            'Plan1': [
              ['Nome', 'Preço'],
            ],
          }),
          arquivo: 'x.xlsx',
        ),
        throwsA(isA<ErroPlanilha>()),
      );
    });

    test('planilha oficial: 196 produtos, 9 marcas, 15 categorias', () async {
      final bytes = File(
        p.join(
          '..',
          '..',
          'docs',
          'referencias',
          'AquaPlin_Produtos_Marcas.xlsx',
        ),
      ).readAsBytesSync();
      final a = await servico.analisar(adm, bytes, arquivo: 'oficial.xlsx');
      expect(a.aba, 'Produtos');
      expect(a.contar(SituacaoLinha.novo), 196);
      expect(a.contar(SituacaoLinha.rejeitada), 0);
      await servico.confirmar(adm, a);
      expect((await servico.marcas(adm)), hasLength(9));
      expect((await servico.categorias(adm)), hasLength(15));
      final again = await servico.analisar(adm, bytes, arquivo: 'oficial.xlsx');
      expect(again.contar(SituacaoLinha.igual), 196);
      // Pesquisa por pedaço do nome, sem acento, e por marca.
      final barrilha = await servico.pesquisar(
        tecnico,
        const FiltroProdutos(texto: 'barrilha hidroazul'),
      );
      expect(barrilha.itens.first.produto.nome, contains('Barrilha'));
      final hth = await servico.pesquisar(
        tecnico,
        const FiltroProdutos(marca: 'HTH'),
      );
      expect(hth.total, 19);
    });
  });

  group('Consulta e cadastro autorizado', () {
    setUp(() async {
      await servico.confirmar(
        adm,
        await servico.analisar(
          adm,
          planilha({
            'Produtos': [
              cabecalho,
              ['HTH', 'Cloro', 'Cloro Granulado', 'Desinfecção'],
              ['Hidroall', 'Corretor', 'Elevador de pH', 'Eleva pH'],
            ],
          }),
          arquivo: 'p.xlsx',
        ),
      );
    });

    test('pesquisa por nome, marca, categoria e função', () async {
      Future<int> achar(String t) async =>
          (await servico.pesquisar(tecnico, FiltroProdutos(texto: t))).total;
      expect(await achar('granulado'), 1);
      expect(await achar('hidroall'), 1);
      expect(await achar('corretor'), 1);
      expect(await achar('desinfeccao'), 1);
      expect(await achar('cloro hth'), 1);
      expect(await achar(''), 2);
      final cat = (await servico.categorias(gestor))
          .firstWhere((c) => c.nome == 'Cloro');
      expect(
        (await servico.pesquisar(
          gestor,
          FiltroProdutos(categoriaId: cat.id),
        )).total,
        1,
      );
    });

    test('cadastro manual só com permissão do administrador', () async {
      const d = DadosProduto(
        marca: 'Genco',
        categoria: 'cloro',
        nome: 'Cloro Estabilizado',
        unidade: 'kg',
      );
      expect(
        () => servico.cadastrarManual(gestor, d),
        throwsA(isA<AcessoNegado>()),
      );
      final id = await servico.cadastrarManual(adm, d);
      final p1 = await servico.produto(tecnico, id);
      expect(p1.manual, isTrue);
      expect(p1.categoria.nome, 'Cloro', reason: 'usa a categoria existente');
      expect(p1.produto.unidadeMedida, 'kg');
      expect(
        () => servico.cadastrarManual(
          adm,
          const DadosProduto(
            marca: 'HTH',
            categoria: 'Cloro',
            nome: 'cloro granulado',
          ),
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('unidade e desativação pelo administrador', () async {
      final p1 = (await servico.pesquisar(adm)).itens.first;
      await servico.definirUnidade(adm, p1.id, 'kg');
      expect((await servico.produto(adm, p1.id)).produto.unidadeMedida, 'kg');
      expect(
        () => servico.definirUnidade(adm, p1.id, 'tonelada'),
        throwsA(isA<ErroRegra>()),
      );
      expect(
        () => servico.definirUnidade(gestor, p1.id, 'g'),
        throwsA(isA<AcessoNegado>()),
      );
      await servico.definirAtivo(adm, p1.id, ativo: false);
      expect((await servico.pesquisar(adm)).total, 1);
      expect(
        (await servico.pesquisar(
          adm,
          const FiltroProdutos(incluirInativos: true),
        )).total,
        2,
      );
      await servico.definirAtivo(adm, p1.id, ativo: true);
      expect((await servico.pesquisar(adm)).total, 2);
    });
  });

  test('banco da Entrega 5 ganha as tabelas de produtos', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    await banco.customStatement('DROP TABLE mensalidades');
    for (final t in [
      'fila_sincronizacao',
      'operacoes_recebidas',
      'anexos',
      'manutencoes',
      'aplicacoes_produto',
      'servico_materiais',
      'servico_equipamentos',
      'servicos',
      'tipos_servico',
      'pendencias_estoque',
      'movimentacao_lotes',
      'movimentacoes_estoque',
      'lotes_estoque',
      'compra_itens',
      'compras',
      'itens_estoque',
      'importacoes_produtos',
      'produtos',
      'categorias_produto',
    ]) {
      await banco.customStatement('DROP TABLE $t');
    }
    await banco.customStatement('ALTER TABLE dispositivos DROP COLUMN chave');
    await banco.customStatement(
      'ALTER TABLE dispositivos DROP COLUMN chave_pareamento',
    );
    await banco.customStatement(
      'ALTER TABLE dispositivos DROP COLUMN pareamento_expira_em',
    );
    await banco.customStatement(
      'ALTER TABLE clientes DROP COLUMN dias_atendimento',
    );
    await banco.customStatement('PRAGMA user_version = 4');
    await banco.close();
    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final s = ServicoProdutos(banco);
    await s.cadastrarManual(
      a,
      const DadosProduto(marca: 'X', categoria: 'Y', nome: 'Z'),
    );
    expect((await s.pesquisar(a)).total, 1);
  });

  group('Dosagem pelo volume', () {
    test('admin define a dose; técnico não; quantidade sugerida', () async {
      final db = AquaplinDb(NativeDatabase.memory());
      addTearDown(db.close);
      final adm = await criarUsuario(db, Perfil.administrador);
      final tec = await criarUsuario(db, Perfil.tecnico, login: 'tec');
      final s = ServicoProdutos(db);
      final semUnidade = await s.cadastrarManual(
        adm,
        const DadosProduto(marca: 'M', categoria: 'Cloro', nome: 'Sem un'),
      );
      expect(
        () => s.definirDose(adm, semUnidade, 0.004),
        throwsA(isA<ErroRegra>()),
      );
      final cloro = await s.cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'M',
          categoria: 'Cloro',
          nome: 'Cloro',
          unidade: 'kg',
        ),
      );
      await s.definirDose(adm, cloro, 0.004);
      expect(() => s.definirDose(tec, cloro, 1), throwsA(isA<AcessoNegado>()));
      expect(() => s.definirDose(adm, cloro, 0), throwsA(isA<ErroRegra>()));
      final p = await (db.select(
        db.produtos,
      )..where((x) => x.id.equals(cloro))).getSingle();
      expect(p.dosePorM3, 0.004);
      expect(quantidadeSugerida(dosePorM3: p.dosePorM3, volumeM3: 62.5), 0.25);
      expect(quantidadeSugerida(dosePorM3: null, volumeM3: 10), isNull);
      expect(quantidadeSugerida(dosePorM3: 1, volumeM3: 0), isNull);
      await s.definirDose(adm, cloro, null);
      final p2 = await (db.select(
        db.produtos,
      )..where((x) => x.id.equals(cloro))).getSingle();
      expect(p2.dosePorM3, isNull);
    });

    test('banco do esquema 10 ganha a coluna da dose', () async {
      final tmp = await Directory.systemTemp.createTemp('aquaplin_dose_');
      addTearDown(() => tmp.delete(recursive: true));
      final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
      var banco = AquaplinDb(NativeDatabase(arquivo));
      final adm = await criarUsuario(banco, Perfil.administrador);
      await banco.customStatement(
        'ALTER TABLE produtos DROP COLUMN dose_por_m3',
      );
      await banco.customStatement('PRAGMA user_version = 10');
      await banco.close();
      banco = AquaplinDb(NativeDatabase(arquivo));
      addTearDown(banco.close);
      final id = await ServicoProdutos(banco).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'M',
          categoria: 'Cloro',
          nome: 'Cloro',
          unidade: 'kg',
        ),
      );
      await ServicoProdutos(banco).definirDose(adm, id, 0.002);
      final v = await banco.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.first, versaoEsquemaAtual);
    });
  });
}
