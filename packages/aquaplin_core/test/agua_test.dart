import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('faixas e cores', () {
    test('verde, amarelo e vermelho pelo pH padrão', () {
      final f = ParametroAgua.ph.faixaPadrao;
      expect(f.avaliar(7.4), SituacaoAgua.ideal);
      expect(f.avaliar(7.6), SituacaoAgua.ideal);
      expect(f.avaliar(7.7), SituacaoAgua.atencao);
      expect(f.avaliar(7.0), SituacaoAgua.atencao);
      expect(f.avaliar(6.8), SituacaoAgua.fora);
      expect(f.alvo, closeTo(7.4, 1e-9));
    });

    test('cloro combinado acima de 0,2 pede atenção', () {
      expect(cloroCombinado(1.5, 1.6), closeTo(0.1, 1e-9));
      expect(cloroCombinado(2, 1.5), 0);
      expect(cloroCombinado(null, 1), isNull);
      expect(situacaoCloroCombinado(0.2), SituacaoAgua.ideal);
      expect(situacaoCloroCombinado(0.4), SituacaoAgua.atencao);
      expect(situacaoCloroCombinado(0.8), SituacaoAgua.fora);
    });

    test('quantidade para corrigir respeita o sentido do produto', () {
      // 0,02 kg/m³ sobe o pH 0,2; piscina de 40 m³; pH 7,0 → 7,4.
      expect(
        quantidadeParaCorrigir(
          atual: 7.0,
          alvo: 7.4,
          volumeM3: 40,
          dosePorM3: 0.02,
          efeito: 0.2,
        ),
        closeTo(1.6, 1e-9),
      );
      // Produto que sobe não serve para baixar.
      expect(
        quantidadeParaCorrigir(
          atual: 8.0,
          alvo: 7.4,
          volumeM3: 40,
          dosePorM3: 0.02,
          efeito: 0.2,
        ),
        isNull,
      );
    });

    test('faixa inválida é recusada', () {
      expect(
        const FaixaAgua(
          minIdeal: 8,
          maxIdeal: 7,
          minAceitavel: 6,
          maxAceitavel: 9,
        ).problemas(),
        isNotEmpty,
      );
    });
  });

  group('medições', () {
    late AquaplinDb db;
    late String adm;
    late String tecnico;
    late String cliente;
    late String piscina;
    late ServicoAgua agua;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      adm = await criarUsuario(db, Perfil.administrador);
      tecnico = await criarUsuario(db, Perfil.tecnico, login: 'tec');
      cliente = await ServicoClientes(db)
          .criar(adm, const DadosCliente(nome: 'Ana', tipo: TipoCliente.fixo));
      piscina = await ServicoPiscinas(db).criar(
        adm,
        cliente,
        const DadosPiscina(
          identificacao: 'Principal',
          medidas: MedidasPiscina(
            formato: FormatoPiscina.retangular,
            comprimento: 8,
            largura: 4,
            profundidadeMinima: 1.25,
            profundidadeMaxima: 1.25,
          ),
        ),
      );
      agua = ServicoAgua(db);
    });
    tearDown(() => db.close());

    test('faixas padrão vêm do banco e o admin pode mudar', () async {
      final f = await agua.faixas();
      expect(f[ParametroAgua.cloroLivre]!.maxIdeal, 3);
      await agua.definirFaixa(
        adm,
        ParametroAgua.cloroLivre,
        const FaixaAgua(
          minIdeal: 1,
          maxIdeal: 2,
          minAceitavel: 0.5,
          maxAceitavel: 4,
        ),
      );
      expect((await agua.faixas())[ParametroAgua.cloroLivre]!.maxIdeal, 2);
      await expectLater(
        agua.definirFaixa(
          tecnico,
          ParametroAgua.ph,
          ParametroAgua.ph.faixaPadrao,
        ),
        throwsA(isA<AcessoNegado>()),
      );
    });

    test('pH e cloro livre são obrigatórios', () async {
      await expectLater(
        agua.registrar(
          tecnico,
          cliente,
          DadosMedicao(data: DateTime(2026, 12, 1), ph: 7.4),
        ),
        throwsA(isA<ErroRegra>()),
      );
      await expectLater(
        agua.registrar(
          tecnico,
          cliente,
          DadosMedicao(data: DateTime(2026, 12, 1), ph: 15, cloroLivre: 1),
        ),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('última medição e histórico, sem duplicar pelo mesmo id', () async {
      await agua.registrar(
        tecnico,
        cliente,
        DadosMedicao(
          data: DateTime(2026, 12, 1),
          piscinaId: piscina,
          ph: 7.8,
          cloroLivre: 0.5,
          alcalinidade: 90,
        ),
      );
      final id = novoId();
      for (var i = 0; i < 2; i++) {
        await agua.registrar(
          tecnico,
          cliente,
          DadosMedicao(
            data: DateTime(2026, 12, 8),
            piscinaId: piscina,
            ph: 7.4,
            cloroLivre: 2,
            cloroTotal: 2.1,
            aspecto: AspectoAgua.cristalina,
          ),
          id: id,
        );
      }
      final lista = await agua.listar(adm, cliente);
      expect(lista, hasLength(2));
      final u = await agua.ultima(tecnico, cliente);
      expect(u!.medicao.id, id);
      expect(u.medicao.tecnicoId, tecnico);
      expect(u.piscinaNome, 'Principal');
      expect(u.dados.aspecto, AspectoAgua.cristalina);

      await agua.excluir(adm, id);
      expect((await agua.ultima(adm, cliente))!.medicao.ph, 7.8);
    });

    test('sugere produto pelo volume, primeiro o que o cliente tem', () async {
      final produtos = ServicoProdutos(db);
      Future<String> produto(String nome, double dose, double efeito) async {
        final id = await produtos.cadastrarManual(
          adm,
          DadosProduto(
            marca: 'M',
            categoria: 'Químicos',
            nome: nome,
            unidade: 'kg',
          ),
        );
        await produtos.definirCorrecao(
          adm,
          id,
          parametro: ParametroAgua.ph.codigo,
          dosePorM3: dose,
          efeito: efeito,
        );
        return id;
      }

      final barrilhaA = await produto('Barrilha A', 0.02, 0.2);
      final barrilhaB = await produto('Barrilha B', 0.01, 0.2);
      await produto('Redutor', 0.015, -0.2);
      await ServicoEstoque(db).registrarEstoqueInicial(
        adm,
        cliente,
        barrilhaB,
        3,
        data: DateTime(2026),
      );

      // Piscina de 40 m³, pH 7,0 → alvo 7,4.
      final s = await agua.sugerir(
        tecnico,
        cliente,
        DadosMedicao(data: DateTime(2026, 12, 1), ph: 7.0, cloroLivre: 2),
      );
      expect(s.map((x) => x.produto.id), [barrilhaB, barrilhaA]);
      expect(s.first.quantidade, closeTo(0.8, 1e-9));
      expect(s.first.saldoNoCliente, 3);
      expect(s.last.quantidade, closeTo(1.6, 1e-9));

      // pH no ideal: nada a sugerir.
      expect(
        await agua.sugerir(
          tecnico,
          cliente,
          DadosMedicao(data: DateTime(2026, 12, 1), ph: 7.4, cloroLivre: 2),
        ),
        isEmpty,
      );
    });

    test('correção sem unidade ou sem efeito é recusada', () async {
      final produtos = ServicoProdutos(db);
      final id = await produtos.cadastrarManual(
        adm,
        const DadosProduto(
          marca: 'M',
          categoria: 'Químicos',
          nome: 'X',
          unidade: 'kg',
        ),
      );
      await expectLater(
        produtos.definirCorrecao(
          adm,
          id,
          parametro: 'PH',
          dosePorM3: 0.01,
          efeito: 0,
        ),
        throwsA(isA<ErroRegra>()),
      );
      await produtos.definirCorrecao(adm, id, parametro: null);
    });
  });

  group('celular', () {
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

    setUp(() async {
      pc = AquaplinDb(NativeDatabase.memory());
      celular = AquaplinDb(NativeDatabase.memory());
      pastaPc = await Directory.systemTemp.createTemp('pc');
      pastaCel = await Directory.systemTemp.createTemp('cel');
      adm = await criarUsuario(pc, Perfil.administrador);
      tecnico = await criarUsuario(pc, Perfil.tecnico, login: 'tec');
      clienteId = await ServicoClientes(pc)
          .criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
      central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
      servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: 0,
        endereco: InternetAddress.loopbackIPv4,
      );
      cliente = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
      final p = await central.iniciarPareamento(adm, tecnico, 'Celular');
      await cliente.parear('127.0.0.1:${servidor.porta}', p.codigo, 'Moto');
    });

    tearDown(() async {
      await servidor.parar();
      await pc.close();
      await celular.close();
      await pastaPc.delete(recursive: true);
      await pastaCel.delete(recursive: true);
    });

    test('medição feita sem rede chega ao PC uma vez só', () async {
      // Faixa ajustada no PC chega ao celular.
      await ServicoAgua(pc).definirFaixa(
        adm,
        ParametroAgua.ph,
        const FaixaAgua(
          minIdeal: 7.0,
          maxIdeal: 7.4,
          minAceitavel: 6.8,
          maxAceitavel: 7.8,
        ),
      );
      await cliente.sincronizar();
      expect(
        (await ServicoAgua(celular).faixas())[ParametroAgua.ph]!.maxIdeal,
        7.4,
      );

      final aguaCel = ServicoAguaComFila(celular);
      await aguaCel.registrar(
        tecnico,
        clienteId,
        DadosMedicao(data: DateTime(2026, 12, 2), ph: 7.2, cloroLivre: 1.5),
      );
      expect(await cliente.fila.contarPendentes(), 1);
      expect((await aguaCel.ultima(tecnico, clienteId))!.medicao.ph, 7.2);

      var r = await cliente.sincronizar();
      expect(r.confirmadas, 1);
      await celular.customStatement(
        "UPDATE fila_sincronizacao SET situacao = 'PENDENTE'",
      );
      r = await cliente.sincronizar();
      final noPc = await ServicoAgua(pc).listar(adm, clienteId);
      expect(noPc, hasLength(1));
      expect(noPc.single.medicao.cloroLivre, 1.5);
      expect(
        await ServicoAgua(celular).listar(tecnico, clienteId),
        hasLength(1),
      );
    });
  });

  test('banco da versão 0.21 ganha os parâmetros da água', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_mig18_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));
    var banco = AquaplinDb(NativeDatabase(arquivo));
    final a = await criarUsuario(banco, Perfil.administrador, login: 'emerson');
    final cli = await ServicoClientes(banco)
        .criar(a, const DadosCliente(nome: 'Bruno', tipo: TipoCliente.fixo));
    final prod = await ServicoProdutos(banco).cadastrarManual(
      a,
      const DadosProduto(
        marca: 'M',
        categoria: 'Químicos',
        nome: 'Barrilha',
        unidade: 'kg',
      ),
    );
    await banco.customStatement('DROP TABLE medicoes_agua');
    await banco.customStatement('DROP TABLE faixas_agua');
    for (final c in [
      'correcao_parametro',
      'correcao_dose_por_m3',
      'correcao_efeito',
    ]) {
      await banco.customStatement('ALTER TABLE produtos DROP COLUMN $c');
    }
    await banco.customStatement('PRAGMA user_version = 17');
    await banco.close();

    banco = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(banco.close);
    final agua = ServicoAgua(banco);
    expect((await agua.faixas())[ParametroAgua.ph]!.minIdeal, 7.2);
    await agua.registrar(
      a,
      cli,
      DadosMedicao(data: DateTime(2026, 12, 17), ph: 7.4, cloroLivre: 2),
    );
    await ServicoProdutos(
      banco,
    ).definirCorrecao(a, prod, parametro: 'PH', dosePorM3: 0.01, efeito: 0.2);
    expect(await agua.listar(a, cli), hasLength(1));
    expect(
      (await banco.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      versaoEsquemaAtual,
    );
  });
}
