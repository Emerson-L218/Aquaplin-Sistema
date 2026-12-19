import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('lista de tarefas ignora vazias e repetidas', () {
    expect(listaTarefas(' Aspirar \n\nescovar\nAspirar\n  Medir  a água'), [
      'Aspirar',
      'escovar',
      'Medir a água',
    ]);
    expect(textoTarefas(const ['', ' ']), isNull);
  });

  group('tarefas e avisos', () {
    late AquaplinDb db;
    late String adm;
    late String tecnico;
    late String cliente;
    late String cloro;
    late ServicoAtendimentos servicos;
    late String limpeza;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      adm = await criarUsuario(db, Perfil.administrador);
      tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
      cliente = await ServicoClientes(db)
          .criar(adm, const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo));
      cloro = await ServicoProdutos(db).cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'M',
          categoria: 'Cloro',
          nome: 'Cloro',
          unidade: 'kg',
        ),
      );
      servicos = ServicoAtendimentos(db);
      limpeza = (await servicos.tipos(adm))
          .firstWhere((t) => t.nome == 'Limpeza')
          .id;
    });
    tearDown(() => db.close());

    test('Limpeza já vem com tarefas; serviço guarda as feitas', () async {
      final tipo = (await servicos.tipos(adm))
          .firstWhere((t) => t.id == limpeza);
      expect(listaTarefas(tipo.tarefas), contains('Aspirar o fundo'));

      await servicos.definirTarefas(tecnico, limpeza, [
        'Aspirar',
        'Escovar',
        'aspirar',
      ]);
      final t2 = (await servicos.tipos(adm)).firstWhere((t) => t.id == limpeza);
      expect(listaTarefas(t2.tarefas), ['Aspirar', 'Escovar']);

      final r = await servicos.registrar(
        tecnico,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.rotina,
          data: DateTime(2026, 12, 18),
          tarefas: const ['Aspirar'],
        ),
      );
      final s = (await servicos.listar(adm, cliente)).single;
      expect(s.id, r.servicoId);
      expect(listaTarefas(s.servico.tarefas), ['Aspirar']);

      // Lista vazia apaga (e o padrão não volta).
      await servicos.definirTarefas(adm, limpeza, const []);
      await db.sincronizarCatalogo();
      final t3 = (await servicos.tipos(adm)).firstWhere((t) => t.id == limpeza);
      expect(listaTarefas(t3.tarefas), isEmpty);
    });

    test(
      'aviso de produto acabando não repete e o escritório resolve',
      () async {
        await ServicoEstoque(db).registrarEstoqueInicial(
          adm,
          cliente,
          cloro,
          0.5,
          data: DateTime(2026),
        );
        final avisos = ServicoAvisosReposicao(db);
        final id = await avisos.avisar(
          tecnico,
          cliente,
          cloro,
          observacoes: 'Só meio balde',
        );
        expect(await avisos.avisar(tecnico, cliente, cloro), id);
        final abertos = await avisos.abertos(adm);
        expect(abertos.single.aviso.saldo, 0.5);
        expect(abertos.single.clienteNome, 'Ana');
        expect(abertos.single.produtoNome, 'Cloro – M');
        await expectLater(
          avisos.resolver(tecnico, id),
          throwsA(isA<AcessoNegado>()),
        );
        await avisos.resolver(adm, id);
        expect(await avisos.abertos(adm), isEmpty);
        // Depois de resolvido, um novo aviso pode ser feito.
        expect(await avisos.avisar(tecnico, cliente, cloro), isNot(id));
      },
    );
  });

  group('celular', () {
    late AquaplinDb pc;
    late AquaplinDb celular;
    late Directory pastaPc;
    late Directory pastaCel;
    late ServidorSincronizacao servidor;
    late ClienteSincronizacao cliente;
    late String adm;
    late String tecnico;
    late String clienteId;
    late String cloro;
    late String motor;
    late String limpeza;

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
      cliente = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
      final par = await central.iniciarPareamento(adm, tecnico, 'Celular');
      await cliente.parear('127.0.0.1:${servidor.porta}', par.codigo, 'Moto');
    });

    tearDown(() async {
      await servidor.parar();
      await pc.close();
      await celular.close();
      await pastaPc.delete(recursive: true);
      await pastaCel.delete(recursive: true);
    });

    test('manutenção, tarefas e aviso feitos sem rede chegam ao PC', () async {
      final atend = ServicoAtendimentosComFila(celular);
      final manut = await atend.registrarManutencao(
        tecnico,
        motor,
        DadosManutencao(
          data: DateTime(2026, 12, 18),
          tipo: TipoManutencao.reparo,
          descricao: 'Troca do selo mecânico',
        ),
      );
      await ServicoAnexosComFila(celular, pasta: pastaCel.path).adicionar(
        tecnico,
        clienteId: clienteId,
        entidade: EntidadeAnexo.manutencao,
        entidadeId: manut,
        nomeArquivo: 'selo.jpg',
        bytes: List.filled(500, 3),
      );
      await atend.registrar(
        tecnico,
        clienteId,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.rotina,
          data: DateTime(2026, 12, 18),
          tarefas: const ['Aspirar o fundo', 'Medir a água'],
        ),
      );
      final avisos = ServicoAvisosReposicaoComFila(celular);
      final a1 = await avisos.avisar(tecnico, clienteId, cloro);
      // Segundo toque: não cria outro nem põe na fila de novo.
      expect(await avisos.avisar(tecnico, clienteId, cloro), a1);
      expect(await cliente.fila.contarPendentes(), 4);

      final r = await cliente.sincronizar();
      expect(r.confirmadas, 4);
      final m = await ServicoAtendimentos(pc)
          .manutencoesDoCliente(adm, clienteId);
      expect(m.single.manutencao.descricao, 'Troca do selo mecânico');
      expect(
        await ServicoAnexos(pc, pasta: pastaPc.path).listar(
          adm,
          clienteId,
          entidade: EntidadeAnexo.manutencao,
          entidadeId: manut,
        ),
        hasLength(1),
      );
      final s = (await ServicoAtendimentos(pc).listar(adm, clienteId)).single;
      expect(listaTarefas(s.servico.tarefas), [
        'Aspirar o fundo',
        'Medir a água',
      ]);
      expect(
        (await ServicoAvisosReposicao(pc).abertos(adm)).single.aviso.id,
        a1,
      );
      // O aviso continua visível no celular depois da sincronização.
      expect(
        await ServicoAvisosReposicao(celular)
            .abertos(tecnico, clienteId: clienteId),
        hasLength(1),
      );
    });
  });

  test('banco da versão 0.22 ganha tarefas e avisos', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig19_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    await banco.customStatement('DROP TABLE avisos_reposicao');
    for (final t in ['tipos_servico', 'servicos']) {
      await banco.customStatement('ALTER TABLE $t DROP COLUMN tarefas');
    }
    await banco.customStatement('PRAGMA user_version = 18');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final tipos = await ServicoAtendimentos(banco).tipos(a);
    expect(
      listaTarefas(tipos.firstWhere((t) => t.nome == 'Limpeza').tarefas),
      tarefasPadrao['Limpeza'],
    );
    expect(await ServicoAvisosReposicao(banco).abertos(a), isEmpty);
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
