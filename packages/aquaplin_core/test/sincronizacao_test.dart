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
  late SincronizacaoCentral central;
  late ClienteSincronizacao cliente;
  late String adm;
  late String tecnico;
  late String clienteId;
  late String cloro;
  late String limpeza;
  late String endereco;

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
    ).registrarEstoqueInicial(adm, clienteId, cloro, 5, data: DateTime(2026));
    limpeza = (await ServicoAtendimentos(pc).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
    servidor = await ServidorSincronizacao.iniciar(
      central,
      porta: 0,
      endereco: InternetAddress.loopbackIPv4,
    );
    endereco = '127.0.0.1:${servidor.porta}';
    cliente = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
  });

  tearDown(() async {
    await servidor.parar();
    await pc.close();
    await celular.close();
    await pastaPc.delete(recursive: true);
    await pastaCel.delete(recursive: true);
  });

  Future<void> parear() async {
    final p = await central.iniciarPareamento(adm, tecnico, 'Celular teste');
    await cliente.parear(endereco, p.codigo.toLowerCase(), 'Moto G');
  }

  test('endereço do Wi-Fi vem antes dos adaptadores virtuais', () {
    expect(
      ordenarEnderecos([
        (interface: 'vEthernet (WSL)', endereco: '172.27.96.1'),
        (interface: 'Ethernet 3', endereco: '192.0.2.2'),
        (interface: 'Conexão Local* 2', endereco: '169.254.10.4'),
        (interface: 'Wi-Fi', endereco: '192.168.0.15'),
        (interface: 'VirtualBox Host-Only Network', endereco: '192.168.56.1'),
      ]),
      ['192.168.0.15', '192.0.2.2', '192.168.56.1', '172.27.96.1'],
    );
  });

  test('cifra: chave errada não abre e código é normalizado', () async {
    final chave = CifraSync.novaChave();
    final c = await CifraSync.cifrarJson({'a': 1}, chave);
    expect(await CifraSync.decifrarJson(c, chave), {'a': 1});
    expect(
      () => CifraSync.decifrar(c, CifraSync.novaChave()),
      throwsA(isA<ChaveInvalida>()),
    );
    final codigo = CifraSync.novoCodigo();
    expect(codigo, matches(RegExp(r'^[A-Z2-9]{5}-[A-Z2-9]{5}$')));
    expect(
      await CifraSync.chaveDoCodigo(codigo.replaceAll('-', ' ').toLowerCase()),
      await CifraSync.chaveDoCodigo(codigo),
    );
  });

  test('pareamento baixa os dados sem valores nem senhas de outros', () async {
    await parear();
    expect(await cliente.usuarioDoCelular(), tecnico);
    final clientes = await celular.select(celular.clientes).get();
    expect(clientes.single.nome, 'João');
    final usuarios = await celular.select(celular.usuarios).get();
    expect(usuarios, hasLength(2));
    expect(usuarios.firstWhere((u) => u.id == adm).hashSenha, '');
    expect(usuarios.firstWhere((u) => u.id == tecnico).hashSenha, isNotEmpty);
    expect(await ServicoEstoque(celular).saldo(tecnico, clienteId, cloro), 5);
    final ds = await central.dispositivos(adm);
    expect(ds.single.dispositivo.nome, 'Moto G');
    expect(ds.single.dispositivo.chave, isNotNull);
    // O código só vale uma vez.
    final outro = ClienteSincronizacao(
      AquaplinDb(NativeDatabase.memory()),
      pastaAnexos: pastaCel.path,
    );
    expect(
      () => outro.parear(endereco, 'AAAAA-BBBBB', 'x'),
      throwsA(isA<FalhaSincronizacao>()),
    );
  });

  test('serviço feito sem rede chega ao PC uma vez só', () async {
    await parear();
    final servicos = ServicoAtendimentosComFila(celular);
    final r = await servicos.registrar(
      tecnico,
      clienteId,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 2, 1),
        descricao: 'Limpeza',
        tecnicoId: tecnico,
      ),
      aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 2)],
    );
    await ServicoEstoqueComFila(celular).registrarSaida(
      tecnico,
      clienteId,
      cloro,
      MotivoMovimentacao.aplicacao,
      1,
    );
    expect(await cliente.fila.contarPendentes(), 2);
    // No celular o saldo já desconta.
    expect(await ServicoEstoque(celular).saldo(tecnico, clienteId, cloro), 2);

    final res = await cliente.sincronizar();
    expect(res.confirmadas, 2);
    expect(res.pendentes, 0);
    // Reenvio (ex.: resposta perdida): nada duplica.
    for (var i = 0; i < 4; i++) {
      final cel = await celular
          .customSelect('SELECT count(*) AS n FROM fila_sincronizacao')
          .getSingle();
      expect(cel.read<int>('n'), 2);
      await celular.customStatement(
        "UPDATE fila_sincronizacao SET situacao = 'PENDENTE'",
      );
      await cliente.sincronizar();
    }
    expect(await ServicoEstoque(pc).saldo(adm, clienteId, cloro), 2);
    final lista = await ServicoAtendimentos(pc).listar(adm, clienteId);
    expect(lista.single.servico.id, r.servicoId);
    expect(await ServicoEstoque(celular).saldo(tecnico, clienteId, cloro), 2);
    expect(await celular.select(celular.servicos).get(), hasLength(1));
  });

  test('foto vai para o PC antes da operação', () async {
    await parear();
    final r = await ServicoAtendimentosComFila(celular).registrar(
      tecnico,
      clienteId,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 2, 1),
      ),
    );
    await ServicoAnexosComFila(celular, pasta: pastaCel.path).adicionar(
      tecnico,
      clienteId: clienteId,
      entidade: EntidadeAnexo.servico,
      entidadeId: r.servicoId,
      nomeArquivo: 'antes.jpg',
      bytes: List.generate(5000, (i) => i % 256),
      legenda: 'Antes',
    );
    final res = await cliente.sincronizar();
    expect(res.confirmadas, 2);
    final anexos = await ServicoAnexos(
      pc,
      pasta: pastaPc.path,
    ).listar(adm, clienteId);
    expect(anexos.single.legenda, 'Antes');
    final a = anexos.single;
    expect(
      await ServicoAnexos(
        pc,
        pasta: pastaPc.path,
      ).lerArquivo(a.hash, a.extensao),
      hasLength(5000),
    );
  });

  test('operação recusada pelo PC fica visível no celular', () async {
    await parear();
    // Operação forjada em nome de outro usuário.
    await FilaOperacoes(celular).enfileirar(TipoOperacao.situacaoServico, adm, {
      'servicoId': 'x',
      'situacao': 'CONCLUIDO',
    });
    final res = await cliente.sincronizar();
    expect(res.rejeitadas, hasLength(1));
    expect(res.rejeitadas.single.$2, contains('outro usuário'));
    expect((await cliente.estado()).rejeitadas, 1);
  });

  test('celular desconectado no PC não sincroniza mais', () async {
    await parear();
    final d = (await central.dispositivos(adm)).single.dispositivo;
    await central.revogar(adm, d.id);
    expect(
      () => cliente.sincronizar(),
      throwsA(
        isA<FalhaSincronizacao>().having((f) => f.revogado, 'revogado', true),
      ),
    );
    // Técnico não administra celulares.
    expect(
      () => central.iniciarPareamento(tecnico, tecnico, ''),
      throwsA(isA<AcessoNegado>()),
    );
  });

  test(
    'sem rede: trabalha no celular e envia tudo depois, sem duplicar',
    () async {
      await parear();
      await servidor.parar(); // fora do Wi-Fi do escritório
      final servicos = ServicoAtendimentosComFila(celular);
      for (var i = 1; i <= 3; i++) {
        await servicos.registrar(
          tecnico,
          clienteId,
          DadosServico(
            tipoId: limpeza,
            natureza: NaturezaServico.rotina,
            data: DateTime(2026, 2, i),
          ),
          aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 1)],
        );
      }
      expect(await ServicoEstoque(celular).saldo(tecnico, clienteId, cloro), 2);
      await expectLater(
        cliente.sincronizar(),
        throwsA(isA<FalhaSincronizacao>()),
      );
      expect(await cliente.fila.contarPendentes(), 3, reason: 'nada se perde');

      // De volta ao escritório.
      servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: 0,
        endereco: InternetAddress.loopbackIPv4,
      );
      await celular
          .into(celular.configuracoes)
          .insertOnConflictUpdate(
            ConfiguracoesCompanion.insert(
              chave: ChavesSync.endereco,
              valor: 'http://127.0.0.1:${servidor.porta}',
              atualizadoEm: DateTime.now(),
            ),
          );
      final r = await cliente.sincronizar();
      expect(r.confirmadas, 3);
      await cliente.sincronizar();
      expect(
        await ServicoAtendimentos(pc).listar(adm, clienteId),
        hasLength(3),
      );
      expect(await ServicoEstoque(pc).saldo(adm, clienteId, cloro), 2);
      expect(await ServicoEstoque(celular).saldo(tecnico, clienteId, cloro), 2);
    },
  );

  test('sem PC ligado a mensagem é clara', () async {
    await parear();
    await servidor.parar();
    expect(
      () => cliente.sincronizar(),
      throwsA(
        isA<FalhaSincronizacao>().having(
          (f) => f.mensagem,
          'mensagem',
          contains('Wi-Fi'),
        ),
      ),
    );
  });

  test('despesa do técnico com cupom chega ao PC para aprovar', () async {
    await parear();
    final r = await ServicoAtendimentosComFila(celular).registrar(
      tecnico,
      clienteId,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 12, 11),
        tecnicoId: tecnico,
      ),
    );
    final despesas = DespesasTecnicoComFila(
      celular,
      pastaAnexos: pastaCel.path,
    );
    final materiais = idCategoriaPadrao(
      TipoLancamento.despesa,
      'Materiais e peças',
    );
    final id = await despesas.registrar(
      tecnico,
      DadosDespesaTecnico(
        descricao: 'Luva 50 mm',
        valor: 3590,
        categoriaId: materiais,
        data: DateTime(2026, 12, 11),
        forma: TipoFormaPagamento.dinheiro,
        servicoId: r.servicoId,
        comprovante: DadosComprovante(
          nomeArquivo: 'cupom.jpg',
          bytes: List.generate(4000, (i) => i % 256),
        ),
      ),
    );
    // No celular a OS e a despesa ainda não têm número (só o PC numera).
    expect(
      (await celular.select(celular.servicos).getSingle()).numeroOs,
      isNull,
    );
    expect((await despesas.financeiro.minhasDespesas(tecnico)), hasLength(1));

    // Despesa do escritório não vai para o celular.
    await ServicoFinanceiro(pc).registrar(
      adm,
      DadosLancamento(
        tipo: TipoLancamento.despesa,
        descricao: 'Aluguel',
        categoriaId: idCategoriaPadrao(
          TipoLancamento.despesa,
          'Despesas administrativas',
        ),
        classificacao: ClassificacaoDespesa.indireto,
        valorTotal: 150000,
        dataOperacao: DateTime(2026, 12, 1),
      ),
    );
    final res = await cliente.sincronizar();
    expect(res.rejeitadas, isEmpty);
    expect(res.confirmadas, 2);
    expect(await celular.select(celular.lancamentos).get(), hasLength(1));
    final finPc = ServicoFinanceiro(pc, pastaAnexos: pastaPc.path);
    final d = await finPc.detalhe(adm, id);
    expect(d.lancamento.aprovacao, AprovacaoLancamento.aguardando.codigo);
    expect(d.lancamento.numero, isNotNull);
    expect(d.lancamento.clienteId, clienteId);
    expect(d.comprovantes, hasLength(1));
    expect(d.nomes['os'], startsWith('OS 0000'));
    // Reenvio não duplica.
    await celular.customStatement(
      "UPDATE fila_sincronizacao SET situacao = 'PENDENTE'",
    );
    await cliente.sincronizar();
    expect(await finPc.minhasDespesas(tecnico), hasLength(1));
    // A volta traz a despesa (com número) e a OS numerada para o celular.
    final noCel = await despesas.financeiro.minhasDespesas(tecnico);
    expect(noCel.single.lancamento.numero, isNotNull);
    expect(
      (await celular.select(celular.servicos).getSingle()).numeroOs,
      isNotNull,
    );
  });

  test('agenda: check-in e conclusão no celular chegam ao PC', () async {
    final hoje = DateTime.now();
    final visita = await ServicoAgenda(pc).agendar(
      adm,
      clienteId,
      DadosAgendamento(
        tipoId: limpeza,
        dataHora: DateTime(hoje.year, hoje.month, hoje.day, 8),
        tecnicoId: tecnico,
      ),
    );
    await parear();
    final agendaCel = ServicoAgendaComFila(celular);
    final doDia = await agendaCel.doDia(tecnico, hoje);
    expect(doDia.single.servico.id, visita);
    final chegada = DateTime(hoje.year, hoje.month, hoje.day, 8, 7);
    await agendaCel.checkin(tecnico, visita, em: chegada);
    await agendaCel.concluir(
      tecnico,
      visita,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(hoje.year, hoje.month, hoje.day, 8),
        descricao: 'Feito',
      ),
      aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 1)],
    );
    final res = await cliente.sincronizar();
    expect(res.rejeitadas, isEmpty);
    expect(res.confirmadas, 2);
    final s = await (pc.select(
      pc.servicos,
    )..where((t) => t.id.equals(visita))).getSingle();
    expect(s.situacao, SituacaoServico.concluido.codigo);
    expect(s.checkinEm, chegada);
    expect(s.checkoutEm, isNotNull);
    expect(s.descricao, 'Feito');
    expect(await ServicoEstoque(pc).saldo(adm, clienteId, cloro), 4);
    expect(await pc.select(pc.servicos).get(), hasLength(1));
    // Reenvio não aplica de novo.
    await celular.customStatement(
      "UPDATE fila_sincronizacao SET situacao = 'PENDENTE'",
    );
    await cliente.sincronizar();
    expect(await ServicoEstoque(pc).saldo(adm, clienteId, cloro), 4);
  });
}
