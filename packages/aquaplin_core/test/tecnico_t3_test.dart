import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AquaplinDb pc;
  late AquaplinDb celular;
  late Directory pastaPc;
  late Directory pastaCel;
  late ServidorSincronizacao servidor;
  late ClienteSincronizacao sync;
  late String adm;
  late String tecnico;
  late String clienteId;
  late String cloro;
  late String motor;
  late String limpeza;
  final materiais = idCategoriaPadrao(
    TipoLancamento.despesa,
    'Materiais e peças',
  );

  setUp(() async {
    pc = AquaplinDb(NativeDatabase.memory());
    celular = AquaplinDb(NativeDatabase.memory());
    pastaPc = await Directory.systemTemp.createTemp('pc');
    pastaCel = await Directory.systemTemp.createTemp('cel');
    adm = await criarUsuario(pc, Perfil.administrador);
    tecnico = await criarUsuario(pc, Perfil.tecnico, login: 'tec');
    clienteId = await ServicoClientes(pc)
        .criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
    cloro = await ServicoProdutos(pc).cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'M',
        categoria: 'Cloro',
        nome: 'Cloro',
        unidade: 'kg',
      ),
    );
    await ServicoEstoque(
      pc,
    ).registrarEstoqueInicial(adm, clienteId, cloro, 10, data: DateTime(2026));
    final eq = ServicoEquipamentos(pc);
    motor = await eq.criar(
      adm,
      clienteId,
      DadosEquipamento(
        identificacao: 'Motor',
        categoriaId: (await eq.categorias(adm))
            .firstWhere((c) => c.nome == 'Motores')
            .id,
      ),
    );
    limpeza = (await ServicoAtendimentos(pc).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    final central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
    servidor = await ServidorSincronizacao.iniciar(
      central,
      porta: 0,
      endereco: InternetAddress.loopbackIPv4,
    );
    sync = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
    final par = await central.iniciarPareamento(adm, tecnico, 'Celular');
    await sync.parear('127.0.0.1:${servidor.porta}', par.codigo, 'Moto');
    await sync.sincronizar();
  });

  tearDown(() async {
    await servidor.parar();
    await pc.close();
    await celular.close();
    await pastaPc.delete(recursive: true);
    await pastaCel.delete(recursive: true);
  });

  DadosServico servico(String descricao) => DadosServico(
    tipoId: limpeza,
    natureza: NaturezaServico.rotina,
    data: DateTime(2026, 12, 18),
    situacao: SituacaoServico.concluido,
    descricao: descricao,
    tecnicoId: tecnico,
  );

  DadosDespesaTecnico despesa(int valor, {int parcelas = 1}) =>
      DadosDespesaTecnico(
        descricao: 'Luva 50 mm',
        valor: valor,
        categoriaId: materiais,
        data: DateTime(2026, 12, 18),
        forma: TipoFormaPagamento.credito,
        parcelas: parcelas,
      );

  test('correções antes e depois de enviar chegam ao PC', () async {
    final atend = ServicoAtendimentosComFila(celular);
    final agua = ServicoAguaComFila(celular);
    final despesas = DespesasTecnicoComFila(
      celular,
      pastaAnexos: pastaCel.path,
    );
    final r = await atend.registrar(
      tecnico,
      clienteId,
      servico('Limpeza'),
      aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 2)],
    );
    final medicao = await agua.registrar(
      tecnico,
      clienteId,
      DadosMedicao(data: DateTime(2026, 12, 18), ph: 7.0, cloroLivre: 1),
    );
    final manut = await atend.registrarManutencao(
      tecnico,
      motor,
      DadosManutencao(
        data: DateTime(2026, 12, 18),
        tipo: TipoManutencao.reparo,
        descricao: 'Troca do selo',
      ),
    );
    final desp = await despesas.registrar(tecnico, despesa(3590));

    // Corrige tudo ainda sem rede (antes de enviar).
    await atend.alterar(tecnico, r.servicoId, servico('Limpeza completa'));
    final apl = (await atend.servico(
      tecnico,
      r.servicoId,
    )).aplicacoes.single.aplicacao;
    await atend.corrigirAplicacao(tecnico, apl.id, 1.5);
    await agua.alterar(
      tecnico,
      medicao,
      DadosMedicao(data: DateTime(2026, 12, 18), ph: 7.4, cloroLivre: 1),
    );
    await atend.alterarManutencao(
      tecnico,
      manut,
      DadosManutencao(
        data: DateTime(2026, 12, 18),
        tipo: TipoManutencao.reparo,
        descricao: 'Troca do selo mecânico',
      ),
    );
    await despesas.corrigir(tecnico, desp, despesa(4000, parcelas: 2));

    var res = await sync.sincronizar();
    expect(res.rejeitadas, isEmpty, reason: '${res.rejeitadas}');
    expect(res.confirmadas, res.enviadas);

    final noPc = await ServicoAtendimentos(pc).servico(adm, r.servicoId);
    expect(noPc.servico.descricao, 'Limpeza completa');
    final aplPc = noPc.aplicacoes.single;
    expect(aplPc.aplicacao.id, apl.id, reason: 'mesmo ID no PC e no celular');
    expect(aplPc.aplicacao.quantidade, 1.5);
    expect(aplPc.estornada, isFalse);
    expect(await ServicoEstoque(pc).saldo(adm, clienteId, cloro), 8.5);
    final m = await ServicoAgua(pc).ultima(adm, clienteId);
    expect(m!.medicao.ph, 7.4);
    final mt = await ServicoAtendimentos(pc)
        .manutencoesDoCliente(adm, clienteId);
    expect(mt.single.manutencao.descricao, 'Troca do selo mecânico');
    final fin = ServicoFinanceiro(pc, pastaAnexos: pastaPc.path);
    final minhas = await fin.minhasDespesas(tecnico);
    expect(minhas, hasLength(2));
    expect(minhas.map((x) => x.parcela.valor).fold(0, (a, b) => a + b), 4000);

    // Depois de enviado: nova correção vai como pedido e fica no histórico.
    await atend.alterar(tecnico, r.servicoId, servico('Limpeza e escovação'));
    res = await sync.sincronizar();
    expect(res.rejeitadas, isEmpty);
    expect(
      (await ServicoAtendimentos(
        pc,
      ).servico(adm, r.servicoId)).servico.descricao,
      'Limpeza e escovação',
    );
    final historico = await (pc.select(
      pc.auditoria,
    )..where((a) => a.registroId.equals(r.servicoId))).get();
    expect(
      historico.where((a) => a.usuarioId == tecnico).length,
      greaterThanOrEqualTo(3),
    );
  });

  test(
    'se o escritório também mudou, vale o PC e o celular é avisado',
    () async {
      final atend = ServicoAtendimentosComFila(celular);
      final r = await atend.registrar(tecnico, clienteId, servico('Limpeza'));
      final despesas = DespesasTecnicoComFila(
        celular,
        pastaAnexos: pastaCel.path,
      );
      final desp = await despesas.registrar(tecnico, despesa(3590));
      await sync.sincronizar();

      // O escritório corrige e aprova enquanto o técnico corrige no celular.
      await ServicoAtendimentos(pc)
          .alterar(adm, r.servicoId, servico('Ajustado pelo escritório'));
      final fin = ServicoFinanceiro(pc, pastaAnexos: pastaPc.path);
      await fin.decidirAprovacao(adm, desp, aprovar: true);
      await atend.alterar(tecnico, r.servicoId, servico('Ajustado no celular'));
      await despesas.corrigir(tecnico, desp, despesa(5000));

      final res = await sync.sincronizar();
      expect(res.rejeitadas, hasLength(2));
      expect(
        res.rejeitadas.map((x) => x.$2),
        everyElement(contains('escritório')),
      );
      expect(
        (await ServicoAtendimentos(
          pc,
        ).servico(adm, r.servicoId)).servico.descricao,
        'Ajustado pelo escritório',
      );
      // O celular volta a mostrar o que está no PC.
      expect(
        (await ServicoAtendimentos(
          celular,
        ).servico(tecnico, r.servicoId)).servico.descricao,
        'Ajustado pelo escritório',
      );
      expect(
        (await fin.minhasDespesas(tecnico)).single.lancamento.valorTotal,
        3590,
      );
    },
  );

  test('técnico só corrige a saída de estoque que ele lançou', () async {
    final est = ServicoEstoque(pc);
    final doAdm = await est.registrarSaida(
      adm,
      clienteId,
      cloro,
      MotivoMovimentacao.aplicacao,
      1,
    );
    await expectLater(
      est.corrigirSaida(tecnico, doAdm.movimentacaoId, 2),
      throwsA(isA<AcessoNegado>()),
    );
    final doTec = await est.registrarSaida(
      tecnico,
      clienteId,
      cloro,
      MotivoMovimentacao.aplicacao,
      1,
    );
    final novo = novoId();
    await est.corrigirSaida(tecnico, doTec.movimentacaoId, 0.5, id: novo);
    // Reenvio não corrige duas vezes.
    await est.corrigirSaida(tecnico, doTec.movimentacaoId, 0.5, id: novo);
    expect(await est.saldo(adm, clienteId, cloro), 8.5);
    await expectLater(
      est.corrigirSaida(tecnico, doTec.movimentacaoId, 0.7, versaoBase: 1),
      throwsA(isA<ErroConflito>()),
    );
  });
}
