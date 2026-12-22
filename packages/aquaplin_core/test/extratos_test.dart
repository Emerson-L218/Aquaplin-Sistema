import 'dart:convert';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

const _ofx = '''
OFXHEADER:100
DATA:OFXSGML
VERSION:102
ENCODING:USASCII

<OFX>
<BANKMSGSRSV1><STMTTRNRS><STMTRS>
<CURDEF>BRL
<BANKACCTFROM><BANKID>0341<ACCTID>12345-6<ACCTTYPE>CHECKING</BANKACCTFROM>
<BANKTRANLIST>
<DTSTART>20261201<DTEND>20261231
<STMTTRN>
<TRNTYPE>CREDIT
<DTPOSTED>20261203120000[-03:EST]
<TRNAMT>500.00
<FITID>A001
<MEMO>PIX RECEBIDO ANA SOUZA
</STMTTRN>
<STMTTRN>
<TRNTYPE>DEBIT
<DTPOSTED>20261205
<TRNAMT>-250.00
<FITID>A002
<MEMO>COMPRA CARTAO DEBITO CASA DAS PISCINAS
</STMTTRN>
</BANKTRANLIST>
<LEDGERBAL><BALAMT>5250.00<DTASOF>20261205</LEDGERBAL>
</STMTRS></STMTTRNRS></BANKMSGSRSV1>
</OFX>
''';

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late ServicoFinanceiro fin;
  late String conta;
  var hoje = DateTime(2026, 12, 10, 10);
  final materiais = idCategoriaPadrao(
    TipoLancamento.despesa,
    'Materiais e peças',
  );
  final extras = idCategoriaPadrao(TipoLancamento.receita, 'Serviços extras');
  final tarifas = idCategoriaPadrao(
    TipoLancamento.despesa,
    'Despesas administrativas',
  );

  setUp(() async {
    hoje = DateTime(2026, 12, 10, 10);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    conta = await fin.salvarConta(
      adm,
      nome: 'Itaú',
      tipo: TipoConta.banco,
      numero: '12345-6',
      saldoInicial: 500000,
      saldoInicialEm: DateTime(2026, 12),
    );
  });
  tearDown(() => db.close());

  Future<ExtratoDaConta> dezembro() =>
      fin.extratoDaConta(adm, conta, DateTime(2026, 12), DateTime(2027));

  group('leitura dos arquivos', () {
    test('OFX: data, valor com sinal, código do banco e saldo', () {
      final e = lerExtrato('itau.ofx', utf8.encode(_ofx));
      expect(e.formato, 'OFX');
      expect(e.contaNoArquivo, '12345-6');
      expect(e.linhas, hasLength(2));
      expect(e.linhas[0].valor, 50000);
      expect(e.linhas[0].data, DateTime(2026, 12, 3));
      expect(e.linhas[0].codigoBanco, 'A001');
      expect(e.linhas[1].valor, -25000);
      expect(e.linhas[1].identificacao, 'Débito');
      expect(e.saldoFinal, 525000);
      expect(e.totalEntradas, 50000);
      expect(e.totalSaidas, 25000);
    });

    test('CSV com ponto e vírgula, vírgula decimal e "Saldo anterior"', () {
      const csv =
          'Extrato conta corrente\n'
          'Data;Lançamento;Documento;Valor (R\$);Saldo (R\$)\n'
          '01/12/2026;SALDO ANTERIOR;;;5.000,00\n'
          '03/12/2026;PIX RECEBIDO ANA;123;500,00;5.500,00\n'
          '05/12/2026;COMPRA DEBITO;456;-250,00;5.250,00\n'
          '05/12/2026;SALDO DO DIA;;;5.250,00\n';
      final e = lerExtrato('extrato.csv', latin1.encode(csv));
      expect(e.formato, 'CSV');
      expect(e.linhas.map((l) => l.valor), [50000, -25000]);
      expect(e.saldoInicial, 500000);
      expect(e.saldoFinal, 525000);
      expect(e.linhas.first.identificacao, '123');
    });

    test('CSV com colunas Crédito e Débito e datas do mais novo ao '
        'mais antigo', () {
      const csv =
          'data,descricao,credito,debito,saldo\n'
          '2026-12-05,"Compra, material",,250.00,5250.00\n'
          '2026-12-03,Pix Ana,500.00,,5500.00\n';
      final e = lerExtrato('nubank.csv', utf8.encode(csv));
      expect(e.linhas.map((l) => l.valor), [50000, -25000]);
      expect(e.linhas.last.descricao, 'Compra, material');
      expect(e.saldoFinal, 525000);
    });

    test('arquivo sem movimentações dá uma mensagem clara', () {
      expect(
        () => lerExtrato('x.csv', utf8.encode('nome;idade\nAna;30\n')),
        throwsA(isA<ErroLeituraExtrato>()),
      );
    });
  });

  test('TESTE 6 e 7: entradas e saídas separadas; reimportar não '
      'duplica', () async {
    final previa = await fin.previaExtrato(
      adm,
      conta,
      'itau.ofx',
      utf8.encode(_ofx),
    );
    expect(previa.novas, 2);
    expect(previa.avisoConta, isNull);
    final r = await fin.importarExtrato(
      adm,
      conta,
      'itau.ofx',
      utf8.encode(_ofx),
    );
    expect(r.novas, 2);
    var e = await dezembro();
    expect(e.resumo.entradas, 50000);
    expect(e.resumo.saidas, 25000);
    expect(e.resumo.quantidade, 2);
    expect(e.resumo.naoIdentificadas, 2);
    final entrada = e.linhas.firstWhere((l) => l.entrada);
    final saida = e.linhas.firstWhere((l) => !l.entrada);
    expect(entrada.transacao.valor, 50000);
    expect(saida.transacao.valor, 25000);
    // Saldo pelo saldo final do banco: 5.250,00 no dia 5.
    expect(saida.saldo, 525000);
    expect(entrada.saldo, 550000);
    expect(e.resumo.saldoInicial, 500000);
    expect(e.resumo.saldoFinal, 525000);

    // TESTE 7: o mesmo arquivo de novo é recusado e nada se repete.
    expect(
      () => fin.importarExtrato(adm, conta, 'itau.ofx', utf8.encode(_ofx)),
      throwsA(isA<ErroRegra>()),
    );
    // Outro arquivo com o mesmo período (bytes diferentes) só traz o novo.
    final maior = _ofx.replaceFirst(
      '</BANKTRANLIST>',
      '<STMTTRN><TRNTYPE>FEE<DTPOSTED>20261208<TRNAMT>-12.90<FITID>A003'
          '<MEMO>TARIFA PACOTE</STMTTRN></BANKTRANLIST>',
    );
    final p2 = await fin.previaExtrato(
      adm,
      conta,
      'itau2.ofx',
      utf8.encode(maior),
    );
    expect((p2.novas, p2.repetidas), (1, 2));
    final r2 = await fin.importarExtrato(
      adm,
      conta,
      'itau2.ofx',
      utf8.encode(maior),
    );
    expect((r2.novas, r2.repetidas), (1, 2));
    e = await dezembro();
    expect(e.resumo.quantidade, 3);
  });

  test('mesmo valor sem o nome do cliente não é sugestão segura', () async {
    const ofx = '''
<OFX><BANKMSGSRSV1><STMTTRNRS><STMTRS><BANKTRANLIST>
<STMTTRN><TRNTYPE>CREDIT<DTPOSTED>20261210<TRNAMT>350.00<FITID>S1<MEMO>PIX RECEBIDO JOAO NOGUEIRA</STMTTRN>
</BANKTRANLIST></STMTRS></STMTTRNRS></BANKMSGSRSV1></OFX>
''';
    final cliente = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo),
    );
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Limpeza',
        categoriaId: extras,
        valorTotal: 35000,
        dataOperacao: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 10),
        clienteId: cliente,
      ),
    );
    await fin.importarExtrato(adm, conta, 's.ofx', utf8.encode(ofx));
    final t = (await dezembro()).linhas.single.transacao;
    final c = (await fin.candidatosConciliacao(adm, t.id)).single;
    expect(c.identificado, isFalse);
    expect(c.segura, isFalse);
    expect(
      await fin.conciliarSugestoesSeguras(
        adm,
        conta,
        DateTime(2026, 12),
        DateTime(2027),
      ),
      0,
    );
  });

  test('extratoIdentifica: nome e CPF/CNPJ', () {
    expect(extratoIdentifica('PIX ANA P SOUZA', 'Ana Souza', null), isTrue);
    expect(extratoIdentifica('PIX JOSE SOUZA', 'Ana Souza', null), isFalse);
    expect(
      extratoIdentifica('PIX 123.456.789-09', 'Ana', '12345678909'),
      isTrue,
    );
    expect(
      extratoIdentifica('DOC 9912345678909', 'Ana', '12345678909'),
      isFalse,
    );
  });

  test('só o administrador importa e concilia', () async {
    expect(
      () => fin.previaExtrato(gestor, conta, 'a.ofx', utf8.encode(_ofx)),
      throwsA(isA<AcessoNegado>()),
    );
  });

  test('aviso quando o arquivo é de outra conta', () async {
    final outra = await fin.salvarConta(
      adm,
      nome: 'Bradesco',
      tipo: TipoConta.banco,
      numero: '999-1',
    );
    final p = await fin.previaExtrato(adm, outra, 'a.ofx', utf8.encode(_ofx));
    expect(p.avisoConta, contains('12345-6'));
  });

  test('TESTE 8: despesa lançada antes é encontrada e conciliada, sem '
      'criar outra', () async {
    // Despesa paga no débito (sem dizer a conta) e receita em aberto.
    final desp = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Material Casa das Piscinas',
        categoriaId: materiais,
        classificacao: ClassificacaoDespesa.direto,
        valorTotal: 25000,
        dataOperacao: DateTime(2026, 12, 5),
        pagoEm: DateTime(2026, 12, 5),
      ),
    )).first;
    final rec = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Troca de areia Ana Souza',
        categoriaId: extras,
        valorTotal: 50000,
        dataOperacao: DateTime(2026, 12, 1),
        primeiroVencimento: DateTime(2026, 12, 4),
      ),
    )).first;
    final r = await fin.importarExtrato(
      adm,
      conta,
      'itau.ofx',
      utf8.encode(_ofx),
    );
    expect(r.comSugestao, 2);
    var e = await dezembro();
    expect(e.resumo.pendentes, 2);

    final saida = e.linhas.firstWhere((l) => !l.entrada).transacao;
    final cs = await fin.candidatosConciliacao(adm, saida.id);
    expect(cs, hasLength(1));
    expect(cs.single.tipo, TipoCandidato.baixa);
    expect(cs.single.lancamentoId, desp);
    expect(cs.single.segura, isTrue);

    // Confirmar as seguras de uma vez: as duas são únicas.
    final n = await fin.conciliarSugestoesSeguras(
      adm,
      conta,
      DateTime(2026, 12),
      DateTime(2027),
    );
    expect(n, 2);
    e = await dezembro();
    expect(e.resumo.conciliadas, 2);
    expect(e.linhas.firstWhere((l) => !l.entrada).lancamentoId, desp);

    // Nenhuma despesa nova; a baixa ganhou a conta do extrato.
    expect(await db.select(db.lancamentos).get(), hasLength(2));
    final baixas = await db.select(db.baixas).get();
    expect(baixas, hasLength(2)); // a da despesa + a do recebimento
    expect(baixas.every((b) => b.contaId == conta), isTrue);
    // A receita em aberto ficou recebida no dia do extrato.
    final parc = (await db.select(db.lancamentoParcelas).get()).firstWhere(
      (p) => p.lancamentoId == rec,
    );
    expect(parc.valorPago, 50000);
    expect((await fin.conciliacoesDoLancamento(adm, rec)).single.conta, 'Itaú');

    // Saldo do banco conferido com o do sistema: 5.000 + 500 − 250.
    final saldos = await fin.saldosConferidos(adm);
    expect(saldos.single.saldoBanco, 525000);
    expect(saldos.single.saldoSistema, 525000);
    expect(saldos.single.diferenca, 0);

    // Desfazer guarda o motivo e volta para a conferência.
    await fin.desfazerConciliacao(adm, saida.id, 'Confundi a compra');
    e = await dezembro();
    expect(e.resumo.conciliadas, 1);
    expect(e.resumo.pendentes, 1);
    final desfeita = (await db.select(db.conciliacoes).get()).firstWhere(
      (c) => c.desfeitaEm != null,
    );
    expect(desfeita.motivoDesfazer, 'Confundi a compra');
  });

  test('movimentação não identificada: lançar com a classificação do '
      'administrador, ou marcar sem efeito', () async {
    final maior = _ofx.replaceFirst(
      '</BANKTRANLIST>',
      '<STMTTRN><TRNTYPE>FEE<DTPOSTED>20261208<TRNAMT>-12.90<FITID>A003'
          '<MEMO>TARIFA PACOTE</STMTTRN></BANKTRANLIST>',
    );
    await fin.importarExtrato(adm, conta, 'a.ofx', utf8.encode(maior));
    var e = await dezembro();
    expect(e.resumo.naoIdentificadas, 3);
    final tarifa = e.linhas.firstWhere((l) => l.transacao.valor == 1290);
    expect(
      () => fin.lancarDaTransacao(
        adm,
        tarifa.transacao.id,
        DadosLancamento(
          tipo: TipoLancamento.receita,
          descricao: 'x',
          categoriaId: extras,
          valorTotal: 1,
          dataOperacao: hoje,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    final id = await fin.lancarDaTransacao(
      adm,
      tarifa.transacao.id,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Tarifa do pacote',
        categoriaId: tarifas,
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 0, // o valor vem do extrato
        dataOperacao: hoje,
      ),
    );
    final l = await (db.select(
      db.lancamentos,
    )..where((x) => x.id.equals(id))).getSingle();
    expect(l.valorTotal, 1290);
    expect(l.origem, OrigemLancamento.extrato.codigo);
    expect(l.dataOperacao, DateTime(2026, 12, 8));

    final pix = e.linhas.firstWhere((l) => l.entrada);
    await fin.marcarSemEfeito(adm, pix.transacao.id, 'Transferência minha');
    e = await dezembro();
    expect(e.resumo.conciliadas, 1);
    expect(e.resumo.semEfeito, 1);
    expect(e.resumo.naoIdentificadas, 1);
    final filtradas = await fin.extratoDaConta(
      adm,
      conta,
      DateTime(2026, 12),
      DateTime(2027),
      situacao: SituacaoTransacao.semEfeito,
    );
    expect(filtradas.linhas.single.transacao.observacoes, contains('minha'));
    await fin.voltarParaConferencia(adm, pix.transacao.id);
    e = await dezembro();
    expect(e.resumo.semEfeito, 0);
  });

  test('pagamento de fatura do cartão é sugerido para a saída do '
      'banco', () async {
    final cartao = await fin.salvarCartao(
      adm,
      DadosCartao(
        nome: 'Visa',
        diaFechamento: 1,
        diaVencimento: 10,
        contaPagamentoId: conta,
      ),
    );
    await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Bomba',
        categoriaId: materiais,
        classificacao: ClassificacaoDespesa.investimento,
        valorTotal: 25000,
        dataOperacao: DateTime(2026, 11, 20),
        cartaoId: cartao,
      ),
    );
    final f = (await fin.faturas(adm, cartao)).first;
    await fin.pagarFatura(
      adm,
      f.fatura.id,
      data: DateTime(2026, 12, 5),
      valor: 25000,
      contaId: conta,
    );
    await fin.importarExtrato(adm, conta, 'a.ofx', utf8.encode(_ofx));
    final saida = (await dezembro()).linhas.firstWhere((l) => !l.entrada);
    final cs = await fin.candidatosConciliacao(adm, saida.transacao.id);
    expect(cs.first.tipo, TipoCandidato.fatura);
    await fin.conciliar(adm, saida.transacao.id, cs.first);
    final linha = (await dezembro()).linhas.firstWhere((l) => !l.entrada);
    expect(linha.situacao, SituacaoTransacao.conciliada);
    expect(linha.ligadoA, contains('fatura'));
    // Sem despesa nova.
    expect(await db.select(db.lancamentos).get(), hasLength(1));
  });

  test('TESTE 10: receita de serviço ligada a cliente, OS e extrato', () async {
    final cli = await ServicoClientes(
      db,
    ).criar(adm, const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo));
    final tipo = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    final os = (await ServicoAtendimentos(db).registrar(
      adm,
      cli,
      DadosServico(
        tipoId: tipo,
        natureza: NaturezaServico.extra,
        data: DateTime(2026, 12, 2),
      ),
    )).servicoId;
    final rec = (await fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.receita,
        descricao: 'Troca de areia',
        categoriaId: extras,
        valorTotal: 50000,
        dataOperacao: DateTime(2026, 12, 2),
        clienteId: cli,
        servicoId: os,
      ),
    )).first;
    await fin.importarExtrato(adm, conta, 'a.ofx', utf8.encode(_ofx));
    final entrada = (await dezembro()).linhas.firstWhere((l) => l.entrada);
    final c = (await fin.candidatosConciliacao(
      adm,
      entrada.transacao.id,
    )).single;
    expect(c.lancamentoId, rec);
    expect(c.detalhe, allOf(contains('Ana Souza'), contains('OS 0')));
    await fin.conciliar(adm, entrada.transacao.id, c);
    final l = await (db.select(
      db.lancamentos,
    )..where((x) => x.id.equals(rec))).getSingle();
    expect((l.clienteId, l.servicoId), (cli, os));
    expect(await fin.conciliacoesDoLancamento(adm, rec), hasLength(1));
    expect(
      (await dezembro()).linhas.firstWhere((x) => x.entrada).lancamentoId,
      rec,
    );
  });

  test('banco da versão 0.17 ganha os extratos', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig15_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoFinanceiro(banco)
        .salvarConta(a, nome: 'Banco', tipo: TipoConta.banco);
    for (final t in [
      'conciliacoes',
      'extrato_transacoes',
      'extratos_importados',
    ]) {
      await banco.customStatement('DROP TABLE $t');
    }
    await banco.customStatement('PRAGMA user_version = 14');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final r = await ServicoFinanceiro(banco)
        .importarExtrato(a, c, 'a.ofx', utf8.encode(_ofx));
    expect(r.novas, 2);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
