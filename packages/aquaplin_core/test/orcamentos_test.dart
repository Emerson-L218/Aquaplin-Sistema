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
  late ServicoOrcamentos orc;
  late String cliente;
  final hoje = DateTime(2026, 12, 10, 10);

  DadosOrcamento troca({int desconto = 0}) => DadosOrcamento(
    clienteId: cliente,
    tipo: TipoOrcamento.instalacao,
    titulo: 'Troca da bomba e do filtro',
    data: DateTime(2026, 12, 10),
    validoAte: DateTime(2026, 12, 25),
    desconto: desconto,
    condicoesPagamento: '50% na aprovação e 50% na entrega',
    prazoExecucao: '3 dias úteis',
    itens: const [
      ItemOrcamentoDados(
        tipo: TipoItemOrcamento.equipamento,
        descricao: 'Bomba 1/2 CV',
        quantidade: 1,
        unidade: 'un',
        valorUnitario: 120000,
        custoUnitario: 85000,
      ),
      ItemOrcamentoDados(
        tipo: TipoItemOrcamento.material,
        descricao: 'Areia para filtro (saco 25 kg)',
        quantidade: 2,
        unidade: 'un',
        valorUnitario: 9000,
        custoUnitario: 5500,
      ),
      ItemOrcamentoDados(
        descricao: 'Mão de obra da instalação',
        quantidade: 1,
        valorUnitario: 35000,
      ),
    ],
  );

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    orc = ServicoOrcamentos(db, relogio: () => hoje);
    cliente = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(
        nome: 'Ana Souza',
        tipo: TipoCliente.fixo,
        telefone1: '11987654321',
      ),
    );
  });
  tearDown(() => db.close());

  test('elaborar: número, totais, custo e resultado previstos', () async {
    final id = await orc.criar(gestor, troca(desconto: 3000));
    final d = await orc.detalhe(gestor, id);
    expect(d.numero, 'ORC-00001');
    expect(d.situacao, SituacaoOrcamento.rascunho);
    expect(d.subtotal, 173000);
    expect(d.total, 170000);
    expect(d.custoPrevisto, 96000);
    expect(d.resultadoPrevisto, 74000);
    expect(d.itens.map((i) => i.ordem), [1, 2, 3]);
    expect(await orc.criar(gestor, troca()), isNotEmpty);
    expect(
      (await orc.pesquisar(gestor, texto: 'orc-00002')).single.numero,
      'ORC-00002',
    );
    expect(d.vencido(DateTime(2026, 12, 26)), isTrue);
    expect(d.vencido(DateTime(2026, 12, 25)), isFalse);
  });

  test('regras: título, itens, desconto, validade e permissão', () async {
    Future<void> erro(DadosOrcamento d) =>
        expectLater(orc.criar(gestor, d), throwsA(isA<ErroRegra>()));
    final base = troca();
    await erro(
      DadosOrcamento(
        clienteId: cliente,
        tipo: base.tipo,
        titulo: ' ',
        data: base.data,
        itens: base.itens,
      ),
    );
    await erro(
      DadosOrcamento(
        clienteId: cliente,
        tipo: base.tipo,
        titulo: 'x',
        data: base.data,
        itens: const [],
      ),
    );
    await erro(troca(desconto: 999999));
    await erro(
      DadosOrcamento(
        clienteId: cliente,
        tipo: base.tipo,
        titulo: 'x',
        data: base.data,
        validoAte: DateTime(2026, 12, 1),
        itens: base.itens,
      ),
    );
    await expectLater(
      orc.criar(tecnico, troca()),
      throwsA(isA<AcessoNegado>()),
    );
  });

  test('alterar só antes da decisão; duplicar copia como rascunho', () async {
    final id = await orc.criar(gestor, troca());
    await orc.marcarEnviado(gestor, id);
    expect((await orc.detalhe(gestor, id)).situacao, SituacaoOrcamento.enviado);
    await orc.alterar(gestor, id, troca(desconto: 10000));
    final d = await orc.detalhe(gestor, id);
    expect(d.total, 163000);
    expect(d.itens, hasLength(3), reason: 'itens antigos não aparecem');
    await orc.recusar(gestor, id, 'Achou caro');
    await expectLater(
      orc.alterar(gestor, id, troca()),
      throwsA(isA<ErroRegra>()),
    );
    expect(
      (await orc.detalhe(gestor, id)).orcamento.motivoRecusa,
      'Achou caro',
    );

    final copia = await orc.duplicar(gestor, id);
    final c = await orc.detalhe(gestor, copia);
    expect(c.situacao, SituacaoOrcamento.rascunho);
    expect(c.numero, 'ORC-00002');
    expect(c.total, 163000);
    expect(c.orcamento.data, DateTime(2026, 12, 10));
    expect(c.orcamento.validoAte, DateTime(2026, 12, 25));
    // Itens usados antes (agilidade): sem repetir a descrição.
    final usados = await orc.itensUsados(gestor, texto: 'bomba');
    expect(usados.single.valorUnitario, 120000);
    expect(usados.single.custoUnitario, 85000);
  });

  test('aprovar: vira OS agendada e receita prevista ligada', () async {
    final id = await orc.criar(gestor, troca(desconto: 3000));
    final servicoId = await orc.aprovar(
      gestor,
      id,
      DadosAprovacao(
        dataServico: DateTime(2026, 12, 15, 8),
        parcelas: 2,
        primeiroVencimento: DateTime(2026, 12, 15),
      ),
    );
    final d = await orc.detalhe(gestor, id);
    expect(d.situacao, SituacaoOrcamento.aprovado);
    expect(d.orcamento.servicoId, servicoId);
    expect(d.numeroOs, startsWith('OS 0'));

    final s = await (db.select(
      db.servicos,
    )..where((t) => t.id.equals(servicoId))).getSingle();
    expect(s.situacao, SituacaoServico.agendado.codigo);
    expect(s.natureza, NaturezaServico.extra.codigo);
    expect(s.data, DateTime(2026, 12, 15, 8));
    expect(s.descricao, contains('ORC-00001'));
    final tipo = await (db.select(
      db.tiposServico,
    )..where((t) => t.id.equals(s.tipoId))).getSingle();
    expect(tipo.nome, 'Instalação de equipamento');
    final materiais = await (db.select(
      db.servicoMateriais,
    )..where((m) => m.servicoId.equals(servicoId))).get();
    expect(materiais.map((m) => m.descricao), [
      'Bomba 1/2 CV',
      'Areia para filtro (saco 25 kg)',
    ]);

    // Receita: origem Orçamento, cliente e OS, a receber em 2 parcelas.
    final l = d.receitas.single;
    expect(l.valorTotal, 170000);
    expect(l.origem, OrigemLancamento.orcamento.codigo);
    expect(l.origemId, id);
    expect((l.clienteId, l.servicoId), (cliente, servicoId));
    expect(
      l.categoriaId,
      idCategoriaPadrao(TipoLancamento.receita, 'Orçamentos aprovados'),
    );
    final parcelas = await (db.select(
      db.lancamentoParcelas,
    )..where((p) => p.lancamentoId.equals(l.id))).get();
    expect(parcelas.map((p) => p.valor), [85000, 85000]);

    // Financeiro da OS e previsto × realizado.
    final fin = ServicoFinanceiro(db, relogio: () => hoje);
    final f = await fin.financeiroDaOs(adm, servicoId);
    expect(f.totalReceitas, 170000);
    final previsto = (await orc.previstoDaOs(adm, servicoId))!;
    expect(previsto.receitaPrevista, 170000);
    expect(previsto.custoPrevisto, 96000);

    // Não aprova duas vezes nem cancela depois de aprovado.
    await expectLater(
      orc.aprovar(gestor, id, DadosAprovacao(dataServico: hoje)),
      throwsA(isA<ErroRegra>()),
    );
    await expectLater(orc.cancelar(gestor, id, 'x'), throwsA(isA<ErroRegra>()));
  });

  test('aprovar sem receita e com tipo e técnico escolhidos', () async {
    final id = await orc.criar(gestor, troca());
    final limpeza = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza');
    final servicoId = await orc.aprovar(
      gestor,
      id,
      DadosAprovacao(
        dataServico: DateTime(2026, 12, 16, 9),
        tipoServicoId: limpeza.id,
        tecnicoId: tecnico,
        gerarReceita: false,
      ),
    );
    final s = await (db.select(
      db.servicos,
    )..where((t) => t.id.equals(servicoId))).getSingle();
    expect((s.tipoId, s.tecnicoId), (limpeza.id, tecnico));
    expect(await db.lancamentos.count().getSingle(), 0);
  });

  test('cancelar guarda o motivo; orçamentos não vão ao celular', () async {
    final id = await orc.criar(gestor, troca());
    await orc.cancelar(gestor, id, 'Feito em duplicidade');
    final d = await orc.detalhe(gestor, id);
    expect(d.situacao, SituacaoOrcamento.cancelado);
    expect(
      await orc.pesquisar(gestor, situacao: SituacaoOrcamento.cancelado),
      hasLength(1),
    );
    final foto = await tirarFoto(db, tecnico);
    expect(foto.containsKey('orcamentos'), isFalse);
    expect(foto.containsKey('orcamento_itens'), isFalse);
  });

  test('PDF do orçamento com os dados da empresa', () async {
    await orc.salvarDadosEmpresa(
      adm,
      const DadosEmpresa(
        nome: 'AquaPlin Serviços em Piscinas',
        telefone: '11 98765-4321',
        email: 'contato@exemplo.com',
      ),
    );
    final empresa = await orc.dadosEmpresa();
    expect(empresa.telefone, '11 98765-4321');
    expect(empresa.documento, isNull);
    final id = await orc.criar(gestor, troca(desconto: 3000));
    final pdf = await gerarPdfOrcamento(
      await orc.detalhe(gestor, id),
      empresa,
      fonte:
          File(
            '/opt/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
          ).existsSync()
          ? File(
              '/opt/flutter/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
            ).readAsBytesSync().buffer.asByteData()
          : null,
    );
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(pdf.length, greaterThan(1000));
  });

  test('banco da versão 0.19 ganha os orçamentos', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig17_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final cli = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Bruno', tipo: TipoCliente.fixo));
    for (final t in ['orcamento_itens', 'orcamentos']) {
      await banco.customStatement('DROP TABLE $t');
    }
    await banco.customStatement('PRAGMA user_version = 16');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final id = await ServicoOrcamentos(banco).criar(
      a,
      DadosOrcamento(
        clienteId: cli,
        tipo: TipoOrcamento.limpeza,
        titulo: 'Limpeza pesada',
        data: DateTime(2026, 12, 10),
        itens: const [
          ItemOrcamentoDados(
            descricao: 'Limpeza',
            quantidade: 1,
            valorUnitario: 25000,
          ),
        ],
      ),
    );
    expect(id, isNotEmpty);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
