import 'dart:convert';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

/// Uma linha do extrato: dia, valor em reais, texto e código do banco.
typedef _L = (DateTime, String, String, String);

String _d(DateTime d) =>
    '${d.year}${'${d.month}'.padLeft(2, '0')}${'${d.day}'.padLeft(2, '0')}';

String _ofx(List<_L> linhas) => [
  'OFXHEADER:100\n<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS>',
  '<BANKACCTFROM><ACCTID>12345-6</BANKACCTFROM><BANKTRANLIST>',
  for (final (d, v, t, id) in linhas)
    '<STMTTRN>\n<TRNTYPE>${v.startsWith('-') ? 'DEBIT' : 'CREDIT'}\n'
        '<DTPOSTED>${_d(d)}\n<TRNAMT>$v\n<FITID>$id\n<MEMO>$t\n</STMTTRN>',
  '</BANKTRANLIST></STMTRS></STMTTRNRS></BANKMSGSRSV1></OFX>',
].join('\n');

void main() {
  late AquaplinDb db;
  late ServicoFinanceiro fin;
  late ServicoClientes clientes;
  late String adm, gestor, ana, bia, conta;
  late DateTime hoje;
  final nov = DateTime(2026, 11), dez = DateTime(2026, 12);
  final jan = DateTime(2027);
  DateTime dia(int d, [int m = 12]) => DateTime(2026, m, d);

  Future<String> cliente(String nome, {String? documento}) async {
    final c = await clientes.criar(
      adm,
      DadosCliente(nome: nome, tipo: TipoCliente.fixo, documento: documento),
    );
    await clientes.reajustarMensalidade(
      adm,
      c,
      valor: 350,
      vigenteDesde: DateTime(2026),
    );
    return c;
  }

  setUp(() async {
    hoje = DateTime(2026, 12, 20, 9);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    clientes = ServicoClientes(db, relogio: () => hoje);
    conta = await fin.salvarConta(adm, nome: 'Itaú', tipo: TipoConta.banco);
    ana = await cliente('Ana Souza', documento: '529.982.247-25');
    bia = await cliente('Bia Lima');
  });
  tearDown(() => db.close());

  Future<ResultadoImportacaoExtrato> importar(List<_L> linhas, [String? n]) =>
      fin.importarExtrato(
        adm,
        conta,
        n ?? 'x${linhas.hashCode}.ofx',
        utf8.encode(_ofx(linhas)),
      );

  Future<FaturaCompleta> fatura(String c, [DateTime? mes]) async =>
      (await fin.faturasClientes(adm, mes: mes ?? dez, clienteId: c)).last;

  Future<QuadroConciliacao> quadro([DateTime? mes]) {
    final m = mes ?? dez;
    return fin.quadroConciliacao(adm, m, somarMeses(m, 1, dia: 1));
  }

  Future<LinhaConciliacao> linha(String nome, [DateTime? mes]) async =>
      (await quadro(mes)).linhas
          .singleWhere((l) => l.fatura?.cliente.nome == nome);

  /// Dinheiro que entrou de fato (recebimentos válidos).
  Future<int> caixa() async => (await db.select(db.baixas).get())
      .where((b) => b.estornadaEm == null)
      .fold<int>(0, (s, b) => s + b.valor);

  test('REGRA: compara com o valor final da fatura, não com a '
      'mensalidade', () async {
    await fin.gerarMensalidades(adm, dez, {ana, bia});
    final f = await fatura(ana);
    await fin.ajustarFatura(
      adm,
      f.fatura.id,
      tipo: TipoAjusteFatura.desconto,
      valor: 3000,
      justificativa: 'Faltou uma visita',
    );
    await importar([
      (dia(9), '320.00', 'PIX RECEBIDO ANA P SOUZA', 'A1'),
      // Bia pagou 320, mas a fatura dela é 350: não bate.
      (dia(9), '320.00', 'PIX RECEBIDO BIA LIMA', 'A2'),
    ]);
    var l = await linha('Ana Souza');
    expect(l.resultado, ResultadoConciliacao.sugestao);
    expect(l.segura, isTrue);
    l = await linha('Bia Lima');
    expect(l.resultado, ResultadoConciliacao.divergente);
    expect(l.diferenca, -3000);

    // Pagar a mensalidade do cadastro (350) não é o valor da fatura (320).
    await fin.ajustarFatura(
      adm,
      (await fatura(bia)).fatura.id,
      tipo: TipoAjusteFatura.correcao,
      valor: 32000,
      justificativa: 'Combinado',
    );
    l = await linha('Bia Lima');
    expect((l.resultado, l.segura), (ResultadoConciliacao.sugestao, true));

    expect(await fin.conciliarFaturasSeguras(adm, dez, jan), 2);
    // Uma única receita de 320 para cada, na data do banco.
    expect(await caixa(), 64000);
    expect((await fatura(ana)).situacao, SituacaoFaturaCliente.paga);
    final m = await db.select(db.mensalidades).get();
    expect(m.map((x) => x.valor), everyElement(350));
  });

  test('TESTE 2: conciliar, mostrar o resumo e desfazer reabre a '
      'fatura', () async {
    await fin.gerarMensalidades(adm, dez, {ana, bia});
    await importar([(dia(10), '350.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
    final l = await linha('Ana Souza');
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 35000,
    });
    var q = await quadro();
    expect(q.linhas.map((x) => x.resultado), [
      ResultadoConciliacao.conciliado,
      ResultadoConciliacao.pendente,
    ]);
    expect(q.resumo.faturas, 2);
    expect(q.resumo.faturado, 70000);
    expect(q.resumo.recebidoNoBanco, 35000);
    expect(q.resumo.conciliado, 35000);
    expect(q.resumo.pendente, 35000);

    // Não dá para conciliar de novo nem estornar por fora.
    await expectLater(
      () => fin.conciliarComFaturas(adm, l.transacao!.id, {
        l.fatura!.fatura.id: 1,
      }),
      throwsA(isA<ErroRegra>()),
    );
    final d = await fin.detalheFaturaCliente(adm, l.fatura!.fatura.id);
    expect(d.conciliados.values.single.id, l.transacao!.id);
    await expectLater(
      () => fin.estornarBaixa(adm, d.recebimentos.single.id, 'x'),
      throwsA(isA<ErroRegra>()),
    );

    // Só o administrador, sempre com motivo.
    await expectLater(
      () => fin.desfazerConciliacao(gestor, l.transacao!.id, 'x'),
      throwsA(isA<AcessoNegado>()),
    );
    await expectLater(
      () => fin.desfazerConciliacao(adm, l.transacao!.id, ' '),
      throwsA(isA<ErroRegra>()),
    );
    await fin.desfazerConciliacao(adm, l.transacao!.id, 'Cliente errado');
    expect(await caixa(), 0);
    expect((await fatura(ana)).recebido, 0);
    q = await quadro();
    expect(q.resumo.conciliado, 0);
    expect((await linha('Ana Souza')).resultado, ResultadoConciliacao.sugestao);
    // A história fica: conciliação desfeita, com o motivo.
    final c = await db.select(db.conciliacoes).getSingle();
    expect(c.motivoDesfazer, 'Cliente errado');
    expect(await db.select(db.extratoTransacoes).get(), hasLength(1));
  });

  test('TESTE 3: pagamento parcial de 200 e depois 120', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    final f = await fatura(ana);
    await fin.ajustarFatura(
      adm,
      f.fatura.id,
      tipo: TipoAjusteFatura.desconto,
      valor: 3000,
      justificativa: 'Combinado',
    );
    await importar([(dia(10), '200.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
    var l = await linha('Ana Souza');
    expect(l.resultado, ResultadoConciliacao.divergente);
    expect(l.observacao, contains('120,00'));
    // Valor menor nunca é confirmado em lote.
    expect(await fin.conciliarFaturasSeguras(adm, dez, jan), 0);
    await fin.conciliarComFaturas(adm, l.transacao!.id, {f.fatura.id: 20000});
    l = await linha('Ana Souza');
    expect(l.resultado, ResultadoConciliacao.parcial);
    expect(l.fatura!.saldo, 12000);
    expect((await quadro()).resumo.parciais, 1);

    await importar([(dia(15), '120.00', 'PIX RECEBIDO ANA SOUZA', 'A2')]);
    final nova = (await quadro()).linhas.last;
    expect(
      (nova.resultado, nova.segura),
      (ResultadoConciliacao.sugestao, true),
    );
    await fin.conciliarComFaturas(adm, nova.transacao!.id, {
      f.fatura.id: 12000,
    });
    expect((await fatura(ana)).situacao, SituacaoFaturaCliente.paga);
    expect(await caixa(), 32000);
    expect((await quadro()).linhas.map((x) => x.resultado).toSet(), {
      ResultadoConciliacao.conciliado,
    });
  });

  test('TESTE 4: fatura de novembro paga em dezembro continua em '
      'novembro', () async {
    await fin.gerarMensalidades(adm, nov, {ana});
    // 40 dias de atraso.
    await importar([(dia(20), '350.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
    final l = await linha('Ana Souza', nov);
    expect(l.segura, isTrue);
    // Também aparece em dezembro, porque o dinheiro entrou lá.
    expect((await linha('Ana Souza')).transacao!.id, l.transacao!.id);
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 35000,
    });
    final f = await fatura(ana, nov);
    expect(f.fatura.competencia, nov);
    expect(f.situacao, SituacaoFaturaCliente.paga);
    final rn = await fin.resumo(adm, nov), rd = await fin.resumo(adm, dez);
    expect((rn.receitasCompetencia, rn.recebido), (35000, 0));
    expect((rd.receitasCompetencia, rd.recebido), (0, 35000));
  });

  test('um pagamento para várias faturas', () async {
    await fin.gerarMensalidades(adm, nov, {ana});
    await fin.gerarMensalidades(adm, dez, {ana});
    await importar([(dia(10), '700.00', 'TED ANA SOUZA', 'A1')]);
    final l = (await quadro()).linhas.singleWhere((x) => x.transacao != null);
    expect(l.resultado, ResultadoConciliacao.sugestao);
    expect(l.outrasFaturas, hasLength(1));
    expect(l.segura, isFalse); // duas faturas: a pessoa confirma
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 35000,
      l.outrasFaturas.single.fatura.id: 35000,
    });
    for (final m in [nov, dez]) {
      expect((await fatura(ana, m)).situacao, SituacaoFaturaCliente.paga);
    }
    expect(await caixa(), 70000);
    // No resumo de dezembro o banco conta uma vez só.
    expect((await quadro()).resumo.recebidoNoBanco, 70000);
    // Na tela do extrato aparecem as duas.
    final e = await fin.extratoDaConta(adm, conta, dez, jan);
    expect(e.linhas.single.ligadoA, contains(' + '));
    // Desfazer reabre as duas.
    await fin.desfazerConciliacao(adm, l.transacao!.id, 'Teste');
    expect(await caixa(), 0);
    expect(await fin.faturasEmAberto(adm, clienteId: ana), hasLength(2));
  });

  test('pagamento a mais: crédito abate a próxima fatura', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    await importar([(dia(10), '380.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
    final l = await linha('Ana Souza');
    expect(l.resultado, ResultadoConciliacao.divergente);
    expect(l.observacao, contains('30,00 a mais'));
    final partes = {l.fatura!.fatura.id: 35000};
    await expectLater(
      () => fin.conciliarComFaturas(adm, l.transacao!.id, partes),
      throwsA(isA<ErroRegra>()),
    );
    expect(await caixa(), 0); // nada ficou pela metade
    await fin.conciliarComFaturas(
      adm,
      l.transacao!.id,
      partes,
      sobra: SobraPagamento.credito,
    );
    expect(await caixa(), 38000); // o que entrou no banco, uma vez
    expect(await fin.creditoDisponivel(adm, ana), 3000);

    await fin.gerarFaturas(gestor, jan, {ana});
    var f = await fatura(ana, jan);
    expect((f.fatura.valorOriginal, f.fatura.valorFinal), (35000, 32000));
    expect(await fin.creditoDisponivel(adm, ana), 0);
    // Cancelar a fatura devolve o crédito, que vai para a próxima.
    await fin.cancelarFatura(adm, f.fatura.id, 'Refazer');
    expect(await fin.creditoDisponivel(adm, ana), 3000);
    await fin.gerarFaturas(gestor, jan, {ana});
    // Desfazer a conciliação desfaz o abatimento e a receita da sobra.
    await fin.desfazerConciliacao(adm, l.transacao!.id, 'Engano');
    f = await fatura(ana, jan);
    expect(f.fatura.valorFinal, 35000);
    expect(await fin.creditoDisponivel(adm, ana), 0);
    expect(await caixa(), 0);
    final sobra = (await db.select(db.lancamentos).get()).singleWhere(
      (x) => x.origem == OrigemLancamento.extrato.codigo,
    );
    expect(sobra.canceladoEm, isNotNull);
  });

  test('pagador conhecido: confirma uma vez e reconhece depois', () async {
    await fin.gerarMensalidades(adm, nov, {ana});
    await importar([
      (dia(10, 11), '350.00', 'PIX RECEBIDO CARLOS PEREIRA', 'A1'),
    ]);
    var l = await linha('Ana Souza', nov);
    // Só o valor bate: nunca é segura.
    expect(
      (l.resultado, l.segura, l.identificada),
      (ResultadoConciliacao.sugestao, false, false),
    );
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 35000,
    });
    await fin.gerarMensalidades(adm, dez, {ana, bia});
    await importar([
      (dia(10), '350.00', 'PIX RECEBIDO 10/12 CARLOS PEREIRA', 'A2'),
    ]);
    final q = await quadro();
    l = q.linhas.singleWhere((x) => x.transacao != null);
    expect(l.fatura!.cliente.id, ana);
    expect(l.segura, isTrue);
    // Desfeita a primeira, esquece.
    final primeira = (await quadro(nov)).linhas.first.transacao!;
    await fin.desfazerConciliacao(adm, primeira.id, 'Era da Bia');
    expect((await quadro()).seguras, 0);
  });

  test('recebimento já lançado à mão só é ligado, sem repetir', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    final f = await fatura(ana);
    await fin.baixar(
      adm,
      f.parcelaId!,
      DadosBaixa(data: dia(10), valor: 35000),
    );
    expect(
      (await linha('Ana Souza')).observacao,
      contains('ainda sem o extrato'),
    );
    await importar([(dia(11), '350.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
    final l = await linha('Ana Souza');
    expect(l.baixaId, isNotNull);
    expect(await fin.conciliarFaturasSeguras(adm, dez, jan), 1);
    expect(await caixa(), 35000);
    // Desfazer mantém o recebimento que já existia.
    await fin.desfazerConciliacao(adm, l.transacao!.id, 'Teste');
    expect(await caixa(), 35000);
    expect((await fatura(ana)).situacao, SituacaoFaturaCliente.paga);
  });

  test('em dúvida, nada é confirmado em lote', () async {
    await fin.gerarMensalidades(adm, dez, {ana, bia});
    await importar([
      // Mesmo valor nas duas faturas e pagador desconhecido.
      (dia(9), '350.00', 'PIX RECEBIDO J P NOGUEIRA', 'A1'),
      // Dois pagamentos iguais da mesma cliente.
      (dia(9), '350.00', 'PIX RECEBIDO BIA LIMA', 'A2'),
      (dia(10), '350.00', 'PIX RECEBIDO BIA LIMA', 'A3'),
      (dia(10), '-80.00', 'PIX ENVIADO ANA SOUZA', 'A4'),
    ]);
    final q = await quadro();
    expect(q.seguras, 0);
    expect(q.resumo.naoIdentificados, 1);
    expect(q.resumo.recebidoNoBanco, 105000);
    expect(await fin.conciliarFaturasSeguras(adm, dez, jan), 0);
    expect(await caixa(), 0);
    // Filtros.
    final soBia = await fin.quadroConciliacao(adm, dez, jan, texto: 'bia');
    expect(soBia.resumo.faturas, 1);
    expect(soBia.linhas, hasLength(2));
    final nao = await fin.quadroConciliacao(
      adm,
      dez,
      jan,
      resultado: ResultadoConciliacao.naoIdentificado,
    );
    expect(nao.linhas, hasLength(1));
    await expectLater(
      () => fin.quadroConciliacao(gestor, dez, jan),
      throwsA(isA<AcessoNegado>()),
    );
  });

  test('lançar receita avisa que há fatura em aberto', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    await importar([(dia(9), '350.00', 'PIX RECEBIDO XYZ', 'A1')]);
    final t = await db.select(db.extratoTransacoes).getSingle();
    final d = DadosLancamento(
      tipo: TipoLancamento.receita,
      descricao: 'Serviço',
      categoriaId: idCategoriaPadrao(TipoLancamento.receita, 'Serviços extras'),
      valorTotal: 0,
      dataOperacao: hoje,
      clienteId: ana,
    );
    await expectLater(
      () => fin.lancarDaTransacao(adm, t.id, d),
      throwsA(isA<FaturaEmAberto>()),
    );
    await fin.lancarDaTransacao(adm, t.id, d, mesmoComFatura: true);
    expect(await caixa(), 35000);
    // Desfazer cancela a receita que só existia por causa do extrato.
    await fin.desfazerConciliacao(adm, t.id, 'Era a fatura');
    expect(await caixa(), 0);
  });

  group('repetições no extrato', () {
    test('OFX e CSV do mesmo período não duplicam', () async {
      await importar([
        (dia(9), '350.00', 'PIX RECEBIDO ANA SOUZA', 'A1'),
        (dia(9), '350.00', 'PIX RECEBIDO BIA LIMA', 'A2'),
        (dia(10), '-12.90', 'TARIFA PACOTE', 'A3'),
      ]);
      const csv =
          'Data;Lançamento;Valor\n'
          '09/12/2026;Pix - Bia Lima;350,00\n'
          '09/12/2026;Pix - Ana Souza;350,00\n'
          '10/12/2026;TARIFA PACOTE;-12,90\n'
          '11/12/2026;Pix - Ana Souza;90,00\n';
      final previa = await fin.previaExtrato(
        adm,
        conta,
        'a.csv',
        utf8.encode(csv),
      );
      expect((previa.novas, previa.repetidas), (1, 3));
      final r = await fin.importarExtrato(
        adm,
        conta,
        'a.csv',
        utf8.encode(csv),
      );
      expect((r.novas, r.repetidas), (1, 3));
      expect(await db.select(db.extratoTransacoes).get(), hasLength(4));
    });

    test('texto diferente vira possível duplicidade para decidir', () async {
      await importar([(dia(9), '350.00', 'PIX RECEBIDO ANA SOUZA', 'A1')]);
      const csv = 'Data;Lançamento;Valor\n09/12/2026;Crédito em conta;350,00\n';
      final r = await fin.importarExtrato(
        adm,
        conta,
        'a.csv',
        utf8.encode(csv),
      );
      expect(r.novas, 1);
      var q = await quadro();
      expect(q.resumo.duplicidades, 1);
      final l = q.linhas.singleWhere(
        (x) => x.resultado == ResultadoConciliacao.duplicidade,
      );
      await fin.resolverDuplicidade(adm, l.transacao!.id, repetida: true);
      q = await quadro();
      expect(q.resumo.duplicidades, 0);
      expect(q.resumo.recebidoNoBanco, 35000);
    });

    test('código do banco repetido no arquivo ou em outro arquivo não '
        'perde nada', () async {
      await importar([
        (dia(9), '100.00', 'PIX ANA SOUZA', '000'),
        (dia(9), '200.00', 'PIX BIA LIMA', '000'),
      ]);
      final outro = [(dia(15), '300.00', 'PIX ANA SOUZA', '000')];
      expect((await importar(outro, 'b.ofx')).novas, 1);
      expect(await db.select(db.extratoTransacoes).get(), hasLength(3));
      // De novo, com outra linha a mais: só a nova entra.
      final r = await importar([
        ...outro,
        (dia(16), '40.00', 'PIX BIA LIMA', '001'),
      ], 'c.ofx');
      expect((r.novas, r.repetidas), (1, 1));
    });
  });

  test('chaveDoPagador', () {
    expect(chaveDoPagador('PIX RECEBIDO 529.982.247-25'), '52998224725');
    expect(
      chaveDoPagador('Pix recebido 10/12 Carlos Pereira'),
      chaveDoPagador('TED PEREIRA CARLOS 881'),
    );
    expect(chaveDoPagador('PIX RECEBIDO JOAO'), isNull);
    expect(chaveDoPagador('TED 12345'), isNull);
  });

  test('banco da versão 0.32 ganha a conciliação sem mudar nada', () async {
    final arquivo = sql.sqlite3.openInMemory();
    AquaplinDb abrir() => AquaplinDb(
      NativeDatabase.opened(arquivo, closeUnderlyingOnClose: false),
    );
    final antigo = abrir();
    final a = await criarUsuario(antigo, Perfil.administrador);
    final f = ServicoFinanceiro(antigo, relogio: () => hoje);
    final ct = await f.salvarConta(a, nome: 'Itaú', tipo: TipoConta.banco);
    final c = ServicoClientes(antigo, relogio: () => hoje);
    final id = await c.criar(
      a,
      const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
    );
    await c.reajustarMensalidade(
      a,
      id,
      valor: 350,
      vigenteDesde: DateTime(2026),
    );
    await f.gerarMensalidades(a, dez, {id});
    await f.importarExtrato(
      a,
      ct,
      'a.ofx',
      utf8.encode(_ofx([(dia(10), '350.00', 'PIX ANA SOUZA', 'A1')])),
    );
    final t = await antigo.select(antigo.extratoTransacoes).getSingle();
    await f.conciliar(a, t.id, (await f.candidatosConciliacao(a, t.id)).single);
    await antigo.close();

    // Volta ao formato da 0.32.
    arquivo
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute('DROP TABLE creditos_clientes')
      ..execute('DROP TABLE pagadores_conhecidos')
      ..execute('ALTER TABLE conciliacoes DROP COLUMN baixa_criada')
      ..execute('ALTER TABLE extrato_transacoes DROP COLUMN duplicidade_de')
      ..execute('PRAGMA user_version = 22');
    List<Object?> tudo(String t) =>
        arquivo.select('SELECT * FROM $t ORDER BY id').rows.toList();
    const tabelas = ['lancamentos', 'lancamento_parcelas', 'baixas', 'faturas'];
    final antes = {for (final t in tabelas) t: tudo(t)};

    final novo = abrir();
    final fn = ServicoFinanceiro(novo, relogio: () => hoje);
    // Recebimento criado pela versão antiga: desfazer agora o estorna.
    expect(
      (await novo.select(novo.conciliacoes).getSingle()).baixaCriada,
      true,
    );
    expect({for (final t in tabelas) t: tudo(t)}, antes);
    await fn.desfazerConciliacao(a, t.id, 'Teste');
    expect((await fn.faturasEmAberto(a)).single.saldo, 35000);
    await novo.close();
    arquivo.close();
  });
}
