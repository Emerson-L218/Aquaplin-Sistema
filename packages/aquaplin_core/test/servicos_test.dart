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
  late String tecnico;
  late ServicoAtendimentos servicos;
  late ServicoEquipamentos equipamentos;
  late ServicoEstoque estoque;
  late String cliente;
  late String motor;
  late String limpeza;
  late String manutencaoMotor;
  late String cloro;

  setUp(() async {
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    servicos = ServicoAtendimentos(db);
    equipamentos = ServicoEquipamentos(db);
    estoque = ServicoEstoque(db);
    cliente = await ServicoClientes(db)
        .criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
    final cats = await equipamentos.categorias(adm);
    motor = await equipamentos.criar(
      adm,
      cliente,
      DadosEquipamento(
        identificacao: 'Motor da piscina',
        categoriaId: cats.firstWhere((c) => c.nome == 'Motores').id,
        dataInstalacao: DateTime(2025, 3, 1),
      ),
    );
    final tipos = await servicos.tipos(adm);
    limpeza = tipos.firstWhere((t) => t.nome == 'Limpeza').id;
    manutencaoMotor = tipos
        .firstWhere((t) => t.nome == 'Manutenção do motor')
        .id;
    cloro = await ServicoProdutos(db).cadastrarManual(
      adm,
      const DadosProduto(
        marca: 'M',
        categoria: 'Cloro',
        nome: 'Cloro',
        unidade: 'kg',
      ),
    );
  });
  tearDown(() => db.close());

  test('último serviço e atendidos do dia ignoram cancelados', () async {
    expect(await servicos.ultimoServico(adm, cliente), isNull);
    final hoje = DateTime.now();
    final antigo = await servicos.registrar(
      adm,
      cliente,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: hoje.subtract(const Duration(days: 7)),
        descricao: 'semana passada',
      ),
    );
    await servicos.registrar(
      adm,
      cliente,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: hoje.subtract(const Duration(days: 1)),
        descricao: 'cancelado',
        situacao: SituacaoServico.cancelado,
      ),
    );
    final u = await servicos.ultimoServico(adm, cliente);
    expect(u!.id, antigo.servicoId);
    expect(await servicos.atendidosNoDia(adm, hoje), isEmpty);
    await servicos.registrar(
      adm,
      cliente,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: hoje,
      ),
    );
    expect(await servicos.atendidosNoDia(adm, hoje), {cliente});
    expect(
      await servicos.atendidosNoDia(adm, hoje.add(const Duration(days: 1))),
      isEmpty,
    );
  });

  test('tipos padrão do documento e criação de novos sem duplicar', () async {
    final tipos = await servicos.tipos(adm);
    expect(tipos.map((t) => t.nome), containsAll(tiposServicoPadrao));
    // IDs fixos: iguais no PC e no celular.
    expect(
      tipos.firstWhere((t) => t.nome == 'Limpeza').id,
      idFixo('tipo-servico/Limpeza'),
    );
    await servicos.criarTipo(tecnico, 'Aspiração');
    expect(
      () => servicos.criarTipo(adm, ' aspiracao '),
      throwsA(isA<ErroRegra>()),
    );
    expect(() => servicos.criarTipo(adm, 'LIMPEZA'), throwsA(isA<ErroRegra>()));
  });

  test('serviço com produto aplicado desconta o estoque uma vez', () async {
    await estoque.registrarEstoqueInicial(
      adm,
      cliente,
      cloro,
      5,
      data: DateTime(2026, 1, 1),
    );
    final id = novoId();
    for (var i = 0; i < 3; i++) {
      final r = await servicos.registrar(
        tecnico,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.rotina,
          data: DateTime(2026, 2, 1),
          descricao: 'Limpeza e tratamento',
          tecnicoId: tecnico,
          materiais: const [MaterialServico('Escova nova', '1 un')],
        ),
        aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 2)],
        id: id,
      );
      expect(r.servicoId, id);
    }
    expect(await estoque.saldo(adm, cliente, cloro), 3);
    final lista = await servicos.listar(adm, cliente);
    expect(lista, hasLength(1));
    final s = lista.single;
    expect(s.tipo.nome, 'Limpeza');
    expect(s.tecnicoNome, isNotNull);
    expect(s.materiais.single.descricao, 'Escova nova');
    expect(s.aplicacoes.single.aplicacao.quantidade, 2);
    final movs = await estoque.movimentacoes(adm, cliente, produtoId: cloro);
    final saida = movs.firstWhere((m) => !m.entrada).movimentacao;
    expect(saida.origemTipo, 'SERVICO');
    expect(saida.origemId, id);
  });

  test(
    'aplicação maior que o saldo grava o serviço e gera pendência',
    () async {
      final r = await servicos.registrar(
        tecnico,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.rotina,
          data: DateTime(2026, 2, 1),
        ),
        aplicacoes: [AplicacaoDados(produtoId: cloro, quantidade: 1)],
      );
      expect(r.pendencias, 1);
      expect(await servicos.listar(adm, cliente), hasLength(1));
      expect(await estoque.contarPendenciasAbertas(adm), 1);
    },
  );

  test(
    'manutenção fica no histórico do equipamento mesmo após substituição',
    () async {
      await servicos.registrar(
        tecnico,
        cliente,
        DadosServico(
          tipoId: manutencaoMotor,
          natureza: NaturezaServico.extra,
          data: DateTime(2026, 1, 10),
          descricao: 'Troca do selo mecânico',
          equipamentoIds: [motor],
          tipoManutencao: TipoManutencao.trocaPeca,
        ),
      );
      await servicos.registrarManutencao(
        adm,
        motor,
        DadosManutencao(
          data: DateTime(2026, 2, 1),
          tipo: TipoManutencao.reparo,
          descricao: 'Rebobinado',
        ),
      );
      final cats = await equipamentos.categorias(adm);
      final novo = await equipamentos.substituir(
        adm,
        motor,
        DadosEquipamento(
          identificacao: 'Motor novo',
          categoriaId: cats.firstWhere((c) => c.nome == 'Motores').id,
        ),
        motivo: 'Queimou',
        data: DateTime(2026, 3, 1),
      );

      final hist = await servicos.historicoEquipamento(adm, motor);
      expect(hist.map((e) => e.titulo), [
        'Substituído por "Motor novo"',
        'Reparo',
        'Troca de peça',
        'Instalação',
      ]);
      expect(hist[2].descricao, 'Troca do selo mecânico');
      expect(hist[2].servicoId, isNotNull);

      final histNovo = await servicos.historicoEquipamento(adm, novo);
      expect(histNovo.first.titulo, 'Entrou no lugar de "Motor da piscina"');

      // Manutenção avulsa em equipamento já substituído continua possível.
      await servicos.registrarManutencao(
        adm,
        motor,
        DadosManutencao(
          data: DateTime(2026, 3, 5),
          tipo: TipoManutencao.manutencao,
          descricao: 'Revisado para venda',
        ),
      );
      final doCliente = await servicos.manutencoesDoCliente(adm, cliente);
      expect(doCliente, hasLength(3));
      expect(doCliente.first.equipamento.identificacao, 'Motor da piscina');
    },
  );

  test('alterar guarda o histórico e manutenção exige equipamento', () async {
    expect(
      () => servicos.registrar(
        adm,
        cliente,
        DadosServico(
          tipoId: limpeza,
          natureza: NaturezaServico.extra,
          data: DateTime(2026, 1, 1),
          tipoManutencao: TipoManutencao.reparo,
        ),
      ),
      throwsA(isA<ErroRegra>()),
    );
    final r = await servicos.registrar(
      adm,
      cliente,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 1, 1),
        situacao: SituacaoServico.agendado,
      ),
    );
    await servicos.alterar(
      adm,
      r.servicoId,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026, 1, 1),
        situacao: SituacaoServico.concluido,
        descricao: 'Feito',
        equipamentoIds: [motor],
      ),
    );
    final s = await servicos.servico(adm, r.servicoId);
    expect(s.situacao, SituacaoServico.concluido);
    expect(s.equipamentos.single.id, motor);
    final hist = await servicos.historicoDoCliente(adm, cliente);
    final campos = hist.map((h) => h.registro.campo).toSet();
    expect(campos, containsAll(['situacao', 'descricao', 'equipamentos']));
    expect(hist.first.contexto, 'Serviço "Limpeza"');
  });

  test('anexos: guarda o arquivo uma vez, lista e exclui sem apagar', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_anexos_');
    addTearDown(() => tmp.delete(recursive: true));
    final anexos = ServicoAnexos(db, pasta: tmp.path);
    final bytes = List<int>.generate(1000, (i) => i % 256);
    final a = await anexos.adicionar(
      tecnico,
      clienteId: cliente,
      entidade: EntidadeAnexo.equipamento,
      entidadeId: motor,
      nomeArquivo: r'C:\Fotos\Motor.JPG',
      bytes: bytes,
      legenda: 'Placa do motor',
    );
    await anexos.adicionar(
      adm,
      clienteId: cliente,
      entidade: EntidadeAnexo.cliente,
      entidadeId: cliente,
      nomeArquivo: 'contrato.pdf',
      bytes: [1, 2, 3],
    );
    final lista = await anexos.listar(adm, cliente);
    expect(lista, hasLength(2));
    final foto = lista.firstWhere((x) => x.id == a);
    expect(foto.tipo, 'FOTO');
    expect(foto.nomeOriginal, 'Motor.JPG');
    expect(await anexos.arquivo(foto).readAsBytes(), bytes);
    expect(
      await anexos.listar(
        adm,
        cliente,
        entidade: EntidadeAnexo.equipamento,
        entidadeId: motor,
      ),
      hasLength(1),
    );
    expect(() => anexos.excluir(tecnico, a), throwsA(isA<AcessoNegado>()));
    await anexos.excluir(adm, a);
    expect(await anexos.listar(adm, cliente), hasLength(1));
    expect(await anexos.arquivo(foto).exists(), isTrue);
  });

  test('banco da Entrega 7 ganha as tabelas de serviços', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final c = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Antigo', tipo: TipoCliente.fixo));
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
    await banco.customStatement('PRAGMA user_version = 6');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final s = ServicoAtendimentos(banco);
    final tipos = await s.tipos(a);
    expect(tipos, hasLength(tiposServicoPadrao.length));
    await s.registrar(
      a,
      c,
      DadosServico(
        tipoId: tipos.first.id,
        natureza: NaturezaServico.rotina,
        data: DateTime(2026),
      ),
    );
    expect(await banco.servicos.count().getSingle(), 1);
  });
}
