import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late DateTime agora;
  late ServicoEstoque estoque;
  late String cliente;
  late String cloro;
  late String algicida;

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    agora = DateTime(2026, 1, 10, 9);
    estoque = ServicoEstoque(db, relogio: () => agora);
    cliente = await ServicoClientes(
      db,
    ).criar(gestor, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
    final produtos = ServicoProdutos(db);
    cloro = await produtos.cadastrarManual(
      adm,
      const DadosProduto(marca: 'Marca', categoria: 'Cloro', nome: 'Cloro'),
    );
    algicida = await produtos.cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'Marca',
        categoria: 'Algicida',
        nome: 'Algicida',
        unidade: 'L',
      ),
    );
  });
  tearDown(() => db.close());

  Future<double> saldo(String produto) => estoque.saldo(adm, cliente, produto);

  test(
    '2 kg + 10 kg = 12 kg: a compra soma e preserva o lote anterior',
    () async {
      await estoque.registrarEstoqueInicial(
        adm,
        cliente,
        cloro,
        2,
        unidade: 'kg',
      );
      expect(await saldo(cloro), 2);

      agora = DateTime(2026, 2, 1, 9);
      final compraId = await estoque.registrarCompra(
        gestor,
        cliente,
        DadosCompra(
          data: agora,
          fornecedor: 'Loja',
          itens: [
            ItemCompraDados(
              produtoId: cloro,
              quantidade: 10,
              valorUnitario: 25,
            ),
          ],
        ),
      );
      expect(await saldo(cloro), 12);

      final lotes = await estoque.lotes(adm, cliente, cloro);
      expect(lotes, hasLength(2));
      expect(lotes.last.lote.quantidadeInicial, 2); // o lote anterior não muda
      expect(lotes.last.restante, 2);
      expect(lotes.first.lote.origem, 'COMPRA');

      final compras = await estoque.compras(adm, cliente);
      expect(compras.single.compra.id, compraId);
      final item = compras.single.itens.single;
      expect(item.item.saldoAnterior, 2);
      expect(item.item.saldoApos, 12);
      expect(item.item.unidade, 'kg');
      expect(compras.single.compra.valorTotal, 250);

      final linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
      expect(linha.estoqueInicial, 2);
      expect(linha.comprado, 10);
      expect(linha.atual, 12);
      expect(linha.ultimaCompra, DateTime(2026, 2, 1, 9));
      expect(linha.unidade, 'kg');
    },
  );

  test(
    'FIFO: o lote mais antigo sai primeiro e a duração é calculada',
    () async {
      await estoque.registrarEstoqueInicial(
        adm,
        cliente,
        cloro,
        2,
        unidade: 'kg',
        data: DateTime(2026, 1, 1),
      );
      await estoque.registrarCompra(
        adm,
        cliente,
        DadosCompra(
          data: DateTime(2026, 1, 5),
          itens: [ItemCompraDados(produtoId: cloro, quantidade: 10)],
        ),
      );
      final r = await estoque.registrarSaida(
        tecnico,
        cliente,
        cloro,
        MotivoMovimentacao.aplicacao,
        3,
        data: DateTime(2026, 3, 16),
      );
      expect(r.alocado, 3);
      expect(r.gerouPendencia, isFalse);
      expect(await saldo(cloro), 9);

      final lotes = await estoque.lotes(adm, cliente, cloro);
      final inicial = lotes.firstWhere(
        (l) => l.lote.origem == 'ESTOQUE_INICIAL',
      );
      final compra = lotes.firstWhere((l) => l.lote.origem == 'COMPRA');
      expect(inicial.restante, 0);
      expect(compra.restante, 9);
      // 01/01 a 16/03 = 74 dias ≈ 2,4 meses.
      expect(inicial.duracaoDias, 74);
      expect(inicial.textoDuracao, 'Este produto durou 2,4 meses.');
      expect(compra.textoDuracao, 'Duração ainda não determinada');

      final compras = await estoque.compras(adm, cliente);
      expect(
        compras.single.itens.single.lote!.textoDuracao,
        'Duração ainda não determinada',
      );
    },
  );

  test('FIFO respeita a validade: o que vence antes sai primeiro', () async {
    await estoque.registrarCompra(
      adm,
      cliente,
      DadosCompra(
        data: DateTime(2026, 1, 1),
        itens: [
          ItemCompraDados(
            produtoId: cloro,
            quantidade: 5,
            unidade: 'kg',
            validade: DateTime(2027, 6, 1),
          ),
        ],
      ),
    );
    await estoque.registrarCompra(
      adm,
      cliente,
      DadosCompra(
        data: DateTime(2026, 1, 2),
        itens: [
          ItemCompraDados(
            produtoId: cloro,
            quantidade: 5,
            validade: DateTime(2026, 3, 1),
          ),
        ],
      ),
    );
    await estoque.registrarSaida(
      adm,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      2,
      data: DateTime(2026, 1, 9),
    );
    final lotes = await estoque.lotes(adm, cliente, cloro);
    final venceAntes = lotes.firstWhere(
      (l) => l.lote.validade == DateTime(2026, 3, 1),
    );
    expect(venceAntes.restante, 3);
    final linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
    expect(linha.proximaValidade, DateTime(2026, 3, 1));
  });

  test(
    'FIFO: lote antigo sem validade sai antes de um novo com validade',
    () async {
      await estoque.registrarEstoqueInicial(
        adm,
        cliente,
        cloro,
        2,
        unidade: 'kg',
        data: DateTime(2026, 1, 1),
      );
      await estoque.registrarCompra(
        adm,
        cliente,
        DadosCompra(
          data: DateTime(2026, 1, 5),
          itens: [
            ItemCompraDados(
              produtoId: cloro,
              quantidade: 10,
              validade: DateTime(2027, 1, 1),
            ),
          ],
        ),
      );
      await estoque.registrarSaida(
        adm,
        cliente,
        cloro,
        MotivoMovimentacao.aplicacao,
        2.5,
        data: DateTime(2026, 2, 1),
      );
      final lotes = await estoque.lotes(adm, cliente, cloro);
      expect(
        lotes.firstWhere((l) => l.lote.origem == 'ESTOQUE_INICIAL').restante,
        0,
      );
      expect(lotes.firstWhere((l) => l.lote.origem == 'COMPRA').restante, 9.5);
    },
  );

  test('saída maior que o saldo não fica negativa: vira pendência', () async {
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      1,
      unidade: 'kg',
    );
    final r = await estoque.registrarSaida(
      tecnico,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      3,
    );
    expect(r.alocado, 1);
    expect(r.excedente, 2);
    expect(r.gerouPendencia, isTrue);
    expect(await saldo(cloro), 0);
    expect(await estoque.contarPendenciasAbertas(adm), 1);

    // A aplicação fica registrada inteira.
    final movs = await estoque.movimentacoes(adm, cliente, produtoId: cloro);
    expect(
      movs
          .firstWhere((m) => m.motivo == MotivoMovimentacao.aplicacao)
          .movimentacao
          .quantidade,
      3,
    );
    final linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
    expect(linha.situacao, SituacaoEstoque.pendencia);
    expect(linha.atual, 0);

    // Técnico não resolve pendência.
    final pend = (await estoque.pendencias(adm)).single;
    expect(pend.clienteNome, 'João');
    expect(
      () => estoque.resolverPendencia(
        tecnico,
        pend.pendencia.id,
        ResolucaoPendencia.aceita,
      ),
      throwsA(isA<AcessoNegado>()),
    );

    await estoque.resolverPendencia(
      adm,
      pend.pendencia.id,
      ResolucaoPendencia.entradaNaoLancada,
    );
    expect(await saldo(cloro), 0);
    expect(await estoque.contarPendenciasAbertas(adm), 0);
    final lotes = await estoque.lotes(adm, cliente, cloro);
    final ajuste = lotes.firstWhere((l) => l.lote.origem == 'AJUSTE');
    expect(ajuste.lote.quantidadeInicial, 2);
    expect(ajuste.restante, 0);
    final resolvida = (await estoque.pendencias(
      adm,
      somenteAbertas: false,
    )).single;
    expect(resolvida.resolucao, ResolucaoPendencia.entradaNaoLancada);
  });

  test('corrigir a quantidade estorna e lança de novo', () async {
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      4,
      unidade: 'kg',
    );
    await estoque.registrarSaida(
      tecnico,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      5,
    );
    final pend = (await estoque.pendencias(adm)).single;
    await estoque.resolverPendencia(
      adm,
      pend.pendencia.id,
      ResolucaoPendencia.quantidadeCorrigida,
      novaQuantidade: 3,
    );
    expect(await saldo(cloro), 1);
    expect(await estoque.contarPendenciasAbertas(adm), 0);
    final movs = await estoque.movimentacoes(adm, cliente, produtoId: cloro);
    final original = movs.firstWhere((m) => m.movimentacao.quantidade == 5);
    final nova = movs.firstWhere((m) => m.movimentacao.quantidade == 3);
    expect(original.estornada, isTrue);
    expect(nova.movimentacao.corrigeId, original.movimentacao.id);
    expect(nova.alocado, 3);
  });

  test('o mesmo ID de movimentação não desconta duas vezes', () async {
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      10,
      unidade: 'kg',
    );
    final id = novoId();
    for (var i = 0; i < 5; i++) {
      final r = await estoque.registrarSaida(
        tecnico,
        cliente,
        cloro,
        MotivoMovimentacao.aplicacao,
        2,
        id: id,
      );
      expect(r.movimentacaoId, id);
      expect(r.alocado, 2);
    }
    expect(await saldo(cloro), 8);
    expect(await db.movimentacoesEstoque.count().getSingle(), 2);
  });

  test(
    'permissões: técnico aplica, gestor compra, ajustes só o admin',
    () async {
      expect(
        () => estoque.registrarCompra(
          tecnico,
          cliente,
          DadosCompra(
            data: agora,
            itens: [ItemCompraDados(produtoId: algicida, quantidade: 1)],
          ),
        ),
        throwsA(isA<AcessoNegado>()),
      );
      await estoque.registrarCompra(
        gestor,
        cliente,
        DadosCompra(
          data: agora,
          itens: [
            ItemCompraDados(
              produtoId: algicida,
              quantidade: 5,
              valorUnitario: 30,
            ),
          ],
        ),
      );
      await estoque.registrarSaida(
        tecnico,
        cliente,
        algicida,
        MotivoMovimentacao.aplicacao,
        1,
      );
      expect(
        () => estoque.registrarSaida(
          gestor,
          cliente,
          algicida,
          MotivoMovimentacao.perda,
          1,
        ),
        throwsA(isA<AcessoNegado>()),
      );
      expect(
        () => estoque.registrarEntrada(
          gestor,
          cliente,
          algicida,
          MotivoMovimentacao.ajustePositivo,
          1,
        ),
        throwsA(isA<AcessoNegado>()),
      );
      // Valores de compra ficam ocultos para o técnico.
      final doTecnico = await estoque.compras(tecnico, cliente);
      expect(doTecnico.single.compra.valorTotal, isNull);
      expect(doTecnico.single.itens.single.item.valorUnitario, isNull);
      expect(
        (await estoque.compras(gestor, cliente)).single.compra.valorTotal,
        150,
      );
    },
  );

  test('primeira entrada sem unidade: só o administrador define', () async {
    expect(
      () => estoque.registrarEstoqueInicial(gestor, cliente, cloro, 1),
      throwsA(
        isA<ErroRegra>().having(
          (e) => e.mensagem,
          'mensagem',
          contains('unidade'),
        ),
      ),
    );
    expect(
      () => estoque.registrarEstoqueInicial(
        gestor,
        cliente,
        cloro,
        1,
        unidade: 'kg',
      ),
      throwsA(
        isA<ErroRegra>().having(
          (e) => e.mensagem,
          'mensagem',
          contains('administrador'),
        ),
      ),
    );
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      1,
      unidade: 'kg',
    );
    await estoque.registrarEstoqueInicial(gestor, cliente, cloro, 1);
    expect(await saldo(cloro), 2);
  });

  test('média mensal, saldo em meses e situação do estoque', () async {
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      algicida,
      10,
      data: DateTime(2026, 1, 1),
    );
    await estoque.registrarSaida(
      adm,
      cliente,
      algicida,
      MotivoMovimentacao.aplicacao,
      1,
      data: DateTime(2026, 1, 5),
    );
    // Menos de 4 semanas de histórico: sem média (nada inventado).
    var linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
    expect(linha.consumoMedioMensal, isNull);
    expect(linha.saldoEmMeses, isNull);
    expect(linha.consumidoMes, 1);
    expect(linha.situacao, SituacaoEstoque.normal);

    for (final d in [DateTime(2026, 2, 5), DateTime(2026, 3, 5)]) {
      await estoque.registrarSaida(
        adm,
        cliente,
        algicida,
        MotivoMovimentacao.aplicacao,
        2,
        data: d,
      );
    }
    agora = DateTime(2026, 4, 1, 9); // 90 dias ≈ 2,96 meses
    linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
    expect(linha.atual, 5);
    expect(linha.consumidoMes, 0);
    expect(linha.consumoMedioMensal, closeTo(5 / (90 / diasPorMes), 0.001));
    expect(linha.saldoEmMeses, closeTo(2.96, 0.01));

    await estoque.definirItem(adm, cliente, algicida, estoqueMinimo: 6);
    linha = (await estoque.estoqueDoCliente(adm, cliente)).single;
    expect(linha.situacao, SituacaoEstoque.abaixoMinimo);
  });

  test('estorno: entrada usada não pode ser estornada; livre pode', () async {
    final entrada = await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      3,
      unidade: 'kg',
    );
    final outra = await estoque.registrarEntrada(
      adm,
      cliente,
      cloro,
      MotivoMovimentacao.reposicao,
      4,
    );
    await estoque.registrarSaida(
      adm,
      cliente,
      cloro,
      MotivoMovimentacao.aplicacao,
      1,
    );
    expect(
      () => estoque.estornar(adm, entrada, 'erro'),
      throwsA(isA<ErroRegra>()),
    );
    await estoque.estornar(adm, outra, 'lançado no cliente errado');
    expect(await saldo(cloro), 2);
    final movs = await estoque.movimentacoes(adm, cliente, produtoId: cloro);
    expect(movs.where((m) => m.estornada), hasLength(1));
    expect(
      () => estoque.estornar(adm, outra, 'de novo'),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('cliente arquivado não recebe lançamentos', () async {
    await ServicoClientes(db).arquivar(adm, cliente);
    expect(
      () => estoque.registrarEstoqueInicial(adm, cliente, algicida, 1),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('banco da Entrega 6 ganha as tabelas de estoque', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Antigo', tipo: TipoCliente.fixo));
    final prod = await ServicoProdutos(banco).cadastrarManual(
      a,
      const DadosProduto(marca: 'M', categoria: 'C', nome: 'P', unidade: 'kg'),
    );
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
    await banco.customStatement('PRAGMA user_version = 5');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final s = ServicoEstoque(banco);
    await s.registrarEstoqueInicial(a, c, prod, 2);
    expect(await s.saldo(a, c, prod), 2);
    expect(await banco.produtos.count().getSingle(), 1);
  });
}
