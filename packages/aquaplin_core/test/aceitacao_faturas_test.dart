import 'dart:convert';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

/// Conferência final do pedido "Faturamento mensal e conciliação bancária":
/// os critérios do item 9.7, na ordem do pedido, num mesmo banco, começando
/// por um banco da versão 0.31 (antes das faturas) que é atualizado.
void main() {
  final hoje = DateTime(2026, 12, 20, 9);
  final nov = DateTime(2026, 11), dez = DateTime(2026, 12);
  final jan = DateTime(2027);
  final arquivo = sql.sqlite3.openInMemory();
  late AquaplinDb db;
  late ServicoFinanceiro fin;
  late String adm, gestor, tecnico, conta;
  final id = <String, String>{};

  AquaplinDb abrir() =>
      AquaplinDb(NativeDatabase.opened(arquivo, closeUnderlyingOnClose: false));

  Map<String, List<List<Object?>>> foto(Iterable<String> tabelas) => {
    for (final t in tabelas)
      t: [
        for (final l in arquivo.select('SELECT * FROM "$t"').rows) [...l],
      ],
  };

  String linha(int dia, String valor, String texto, String codigo) =>
      '<STMTTRN>\n<TRNTYPE>CREDIT\n<DTPOSTED>202612'
      '${'$dia'.padLeft(2, '0')}\n<TRNAMT>$valor\n<FITID>$codigo\n'
      '<MEMO>$texto\n</STMTTRN>';

  Future<ResultadoImportacaoExtrato> importar(String nome, List<String> l) =>
      fin.importarExtrato(
        adm,
        conta,
        nome,
        utf8.encode(
          'OFXHEADER:100\n<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS>\n'
          '<BANKACCTFROM><ACCTID>12345-6</BANKACCTFROM><BANKTRANLIST>\n'
          '${l.join('\n')}\n</BANKTRANLIST></STMTRS></STMTTRNRS>'
          '</BANKMSGSRSV1></OFX>',
        ),
      );

  Future<FaturaCompleta> fatura(String nome, [DateTime? mes]) async =>
      (await fin.faturasClientes(
        adm,
        mes: mes ?? dez,
        clienteId: id[nome],
      )).last;

  Future<LinhaConciliacao> doBanco(String texto) async =>
      (await fin.quadroConciliacao(adm, dez, jan)).linhas.firstWhere(
        (l) => l.transacao?.descricao.contains(texto) ?? false,
      );

  /// O dinheiro que entrou no mês precisa ser igual em todas as telas:
  /// painel, relatório de entradas e saídas e fluxo de caixa.
  Future<void> conferirCaixa(DateTime mes, int esperado) async {
    final fim = somarMeses(mes, 1, dia: 1);
    expect((await fin.resumo(adm, mes)).recebido, esperado, reason: 'painel');
    final rel = await fin.entradasESaidas(
      adm,
      mes,
      fim,
      visao: VisaoFinanceira.caixa,
    );
    expect(rel.totalEntradas, esperado, reason: 'entradas e saídas');
    expect(
      (await fin.fluxoDeCaixa(adm, mes, fim)).entradas,
      esperado,
      reason: 'fluxo de caixa',
    );
  }

  setUpAll(() async {
    db = abrir();
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    final clientes = ServicoClientes(db, relogio: () => hoje);
    conta = await fin.salvarConta(adm, nome: 'Itaú', tipo: TipoConta.banco);
    for (final n in ['Ana Souza', 'Bia Lima', 'Caio Reis', 'Dora Melo']) {
      final c = id[n] = await clientes.criar(
        adm,
        DadosCliente(nome: n, tipo: TipoCliente.fixo),
      );
      await clientes.reajustarMensalidade(
        adm,
        c,
        valor: 350,
        vigenteDesde: DateTime(2026),
      );
    }
    // Vida antes da atualização: mensalidades de novembro, uma já recebida.
    await fin.gerarMensalidades(adm, nov, {id['Bia Lima']!, id['Dora Melo']!});
    await fin.baixar(
      adm,
      (await fatura('Bia Lima', nov)).parcelaId!,
      DadosBaixa(data: DateTime(2026, 11, 10), valor: 35000, contaId: conta),
    );
  });
  tearDownAll(() async {
    await db.close();
    arquivo.close();
  });

  test('Teste 6: atualizar da 0.31 não muda nenhum dado anterior', () async {
    await db.close();
    // Volta ao formato da 0.31: sem faturas e sem conciliação de faturas.
    arquivo
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute('DROP TABLE creditos_clientes')
      ..execute('DROP TABLE pagadores_conhecidos')
      ..execute('DROP TABLE fatura_ajustes')
      ..execute('DROP TABLE faturas')
      ..execute("DELETE FROM sequencias WHERE nome = 'faturas'")
      ..execute('ALTER TABLE conciliacoes DROP COLUMN baixa_criada')
      ..execute('ALTER TABLE extrato_transacoes DROP COLUMN duplicidade_de')
      ..execute('PRAGMA user_version = 21');
    final tabelas = [
      for (final t in arquivo.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND "
        "name NOT LIKE 'sqlite_%' AND name NOT IN ('sequencias', "
        "'conciliacoes', 'extrato_transacoes')",
      ))
        t['name'] as String,
    ];
    expect(tabelas.length, greaterThan(30));
    final antes = foto(tabelas);

    db = abrir();
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    // As mensalidades antigas aparecem como faturas, com o mesmo dinheiro.
    final b = await fatura('Bia Lima', nov);
    expect(b.situacao, SituacaoFaturaCliente.paga);
    expect((await fatura('Dora Melo', nov)).situacao.nome, 'Vencida');
    await conferirCaixa(nov, 35000);
    final depois = foto(tabelas);
    for (final t in tabelas) {
      expect(depois[t], antes[t], reason: t);
    }
    expect(arquivo.select('PRAGMA integrity_check').single.values, ['ok']);
    expect(arquivo.select('PRAGMA foreign_key_check'), isEmpty);
  });

  test('9.7-1: uma fatura gerada não cria receita recebida', () async {
    final todos = {id['Ana Souza']!, id['Bia Lima']!, id['Caio Reis']!};
    expect(await fin.gerarFaturas(gestor, dez, todos), hasLength(3));
    expect(await fin.gerarFaturas(gestor, dez, todos), isEmpty);
    // 350 - 30 = 320, sem mexer na mensalidade do cadastro.
    await fin.ajustarFatura(
      adm,
      (await fatura('Ana Souza')).fatura.id,
      tipo: TipoAjusteFatura.desconto,
      valor: 3000,
      justificativa: 'Desconto autorizado',
    );
    for (final n in ['Ana Souza', 'Bia Lima', 'Caio Reis']) {
      await fin.emitirFaturas(gestor, [(await fatura(n)).fatura.id]);
    }
    final f = await fatura('Ana Souza');
    expect((f.fatura.valorOriginal, f.fatura.valorFinal), (35000, 32000));
    expect(
      (await db.select(db.mensalidades).get()).map((m) => m.valor).toSet(),
      {350.0},
    );
    await conferirCaixa(dez, 0);
    final r = await fin.resumo(adm, dez);
    expect(r.aReceberNoMes, 102000);
  });

  final extrato = [
    linha(10, '320.00', 'PIX RECEBIDO ANA SOUZA', 'D1'),
    linha(11, '200.00', 'PIX RECEBIDO BIA LIMA', 'D2'),
    linha(12, '350.00', 'PIX RECEBIDO DORA MELO', 'D3'),
    linha(13, '77.00', 'PIX RECEBIDO FULANO DE TAL', 'D4'),
  ];

  test('9.7-2 e 9.7-3: um recebimento do banco é uma única entrada, e '
      'conciliar não a repete', () async {
    expect((await importar('dezembro.ofx', extrato)).novas, 4);
    // Importar o extrato sozinho não lança dinheiro nenhum.
    await conferirCaixa(dez, 0);

    final l = await doBanco('ANA SOUZA');
    expect((l.resultado, l.segura), (ResultadoConciliacao.sugestao, true));
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 32000,
    });
    expect((await fatura('Ana Souza')).situacao, SituacaoFaturaCliente.paga);
    await conferirCaixa(dez, 32000);

    // O mesmo arquivo de novo é recusado; as mesmas linhas em outro
    // arquivo não entram.
    await expectLater(
      () => importar('dezembro.ofx', extrato),
      throwsA(isA<ErroRegra>()),
    );
    expect((await importar('outro.ofx', extrato.reversed.toList())).novas, 0);
    await expectLater(
      () => fin.conciliarComFaturas(adm, l.transacao!.id, {
        l.fatura!.fatura.id: 32000,
      }),
      throwsA(isA<ErroRegra>()),
    );
    await conferirCaixa(dez, 32000);

    // Rastreável dos dois lados.
    final d = await fin.detalheFaturaCliente(adm, l.fatura!.fatura.id);
    expect(d.recebimentos.single.valor, 32000);
    expect(d.conciliados[d.recebimentos.single.id]!.id, l.transacao!.id);
  });

  test('9.7-4: pagamentos parciais atualizam os saldos', () async {
    var l = await doBanco('BIA LIMA');
    expect(l.resultado, ResultadoConciliacao.divergente);
    final f = l.fatura!.fatura.id;
    await fin.conciliarComFaturas(adm, l.transacao!.id, {f: 20000});
    var b = await fatura('Bia Lima');
    expect((b.recebido, b.saldo), (20000, 15000));
    expect(b.situacao, SituacaoFaturaCliente.parcial);
    await conferirCaixa(dez, 52000);

    await importar('b.ofx', [linha(18, '150.00', 'TED BIA LIMA', 'D5')]);
    l = await doBanco('TED BIA');
    expect((l.fatura!.fatura.id, l.fatura!.saldo), (f, 15000));
    await fin.conciliarComFaturas(adm, l.transacao!.id, {f: 15000});
    b = await fatura('Bia Lima');
    expect((b.recebido, b.saldo), (35000, 0));
    expect(b.situacao, SituacaoFaturaCliente.paga);
    await conferirCaixa(dez, 67000);

    // Quem não pagou continua devendo; o desconhecido não vira receita.
    expect((await fatura('Caio Reis')).saldo, 35000);
    expect(
      (await doBanco('FULANO')).resultado,
      ResultadoConciliacao.naoIdentificado,
    );
  });

  test('9.7-5: pagamento atrasado mantém o mês da fatura', () async {
    final l = await doBanco('DORA MELO');
    expect(l.fatura!.fatura.competencia, nov);
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      l.fatura!.fatura.id: 35000,
    });
    final d = await fatura('Dora Melo', nov);
    expect(d.fatura.competencia, nov);
    expect(d.situacao, SituacaoFaturaCliente.paga);
    await conferirCaixa(nov, 35000); // só o recebimento de novembro
    await conferirCaixa(dez, 102000); // o atrasado entrou em dezembro
    expect((await fin.resumo(adm, nov)).receitasCompetencia, 70000);
  });

  test('9.7-6: conciliação anterior pode ser consultada e '
      'corrigida', () async {
    final l = await doBanco('DORA MELO');
    expect(l.resultado, ResultadoConciliacao.conciliado);
    final linhasDoBanco = foto([
      'extrato_transacoes',
    ])['extrato_transacoes']!.length;
    for (final quem in [gestor, tecnico]) {
      await expectLater(
        () => fin.desfazerConciliacao(quem, l.transacao!.id, 'x'),
        throwsA(isA<AcessoNegado>()),
      );
    }
    await fin.desfazerConciliacao(adm, l.transacao!.id, 'Era do Caio');
    expect((await fatura('Dora Melo', nov)).saldo, 35000);
    await conferirCaixa(dez, 67000);
    // A linha do banco continua lá e pode ir para a fatura certa.
    expect(
      foto(['extrato_transacoes'])['extrato_transacoes'],
      hasLength(linhasDoBanco),
    );
    await fin.conciliarComFaturas(adm, l.transacao!.id, {
      (await fatura('Caio Reis')).fatura.id: 35000,
    });
    expect((await fatura('Caio Reis')).situacao, SituacaoFaturaCliente.paga);
    await conferirCaixa(dez, 102000);
  });

  test('9.7-7: o histórico fica completo e em português', () async {
    final d = await fin.detalheFaturaCliente(
      adm,
      (await fatura('Dora Melo', nov)).fatura.id,
    );
    final textos = [
      for (final h in d.historico) '${h.descricao}: ${h.mudanca}',
    ];
    expect(
      textos,
      containsAll([
        contains(
          'Conciliação com o banco (PIX RECEBIDO DORA MELO, '
          'R\$ 350,00): registro criado',
        ),
        contains('Motivo de desfazer: Era do Caio'),
        contains('Situação: de Válido para Estornado'),
      ]),
    );
    expect(d.recebimentos.single.motivoEstorno, contains('Era do Caio'));

    final a = await fin.detalheFaturaCliente(
      adm,
      (await fatura('Ana Souza')).fatura.id,
    );
    final h = a.historico.firstWhere((h) => h.registro.campo == 'valorFinal');
    expect(h.mudanca, 'Valor final: de R\$ 350,00 para R\$ 320,00');
    expect(h.usuario, 'Usuário Administrador');
    expect(
      a.historico.map((h) => h.mudanca),
      contains('Situação: de Rascunho para Emitida'),
    );
    // Nada de código interno na tela.
    for (final h in [...a.historico, ...d.historico]) {
      expect(
        h.mudanca,
        isNot(matches(RegExp(r'[a-z]Id\b|[a-z]_[a-z]|\d{6,}'))),
      );
      expect(h.usuario, isNotNull);
    }

    // Cada entrada do caixa tem a sua movimentação do banco, uma só vez.
    final validas = [
      for (final b in await db.select(db.baixas).get())
        if (b.estornadaEm == null && !b.data.isBefore(dez)) b.id,
    ];
    final ligadas = [
      for (final c in await db.select(db.conciliacoes).get())
        if (c.desfeitaEm == null) c.baixaId,
    ];
    expect(ligadas, unorderedEquals(validas));
    expect(arquivo.select('PRAGMA integrity_check').single.values, ['ok']);
  });
}
