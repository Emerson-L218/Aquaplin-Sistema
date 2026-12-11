import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  group('Cálculo do volume', () {
    test('retangular: exemplo do print (8 × 4 × 1,40 = 44,80 m³)', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.retangular,
          comprimento: 8,
          largura: 4,
          profundidadeMinima: 1.2,
          profundidadeMaxima: 1.6,
        ),
      );
      expect(c.profundidadeMedia, closeTo(1.4, 1e-9));
      expect(c.volumeM3, closeTo(44.8, 1e-9));
      expect(c.volumeArredondado, 44.8);
      expect(c.litros, 44800);
      expect(c.resumo, '44,80 m³ (44.800 litros)');
      expect(
        c.memoria,
        'Profundidade média = (1,20 + 1,60) ÷ 2 = 1,40 m\n'
        'Retangular: Comprimento × Largura × Profundidade média\n'
        'Volume = 8,00 m × 4,00 m × 1,40 m = 44,80 m³ (44.800 litros)',
      );
    });

    test('quadrada: lado × lado × profundidade média', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.quadrada,
          comprimento: 5,
          profundidadeMinima: 1,
          profundidadeMaxima: 2,
        ),
      );
      expect(c.volumeM3, closeTo(37.5, 1e-9));
      expect(c.memoria, contains('5,00 m × 5,00 m × 1,50 m'));
    });

    test('circular: (π × D² ÷ 4) × profundidade média', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.circular,
          diametro: 4,
          profundidadeMinima: 1.4,
          profundidadeMaxima: 1.4,
        ),
      );
      // π × 16 ÷ 4 × 1,4 = 17,5929…
      expect(c.volumeM3, closeTo(17.592918860, 1e-6));
      expect(c.volumeArredondado, 17.59);
      expect(c.litros, 17593);
      expect(c.memoria, contains('(π × 4,00² ÷ 4) × 1,40 m = 17,59 m³'));
    });

    test('oval: (π × C × L ÷ 4) × profundidade média', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.oval,
          comprimento: 6,
          largura: 3,
          profundidadeMinima: 1,
          profundidadeMaxima: 1.6,
        ),
      );
      // π × 18 ÷ 4 × 1,3 = 18,3783…
      expect(c.volumeM3, closeTo(18.378317, 1e-6));
      expect(c.resumo, '18,38 m³ (18.378 litros)');
    });

    test('profundidade média manual substitui a média calculada', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.retangular,
          comprimento: 10,
          largura: 5,
          profundidadeMinima: 0.4,
          profundidadeMaxima: 2.2,
          profundidadeMediaInformada: 1.5,
        ),
      );
      expect(c.profundidadeMedia, 1.5);
      expect(c.volumeM3, closeTo(75, 1e-9));
      expect(c.memoria, startsWith('Profundidade média informada manualmente'));
    });

    test('com uma só profundidade, ela é a profundidade única', () {
      final c = calcularVolume(
        const MedidasPiscina(
          formato: FormatoPiscina.retangular,
          comprimento: 3,
          largura: 2,
          profundidadeMaxima: 0.6,
        ),
      );
      expect(c.profundidadeMedia, 0.6);
      expect(c.memoria, startsWith('Profundidade única = 0,60 m'));
    });

    test('recusa medidas faltando, zeradas, invertidas ou exageradas', () {
      List<String> problemas(MedidasPiscina m) => m.problemas();
      expect(
        problemas(
          const MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: 8,
            profundidadeMinima: 1,
          ),
        ),
        contains('Informe a largura.'),
      );
      expect(
        problemas(
          const MedidasPiscina(formato: FormatoPiscina.circular, diametro: 4),
        ).single,
        contains('profundidade mínima e a máxima'),
      );
      expect(
        problemas(
          const MedidasPiscina(
            formato: FormatoPiscina.quadrada,
            comprimento: 0,
            profundidadeMinima: 1,
          ),
        ),
        contains('Lado deve ser maior que zero.'),
      );
      expect(
        problemas(
          const MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: 8,
            largura: 4,
            profundidadeMinima: 1.6,
            profundidadeMaxima: 1.2,
          ),
        ),
        contains('A profundidade máxima não pode ser menor que a mínima.'),
      );
      expect(
        problemas(
          const MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: 8,
            largura: 4,
            profundidadeMinima: 140,
          ),
        ).single,
        contains('Confira se está em metros'),
      );
      expect(
        () => calcularVolume(
          const MedidasPiscina(formato: FormatoPiscina.oval, comprimento: 1),
        ),
        throwsArgumentError,
      );
    });

    test('números no formato brasileiro', () {
      expect(formatarNumero(1234.5), '1.234,50');
      expect(formatarNumero(0.005), '0,01');
      expect(formatarInteiro(1234567), '1.234.567');
      expect(lerDecimal('1,40'), 1.4);
      expect(lerDecimal('1.40'), 1.4);
      expect(lerDecimal(' 8 m'), 8);
      expect(lerDecimal('1.234,5'), 1234.5);
      expect(lerDecimal(''), isNull);
      expect(() => lerDecimal('abc'), throwsFormatException);
      expect(validarDecimal('1,4'), isNull);
      expect(validarDecimal('x'), isNotNull);
    });
  });

  group('Cadastro de piscinas', () {
    late AquaplinDb db;
    late String adm;
    late String gestor;
    late String tecnico;
    late ServicoClientes clientes;
    late ServicoPiscinas piscinas;
    late String clienteId;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      adm = await criarUsuario(db, Perfil.administrador);
      gestor = await criarUsuario(db, Perfil.gestor);
      tecnico = await criarUsuario(db, Perfil.tecnico);
      clientes = ServicoClientes(db);
      piscinas = ServicoPiscinas(db);
      clienteId = await clientes.criar(
        gestor,
        const DadosCliente(nome: 'João da Silva', tipo: TipoCliente.fixo),
      );
    });
    tearDown(() => db.close());

    DadosPiscina dados(
      String nome, {
      double comprimento = 8,
      double largura = 4,
      EnderecoPiscina? outroEndereco,
    }) => DadosPiscina(
      identificacao: nome,
      medidas: MedidasPiscina(
        formato: FormatoPiscina.retangular,
        comprimento: comprimento,
        largura: largura,
        profundidadeMinima: 1.2,
        profundidadeMaxima: 1.6,
      ),
      material: 'Alvenaria',
      cascata: true,
      outroEndereco: outroEndereco,
    );

    test('grava volume e memória calculados pelo núcleo', () async {
      final id = await piscinas.criar(gestor, clienteId, dados('Principal'));
      final f = await piscinas.ficha(gestor, id);
      expect(f.piscina.volumeM3, closeTo(44.8, 1e-9));
      expect(f.piscina.profundidadeMedia, closeTo(1.4, 1e-9));
      expect(f.piscina.memoriaCalculo, contains('44,80 m³'));
      expect(f.piscina.profundidadeMediaManual, isFalse);
      expect(f.acessorios, ['Cascata']);
      expect(f.resumoMedidas, '8,00 × 4,00 m · prof. média 1,40 m');
      expect(f.outroEndereco, isNull);
    });

    test(
      'um cliente pode ter várias piscinas, em endereços diferentes',
      () async {
        await piscinas.criar(gestor, clienteId, dados('Adulto'));
        await piscinas.criar(
          gestor,
          clienteId,
          dados(
            'Casa de praia',
            comprimento: 5,
            largura: 3,
            outroEndereco: const EnderecoPiscina(
              logradouro: 'Av. Beira Mar',
              numero: '50',
              cidade: 'Garopaba',
              uf: 'sc',
            ),
          ),
        );
        final lista = await piscinas.listar(tecnico, clienteId);
        expect(lista.map((p) => p.piscina.identificacao), [
          'Adulto',
          'Casa de praia',
        ]);
        final praia = lista.last;
        expect(praia.outroEndereco!.uf, 'SC');
        expect(praia.outroEndereco!.principal, isFalse);
        expect(
          praia.dados.outroEndereco!.resumo,
          'Av. Beira Mar, 50 – Garopaba/SC',
        );
        expect(
          await piscinas.volumeTotal(gestor, clienteId),
          closeTo(44.8 + 5 * 3 * 1.4, 1e-9),
        );
        // O endereço principal do cliente não muda.
        final ficha = await clientes.ficha(gestor, clienteId);
        expect(ficha.endereco!.logradouro, isNull);
      },
    );

    test('não aceita dois nomes iguais no mesmo cliente', () async {
      await piscinas.criar(gestor, clienteId, dados('Principal'));
      expect(
        () => piscinas.criar(gestor, clienteId, dados('PRINCIPAL ')),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('alterar recalcula o volume e registra o histórico', () async {
      final id = await piscinas.criar(gestor, clienteId, dados('Principal'));
      await piscinas.alterar(adm, id, dados('Principal', comprimento: 10));
      final f = await piscinas.ficha(gestor, id);
      expect(f.piscina.volumeM3, closeTo(56, 1e-9));
      expect(f.piscina.versao, 2);
      final h = await piscinas.historicoDoCliente(gestor, clienteId);
      final campos = {
        for (final i in h)
          if (i.registro.campo != null)
            i.registro.campo!: (i.registro.valorAnterior, i.registro.valorNovo),
      };
      expect(campos['comprimento'], ('8,00', '10,00'));
      expect(campos['volume_m3'], ('44,80', '56,00'));
      expect(h.first.contexto, 'Piscina "Principal"');
      expect(h.last.registro.operacao, OperacaoAuditoria.criacao);
    });

    test('dados inválidos não são gravados', () async {
      expect(
        () => piscinas.criar(
          gestor,
          clienteId,
          const DadosPiscina(
            identificacao: 'Sem medidas',
            medidas: MedidasPiscina(formato: FormatoPiscina.circular),
          ),
        ),
        throwsA(isA<ErroRegra>()),
      );
      expect(await db.piscinas.count().getSingle(), 0);
    });

    test('técnico consulta mas não cadastra piscina', () async {
      expect(
        () => piscinas.criar(tecnico, clienteId, dados('X')),
        throwsA(isA<AcessoNegado>()),
      );
      final id = await piscinas.criar(gestor, clienteId, dados('Principal'));
      expect(
        (await piscinas.ficha(tecnico, id)).piscina.identificacao,
        'Principal',
      );
      expect(
        () => piscinas.desativar(tecnico, id),
        throwsA(isA<AcessoNegado>()),
      );
    });

    test(
      'desativar e reativar preservam tudo; total só soma as ativas',
      () async {
        final a = await piscinas.criar(gestor, clienteId, dados('Adulto'));
        await piscinas.criar(gestor, clienteId, dados('Infantil'));
        await piscinas.desativar(gestor, a, motivo: 'Aterrada');
        var lista = await piscinas.listar(gestor, clienteId);
        expect(lista.last.piscina.identificacao, 'Adulto');
        expect(lista.last.desativada, isTrue);
        expect(lista.last.piscina.motivoArquivamento, 'Aterrada');
        expect(
          await piscinas.listar(gestor, clienteId, incluirDesativadas: false),
          hasLength(1),
        );
        expect(
          await piscinas.volumeTotal(gestor, clienteId),
          closeTo(44.8, 1e-9),
        );
        expect(
          () => piscinas.alterar(gestor, a, dados('Adulto')),
          throwsA(isA<ErroRegra>()),
        );
        await piscinas.reativar(gestor, a);
        lista = await piscinas.listar(gestor, clienteId);
        expect(lista.every((p) => !p.desativada), isTrue);
        expect(lista.first.piscina.volumeM3, closeTo(44.8, 1e-9));
      },
    );

    test('cliente arquivado: piscinas ficam guardadas e só leitura', () async {
      final id = await piscinas.criar(gestor, clienteId, dados('Principal'));
      await clientes.arquivar(gestor, clienteId);
      expect(await piscinas.listar(gestor, clienteId), hasLength(1));
      expect(
        () => piscinas.alterar(gestor, id, dados('Principal')),
        throwsA(isA<ErroRegra>()),
      );
      await clientes.reativar(gestor, clienteId);
      await piscinas.alterar(gestor, id, dados('Principal', comprimento: 9));
    });

    test(
      'cliente com piscina não pode ser excluído; piscina por engano sim',
      () async {
        final id = await piscinas.criar(gestor, clienteId, dados('Engano'));
        expect(
          () => clientes.excluir(adm, clienteId),
          throwsA(isA<ErroRegra>()),
        );
        await piscinas.excluir(gestor, id);
        expect(await piscinas.listar(gestor, clienteId), isEmpty);
        expect(() => piscinas.ficha(gestor, id), throwsA(isA<ErroRegra>()));
        // O registro continua no banco, marcado como excluído.
        expect(await db.piscinas.count().getSingle(), 1);
        await clientes.excluir(adm, clienteId);
      },
    );
  });

  test(
    'banco da Entrega 3 ganha a tabela de piscinas sem perder dados',
    () async {
      final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
      addTearDown(() => tmp.delete(recursive: true));
      final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));

      var db = AquaplinDb(NativeDatabase(arquivo));
      final adm = await criarUsuario(
        db,
        Perfil.administrador,
        login: 'emerson',
      );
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
        'piscinas',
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
      await db.customStatement('PRAGMA user_version = 2');
      await db.close();

      db = AquaplinDb(NativeDatabase(arquivo));
      addTearDown(db.close);
      final id = await ServicoPiscinas(db).criar(
        adm,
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
      expect(
        (await ServicoPiscinas(db).ficha(adm, id)).piscina.volumeM3,
        closeTo(16, 1e-9),
      );
      expect(
        (await ServicoClientes(db).ficha(adm, clienteId)).cliente.nome,
        'Cliente antigo',
      );
    },
  );
}
