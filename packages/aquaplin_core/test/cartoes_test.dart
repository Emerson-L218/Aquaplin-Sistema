import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late ServicoFinanceiro fin;
  late String banco;
  var hoje = DateTime(2026, 12, 3, 10);

  final materiais = idCategoriaPadrao(
    TipoLancamento.despesa,
    'Materiais e peças',
  );

  setUp(() async {
    hoje = DateTime(2026, 12, 3, 10);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    banco = await fin.salvarConta(
      adm,
      nome: 'Banco do Brasil',
      tipo: TipoConta.banco,
      saldoInicial: 500000,
    );
  });
  tearDown(() => db.close());

  Future<String> cartao({
    int fecha = 5,
    int vence = 12,
    int? limite = 500000,
  }) => fin.salvarCartao(
    adm,
    DadosCartao(
      nome: 'Cartão empresa',
      instituicao: 'Banco do Brasil',
      finalDigitos: '4321',
      limite: limite,
      diaFechamento: fecha,
      diaVencimento: vence,
      contaPagamentoId: banco,
    ),
  );

  Future<String> compra(
    String cartaoId,
    int valor,
    DateTime data, {
    int parcelas = 1,
    String descricao = 'Compra de material',
    String? clienteId,
  }) async => (await fin.registrar(
    adm,
    DadosLancamento(
      tipo: TipoLancamento.despesa,
      descricao: descricao,
      categoriaId: materiais,
      classificacao: ClassificacaoDespesa.direto,
      valorTotal: valor,
      dataOperacao: data,
      parcelas: parcelas,
      cartaoId: cartaoId,
      clienteId: clienteId,
      finalidade: 'Material para a OS 00125',
    ),
  )).single;

  group('Datas das faturas', () {
    test('vencimento depois do fechamento: mesma fatura do mês', () {
      expect(
        referenciaDaFatura(5, 12, DateTime(2026, 12, 3)),
        DateTime(2026, 12),
      );
      // A partir do dia do fechamento vai para a fatura seguinte.
      expect(referenciaDaFatura(5, 12, DateTime(2026, 12, 5)), DateTime(2027));
      expect(datasDaFatura(5, 12, DateTime(2027)), (
        fechamento: DateTime(2027, 1, 5),
        vencimento: DateTime(2027, 1, 12),
      ));
    });

    test('vencimento antes do fechamento: vence no mês seguinte', () {
      expect(referenciaDaFatura(28, 5, DateTime(2026, 12, 11)), DateTime(2027));
      expect(
        referenciaDaFatura(28, 5, DateTime(2026, 12, 29)),
        DateTime(2027, 2),
      );
      expect(datasDaFatura(28, 5, DateTime(2027, 3)), (
        fechamento: DateTime(2027, 2, 28),
        vencimento: DateTime(2027, 3, 5),
      ));
      // Dia 31 em mês curto vira o último dia.
      expect(
        datasDaFatura(31, 10, DateTime(2027, 3)).fechamento,
        DateTime(2027, 2, 28),
      );
    });
  });

  test('cadastro do cartão: validações e só 4 dígitos', () async {
    final id = await cartao();
    final c = (await fin.cartoes(adm)).single;
    expect(c.id, id);
    expect(c.finalDigitos, '4321');
    await expectLater(
      fin.salvarCartao(
        adm,
        const DadosCartao(
          nome: 'X',
          finalDigitos: '1234567812345678',
          diaFechamento: 5,
          diaVencimento: 12,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    await expectLater(
      fin.salvarCartao(
        adm,
        const DadosCartao(nome: 'X', diaFechamento: 0, diaVencimento: 12),
      ),
      throwsA(isA<ErroRegra>()),
    );
    // Gestor não cadastra cartão (só o administrador).
    await expectLater(
      fin.salvarCartao(
        gestor,
        const DadosCartao(nome: 'X', diaFechamento: 5, diaVencimento: 12),
      ),
      throwsA(isA<AcessoNegado>()),
    );
  });

  test('TESTE 4: R\$ 1.200,00 em 3x no cartão, ligadas à mesma OS', () async {
    final c = await cartao();
    final cliente = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Cliente OS 00125', tipo: TipoCliente.fixo),
    );
    final id = await compra(
      c,
      120000,
      DateTime(2026, 12, 3),
      parcelas: 3,
      clienteId: cliente,
    );
    final d = await fin.detalhe(adm, id);
    expect(d.lancamento.cartaoId, c);
    expect(
      d.lancamento.formaPagamentoId,
      idFormaPadrao(TipoFormaPagamento.credito),
    );
    expect([for (final p in d.parcelas) p.valor], [40000, 40000, 40000]);
    expect(
      [for (final p in d.parcelas) p.competencia],
      [DateTime(2026, 12), DateTime(2027, 1), DateTime(2027, 2)],
    );
    expect(
      [for (final p in d.parcelas) p.vencimento],
      [DateTime(2026, 12, 12), DateTime(2027, 1, 12), DateTime(2027, 2, 12)],
    );
    expect(d.parcelas.every((p) => p.faturaId != null), isTrue);
    expect(d.parcelas.map((p) => p.faturaId).toSet(), hasLength(3));
    for (final mes in [
      DateTime(2026, 12),
      DateTime(2027, 1),
      DateTime(2027, 2),
    ]) {
      expect((await fin.resumo(adm, mes)).despesasCompetencia, 40000);
    }
    final linhas = await fin.pesquisar(adm, FiltroLancamentos(cartaoId: c));
    expect(linhas, hasLength(3));
    expect(linhas.every((l) => l.lancamento.clienteId == cliente), isTrue);
    expect(
      linhas.every(
        (l) => l.lancamento.finalidade == 'Material para a OS 00125',
      ),
      isTrue,
    );

    final r = (await fin.resumoCartoes(adm)).single;
    expect(r.faturas.map((f) => f.fatura.referencia), [
      DateTime(2026, 12),
      DateTime(2027, 1),
      DateTime(2027, 2),
    ]);
    expect(r.faturas.map((f) => f.situacao), [
      SituacaoFatura.aberta,
      SituacaoFatura.futura,
      SituacaoFatura.futura,
    ]);
    expect(r.comprometido, 120000);
    expect(r.disponivel, 500000 - 120000);
    expect(r.atual!.total, 40000);

    // Compra no dia do fechamento vai para a fatura seguinte.
    await compra(c, 5000, DateTime(2026, 12, 5), descricao: 'Pedágio');
    final jan = (await fin.resumoCartoes(adm)).single.faturas[1];
    expect(jan.total, 45000);
    expect(jan.quantidade, 2);
  });

  test(
    'TESTE 5: pagar a fatura liquida as parcelas sem nova despesa',
    () async {
      final c = await cartao();
      final id = await compra(c, 120000, DateTime(2026, 12, 3), parcelas: 3);
      final antes = await fin.resumo(adm, DateTime(2026, 12));
      final qtdAntes = (await db.select(db.lancamentos).get()).length;

      // A parcela de cartão não é paga avulsa: só pela fatura.
      final d = await fin.detalhe(adm, id);
      await expectLater(
        fin.baixar(
          adm,
          d.parcelas.first.id,
          DadosBaixa(data: DateTime(2026, 12, 12), valor: 40000),
        ),
        throwsA(isA<ErroRegra>()),
      );

      hoje = DateTime(2026, 12, 12, 9);
      final dez = (await fin.resumoCartoes(adm)).single.faturas.first;
      expect(dez.situacao, SituacaoFatura.fechada);
      await expectLater(
        fin.pagarFatura(
          adm,
          dez.fatura.id,
          data: hoje,
          valor: 40001,
          contaId: banco,
        ),
        throwsA(isA<ErroRegra>()),
      );
      final pg = await fin.pagarFatura(
        adm,
        dez.fatura.id,
        data: hoje,
        valor: 40000,
        contaId: banco,
      );

      final depois = await fin.resumo(adm, DateTime(2026, 12));
      // Nenhum lançamento novo; a despesa do mês continua R$ 400,00.
      expect((await db.select(db.lancamentos).get()).length, qtdAntes);
      expect(depois.despesasCompetencia, antes.despesasCompetencia);
      expect(depois.despesasCompetencia, 40000);
      // Saiu do banco no dia do pagamento (visão de caixa).
      expect(depois.pago, 40000);
      expect(
        depois.saldosContas.firstWhere((s) => s.$1.id == banco).$2,
        460000,
      );
      final r = (await fin.resumoCartoes(adm)).single;
      expect(r.faturas.first.situacao, SituacaoFatura.paga);
      expect(r.comprometido, 80000);
      final det = await fin.detalhe(adm, id);
      expect(det.parcelas.first.situacao, SituacaoParcela.pago.codigo);
      expect(det.parcelas[1].situacao, SituacaoParcela.pendente.codigo);

      // O estorno é pela fatura (a baixa avulsa não pode ser estornada).
      final baixa = det.baixas[det.parcelas.first.id]!.single;
      expect(baixa.pagamentoFaturaId, pg);
      await expectLater(
        fin.estornarBaixa(adm, baixa.id, 'errado'),
        throwsA(isA<ErroRegra>()),
      );
      await fin.estornarPagamentoFatura(adm, pg, 'Pago na conta errada');
      final det2 = await fin.detalhe(adm, id);
      expect(det2.parcelas.first.valorPago, 0);
      expect(
        (await fin.resumoCartoes(adm)).single.faturas.first.situacao,
        SituacaoFatura.fechada,
      );
      final fatura = await fin.detalheFatura(adm, dez.fatura.id);
      expect(fatura.pagamentos.single.estornadoEm, isNotNull);
      expect(fatura.linhas, hasLength(1));
    },
  );

  test('pagamento parcial da fatura vai das compras mais antigas', () async {
    final c = await cartao();
    final a = await compra(c, 30000, DateTime(2026, 12, 1), descricao: 'A');
    final b = await compra(c, 20000, DateTime(2026, 12, 2), descricao: 'B');
    final f = (await fin.resumoCartoes(adm)).single.faturas.single;
    expect(f.total, 50000);
    await fin.pagarFatura(
      adm,
      f.fatura.id,
      data: DateTime(2026, 12, 12),
      valor: 35000,
      contaId: banco,
    );
    expect((await fin.detalhe(adm, a)).parcelas.single.valorPago, 30000);
    expect((await fin.detalhe(adm, b)).parcelas.single.valorPago, 5000);
    final r = (await fin.resumoCartoes(adm)).single.faturas.single;
    expect(r.situacao, SituacaoFatura.parcial);
    expect(r.emAberto, 15000);
  });

  test('compra cancelada sai da fatura; mudar parcela de fatura', () async {
    final c = await cartao();
    final a = await compra(c, 30000, DateTime(2026, 12, 1));
    final b = await compra(c, 10000, DateTime(2026, 12, 2), descricao: 'B');
    await fin.cancelar(adm, b, 'Compra estornada pela loja');
    var r = (await fin.resumoCartoes(adm)).single;
    expect(r.faturas.single.total, 30000);
    expect(r.comprometido, 30000);

    final pa = (await fin.detalhe(adm, a)).parcelas.single;
    await expectLater(
      fin.alterarVencimento(adm, pa.id, DateTime(2026, 12, 20)),
      throwsA(isA<ErroRegra>()),
    );
    await fin.moverParcelaDeFatura(adm, pa.id, DateTime(2027));
    final pa2 = (await fin.detalhe(adm, a)).parcelas.single;
    expect(pa2.vencimento, DateTime(2027, 1, 12));
    r = (await fin.resumoCartoes(adm)).single;
    expect(r.faturas.map((f) => f.total), [0, 30000]);
  });

  test('regras: só despesa, sem pagar na hora, cartão ativo', () async {
    final c = await cartao();
    await expectLater(
      fin.registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.despesa,
          descricao: 'X',
          categoriaId: materiais,
          classificacao: ClassificacaoDespesa.direto,
          valorTotal: 100,
          dataOperacao: hoje,
          cartaoId: c,
          pagoEm: hoje,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    await expectLater(
      fin.registrar(
        adm,
        DadosLancamento(
          tipo: TipoLancamento.receita,
          descricao: 'X',
          categoriaId: idCategoriaPadrao(
            TipoLancamento.receita,
            'Serviços extras',
          ),
          valorTotal: 100,
          dataOperacao: hoje,
          cartaoId: c,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    final atual = (await fin.cartoes(adm)).single;
    await fin.salvarCartao(
      adm,
      DadosCartao(
        nome: atual.nome,
        diaFechamento: atual.diaFechamento,
        diaVencimento: atual.diaVencimento,
        ativo: false,
      ),
      id: c,
    );
    expect(await fin.cartoes(adm), isEmpty);
    await expectLater(
      compra(c, 100, DateTime(2026, 12, 3)),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('prévia mostra em que fatura cai cada parcela', () async {
    final c = await cartao(fecha: 28, vence: 5);
    final row = (await fin.cartoes(adm)).firstWhere((x) => x.id == c);
    final pv = fin.previaFaturas(row, DateTime(2026, 12, 29), 2);
    expect(pv.map((x) => x.vencimento), [
      DateTime(2027, 2, 5),
      DateTime(2027, 3, 5),
    ]);
  });

  test('banco da versão 0.14.1 ganha cartões sem perder dados', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migr11_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var b = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(b, Perfil.administrador, login: 'emerson');
    var f = ServicoFinanceiro(b);
    final lanc = (await f.registrar(
      a,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Antiga',
        categoriaId: materiais,
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 1000,
        dataOperacao: DateTime(2026, 12),
      ),
    )).single;
    for (final t in [
      'pagamentos_fatura',
      'faturas_cartao',
      'cartoes_credito',
    ]) {
      await b.customStatement('DROP TABLE $t');
    }
    await b.customStatement('DROP INDEX IF EXISTS idx_parcelas_fatura');
    await b.customStatement(
      'ALTER TABLE baixas DROP COLUMN pagamento_fatura_id',
    );
    await b.customStatement(
      'ALTER TABLE lancamento_parcelas DROP COLUMN fatura_id',
    );
    await b.customStatement('ALTER TABLE lancamentos DROP COLUMN cartao_id');
    await b.customStatement('PRAGMA user_version = 11');
    await b.close();

    b = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(b.close);
    f = ServicoFinanceiro(b, relogio: () => DateTime(2026, 12, 3));
    expect((await f.detalhe(a, lanc)).lancamento.descricao, 'Antiga');
    final c = await f.salvarCartao(
      a,
      const DadosCartao(nome: 'Novo', diaFechamento: 5, diaVencimento: 12),
    );
    expect((await f.cartoes(a)).single.id, c);
    expect(
      (await b.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
