import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late ServicoFinanceiro fin;
  late Directory pasta;
  late String clienteA;
  late String clienteB;
  late String limpeza;
  final hoje = DateTime(2026, 12, 11, 10);

  String cat(TipoLancamento t, String nome, [String? sub]) =>
      idCategoriaPadrao(t, nome, sub);
  final alimentacao = cat(TipoLancamento.despesa, 'Alimentação');
  final conexoes = cat(
    TipoLancamento.despesa,
    'Materiais e peças',
    'Conexões hidráulicas',
  );
  final materiais = cat(TipoLancamento.despesa, 'Materiais e peças');
  final servicosExtras = cat(TipoLancamento.receita, 'Serviços extras');

  Future<String> os(String cliente, {DateTime? data, String? tecnicoId}) async {
    final r = await ServicoAtendimentos(db).registrar(
      adm,
      cliente,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: data ?? DateTime(2026, 12, 11),
        tecnicoId: tecnicoId,
      ),
    );
    return r.servicoId;
  }

  Future<ServicoRow> servico(String id) =>
      (db.select(db.servicos)..where((s) => s.id.equals(id))).getSingle();

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    pasta = await Directory.systemTemp.createTemp('aquaplin_os_');
    fin = ServicoFinanceiro(db, pastaAnexos: pasta.path, relogio: () => hoje);
    clienteA = await ServicoClientes(
      db,
    ).criar(adm, const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo));
    clienteB = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Bruno Lima', tipo: TipoCliente.fixo),
    );
    limpeza = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
  });
  tearDown(() async {
    await db.close();
    await pasta.delete(recursive: true);
  });

  test('cada OS ganha um número único e crescente', () async {
    final a = await os(clienteA);
    final b = await os(clienteB);
    expect((await servico(a)).numeroOs, 1);
    expect((await servico(b)).numeroOs, 2);
    expect(formatarNumeroOs(125), 'OS 00125');
    expect(formatarNumeroOs(null), 'OS (a definir)');
    final achadas = await fin.buscarOs(adm, '2');
    expect(achadas.map((o) => o.servico.id), contains(b));
    expect((await fin.buscarOs(adm, 'bruno')).single.servico.id, b);
    expect((await fin.buscarOs(adm, 'OS 00001')).first.servico.id, a);
  });

  test('OS do dia: as do próprio técnico primeiro', () async {
    final outra = await os(clienteA, tecnicoId: adm);
    final minha = await os(clienteB, tecnicoId: tecnico);
    await os(clienteA, data: DateTime(2026, 12, 10), tecnicoId: tecnico);
    final lista = await fin.osDoDia(tecnico, DateTime(2026, 12, 11, 15));
    expect(lista.map((o) => o.servico.id), [minha, outra]);
    expect(lista.first.rotulo, startsWith('OS 00002 · Bruno Lima · 11/12'));
  });

  test('rateio: validações e financeiro de cada OS', () async {
    final a = await os(clienteA);
    final b = await os(clienteB);
    DadosLancamento compra(List<RateioOs> rateio, {int total = 30000}) =>
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'Conexões',
          categoriaId: materiais,
          subcategoriaId: conexoes,
          classificacao: ClassificacaoDespesa.direto,
          valorTotal: total,
          dataOperacao: DateTime(2026, 12, 11),
          rateio: rateio,
        );
    // Soma diferente do total.
    expect(
      () => fin.registrar(adm, compra([RateioOs(a, 10000), RateioOs(b, 100)])),
      throwsA(isA<ErroRegra>()),
    );
    // Uma OS só não é rateio.
    expect(
      () => fin.registrar(adm, compra([RateioOs(a, 30000)])),
      throwsA(isA<ErroRegra>()),
    );
    // OS repetida.
    expect(
      () =>
          fin.registrar(adm, compra([RateioOs(a, 15000), RateioOs(a, 15000)])),
      throwsA(isA<ErroRegra>()),
    );
    expect(dividirEntreOs(10000, [a, b]).map((r) => r.valor), [5000, 5000]);
    expect(dividirEntreOs(100, [a, b, 'x']).map((r) => r.valor), [33, 33, 34]);

    final ids = await fin.registrar(
      adm,
      compra([RateioOs(a, 20000), RateioOs(b, 10000)]),
    );
    final rateios = await fin.rateiosDoLancamento(adm, ids.single);
    expect(rateios.map((r) => r.$1.valor), unorderedEquals([20000, 10000]));

    // Receita direto na OS A.
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Troca de filtro',
        categoriaId: servicosExtras,
        valorTotal: 50000,
        dataOperacao: DateTime(2026, 12, 11),
        servicoId: a,
        pagoEm: DateTime(2026, 12, 11),
        contaId: idContaCaixa,
      ),
    );
    // Despesa indireta ligada à OS: aparece à parte.
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Lanche',
        categoriaId: alimentacao,
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 2000,
        dataOperacao: DateTime(2026, 12, 11),
        servicoId: a,
      ),
    );
    final fa = await fin.financeiroDaOs(adm, a);
    expect(fa.totalReceitas, 50000);
    expect(fa.recebido, 50000);
    expect(fa.totalCustosDiretos, 20000);
    expect(fa.custosDiretos.single.rateado, isTrue);
    expect(fa.outrosCustos.single.valor, 2000);
    expect(fa.resultado, 30000);
    final fb = await fin.financeiroDaOs(adm, b);
    expect(fb.totalCustosDiretos, 10000);
    expect(fb.resultado, -10000);
    // Receita direto na OS pega o cliente da OS.
    final receita = (await fin.pesquisar(adm))
        .firstWhere((l) => l.lancamento.descricao == 'Troca de filtro');
    expect(receita.lancamento.clienteId, clienteA);
    // Técnico não vê o financeiro da OS.
    expect(() => fin.financeiroDaOs(tecnico, a), throwsA(isA<AcessoNegado>()));
  });

  test('despesa do técnico com cupom: aguarda aprovação', () async {
    final a = await os(clienteA, tecnicoId: tecnico);
    final id = await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Luva de 50 mm',
        valor: 3590,
        categoriaId: materiais,
        subcategoriaId: conexoes,
        data: DateTime(2026, 12, 11),
        forma: TipoFormaPagamento.dinheiro,
        servicoId: a,
        comprovante: DadosComprovante(
          nomeArquivo: 'cupom.jpg',
          bytes: List.generate(300, (i) => i % 256),
        ),
      ),
    );
    // Reenvio não duplica.
    await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Luva de 50 mm',
        valor: 3590,
        categoriaId: materiais,
        data: DateTime(2026, 12, 11),
      ),
      id: id,
    );
    final minhas = await fin.minhasDespesas(tecnico);
    expect(minhas, hasLength(1));
    final l = minhas.single.lancamento;
    expect(l.aprovacao, AprovacaoLancamento.aguardando.codigo);
    expect(l.origem, OrigemLancamento.tecnico.codigo);
    expect(l.clienteId, clienteA);
    expect(l.classificacao, ClassificacaoDespesa.direto.codigo);
    expect(l.responsavelId, tecnico);
    final d = await fin.detalhe(adm, id);
    expect(d.comprovantes, hasLength(1));
    expect(d.nomes['os'], startsWith('OS 00001'));

    // Aguardando fica fora do resultado da OS.
    var f = await fin.financeiroDaOs(adm, a);
    expect(f.aguardando.single.valor, 3590);
    expect(f.totalCustosDiretos, 0);
    await fin.decidirAprovacao(adm, id, aprovar: true);
    f = await fin.financeiroDaOs(adm, a);
    expect(f.totalCustosDiretos, 3590);
    expect(f.aguardando, isEmpty);

    // Técnico não lança despesa comum nem vê as dos outros.
    expect(() => fin.pesquisar(tecnico), throwsA(isA<AcessoNegado>()));
    expect(await fin.minhasDespesas(gestor), isEmpty);
  });

  test('despesa do técnico no crédito passa para a fatura do cartão', () async {
    final cartao = await fin.salvarCartao(
      adm,
      const DadosCartao(
        nome: 'Empresa',
        diaFechamento: 5,
        diaVencimento: 15,
        finalDigitos: '1234',
      ),
    );
    final id = await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Combustível',
        valor: 12000,
        categoriaId: cat(TipoLancamento.despesa, 'Deslocamento'),
        subcategoriaId: cat(
          TipoLancamento.despesa,
          'Deslocamento',
          'Combustível',
        ),
        data: DateTime(2026, 12, 11),
        forma: TipoFormaPagamento.credito,
        parcelas: 2,
      ),
    );
    expect(
      () => fin.vincularAoCartao(tecnico, id, cartao),
      throwsA(isA<AcessoNegado>()),
    );
    await fin.vincularAoCartao(adm, id, cartao);
    final faturas = await fin.faturas(adm, cartao);
    expect(faturas, hasLength(2));
    expect(faturas.fold<int>(0, (s, f) => s + f.total), 12000);
    expect(
      () => fin.vincularAoCartao(adm, id, cartao),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('banco da versão 0.15 ganha números de OS sem perder dados', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig13_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Antigo', tipo: TipoCliente.fixo));
    final tipo = (await ServicoAtendimentos(banco).tipos(a))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    final ids = <String>[];
    for (final dia in [20, 3, 10]) {
      ids.add(
        (await ServicoAtendimentos(banco).registrar(
          a,
          c,
          DadosServico(
            tipoId: tipo,
            natureza: NaturezaServico.rotina,
            data: DateTime(2026, 11, dia),
          ),
        )).servicoId,
      );
    }
    await banco.customStatement('DROP TABLE lancamento_rateios');
    // Bancos antigos não tinham número de OS (a coluna nasce vazia).
    await banco.customStatement('UPDATE servicos SET numero_os = NULL');
    await banco.customStatement("DELETE FROM sequencias WHERE nome = 'os'");
    await banco.customStatement('PRAGMA user_version = 12');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final ss = await banco.select(banco.servicos).get();
    final porId = {for (final s in ss) s.id: s.numeroOs};
    // Numeradas pela data: dia 3 = 1, dia 10 = 2, dia 20 = 3.
    expect(porId[ids[1]], 1);
    expect(porId[ids[2]], 2);
    expect(porId[ids[0]], 3);
    final nova = await ServicoAtendimentos(banco).registrar(
      a,
      c,
      DadosServico(
        tipoId: tipo,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 12, 1),
      ),
    );
    final s = await (banco.select(
      banco.servicos,
    )..where((t) => t.id.equals(nova.servicoId))).getSingle();
    expect(s.numeroOs, 4);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });

  test('TESTE 1 e 2: despesa do técnico com OS é direta; almoço sem OS é '
      'indireto', () async {
    final os1 = await os(clienteA, tecnicoId: tecnico);
    final d1 = await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Lanche na obra',
        valor: 10000,
        categoriaId: alimentacao,
        data: DateTime(2026, 12, 11),
        servicoId: os1,
      ),
    );
    final d2 = await fin.registrarDespesaTecnico(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Almoço',
        valor: 3500,
        categoriaId: alimentacao,
        data: DateTime(2026, 12, 11),
      ),
    );
    await fin.decidirAprovacao(adm, d1, aprovar: true);
    await fin.decidirAprovacao(adm, d2, aprovar: true);
    final f = await fin.financeiroDaOs(adm, os1);
    expect(f.custosDiretos.single.lancamento.id, d1);
    expect(f.totalCustosDiretos, 10000);
    final r = await fin.resumo(adm, DateTime(2026, 12));
    expect(r.despesasPorClassificacao[ClassificacaoDespesa.direto], 10000);
    expect(r.despesasPorClassificacao[ClassificacaoDespesa.indireto], 3500);
    final almoco = await fin.detalhe(adm, d2);
    expect(almoco.lancamento.servicoId, isNull);
    expect(almoco.nomes['responsavel'], isNotNull);
  });

  test('TESTE 12: resultado da OS confere e é rastreável', () async {
    final o = await os(clienteA);
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Troca de areia',
        categoriaId: servicosExtras,
        valorTotal: 120000,
        dataOperacao: DateTime(2026, 12, 11),
        servicoId: o,
        parcelas: 2,
      ),
    );
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Areia para filtro',
        categoriaId: materiais,
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 45000,
        dataOperacao: DateTime(2026, 12, 11),
        servicoId: o,
      ),
    );
    final f = await fin.financeiroDaOs(adm, o);
    expect(f.totalReceitas, 120000);
    expect(f.recebido, 0);
    expect(f.totalCustosDiretos, 45000);
    expect(f.resultado, 75000);
    // Cada linha leva ao lançamento de origem (número, categoria).
    for (final l in [...f.receitas, ...f.custosDiretos]) {
      expect(l.lancamento.numero, isNotNull);
      expect(l.categoria, isNotNull);
      expect(l.lancamento.servicoId, o);
    }
  });
}
