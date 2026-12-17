import 'dart:convert';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

/// NF-e de exemplo (só os campos que o sistema lê).
const nfeTeste = '''<?xml version="1.0" encoding="UTF-8"?>
<nfeProc xmlns="http://www.portalfiscal.inf.br/nfe" versao="4.00">
<NFe><infNFe Id="NFe35261211222333000181550010000012341000012345" versao="4.00">
<ide><nNF>1234</nNF><dhEmi>2026-12-05T10:30:00-03:00</dhEmi></ide>
<emit><CNPJ>11222333000181</CNPJ><xNome>DISTRIBUIDORA AGUA LIMPA LTDA</xNome><xFant>Água Limpa</xFant></emit>
<det nItem="1"><prod><cProd>CL10</cProd><cEAN>SEM GTIN</cEAN><xProd>CLORO GRANULADO HIDROAZUL 10KG</xProd><uCom>BD</uCom><qCom>2.0000</qCom><vUnCom>250.00</vUnCom><vProd>500.00</vProd></prod></det>
<det nItem="2"><prod><cProd>AL1</cProd><cEAN>7890000000017</cEAN><xProd>ALGICIDA MANUTENCAO 1L</xProd><uCom>UN</uCom><qCom>5</qCom><vUnCom>30.00</vUnCom><vProd>150.00</vProd></prod></det>
<total><ICMSTot><vProd>650.00</vProd><vFrete>20.00</vFrete><vNF>670.00</vNF></ICMSTot></total>
<cobr><dup><nDup>001</nDup><dVenc>2027-01-05</dVenc><vDup>335.00</vDup></dup><dup><nDup>002</nDup><dVenc>2027-02-05</dVenc><vDup>335.00</vDup></dup></cobr>
</infNFe></NFe></nfeProc>''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late ServicoFinanceiro fin;
  late ServicoEstoque estoque;
  late String cliente;
  late String cloro;
  late String algicida;
  late String limpeza;
  final hoje = DateTime(2026, 12, 10, 10);
  final quimicos = idCategoriaPadrao(
    TipoLancamento.despesa,
    'Produtos químicos',
  );

  Future<String> os({DateTime? data}) async =>
      (await ServicoAtendimentos(db).registrar(
        adm,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.rotina,
          data: data ?? DateTime(2026, 12, 8),
        ),
      )).servicoId;

  Future<LancamentoRow> lancamento(String id) =>
      (db.select(db.lancamentos)..where((l) => l.id.equals(id))).getSingle();

  Future<BaixaRow> baixaDe(String lancamentoId) async {
    final parcela = await (db.select(
      db.lancamentoParcelas,
    )..where((p) => p.lancamentoId.equals(lancamentoId))).getSingle();
    return (db.select(
      db.baixas,
    )..where((b) => b.parcelaId.equals(parcela.id))).getSingle();
  }

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    fin = ServicoFinanceiro(db, relogio: () => hoje);
    estoque = ServicoEstoque(db, relogio: () => hoje);
    cliente = await ServicoClientes(
      db,
    ).criar(adm, const DadosCliente(nome: 'Ana Souza', tipo: TipoCliente.fixo));
    final produtos = ServicoProdutos(db);
    cloro = await produtos.cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'Hidroazul',
        categoria: 'Cloro',
        nome: 'Cloro granulado',
        unidade: 'kg',
      ),
    );
    algicida = await produtos.cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'Genco',
        categoria: 'Algicida',
        nome: 'Algicida manutenção',
        unidade: 'L',
      ),
    );
    limpeza = (await ServicoAtendimentos(db).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
  });
  tearDown(() => db.close());

  Future<String> comprar20kg({int valorKg = 2500, DateTime? data}) =>
      fin.registrarCompraEmpresa(
        gestor,
        DadosCompraEmpresa(
          data: data ?? DateTime(2026, 12, 1),
          itens: [
            ItemCompraEmpresa(
              produtoId: cloro,
              quantidade: 20,
              valorUnitario: valorKg,
            ),
          ],
          pagoEm: data ?? DateTime(2026, 12, 1),
        ),
      );

  group('compra de fornecedor', () {
    test('exemplo do pedido: 20 kg comprados, 5 kg para o cliente', () async {
      final compra = await comprar20kg();
      final detalhe = await fin.compraEmpresa(gestor, compra);
      // Uma despesa só, de origem Compra, custo direto, já paga.
      final l = detalhe.lancamento!;
      expect(l.valorTotal, 50000);
      expect(l.origem, OrigemLancamento.compra.codigo);
      expect(l.origemId, compra);
      expect(l.categoriaId, quimicos);
      expect(l.classificacao, ClassificacaoDespesa.direto.codigo);
      expect(await fin.saldoEmpresa(gestor, cloro), 20);

      await fin.transferirParaCliente(
        gestor,
        produtoId: cloro,
        clienteId: cliente,
        quantidade: 5,
      );
      expect(await fin.saldoEmpresa(gestor, cloro), 15);
      expect(await estoque.saldo(adm, cliente, cloro), 5);
      final linha = (await estoque.estoqueDoCliente(
        adm,
        cliente,
      )).firstWhere((x) => x.produto.id == cloro);
      expect(linha.outrasEntradas, 5);
      // A transferência não é despesa nova.
      expect(
        await db.lancamentos.count().getSingle(),
        1,
        reason: 'só a despesa da compra',
      );
      final movs = await fin.movimentacoesEmpresa(gestor, produtoId: cloro);
      expect(movs.first.motivo, MotivoEmpresa.transferenciaCliente);
      expect(movs.first.cliente, 'Ana Souza');
      expect(movs.first.mov.custoUnitario, 2500);
    });

    test('custo médio ponderado e saldo nunca negativo', () async {
      await comprar20kg(valorKg: 2000); // 20 kg a R$ 20
      await comprar20kg(valorKg: 3000, data: DateTime(2026, 12, 3)); // R$ 30
      final linha = (await fin.estoqueEmpresa(gestor)).single;
      expect(linha.saldo, 40);
      expect(linha.custoMedio, 2500);
      expect(linha.valorEmEstoque, 100000);
      expect(linha.ultimaCompra, DateTime(2026, 12, 3));
      await expectLater(
        fin.transferirParaCliente(
          gestor,
          produtoId: cloro,
          clienteId: cliente,
          quantidade: 41,
        ),
        throwsA(
          isA<ErroRegra>().having(
            (e) => e.mensagem,
            'mensagem',
            contains('o saldo é 40 kg'),
          ),
        ),
      );
      expect(await estoque.saldo(adm, cliente, cloro), 0);
      await fin.ajustarEstoqueEmpresa(
        gestor,
        produtoId: cloro,
        quantidade: -2,
        perda: true,
        justificativa: 'Saco rasgou',
      );
      expect(await fin.saldoEmpresa(gestor, cloro), 38);
      expect((await fin.estoqueEmpresa(gestor)).single.custoMedio, 2500);
      await expectLater(
        fin.ajustarEstoqueEmpresa(
          gestor,
          produtoId: cloro,
          quantidade: 1,
          justificativa: ' ',
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('técnico não mexe no estoque da empresa', () async {
      await expectLater(
        fin.estoqueEmpresa(tecnico),
        throwsA(isA<AcessoNegado>()),
      );
      await expectLater(
        fin.registrarCompraEmpresa(
          tecnico,
          DadosCompraEmpresa(
            data: DateTime(2026, 12, 1),
            itens: [
              ItemCompraEmpresa(
                produtoId: cloro,
                quantidade: 1,
                valorUnitario: 100,
              ),
            ],
          ),
        ),
        throwsA(isA<AcessoNegado>()),
      );
    });

    test(
      'compra parcelada em boletos e com total diferente dos itens',
      () async {
        final compra = await fin.registrarCompraEmpresa(
          gestor,
          DadosCompraEmpresa(
            data: DateTime(2026, 12, 5),
            itens: [
              ItemCompraEmpresa(
                produtoId: algicida,
                quantidade: 5,
                valorUnitario: 3000,
              ),
            ],
            valorTotal: 16000, // com frete
            parcelas: 2,
            vencimentos: [DateTime(2027, 1, 5), DateTime(2027, 2, 5)],
          ),
        );
        final l = (await fin.compraEmpresa(gestor, compra)).lancamento!;
        expect(l.valorTotal, 16000);
        final parcelas = await (db.select(
          db.lancamentoParcelas,
        )..where((p) => p.lancamentoId.equals(l.id))).get();
        expect(parcelas.map((p) => p.vencimento), [
          DateTime(2027, 1, 5),
          DateTime(2027, 2, 5),
        ]);
        expect(parcelas.every((p) => p.valorPago == 0), isTrue);
      },
    );

    test('cancelar a compra cancela a despesa e tira do estoque', () async {
      final compra = await comprar20kg();
      await fin.transferirParaCliente(
        gestor,
        produtoId: cloro,
        clienteId: cliente,
        quantidade: 5,
      );
      // Tem pagamento: primeiro estorna; e faltam 5 kg no depósito.
      final l = (await fin.compraEmpresa(gestor, compra)).lancamento!;
      await expectLater(
        fin.cancelarCompraEmpresa(adm, compra, 'Lançada errada'),
        throwsA(isA<ErroRegra>()),
      );
      final baixa = await baixaDe(l.id);
      await fin.estornarBaixa(adm, baixa.id, 'Lançada errada');
      await expectLater(
        fin.cancelarCompraEmpresa(adm, compra, 'Lançada errada'),
        throwsA(
          isA<ErroRegra>().having(
            (e) => e.mensagem,
            'mensagem',
            contains('o saldo é 15 kg'),
          ),
        ),
      );
      await fin.ajustarEstoqueEmpresa(
        gestor,
        produtoId: cloro,
        quantidade: 5,
        justificativa: 'Cliente devolveu',
      );
      await fin.cancelarCompraEmpresa(adm, compra, 'Lançada errada');
      expect(await fin.saldoEmpresa(gestor, cloro), 0);
      expect((await lancamento(l.id)).canceladoEm, isNotNull);
      expect((await fin.compraEmpresa(gestor, compra)).cancelada, isTrue);
    });
  });

  group('nota fiscal (XML)', () {
    test('lê a NF-e: chave, fornecedor, itens, total e boletos', () {
      final n = lerNfe(utf8.encode(nfeTeste));
      expect(n.chave, '35261211222333000181550010000012341000012345');
      expect(n.numero, '1234');
      expect(n.emissao, DateTime(2026, 12, 5));
      expect(n.emitenteNome, 'Água Limpa');
      expect(n.emitenteDocumento, '11222333000181');
      expect(n.itens, hasLength(2));
      expect(n.itens.first.descricao, 'CLORO GRANULADO HIDROAZUL 10KG');
      expect(n.itens.first.quantidade, 2);
      expect(n.itens.first.unidade, 'BD');
      expect(n.itens.first.valorUnitario, 25000);
      expect(n.itens.first.ean, isNull);
      expect(n.itens.last.ean, '7890000000017');
      expect(n.valorTotal, 67000);
      expect(n.duplicatas.map((d) => d.valor), [33500, 33500]);
      expect(
        () => lerNfe(utf8.encode('<html></html>')),
        throwsA(isA<ErroLeituraNfe>()),
      );
    });

    test(
      'prévia sugere o produto, cria o fornecedor e não repete a nota',
      () async {
        final previa = await fin.previaNfe(gestor, utf8.encode(nfeTeste));
        expect(previa.fornecedor, isNull);
        expect(previa.compraExistente, isNull);
        // Pelo nome parecido.
        expect(previa.produtosSugeridos.first?.produtoId, cloro);
        expect(previa.produtosSugeridos.first?.peloHistorico, isFalse);
        expect(previa.produtosSugeridos.last?.produtoId, algicida);

        final fornecedor = await fin.fornecedorDaNota(gestor, previa.nota);
        final nota = previa.nota;
        await fin.registrarCompraEmpresa(
          gestor,
          DadosCompraEmpresa(
            data: nota.emissao!,
            fornecedorId: fornecedor,
            numeroNota: nota.numero,
            chaveNfe: nota.chave,
            valorTotal: nota.valorTotal,
            parcelas: nota.duplicatas.length,
            vencimentos: [for (final d in nota.duplicatas) d.vencimento],
            itens: [
              // 2 baldes de 10 kg = 20 kg; R$ 250 o balde = R$ 25 o kg.
              ItemCompraEmpresa(
                produtoId: cloro,
                quantidade: 20,
                valorUnitario: 2500,
                descricaoNota: nota.itens.first.descricao,
              ),
              ItemCompraEmpresa(
                produtoId: algicida,
                quantidade: 5,
                valorUnitario: 3000,
                descricaoNota: nota.itens.last.descricao,
              ),
            ],
          ),
        );
        final l = (await fin.comprasEmpresa(gestor)).single;
        expect(l.fornecedor, 'Água Limpa');
        expect(l.lancamento!.descricao, contains('NF 1234'));
        expect(l.lancamento!.fornecedorId, fornecedor);

        final deNovo = await fin.previaNfe(gestor, utf8.encode(nfeTeste));
        expect(deNovo.fornecedor?.id, fornecedor);
        expect(deNovo.compraExistente, isNotNull);
        expect(deNovo.produtosSugeridos.first?.peloHistorico, isTrue);
        expect(await fin.fornecedorDaNota(gestor, nota), fornecedor);
        await expectLater(
          fin.registrarCompraEmpresa(
            gestor,
            DadosCompraEmpresa(
              data: nota.emissao!,
              chaveNfe: nota.chave,
              itens: [
                ItemCompraEmpresa(
                  produtoId: cloro,
                  quantidade: 1,
                  valorUnitario: 100,
                ),
              ],
            ),
          ),
          throwsA(
            isA<ErroRegra>().having(
              (e) => e.mensagem,
              'mensagem',
              contains('já foi lançada'),
            ),
          ),
        );
      },
    );
  });

  group('OS', () {
    test(
      'TESTE 9: compra para uma OS integra fornecedor, estoque e financeiro',
      () async {
        final servico = await os();
        final fornecedor = await ServicoFornecedores(db)
            .criar(adm, const DadosFornecedor(nome: 'Casa das Piscinas'));
        final compra = await fin.registrarCompraEmpresa(
          gestor,
          DadosCompraEmpresa(
            data: DateTime(2026, 12, 8),
            fornecedorId: fornecedor,
            servicoId: servico,
            aplicarNaOs: true,
            pagoEm: DateTime(2026, 12, 8),
            itens: [
              ItemCompraEmpresa(
                produtoId: algicida,
                quantidade: 2,
                valorUnitario: 3500,
              ),
            ],
          ),
        );
        // Financeiro: a despesa é custo direto da OS, do fornecedor.
        final f = await fin.financeiroDaOs(adm, servico);
        expect(f.custosDiretos.single.valor, 7000);
        expect(f.custosDiretos.single.lancamento.fornecedorId, fornecedor);
        expect(f.custosDiretos.single.lancamento.clienteId, cliente);
        // Estoque: entrou e saiu para a OS; nada no estoque do cliente.
        expect(await fin.saldoEmpresa(gestor, algicida), 0);
        expect(await estoque.saldo(adm, cliente, algicida), 0);
        final movs = await fin.movimentacoesEmpresa(gestor);
        expect(movs.map((m) => m.motivo).toSet(), {
          MotivoEmpresa.compra,
          MotivoEmpresa.aplicacaoOs,
        });
        final aplicacao = movs.firstWhere(
          (m) => m.motivo == MotivoEmpresa.aplicacaoOs,
        );
        expect(aplicacao.numeroOs, startsWith('OS 0'));
        expect(aplicacao.fornecedor, 'Casa das Piscinas');
        // Rastreável a partir da compra.
        final d = await fin.compraEmpresa(gestor, compra);
        expect(d.lancamento!.servicoId, servico);
        expect(d.itens.single.$2, contains('Algicida'));
        // Cancelar devolve tudo como era (sem saldo negativo).
        final baixa = await baixaDe(d.lancamento!.id);
        await fin.estornarBaixa(adm, baixa.id, 'Engano');
        await fin.cancelarCompraEmpresa(adm, compra, 'Engano');
        expect(await fin.saldoEmpresa(gestor, algicida), 0);
        expect(await fin.produtosDaEmpresaNaOs(adm, servico), isEmpty);
      },
    );

    test('aplicar do depósito na OS não cria despesa nova', () async {
      await comprar20kg();
      final servico = await os();
      await fin.aplicarNaOs(
        gestor,
        produtoId: cloro,
        servicoId: servico,
        quantidade: 1.5,
      );
      expect(await fin.saldoEmpresa(gestor, cloro), 18.5);
      expect(await estoque.saldo(adm, cliente, cloro), 0);
      final naOs = await fin.produtosDaEmpresaNaOs(adm, servico);
      expect(naOs.single.mov.quantidade, -1.5);
      expect(naOs.single.mov.custoUnitario, 2500);
      expect(naOs.single.mov.clienteId, cliente);
      expect((await fin.financeiroDaOs(adm, servico)).custosDiretos, isEmpty);
      expect(await db.lancamentos.count().getSingle(), 1);
    });
  });

  group('compras antigas dos clientes', () {
    Future<String> compraCliente({double? valor = 10}) =>
        estoque.registrarCompra(
          adm,
          cliente,
          DadosCompra(
            data: DateTime(2026, 11, 20),
            fornecedor: 'Loja X',
            itens: [
              ItemCompraDados(
                produtoId: cloro,
                quantidade: 2,
                valorUnitario: valor,
              ),
            ],
          ),
        );

    test('uma a uma ou em lote: a AquaPlin pagou ou o cliente pagou', () async {
      final a = await compraCliente();
      final b = await compraCliente(valor: 12.5);
      final c = await compraCliente(valor: null);
      final lista = await fin.comprasDeClientesSemDecisao(gestor);
      expect(lista, hasLength(3));
      expect(lista.first.cliente, 'Ana Souza');
      expect(lista.first.produtos, contains('Cloro granulado'));
      expect(lista.firstWhere((x) => x.compra.id == b).valor, 2500);

      // Sem valor: pede o valor e não lança nada.
      await expectLater(
        fin.vincularComprasDeClientes(gestor, [
          a,
          c,
        ], const DadosVinculoCompras()),
        throwsA(isA<ErroRegra>()),
      );
      expect(await db.lancamentos.count().getSingle(), 0);

      final feitas = await fin.vincularComprasDeClientes(gestor, [
        a,
        c,
      ], DadosVinculoCompras(valores: {c: 1800}));
      expect(feitas, 2);
      final compraA = await (db.select(
        db.compras,
      )..where((x) => x.id.equals(a))).getSingle();
      expect(compraA.pagoPor, 'AQUAPLIN');
      final l = await lancamento(compraA.lancamentoId!);
      expect(l.valorTotal, 2000);
      expect(l.clienteId, cliente);
      expect(l.origem, OrigemLancamento.compra.codigo);
      expect(l.dataOperacao, DateTime(2026, 11, 20));
      expect(l.descricao, contains('Loja X'));

      await fin.marcarPagasPeloCliente(gestor, [b]);
      expect(await fin.comprasDeClientesSemDecisao(gestor), isEmpty);
      // Repetir não lança deNovo.
      expect(
        await fin.vincularComprasDeClientes(gestor, [
          a,
        ], const DadosVinculoCompras()),
        0,
      );
      expect(await db.lancamentos.count().getSingle(), 2);
    });

    test('quem pagou não vai para o celular', () async {
      final a = await compraCliente();
      await fin.vincularComprasDeClientes(gestor, [
        a,
      ], const DadosVinculoCompras());
      final foto = await tirarFoto(db, tecnico);
      final linha = foto['compras']!.single;
      expect(linha['valor_total'], isNull);
      expect(linha['lancamento_id'], isNull);
      expect(linha['pago_por'], isNull);
      expect(foto.containsKey('movimentacoes_empresa'), isFalse);
    });
  });

  test('banco da versão 0.18 ganha o estoque da empresa', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig16_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final prod = await ServicoProdutos(banco).cadastrarManual(
      a,
      const DadosProduto(marca: 'M', categoria: 'C', nome: 'P', unidade: 'kg'),
    );
    for (final t in [
      'movimentacoes_empresa',
      'compra_empresa_itens',
      'compras_empresa',
    ]) {
      await banco.customStatement('DROP TABLE $t');
    }
    await banco.customStatement('ALTER TABLE compras DROP COLUMN pago_por');
    await banco.customStatement(
      'ALTER TABLE compras DROP COLUMN lancamento_id',
    );
    await banco.customStatement('PRAGMA user_version = 15');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final f = ServicoFinanceiro(banco);
    await f.registrarCompraEmpresa(
      a,
      DadosCompraEmpresa(
        data: DateTime(2026, 12, 1),
        itens: [
          ItemCompraEmpresa(produtoId: prod, quantidade: 3, valorUnitario: 100),
        ],
      ),
    );
    expect(await f.saldoEmpresa(a, prod), 3);
    expect(await f.comprasDeClientesSemDecisao(a), isEmpty);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
