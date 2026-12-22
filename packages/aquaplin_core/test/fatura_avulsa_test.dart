import 'dart:convert';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  final hoje = DateTime(2026, 12, 20, 9);
  final dez = DateTime(2026, 12), jan = DateTime(2027);
  final vence = DateTime(2026, 12, 28);
  late AquaplinDb db;
  late ServicoFinanceiro fin;
  late ServicoClientes clientes;
  late String adm, gestor, tecnico, leo, ana;

  Future<int> caixa() async => (await fin.resumo(adm, dez)).recebido;

  Future<FaturaCompleta> fatura(String id) async =>
      (await fin.detalheFaturaCliente(adm, id)).completa;

  Future<String> avulsa({int valor = 18000, bool emitir = true}) =>
      fin.criarFaturaAvulsa(
        gestor,
        clienteId: leo,
        descricao: 'Troca da areia do filtro\nMão de obra',
        valor: valor,
        vencimento: vence,
        emitir: emitir,
      );

  /// Receita já lançada, como a de uma OS.
  Future<String> receita({int parcelas = 1}) async => (await fin.registrar(
    adm,
    DadosLancamento(
      tipo: TipoLancamento.receita,
      descricao: 'Conserto do motor',
      categoriaId: idCategoriaPadrao(
        TipoLancamento.receita,
        categoriaServicosExtras,
      ),
      valorTotal: 25000,
      dataOperacao: hoje,
      primeiroVencimento: vence,
      clienteId: leo,
      parcelas: parcelas,
    ),
  )).single;

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    clientes = ServicoClientes(db, relogio: () => hoje);
    leo = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Leo Prado', tipo: TipoCliente.avulso),
    );
    ana = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
    );
    await clientes.reajustarMensalidade(
      adm,
      ana,
      valor: 350,
      vigenteDesde: DateTime(2026),
    );
  });
  tearDown(() => db.close());

  test('cliente avulso: rascunho, ajuste, emissão e mensagem', () async {
    final id = await avulsa(emitir: false);
    expect((await fatura(id)).situacao, SituacaoFaturaCliente.rascunho);
    expect(await db.select(db.lancamentos).get(), isEmpty);
    await fin.ajustarFatura(
      adm,
      id,
      tipo: TipoAjusteFatura.desconto,
      valor: 2000,
      justificativa: 'Combinado',
    );
    expect(await fin.emitirFaturas(gestor, [id]), 1);
    final f = await fatura(id);
    expect((f.tipo, f.mensal), (TipoFatura.avulsa, false));
    expect((f.fatura.valorOriginal, f.saldo), (18000, 16000));
    expect(f.fatura.competencia, dez);
    // Uma conta a receber, sem dinheiro no caixa.
    final l = await db.select(db.lancamentos).getSingle();
    expect((l.descricao, l.valorTotal), ('Troca da areia do filtro', 16000));
    expect(l.chaveOrigem, isNull);
    expect(await caixa(), 0);

    final texto = mensagemEnvioFatura(f, 'AquaPlin', chavePix: 'x@y.z');
    expect(
      texto,
      contains('referente a: Troca da areia do filtro; Mão de obra'),
    );
    expect(texto, contains('R\$ 160,00'));
    expect(texto, contains('Chave Pix para pagamento: x@y.z'));
    expect(texto, isNot(contains('dezembro')));
  });

  test('várias no mês, sem atrapalhar a mensalidade', () async {
    for (var i = 0; i < 2; i++) {
      await fin.criarFaturaAvulsa(
        adm,
        clienteId: ana,
        descricao: 'Limpeza extra $i',
        valor: 5000,
        vencimento: vence,
        emitir: true,
      );
    }
    // A fatura mensal continua podendo ser gerada, com o texto dela.
    expect((await fin.previaMensalidades(adm, dez)).single.jaGerada, isFalse);
    expect(await fin.gerarMensalidades(adm, dez, {ana}), 1);
    expect((await fin.previaMensalidades(adm, dez)).single.jaGerada, isTrue);
    final todas = await fin.faturasClientes(adm, mes: dez, clienteId: ana);
    expect(todas, hasLength(3));
    expect(
      todas.singleWhere((f) => f.mensal).fatura.descricao,
      descricaoFaturaPadrao,
    );
    // Cada PDF tem um nome próprio.
    final nomes = {
      for (final f in todas)
        (await fin.detalheFaturaCliente(adm, f.fatura.id)).nomeArquivoPdf,
    };
    expect(nomes, hasLength(3));
  });

  test('cobrança que já existe ganha fatura sem contar duas vezes', () async {
    final l = await receita();
    final c = (await fin.cobrancasSemFatura(gestor, leo)).single;
    expect((c.lancamento.id, c.saldo), (l, 25000));
    final id = await fin.criarFaturaDaCobranca(gestor, l);
    final f = await fatura(id);
    expect(f.situacao, SituacaoFaturaCliente.emitida);
    expect((f.saldo, f.fatura.vencimento), (25000, vence));
    expect(await db.select(db.lancamentos).get(), hasLength(1));
    expect((await fin.resumo(adm, dez)).aReceberNoMes, 25000);
    expect(await fin.cobrancasSemFatura(adm, leo), isEmpty);
    await expectLater(
      () => fin.criarFaturaDaCobranca(adm, l),
      throwsA(isA<ErroRegra>()),
    );

    // Cancelar a fatura não cancela a cobrança, que pode ganhar outra.
    await expectLater(
      () => fin.cancelarFatura(gestor, id, 'x'),
      throwsA(isA<AcessoNegado>()),
    );
    await fin.cancelarFatura(adm, id, 'Texto errado');
    expect((await fatura(id)).situacao, SituacaoFaturaCliente.cancelada);
    expect((await db.select(db.lancamentos).getSingle()).canceladoEm, isNull);
    final outra = await fin.criarFaturaDaCobranca(
      adm,
      l,
      descricao: 'Conserto do motor da piscina',
    );
    expect((await fatura(outra)).saldo, 25000);
    // Cancelar a cobrança cancela a fatura junto.
    await fin.cancelar(adm, l, 'Não foi feito');
    expect((await fatura(outra)).situacao, SituacaoFaturaCliente.cancelada);
  });

  test('cancelar a avulsa cancela a conta a receber dela', () async {
    final id = await avulsa();
    await fin.cancelarFatura(adm, id, 'Desistiu');
    expect((await fatura(id)).situacao, SituacaoFaturaCliente.cancelada);
    expect(
      (await db.select(db.lancamentos).getSingle()).canceladoEm,
      isNotNull,
    );
  });

  test('concilia com o extrato pelo valor final, uma vez só', () async {
    final id = await avulsa();
    final conta = await fin.salvarConta(
      adm,
      nome: 'Itaú',
      tipo: TipoConta.banco,
    );
    await fin.importarExtrato(
      adm,
      conta,
      'a.ofx',
      utf8.encode(
        'OFXHEADER:100\n<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS>\n'
        '<BANKACCTFROM><ACCTID>1</BANKACCTFROM><BANKTRANLIST>\n'
        '<STMTTRN>\n<TRNTYPE>CREDIT\n<DTPOSTED>20261219\n<TRNAMT>180.00\n'
        '<FITID>A1\n<MEMO>PIX RECEBIDO LEO PRADO\n</STMTTRN>\n'
        '</BANKTRANLIST></STMTRS></STMTTRNRS></BANKMSGSRSV1></OFX>',
      ),
    );
    final l = (await fin.quadroConciliacao(adm, dez, jan)).linhas.single;
    expect((l.fatura!.fatura.id, l.segura), (id, true));
    expect(await fin.conciliarFaturasSeguras(adm, dez, jan), 1);
    expect((await fatura(id)).situacao, SituacaoFaturaCliente.paga);
    expect(await caixa(), 18000);
  });

  test('regras: permissão, dados e cobrança parcelada', () async {
    await expectLater(
      () => fin.criarFaturaAvulsa(
        tecnico,
        clienteId: leo,
        descricao: 'x',
        valor: 100,
        vencimento: vence,
      ),
      throwsA(isA<AcessoNegado>()),
    );
    await expectLater(() => avulsa(valor: 0), throwsA(isA<ErroRegra>()));
    final l = await receita(parcelas: 2);
    expect(await fin.cobrancasSemFatura(adm, leo), isEmpty);
    await expectLater(
      () => fin.criarFaturaDaCobranca(adm, l),
      throwsA(isA<ErroRegra>()),
    );
    expect(await db.select(db.faturas).get(), isEmpty);
  });

  test('banco da versão 0.34 ganha a fatura avulsa sem mudar nada', () async {
    final arquivo = sql.sqlite3.openInMemory();
    AquaplinDb abrir() => AquaplinDb(
      NativeDatabase.opened(arquivo, closeUnderlyingOnClose: false),
    );
    final antigo = abrir();
    final a = await criarUsuario(antigo, Perfil.administrador);
    final c = ServicoClientes(antigo, relogio: () => hoje);
    final id = await c.criar(
      a,
      const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo),
    );
    await c.reajustarMensalidade(
      a,
      id,
      valor: 350,
      vigenteDesde: DateTime(2026),
    );
    await ServicoFinanceiro(
      antigo,
      relogio: () => hoje,
    ).gerarMensalidades(a, dez, {id});
    await antigo.close();
    arquivo
      ..execute('ALTER TABLE faturas DROP COLUMN tipo')
      ..execute('PRAGMA user_version = 23');
    List<Object?> tudo(String t) => arquivo.select('SELECT * FROM $t').toList();
    final antes = [tudo('faturas'), tudo('lancamentos'), tudo('baixas')];

    final novo = abrir();
    final f = await novo.select(novo.faturas).getSingle();
    expect(f.tipo, TipoFatura.mensal.codigo);
    await novo.close();
    arquivo.execute('ALTER TABLE faturas DROP COLUMN tipo');
    expect([tudo('faturas'), tudo('lancamentos'), tudo('baixas')], antes);
    arquivo.close();
  });
}
