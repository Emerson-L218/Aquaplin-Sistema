import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late ServicoFinanceiro fin;
  late ServicoClientes clientes;
  late String adm, gestor, ana, bia;
  late DateTime hoje;
  final dez = DateTime(2026, 12), nov = DateTime(2026, 11);

  Future<int> receitas() async => (await db.select(db.baixas).get())
      .where((b) => b.estornadaEm == null)
      .fold<int>(0, (s, b) => s + b.valor);

  Future<FaturaCompleta> fatura(String cliente, [DateTime? mes]) async =>
      (await fin.faturasClientes(
        adm,
        mes: mes ?? dez,
        clienteId: cliente,
      )).last;

  setUp(() async {
    hoje = DateTime(2026, 12, 5, 9);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    clientes = ServicoClientes(db, relogio: () => hoje);
    ana = await clientes.criar(
      adm,
      const DadosCliente(
        nome: 'Ana Souza',
        tipo: TipoCliente.fixo,
        documento: '529.982.247-25',
      ),
    );
    bia = await clientes.criar(
      adm,
      const DadosCliente(nome: 'Bia Lima', tipo: TipoCliente.fixo),
    );
    for (final c in [ana, bia]) {
      await clientes.reajustarMensalidade(
        adm,
        c,
        valor: 350,
        vigenteDesde: DateTime(2026),
      );
    }
  });
  tearDown(() => db.close());

  test('TESTE 1: gerar, ajustar e emitir preserva o valor original', () async {
    expect(await fin.gerarFaturas(gestor, dez, {ana, bia}), hasLength(2));
    // Não duplica o mesmo cliente e mês.
    expect(await fin.gerarFaturas(gestor, dez, {ana, bia}), isEmpty);
    var f = await fatura(ana);
    expect(f.situacao, SituacaoFaturaCliente.rascunho);
    expect(f.fatura.numero, 1);
    expect(f.fatura.vencimento, DateTime(2026, 12, 10));
    // Rascunho não é conta a receber nem receita.
    expect(await db.select(db.lancamentos).get(), isEmpty);

    // Só o administrador ajusta, sempre com justificativa.
    Future<void> ajustar(String quem, int valor, String porque) =>
        fin.ajustarFatura(
          quem,
          f.fatura.id,
          tipo: TipoAjusteFatura.desconto,
          valor: valor,
          justificativa: porque,
        );
    await expectLater(
      () => ajustar(gestor, 3000, 'x'),
      throwsA(isA<AcessoNegado>()),
    );
    await expectLater(() => ajustar(adm, 3000, ' '), throwsA(isA<ErroRegra>()));
    await expectLater(
      () => ajustar(adm, 35000, 'tudo'),
      throwsA(isA<ErroRegra>()),
    );
    await ajustar(adm, 3000, 'Combinado com a cliente');
    f = await fatura(ana);
    expect(f.fatura.valorOriginal, 35000);
    expect(f.ajustes, -3000);
    expect(f.fatura.valorFinal, 32000);

    var d = await fin.detalheFaturaCliente(adm, f.fatura.id);
    final a = d.ajustes.single;
    expect(a.usuario, 'Usuário Administrador');
    expect(a.tipo, TipoAjusteFatura.desconto);
    expect((a.ajuste.valorAnterior, a.ajuste.valorNovo), (35000, 32000));
    expect(a.ajuste.justificativa, 'Combinado com a cliente');
    expect(a.ajuste.criadoEm, hoje);
    expect(
      d.historico.any(
        (h) =>
            h.registro.campo == 'valorFinal' &&
            h.registro.valorAnterior == '35000' &&
            h.registro.valorNovo == '32000' &&
            h.usuario == 'Usuário Administrador',
      ),
      isTrue,
    );
    // A mensalidade do cadastro não muda.
    expect((await clientes.mensalidade(adm, ana)).atual?.valor, 350);

    // Emitir: uma conta a receber pelo valor final, sem receita recebida.
    expect(await fin.emitirFaturas(gestor, [f.fatura.id]), 1);
    expect(await fin.emitirFaturas(gestor, [f.fatura.id]), 0);
    f = await fatura(ana);
    expect(f.situacao, SituacaoFaturaCliente.emitida);
    final l = await db.select(db.lancamentos).getSingle();
    expect(l.valorTotal, 32000);
    expect(await receitas(), 0);
    final r = await fin.resumo(adm, dez);
    expect(r.recebido, 0);
    expect(r.aReceberNoMes, 32000);

    // Ajuste depois de emitida acompanha a conta a receber.
    await fin.ajustarFatura(
      adm,
      f.fatura.id,
      tipo: TipoAjusteFatura.acrescimo,
      valor: 5000,
      justificativa: 'Limpeza extra',
    );
    expect((await db.select(db.lancamentos).getSingle()).valorTotal, 37000);
    expect((await db.select(db.lancamentoParcelas).getSingle()).valor, 37000);
    d = await fin.detalheFaturaCliente(adm, f.fatura.id);
    await fin.desfazerAjusteFatura(adm, d.ajustes.last.ajuste.id, 'Engano');
    d = await fin.detalheFaturaCliente(adm, f.fatura.id);
    expect(d.fatura.valorFinal, 32000);
    expect(d.ajustes.last.desfeito, isTrue);
    expect((await db.select(db.lancamentoParcelas).getSingle()).valor, 32000);

    final resumo = ResumoFaturas(await fin.faturasClientes(adm, mes: dez));
    expect((resumo.emitidas, resumo.rascunhos), (1, 1));
    expect(
      (resumo.faturado, resumo.recebido, resumo.pendente),
      (32000, 0, 32000),
    );
  });

  test('correção informa o novo valor final', () async {
    final id = (await fin.gerarFaturas(adm, dez, {ana})).single;
    await fin.ajustarFatura(
      adm,
      id,
      tipo: TipoAjusteFatura.correcao,
      valor: 36000,
      justificativa: 'Valor novo combinado',
    );
    final d = await fin.detalheFaturaCliente(adm, id);
    expect(d.fatura.valorFinal, 36000);
    expect(d.ajustes.single.ajuste.valor, 1000);
  });

  test(
    'pagamento parcial, quitação, vencida e competência (9.3 e 9.4)',
    () async {
      await fin.gerarMensalidades(adm, nov, {ana});
      var f = await fatura(ana, nov);
      expect(f.situacao, SituacaoFaturaCliente.vencida);
      await fin.ajustarFatura(
        adm,
        f.fatura.id,
        tipo: TipoAjusteFatura.desconto,
        valor: 3000,
        justificativa: 'Desconto',
      );
      await fin.baixar(
        adm,
        f.parcelaId!,
        DadosBaixa(data: DateTime(2026, 12, 2), valor: 20000),
      );
      f = await fatura(ana, nov);
      expect(f.situacao, SituacaoFaturaCliente.parcial);
      expect(f.textoSituacao, 'Parcialmente paga · vencida');
      expect((f.recebido, f.saldo), (20000, 12000));
      expect(
        await fin.faturasClientes(
          adm,
          mes: nov,
          situacao: SituacaoFaturaCliente.vencida,
        ),
        hasLength(1),
      );
      // O valor final não fica abaixo do já recebido.
      await expectLater(
        () => fin.ajustarFatura(
          adm,
          f.fatura.id,
          tipo: TipoAjusteFatura.correcao,
          valor: 19999,
          justificativa: 'x',
        ),
        throwsA(isA<ErroRegra>()),
      );
      await fin.baixar(
        adm,
        f.parcelaId!,
        DadosBaixa(data: DateTime(2026, 12, 4), valor: 12000),
      );
      f = await fatura(ana, nov);
      expect(f.situacao, SituacaoFaturaCliente.paga);
      expect(f.saldo, 0);
      // Continua de novembro; o dinheiro é de dezembro, uma vez só.
      expect(f.fatura.competencia, nov);
      expect((await fin.resumo(adm, nov)).recebido, 0);
      expect((await fin.resumo(adm, dez)).recebido, 32000);
      expect(await receitas(), 32000);
    },
  );

  test('desconto igual ao que falta quita a fatura', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    var f = await fatura(ana);
    await fin.baixar(adm, f.parcelaId!, DadosBaixa(data: hoje, valor: 32000));
    await fin.ajustarFatura(
      adm,
      f.fatura.id,
      tipo: TipoAjusteFatura.abatimento,
      valor: 3000,
      justificativa: 'Falta de visita',
    );
    f = await fatura(ana);
    expect(f.situacao, SituacaoFaturaCliente.paga);
  });

  test('cancelar libera o mês e não deixa conta a receber', () async {
    await fin.gerarMensalidades(adm, dez, {ana});
    final f = await fatura(ana);
    await expectLater(
      () => fin.cancelarFatura(gestor, f.fatura.id, 'x'),
      throwsA(isA<AcessoNegado>()),
    );
    // Pelo lançamento ou pela fatura, os dois ficam cancelados.
    await fin.cancelar(adm, f.fatura.lancamentoId!, 'Cliente viajou');
    expect((await fatura(ana)).situacao, SituacaoFaturaCliente.cancelada);
    final p = (await fin.previaMensalidades(
      adm,
      dez,
    )).singleWhere((x) => x.cliente.id == ana);
    expect((p.jaGerada, p.canceladaAntes), (false, true));
    // Gera outra; a antiga continua guardada.
    expect(await fin.gerarMensalidades(adm, dez, {ana}), 1);
    final todas = await fin.faturasClientes(adm, mes: dez, clienteId: ana);
    expect(todas.map((x) => x.situacao), [
      SituacaoFaturaCliente.cancelada,
      SituacaoFaturaCliente.emitida,
    ]);
    expect(await db.select(db.lancamentos).get(), hasLength(2));
    expect((await fin.resumo(adm, dez)).aReceberNoMes, 35000);
  });

  test('vencimento, descrição e proteção do mês e do cliente', () async {
    await fin.gerarMensalidades(adm, nov, {ana});
    final f = await fatura(ana, nov);
    await fin.alterarFatura(
      adm,
      f.fatura.id,
      descricao: 'Limpeza semanal e produtos',
      vencimento: DateTime(2026, 12, 20),
    );
    expect(
      (await db.select(db.lancamentoParcelas).getSingle()).vencimento,
      DateTime(2026, 12, 20),
    );
    // Pelo lançamento, a fatura acompanha.
    await fin.alterarVencimento(adm, f.parcelaId!, DateTime(2026, 12, 22));
    expect((await fatura(ana, nov)).fatura.vencimento, DateTime(2026, 12, 22));
    // A próxima já vem com a descrição usada.
    await fin.gerarFaturas(adm, dez, {ana});
    expect((await fatura(ana)).fatura.descricao, 'Limpeza semanal e produtos');

    final l = await db.select(db.lancamentos).getSingle();
    await expectLater(
      () => fin.alterar(
        adm,
        l.id,
        AlteracaoLancamento(
          descricao: l.descricao,
          categoriaId: l.categoriaId,
          competencia: dez,
          clienteId: l.clienteId,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('banco da versão 0.31 ganha as faturas sem mudar nada', () async {
    final arquivo = sql.sqlite3.openInMemory();
    final antigo = AquaplinDb(
      NativeDatabase.opened(arquivo, closeUnderlyingOnClose: false),
    );
    final a = await criarUsuario(antigo, Perfil.administrador);
    final c = ServicoClientes(antigo, relogio: () => hoje);
    final f = ServicoFinanceiro(antigo, relogio: () => hoje);
    final ids = <String>[];
    for (final n in ['Um', 'Dois']) {
      final id = await c.criar(
        a,
        DadosCliente(nome: n, tipo: TipoCliente.fixo),
      );
      await c.reajustarMensalidade(
        a,
        id,
        valor: 200,
        vigenteDesde: DateTime(2026),
      );
      ids.add(id);
    }
    await f.gerarMensalidades(a, dez, ids.toSet());
    final fs = await f.faturasClientes(a, mes: dez);
    await f.baixar(a, fs.first.parcelaId!, DadosBaixa(data: hoje, valor: 5000));
    await f.cancelar(a, fs.last.fatura.lancamentoId!, 'Teste');
    await antigo.close();

    List<Object?> tudo(String t) =>
        arquivo.select('SELECT * FROM $t ORDER BY id').rows.toList();
    // Volta ao formato da 0.31.
    arquivo.execute('PRAGMA foreign_keys = OFF');
    arquivo.execute('DROP TABLE fatura_ajustes');
    arquivo.execute('DROP TABLE faturas');
    arquivo.execute("DELETE FROM sequencias WHERE nome = 'faturas'");
    arquivo.execute('PRAGMA user_version = 21');
    const tabelas = [
      'lancamentos',
      'lancamento_parcelas',
      'baixas',
      'clientes',
    ];
    final antes = {for (final t in tabelas) t: tudo(t)};

    final novo = AquaplinDb(
      NativeDatabase.opened(arquivo, closeUnderlyingOnClose: false),
    );
    final f2 = ServicoFinanceiro(novo, relogio: () => hoje);
    final r = await f2.faturasClientes(a, mes: dez);
    expect(r, hasLength(2));
    final parcial = r.singleWhere((x) => x.recebido > 0);
    expect(parcial.situacao, SituacaoFaturaCliente.parcial);
    expect(parcial.fatura.valorOriginal, 20000);
    expect(parcial.saldo, 15000);
    expect(
      r.where((x) => x.situacao == SituacaoFaturaCliente.cancelada),
      hasLength(1),
    );
    for (final t in tabelas) {
      expect(tudo(t), antes[t], reason: t);
    }
    // Não gera de novo quem já tinha; o cancelado pode ganhar outra.
    expect(await f2.gerarMensalidades(a, dez, ids.toSet()), 1);
    expect((await f2.faturasClientes(a, mes: dez)).last.fatura.numero, 3);
    await novo.close();
    arquivo.close();
  });
}
