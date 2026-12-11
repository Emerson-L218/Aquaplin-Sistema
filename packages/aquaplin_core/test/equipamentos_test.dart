import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  group('Cálculo de consumo', () {
    test('exemplo do documento: 1.000 W × 8 h × 30 dias = 240 kWh', () {
      final c = calcularConsumo(
        potencia: 1000,
        unidade: UnidadePotencia.watt,
        regime: const DadosRegime(horasDia: 8, diasMes: 30),
      );
      expect(c.potenciaKw, 1);
      expect(c.kwhMes, closeTo(240, 1e-9));
      expect(c.linhas.first, 'Potência = 1.000 W ÷ 1.000 = 1,000 kW');
      expect(
        c.linhas.last,
        'Consumo = 1,000 kW × 8 h/dia × 30 dias = 240,00 kWh/mês (estimativa)',
      );
      expect(c.custo(0.85), closeTo(204, 1e-9));
    });

    test('kW e CV são convertidos; quantidade multiplica', () {
      expect(potenciaEmKw(1.5, UnidadePotencia.quilowatt), 1.5);
      expect(potenciaEmKw(1, UnidadePotencia.cv), closeTo(0.7355, 1e-12));
      final c = calcularConsumo(
        potencia: 0.5,
        unidade: UnidadePotencia.cv,
        regime: const DadosRegime(quantidade: 2, horasDia: 6, diasMes: 30),
      );
      // 0,5 CV = 0,36775 kW × 2 × 6 × 30 = 132,39 kWh
      expect(c.kwhMes, closeTo(132.39, 1e-9));
      expect(c.memoria, contains('0,5 CV'.replaceAll('0,5', '0,50')));
      expect(c.memoria, contains('× 2 unidades'));
    });

    test('valida potência e horário', () {
      expect(problemasPotencia(null, UnidadePotencia.watt), isNotEmpty);
      expect(problemasPotencia(0, UnidadePotencia.watt), isNotEmpty);
      expect(
        problemasPotencia(750, UnidadePotencia.quilowatt).single,
        contains('Confira a unidade'),
      );
      expect(problemasPotencia(750, UnidadePotencia.watt), isEmpty);
      expect(
        const DadosRegime(horasDia: 25, diasMes: 30).problemas(),
        isNotEmpty,
      );
      expect(
        const DadosRegime(horasDia: 8, diasMes: 32).problemas(),
        isNotEmpty,
      );
      expect(
        const DadosRegime(quantidade: 0, horasDia: 8, diasMes: 30).problemas(),
        isNotEmpty,
      );
    });
  });

  group('Equipamentos', () {
    late AquaplinDb db;
    late String adm;
    late String gestor;
    late String tecnico;
    late DateTime agora;
    late ServicoEquipamentos servico;
    late String clienteId;
    late String motores;
    late String filtros;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      adm = await criarUsuario(db, Perfil.administrador);
      gestor = await criarUsuario(db, Perfil.gestor);
      tecnico = await criarUsuario(db, Perfil.tecnico);
      agora = DateTime(2026, 12, 1, 9);
      servico = ServicoEquipamentos(db, relogio: () => agora);
      clienteId = await ServicoClientes(
        db,
      ).criar(gestor, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
      final cats = await servico.categorias(gestor);
      motores = cats
          .firstWhere((c) => c.grupo == 'ELETRICO' && c.nome == 'Motores')
          .id;
      filtros = cats
          .firstWhere((c) => c.grupo == 'HIDRAULICO' && c.nome == 'Filtros')
          .id;
    });
    tearDown(() => db.close());

    DadosEquipamento motor(String nome, {double watts = 1000}) =>
        DadosEquipamento(
          identificacao: nome,
          categoriaId: motores,
          marca: 'Dancor',
          potencia: watts,
          unidadePotencia: UnidadePotencia.watt,
          tensao: '220 V',
        );

    test(
      'categorias padrão do documento, com ID fixo e sem duplicar',
      () async {
        final cats = await servico.categorias(gestor);
        final total = categoriasPadrao.values.fold(0, (s, l) => s + l.length);
        expect(cats, hasLength(total));
        expect(cats.first.grupo, 'HIDRAULICO');
        expect(
          cats.where((c) => c.grupo == 'HIDRAULICO').last.nome,
          'Outros',
          reason: '"Outros" por último no grupo',
        );
        expect(motores, idFixo('categoria-equipamento/ELETRICO/Motores'));
        // Reabrir o banco não duplica.
        await db.sincronizarCatalogo();
        expect(await servico.categorias(gestor), hasLength(total));
        // Categoria nova; repetir o nome devolve a mesma.
        final a = await servico.criarCategoria(
          tecnico,
          GrupoEquipamento.acessorio,
          'Escadas',
        );
        final b = await servico.criarCategoria(
          gestor,
          GrupoEquipamento.acessorio,
          ' escadas ',
        );
        expect(a, b);
      },
    );

    test('vários motores no mesmo cliente, cada um com seu consumo', () async {
      await servico.criar(
        gestor,
        clienteId,
        motor('Motor da piscina'),
        regime: const DadosRegime(horasDia: 8, diasMes: 30),
      );
      await servico.criar(
        gestor,
        clienteId,
        motor('Motor da cascata', watts: 500),
        regime: const DadosRegime(horasDia: 2, diasMes: 20),
      );
      await servico.criar(
        gestor,
        clienteId,
        DadosEquipamento(identificacao: 'Filtro', categoriaId: filtros),
      );
      final lista = await servico.listar(tecnico, clienteId);
      expect(lista, hasLength(3));
      final h = await servico.historicoDoCliente(gestor, clienteId);
      expect(h, hasLength(3), reason: 'criação dos 3 equipamentos');
      final resumo = await servico.resumoConsumo(gestor, clienteId);
      expect(resumo.itens, hasLength(2));
      expect(resumo.totalKwh, closeTo(240 + 20, 1e-9));
      expect(resumo.custoTotal, isNull, reason: 'sem tarifa');
      await servico.definirTarifa(gestor, clienteId, 0.9);
      final r2 = await servico.resumoConsumo(gestor, clienteId);
      expect(r2.custoTotal, closeTo(260 * 0.9, 1e-9));
    });

    test(
      'identificação repetida entre equipamentos em uso é recusada',
      () async {
        await servico.criar(gestor, clienteId, motor('Motor da piscina'));
        expect(
          () => servico.criar(gestor, clienteId, motor('MOTOR DA PISCINA')),
          throwsA(isA<ErroRegra>()),
        );
      },
    );

    test('mudar o horário guarda o anterior no histórico', () async {
      final id = await servico.criar(
        gestor,
        clienteId,
        motor('Motor da piscina'),
        regime: const DadosRegime(horasDia: 8, diasMes: 30),
      );
      agora = DateTime(2027, 1, 10);
      await servico.alterarRegime(
        tecnico,
        id,
        const DadosRegime(horasDia: 6, diasMes: 30),
      );
      final regimes = await servico.historicoRegimes(gestor, id);
      expect(regimes, hasLength(2));
      expect(regimes.first.horasDia, 6);
      expect(regimes.first.vigenteAte, isNull);
      expect(regimes.last.horasDia, 8);
      expect(regimes.last.vigenteAte, DateTime(2027, 1, 10));
      final f = await servico.ficha(gestor, id);
      expect(f.consumo!.kwhMes, closeTo(180, 1e-9));
      // Mesmo horário de novo não cria outro registro.
      await servico.alterarRegime(
        tecnico,
        id,
        const DadosRegime(horasDia: 6, diasMes: 30),
      );
      expect(await servico.historicoRegimes(gestor, id), hasLength(2));
      final h = await servico.historicoDoCliente(gestor, clienteId);
      expect(
        h.any(
          (i) =>
              i.registro.campo == 'regime' &&
              i.registro.valorAnterior == '1 × 8,00 h/dia × 30,00 dias/mês',
        ),
        isTrue,
      );
    });

    test(
      'substituir mantém o antigo com histórico e o novo herda o horário',
      () async {
        final antigo = await servico.criar(
          gestor,
          clienteId,
          motor('Motor da piscina'),
          regime: const DadosRegime(horasDia: 8, diasMes: 30),
        );
        agora = DateTime(2027, 2, 1);
        final novo = await servico.substituir(
          gestor,
          antigo,
          motor('Motor da piscina', watts: 750),
          motivo: 'Queimou',
        );
        final fa = await servico.ficha(gestor, antigo);
        expect(fa.situacao, SituacaoEquipamento.substituido);
        expect(fa.equipamento.substituidoPorId, novo);
        expect(fa.substitutoNome, 'Motor da piscina');
        expect(fa.equipamento.motivoRetirada, 'Queimou');
        expect(fa.regime, isNull, reason: 'regime encerrado');
        expect(await servico.historicoRegimes(gestor, antigo), hasLength(1));
        final fn = await servico.ficha(gestor, novo);
        expect(fn.emUso, isTrue);
        expect(fn.consumo!.kwhMes, closeTo(180, 1e-9));
        final resumo = await servico.resumoConsumo(gestor, clienteId);
        expect(resumo.itens.single.ficha.id, novo);
        expect(
          () => servico.alterar(gestor, antigo, motor('X')),
          throwsA(isA<ErroRegra>()),
        );
        expect(
          () => servico.reativar(gestor, antigo),
          throwsA(isA<ErroRegra>()),
        );
        expect(
          () => servico.excluir(gestor, novo),
          throwsA(isA<ErroRegra>()),
          reason: 'o novo entrou no lugar de outro',
        );
      },
    );

    test('retirar e reativar', () async {
      final id = await servico.criar(
        gestor,
        clienteId,
        motor('Motor do aquecedor'),
        regime: const DadosRegime(horasDia: 4, diasMes: 30),
      );
      await servico.retirar(gestor, id, motivo: 'Desligado no inverno');
      expect((await servico.resumoConsumo(gestor, clienteId)).itens, isEmpty);
      expect(
        await servico.listar(gestor, clienteId, incluirForaDeUso: false),
        isEmpty,
      );
      await servico.reativar(gestor, id);
      final f = await servico.ficha(gestor, id);
      expect(f.emUso, isTrue);
      expect(f.regime, isNull, reason: 'horário precisa ser informado de novo');
    });

    test('alterar registra cada campo no histórico', () async {
      final id = await servico.criar(gestor, clienteId, motor('Motor'));
      await servico.alterar(
        gestor,
        id,
        DadosEquipamento(
          identificacao: 'Motor',
          categoriaId: motores,
          marca: 'Jacuzzi',
          potencia: 1,
          unidadePotencia: UnidadePotencia.cv,
          tensao: '220 V',
          estado: EstadoConservacao.bom,
        ),
      );
      final h = await servico.historicoDoCliente(gestor, clienteId);
      final campos = {
        for (final i in h)
          if (i.registro.campo != null)
            i.registro.campo!: (i.registro.valorAnterior, i.registro.valorNovo),
      };
      expect(campos['marca'], ('Dancor', 'Jacuzzi'));
      expect(campos['potencia'], ('1.000 W', '1,00 CV'));
      expect(campos['estado_conservacao'], (null, 'Bom'));
      expect(h.first.contexto, 'Equipamento "Motor"');
    });

    test(
      'ligado a uma piscina do próprio cliente; piscina não é excluída',
      () async {
        final piscinas = ServicoPiscinas(db);
        final pid = await piscinas.criar(
          gestor,
          clienteId,
          const DadosPiscina(
            identificacao: 'Principal',
            medidas: MedidasPiscina(
              formato: FormatoPiscina.quadrada,
              comprimento: 4,
              profundidadeMinima: 1,
            ),
          ),
        );
        final id = await servico.criar(
          gestor,
          clienteId,
          DadosEquipamento(
            identificacao: 'Filtro',
            categoriaId: filtros,
            piscinaId: pid,
          ),
        );
        expect((await servico.ficha(gestor, id)).piscinaNome, 'Principal');
        expect(() => piscinas.excluir(gestor, pid), throwsA(isA<ErroRegra>()));
        final outro = await ServicoClientes(db).criar(
          gestor,
          const DadosCliente(nome: 'Outro', tipo: TipoCliente.fixo),
        );
        expect(
          () => servico.criar(
            gestor,
            outro,
            DadosEquipamento(
              identificacao: 'Filtro',
              categoriaId: filtros,
              piscinaId: pid,
            ),
          ),
          throwsA(isA<ErroRegra>()),
        );
      },
    );

    test('permissões e tarifa', () async {
      // Técnico registra equipamento (permissão padrão), mas não a tarifa.
      await servico.criar(tecnico, clienteId, motor('Motor'));
      expect(
        () => servico.definirTarifa(tecnico, clienteId, 0.8),
        throwsA(isA<AcessoNegado>()),
      );
      expect(
        () => servico.definirTarifa(gestor, clienteId, 0),
        throwsA(isA<ErroRegra>()),
      );
      await servico.definirTarifa(adm, clienteId, 0.8);
      agora = DateTime(2027, 3, 1);
      await servico.definirTarifa(adm, clienteId, 0.95);
      expect((await servico.tarifaAtual(gestor, clienteId))!.valorKwh, 0.95);
      expect(await db.select(db.tarifasEnergia).get(), hasLength(2));
    });

    test('cliente com equipamento não pode ser excluído', () async {
      final id = await servico.criar(gestor, clienteId, motor('Motor'));
      expect(
        () => ServicoClientes(db).excluir(adm, clienteId),
        throwsA(isA<ErroRegra>()),
      );
      await servico.excluir(gestor, id);
      expect(await servico.listar(gestor, clienteId), isEmpty);
      await ServicoClientes(db).excluir(adm, clienteId);
    });
  });

  test('banco da Entrega 4 ganha as tabelas de equipamentos', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));

    var db = AquaplinDb(NativeDatabase(arquivo));
    final adm = await criarUsuario(db, Perfil.administrador, login: 'emerson');
    final clienteId = await ServicoClientes(db).criar(
      adm,
      const DadosCliente(nome: 'Cliente antigo', tipo: TipoCliente.fixo),
    );
    await db.customStatement('DROP TABLE mensalidades');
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
      'importacoes_produtos',
      'produtos',
      'categorias_produto',
      'tarifas_energia',
      'regimes_funcionamento',
      'equipamentos',
      'categorias_equipamento',
    ]) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('ALTER TABLE dispositivos DROP COLUMN chave');
    await db.customStatement(
      'ALTER TABLE dispositivos DROP COLUMN chave_pareamento',
    );
    await db.customStatement(
      'ALTER TABLE dispositivos DROP COLUMN pareamento_expira_em',
    );
    await db.customStatement(
      'ALTER TABLE clientes DROP COLUMN dias_atendimento',
    );
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(db.close);
    final s = ServicoEquipamentos(db);
    final cats = await s.categorias(adm);
    expect(cats, isNotEmpty);
    await s.criar(
      adm,
      clienteId,
      DadosEquipamento(identificacao: 'Motor', categoriaId: cats.first.id),
    );
    expect(await db.equipamentos.count().getSingle(), 1);
  });
}
