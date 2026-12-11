import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  late AquaplinDb db;
  late String adm;
  late String gestor;
  late String tecnico;
  late ServicoClientes servico;
  var hoje = DateTime(2026, 12, 11, 10);

  setUp(() async {
    hoje = DateTime(2026, 12, 11, 10);
    db = AquaplinDb(NativeDatabase.memory());
    adm = await criarUsuario(db, Perfil.administrador);
    gestor = await criarUsuario(db, Perfil.gestor);
    tecnico = await criarUsuario(db, Perfil.tecnico);
    servico = ServicoClientes(db, relogio: () => hoje);
  });
  tearDown(() => db.close());

  group('Dias de atendimento', () {
    test('texto do banco na ordem da semana', () {
      expect(DiaSemana.paraTexto({DiaSemana.qui, DiaSemana.seg}), 'SEG,QUI');
      expect(DiaSemana.paraTexto({}), isNull);
      expect(DiaSemana.lerTexto('QUI,SEG'), {DiaSemana.seg, DiaSemana.qui});
      expect(DiaSemana.lerTexto(null), isEmpty);
      expect(DiaSemana.descrever({DiaSemana.sab, DiaSemana.ter}), 'Ter, Sáb');
      expect(DiaSemana.descrever({}), 'Não informado');
      expect(DiaSemana.daData(DateTime(2026, 12, 11)), DiaSemana.sex);
    });

    test('grava, altera, audita e filtra a lista por dia', () async {
      final a = await servico.criar(
        adm,
        const DadosCliente(
          nome: 'Ana',
          tipo: TipoCliente.fixo,
          diasAtendimento: {DiaSemana.seg, DiaSemana.qui},
        ),
      );
      final b = await servico.criar(
        adm,
        const DadosCliente(
          nome: 'Bruno',
          tipo: TipoCliente.fixo,
          diasAtendimento: {DiaSemana.ter},
        ),
      );
      await servico.criar(
        adm,
        const DadosCliente(nome: 'Carla', tipo: TipoCliente.fixo),
      );
      expect((await servico.ficha(adm, a)).diasAtendimento, {
        DiaSemana.seg,
        DiaSemana.qui,
      });

      Future<List<String>> doDia(DiaSemana d) async => [
        for (final r in (await servico.pesquisar(
          tecnico,
          FiltroClientes(dia: d),
        )).itens)
          r.cliente.nome,
      ];
      expect(await doDia(DiaSemana.seg), ['Ana']);
      expect(await doDia(DiaSemana.ter), ['Bruno']);
      expect(await doDia(DiaSemana.dom), isEmpty);
      expect((await servico.pesquisar(adm)).total, 3);

      final ficha = await servico.ficha(adm, b);
      final d = ficha.dados;
      await servico.alterar(
        gestor,
        b,
        DadosCliente(
          nome: d.nome,
          tipo: d.tipo,
          diasAtendimento: {DiaSemana.ter, DiaSemana.sex},
        ),
      );
      expect(await doDia(DiaSemana.sex), ['Bruno']);
      final hist = await servico.historicoAlteracoes(adm, b);
      expect(
        hist.where((h) => h.registro.campo == 'dias_atendimento'),
        hasLength(1),
      );
    });

    test(
      'sem dias informados (ex.: importação) mantém os já gravados',
      () async {
        final id = await servico.criar(
          adm,
          const DadosCliente(
            nome: 'Ana',
            tipo: TipoCliente.fixo,
            diasAtendimento: {DiaSemana.qua},
          ),
        );
        await servico.alterar(
          adm,
          id,
          const DadosCliente(nome: 'Ana Maria', tipo: TipoCliente.fixo),
        );
        expect((await servico.ficha(adm, id)).diasAtendimento, {DiaSemana.qua});
        await servico.alterar(
          adm,
          id,
          const DadosCliente(
            nome: 'Ana Maria',
            tipo: TipoCliente.fixo,
            diasAtendimento: {},
          ),
        );
        expect((await servico.ficha(adm, id)).diasAtendimento, isEmpty);
      },
    );
  });

  group('Reajuste em lote', () {
    test(
      'prévia, arredondamento, pula quem já tem e grava histórico',
      () async {
        Future<String> cliente(String nome, double? valor) async {
          final id = await servico.criar(
            adm,
            DadosCliente(nome: nome, tipo: TipoCliente.fixo),
          );
          if (valor != null) {
            await servico.reajustarMensalidade(
              adm,
              id,
              valor: valor,
              vigenteDesde: DateTime(2026, 1, 1),
            );
          }
          return id;
        }

        final ana = await cliente('Ana', 200);
        final bia = await cliente('Bia', 333.33);
        await cliente('Caio', null); // sem mensalidade: fora
        final duda = await cliente('Duda', 150);
        await servico.reajustarMensalidade(
          adm,
          duda,
          valor: 160,
          vigenteDesde: DateTime(2027, 1, 1),
        );

        final previa = await servico.previaReajusteEmLote(
          adm,
          percentual: 5,
          vigenteDesde: DateTime(2027, 1, 1),
        );
        expect(previa.map((p) => p.clienteNome), ['Ana', 'Bia', 'Duda']);
        expect(previa[0].valorNovo, 210);
        expect(previa[1].valorNovo, 350); // 349,9965 → 350,00
        expect(previa[2].jaTemReajuste, isTrue);
        final inteiro = await servico.previaReajusteEmLote(
          adm,
          percentual: 7,
          vigenteDesde: DateTime(2027, 1, 1),
          arredondarReais: true,
        );
        expect(inteiro[0].valorNovo, 214);

        expect(
          () => servico.previaReajusteEmLote(
            tecnico,
            percentual: 5,
            vigenteDesde: DateTime(2027),
          ),
          throwsA(isA<AcessoNegado>()),
        );

        final n = await servico.reajustarEmLote(
          gestor,
          previa,
          vigenteDesde: DateTime(2027, 1, 1),
          motivo: 'Reajuste anual 5%',
        );
        expect(n, 2);
        final hist = await servico.historicoMensalidades(adm, ana);
        expect(hist.first.valor, 210);
        expect(hist.first.valorAnterior, 200);
        expect(hist.first.motivo, 'Reajuste anual 5%');
        expect((await servico.historicoMensalidades(adm, bia)), hasLength(2));
        expect((await servico.historicoMensalidades(adm, duda)), hasLength(2));
      },
    );
  });

  group('Mensalidade', () {
    late String cliente;
    setUp(() async {
      cliente = await servico.criar(
        adm,
        const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo),
      );
    });

    test('reajuste guarda histórico com valor anterior e quem fez', () async {
      expect((await servico.mensalidade(adm, cliente)).vazia, isTrue);
      await servico.reajustarMensalidade(
        adm,
        cliente,
        valor: 250,
        vigenteDesde: DateTime(2026, 1, 1),
      );
      hoje = hoje.add(const Duration(minutes: 1));
      await servico.reajustarMensalidade(
        gestor,
        cliente,
        valor: 280.456,
        vigenteDesde: DateTime(2026, 12, 1, 15),
        motivo: '  Reajuste anual ',
      );
      final sit = await servico.mensalidade(adm, cliente);
      expect(sit.atual!.valor, 280.46);
      expect(sit.atual!.vigenteDesde, DateTime(2026, 12, 1));
      expect(sit.proxima, isNull);

      final hist = await servico.historicoMensalidades(gestor, cliente);
      expect(hist, hasLength(2));
      expect(hist.first.valor, 280.46);
      expect(hist.first.valorAnterior, 250);
      expect(hist.first.motivo, 'Reajuste anual');
      expect(hist.first.usuarioNome, 'Usuário Gestor');
      expect(hist.last.valorAnterior, isNull);
      expect(await db.auditoria.count().getSingle(), greaterThanOrEqualTo(3));
    });

    test('reajuste com data futura aparece como próximo', () async {
      await servico.reajustarMensalidade(
        adm,
        cliente,
        valor: 250,
        vigenteDesde: DateTime(2026, 6, 1),
      );
      await servico.reajustarMensalidade(
        adm,
        cliente,
        valor: 300,
        vigenteDesde: DateTime(2027, 1, 1),
      );
      var sit = await servico.mensalidade(adm, cliente);
      expect(sit.atual!.valor, 250);
      expect(sit.proxima!.valor, 300);

      hoje = DateTime(2027, 1, 1, 8);
      sit = await servico.mensalidade(adm, cliente);
      expect(sit.atual!.valor, 300);
      expect(sit.proxima, isNull);
    });

    test('valor inválido é recusado', () async {
      for (final v in [0.0, -10.0, double.nan]) {
        await expectLater(
          servico.reajustarMensalidade(
            adm,
            cliente,
            valor: v,
            vigenteDesde: hoje,
          ),
          throwsA(isA<ErroRegra>()),
        );
      }
    });

    test('técnico não vê nem altera a mensalidade', () async {
      await servico.reajustarMensalidade(
        adm,
        cliente,
        valor: 250,
        vigenteDesde: hoje,
      );
      await expectLater(
        servico.mensalidade(tecnico, cliente),
        throwsA(isA<AcessoNegado>()),
      );
      await expectLater(
        servico.historicoMensalidades(tecnico, cliente),
        throwsA(isA<AcessoNegado>()),
      );
      await expectLater(
        servico.reajustarMensalidade(
          tecnico,
          cliente,
          valor: 1,
          vigenteDesde: hoje,
        ),
        throwsA(isA<AcessoNegado>()),
      );
    });

    test('valores não vão para o celular, os dias vão', () async {
      await servico.reajustarMensalidade(
        adm,
        cliente,
        valor: 250,
        vigenteDesde: hoje,
      );
      final d = (await servico.ficha(adm, cliente)).dados;
      await servico.alterar(
        adm,
        cliente,
        DadosCliente(
          nome: d.nome,
          tipo: d.tipo,
          diasAtendimento: {DiaSemana.sab},
        ),
      );
      final foto = await tirarFoto(db, tecnico);
      expect(foto.containsKey('mensalidades'), isFalse);
      expect(foto['clientes']!.single['dias_atendimento'], 'SAB');
    });

    test('celular com versão antiga ignora colunas que não conhece', () async {
      final foto = await tirarFoto(db, tecnico);
      final linhas = [
        for (final l in foto['clientes']!) {...l, 'coluna_do_futuro': 1},
      ];
      await db.transaction(() => aplicarFoto(db, {'clientes': linhas}));
      expect(await db.clientes.count().getSingle(), 1);
    });
  });
}
