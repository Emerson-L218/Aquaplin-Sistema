import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AquaplinDb db;
  late String adm;
  late String tecnico;
  late ServicoPrecos precos;
  late String cliente;
  final hoje = DateTime(2026, 12, 19, 10);

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
    precos = ServicoPrecos(db, relogio: () => hoje);
    cliente = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(
        nome: 'Ana Castro',
        tipo: TipoCliente.fixo,
        telefone1: '11987654321',
      ),
    );
  });
  tearDown(() => db.close());

  group('cálculos iguais aos da planilha CPU', () {
    final m = ModeloPrecos.planilha();
    final c = m.calculo;

    test('parâmetros, custos e hora técnica', () {
      expect(m.parametros.das, closeTo(86.05, 0.001));
      expect(m.parametros.horasFaturaveis, 132);
      expect(c.totalFixos, closeTo(4106.05, 0.01));
      expect(c.maoDeObra, closeTo(3500, 0.01));
      expect(c.demaisFixos, closeTo(520, 0.01));
      expect(c.totalDepreciacao, closeTo(75.97, 0.01));
      expect(c.custoPorKm, closeTo(0.7919, 0.0001));
      expect(c.produtosPorM3Mes, closeTo(1.3675, 0.0001));
      expect(c.custoPorHora, closeTo(31.68, 0.01));
      expect(c.horaTecnica, closeTo(37.95, 0.01));
    });

    test('visita de manutenção (aba CPU)', () {
      final v = m.visitaPadrao!;
      final p = c.preco(v);
      expect(p.custo, closeTo(72.66, 0.01));
      expect(p.valorImprevistos, closeTo(3.63, 0.01));
      expect(p.valorMargem, closeTo(7.27, 0.01));
      expect(p.valorTaxas, closeTo(3.48, 0.01));
      expect(p.preco, closeTo(87.04, 0.01));
      expect(p.precoMensal, closeTo(348.15, 0.01));
      expect(p.precoPorM3, closeTo(11.61, 0.01));
      final t = c.teto(v);
      expect(t.visitasMaximas, closeTo(88, 0.01));
      expect(t.faturamentoAgendaCheia, closeTo(7659.32, 0.1));
      expect(t.dentro, isFalse, reason: 'a planilha mostra ATENÇÃO');
    });

    test('outros serviços', () {
      double preco(String id) => c.preco(m.composicao('comp.$id')!).preco;
      expect(preco('avaliacao'), closeTo(52.18, 0.01));
      expect(preco('choque'), closeTo(101.11, 0.01));
      expect(preco('verde'), closeTo(328.77, 0.01));
      expect(preco('esvaziar'), closeTo(294.84, 0.01));
    });

    test('S/N desliga o item e a composição pode ter margem própria', () {
      final sem = m.copiar(
        custosFixos: [
          for (final i in m.custosFixos)
            i.id == 'fixo.marketing' ? i.copiar(incluir: false) : i,
        ],
      );
      expect(sem.calculo.demaisFixos, closeTo(420, 0.01));
      final v = m.visitaPadrao!.copiar(margem: () => 0.2);
      expect(c.preco(v).valorMargem, closeTo(72.66 * 0.2, 0.01));
    });

    test('ideia (d): prévia de quanto muda cada preço', () {
      final novo = m.copiar(parametros: m.parametros.copiar(retirada: 3500));
      final mud = compararPrecos(m, novo);
      expect(mud, hasLength(m.composicoes.length));
      final visita = mud.firstWhere((x) => x.composicao.ehVisita);
      expect(visita.mudou, isTrue);
      expect(visita.depois, greaterThan(visita.antes));
    });
  });

  test('litros escritos na despesa de combustível', () {
    expect(litrosNoTexto('Gasolina 30 L'), 30);
    expect(litrosNoTexto('abasteci 32,5 litros posto X'), 32.5);
    expect(litrosNoTexto('Etanol 20lts'), 20);
    expect(litrosNoTexto('Gasolina'), isNull);
  });

  test('visitas por mês pela frequência e dias de atendimento', () {
    expect(visitasPorMesDoCliente(null, null), 4);
    expect(visitasPorMesDoCliente('SEMANAL', 'SEG,QUI'), 8);
    expect(visitasPorMesDoCliente('QUINZENAL', 'TER'), 2);
    expect(visitasPorMesDoCliente('MENSAL', null), 1);
  });

  test('salvar e carregar; técnico não acessa; validação', () async {
    final m = await precos.carregar(adm);
    expect(m.composicoes, hasLength(11), reason: 'valores da planilha');
    final novo = m.copiar(
      parametros: m.parametros.copiar(retirada: 4000),
      composicoes: [
        ...m.composicoes,
        const Composicao(id: 'comp.nova', nome: 'Instalar LED', km: 10),
      ],
    );
    await precos.salvar(adm, novo);
    final lido = await precos.carregar(adm);
    expect(lido.parametros.retirada, 4000);
    expect(lido.composicao('comp.nova')!.km, 10);
    await expectLater(precos.carregar(tecnico), throwsA(isA<AcessoNegado>()));
    await expectLater(
      precos.salvar(
        adm,
        novo.copiar(parametros: novo.parametros.copiar(diasPorMes: 0)),
      ),
      throwsA(isA<ErroRegra>()),
    );
    await expectLater(
      precos.salvar(
        adm,
        novo.copiar(
          composicoes: [
            ...novo.composicoes,
            const Composicao(id: 'x', nome: 'instalar led'),
          ],
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
  });

  test('média do Financeiro e último abastecimento (ideia b)', () async {
    final fin = ServicoFinanceiro(db, relogio: () => hoje);
    String cat(String nome, [String? sub]) =>
        idCategoriaPadrao(TipoLancamento.despesa, nome, sub);
    Future<void> despesa(
      String desc,
      int centavos,
      DateTime dia,
      String categoria, [
      String? sub,
    ]) => fin.registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: desc,
        categoriaId: categoria,
        subcategoriaId: sub,
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: centavos,
        dataOperacao: dia,
        pagoEm: dia,
        contaId: idContaCaixa,
        formaPagamentoId: idFormaPadrao(TipoFormaPagamento.dinheiro),
      ),
    );
    final adminis = cat('Despesas administrativas');
    final telefonia = cat('Despesas administrativas', 'Telefonia');
    await despesa(
      'Celular nov',
      12000,
      DateTime(2026, 11, 5),
      adminis,
      telefonia,
    );
    await despesa(
      'Celular out',
      12000,
      DateTime(2026, 10, 5),
      adminis,
      telefonia,
    );
    await despesa(
      'Celular dez (mês aberto)',
      99900,
      DateTime(2026, 12, 5),
      adminis,
      telefonia,
    );
    final desloc = cat('Deslocamento');
    final comb = cat('Deslocamento', 'Combustível');
    await despesa('Gasolina 30 L', 20670, DateTime(2026, 12, 10), desloc, comb);
    await despesa('Gasolina', 15000, DateTime(2026, 12, 15), desloc, comb);

    final m = ModeloPrecos.planilha();
    final ligado = m.copiar(
      custosFixos: [
        for (final i in m.custosFixos)
          i.id == 'fixo.celular'
              ? i.copiar(categoriasFinanceiras: [telefonia])
              : i,
      ],
    );
    final medias = await precos.mediasFinanceiro(adm, ligado);
    expect(medias['fixo.celular']!.media, closeTo(20, 0.001));
    expect(medias['fixo.celular']!.nomes, contains('Telefonia'));

    final a = await precos.ultimoAbastecimento(adm);
    expect(a, isNotNull);
    expect(a!.litros, 30);
    expect(a.precoLitro, closeTo(6.89, 0.001));
  });

  test('ocupação real da agenda (ideia c) e dados do cliente', () async {
    final tipo = (await ServicoAtendimentos(db).tipos(adm)).first.id;
    final agenda = ServicoAgenda(db, relogio: () => hoje);
    for (var d = 1; d <= 10; d++) {
      await agenda.agendar(
        adm,
        cliente,
        DadosAgendamento(
          tipoId: tipo,
          dataHora: DateTime(2026, 12, d, 9),
          duracaoMin: 60,
        ),
      );
    }
    final m = ModeloPrecos.planilha();
    final o = await precos.ocupacaoReal(adm, m);
    expect(o!.visitas, 10);
    expect(o.horas, closeTo(15, 0.001), reason: '1 h + 0,5 h de deslocamento');
    expect(o.ocupacao, closeTo(15 / 176, 0.0001));

    await ServicoPiscinas(db).criar(
      adm,
      cliente,
      const DadosPiscina(
        identificacao: 'Piscina da casa',
        medidas: MedidasPiscina(
          formato: FormatoPiscina.retangular,
          comprimento: 8,
          largura: 4,
          profundidadeMinima: 1.2,
          profundidadeMaxima: 1.6,
        ),
      ),
    );
    await ServicoClientes(db, relogio: () => hoje).reajustarMensalidade(
      adm,
      cliente,
      valor: 300,
      vigenteDesde: DateTime(2026, 1, 1),
    );
    final dc = await precos.dadosDoCliente(adm, cliente);
    expect(dc.volumeM3, closeTo(44.8, 0.01));
    expect(dc.visitasPorMes, 4);
    expect(dc.mensalidade, 300);
  });

  test('item do orçamento guarda a composição (ideia e)', () async {
    final m = ModeloPrecos.planilha();
    final orc = ServicoOrcamentos(db, relogio: () => hoje);
    final id = await orc.criar(
      adm,
      DadosOrcamento(
        clienteId: cliente,
        tipo: TipoOrcamento.limpeza,
        titulo: 'Manutenção',
        data: DateTime(2026, 12, 19),
        itens: const [
          ItemOrcamentoDados(
            descricao: 'Visita de manutenção',
            quantidade: 4,
            unidade: 'visita',
            valorUnitario: 8704,
            custoUnitario: 7266,
            composicaoId: 'comp.visita',
          ),
          ItemOrcamentoDados(
            descricao: 'Tratamento de choque',
            quantidade: 1,
            valorUnitario: 10111,
            composicaoId: 'comp.choque',
          ),
        ],
      ),
    );
    final d = await orc.detalhe(adm, id);
    expect(d.itens.first.composicaoId, 'comp.visita');
    expect(ServicoPrecos.mensalidadeDoOrcamento(d, m), closeTo(348.16, 0.001));
  });

  test('atualizar custos pelas compras (preço por kg × conteúdo)', () {
    final m = ModeloPrecos.planilha();
    final novo = ServicoPrecos.aplicarPrecosDasCompras(m, {
      'prod.cloro': PrecoDaCompra(
        data: DateTime(2026, 12, 12),
        precoUnidade: 16,
        unidade: 'kg',
        precoEmbalagem: 160,
      ),
    });
    expect(novo.produtos.first.valor, 160);
    final mud = compararPrecos(
      m,
      novo,
    ).firstWhere((x) => x.composicao.ehVisita);
    expect(mud.depois, greaterThan(mud.antes));
  });
}
