import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  group('Validações', () {
    test('CPF e CNPJ conferem os dígitos verificadores', () {
      expect(cpfValido('529.982.247-25'), isTrue);
      expect(cpfValido('529.982.247-24'), isFalse);
      expect(cpfValido('111.111.111-11'), isFalse);
      expect(cnpjValido('11.222.333/0001-81'), isTrue);
      expect(cnpjValido('11.222.333/0001-80'), isFalse);
      expect(validarDocumento(''), isNull);
      expect(validarDocumento('123'), isNotNull);
    });

    test('formata documentos, telefones, CEP e código', () {
      expect(formatarDocumento('52998224725'), '529.982.247-25');
      expect(formatarDocumento('11222333000181'), '11.222.333/0001-81');
      expect(formatarTelefone('48999990000'), '(48) 99999-0000');
      expect(formatarTelefone('4832220000'), '(48) 3222-0000');
      expect(formatarCep('88130000'), '88130-000');
      expect(formatarCodigoCliente(123), 'CLI-000123');
    });

    test('e-mail, CEP, telefone e UF', () {
      expect(validarEmail('joao@exemplo.com.br'), isNull);
      expect(validarEmail('joao@'), isNotNull);
      expect(validarCep('88130-000'), isNull);
      expect(validarCep('8813'), isNotNull);
      expect(validarTelefone('(48) 99999-0000'), isNull);
      expect(validarTelefone('99990000'), isNotNull);
      expect(validarUf('sc'), isNull);
      expect(validarUf('XX'), isNotNull);
    });

    test('semelhança de nomes ignora acentos e maiúsculas', () {
      expect(semelhancaNomes('José da Silva', 'JOSE DA SILVA'), 1);
      expect(semelhancaNomes('José da Silva', 'Jose da Silv'), greaterThan(.9));
      expect(semelhancaNomes('José da Silva', 'Maria Souza'), lessThan(.5));
    });
  });

  group('Consulta de CEP', () {
    test('preenche o endereço com a resposta do ViaCEP', () async {
      Uri? pedida;
      final cep = ServicoCep(
        buscar: (url) async {
          pedida = url;
          return '{"cep":"88130-000","logradouro":"Rua A","bairro":"Centro",'
              '"localidade":"Palhoça","uf":"SC"}';
        },
      );
      final r = await cep.consultar('88130-000');
      expect(pedida.toString(), 'https://viacep.com.br/ws/88130000/json/');
      expect(r.endereco!.cidade, 'Palhoça');
      expect(r.endereco!.uf, 'SC');
    });

    test('sem internet devolve mensagem e permite preencher à mão', () async {
      final cep = ServicoCep(
        buscar: (_) async => throw const SocketException('sem rede'),
      );
      final r = await cep.consultar('88130000');
      expect(r.endereco, isNull);
      expect(r.mensagem, contains('manualmente'));
    });

    test('CEP inexistente', () async {
      final cep = ServicoCep(buscar: (_) async => '{"erro": "true"}');
      expect(
        (await cep.consultar('99999999')).mensagem,
        contains('não encontrado'),
      );
    });
  });

  group('Consulta de CNPJ', () {
    test('lê os dados públicos da empresa (BrasilAPI)', () async {
      Uri? pedida;
      final s = ServicoCnpj(
        buscar: (url) async {
          pedida = url;
          return '{"razao_social":"PISCINAS SOL LTDA","nome_fantasia":"SOL",'
              '"ddd_telefone_1":"4833334444","email":"CONTATO@SOL.COM",'
              '"cep":"88130000","descricao_tipo_de_logradouro":"RUA",'
              '"logradouro":"DAS FLORES","numero":"100","complemento":"",'
              '"bairro":"CENTRO","municipio":"PALHOCA","uf":"SC"}';
        },
      );
      final r = await s.consultar('11.222.333/0001-81');
      expect(
        pedida.toString(),
        'https://brasilapi.com.br/api/cnpj/v1/11222333000181',
      );
      final d = r.dados!;
      expect(d.razaoSocial, 'PISCINAS SOL LTDA');
      expect(d.logradouro, 'RUA DAS FLORES');
      expect(d.email, 'contato@sol.com');
      expect(d.complemento, isNull);
      expect(d.cep, '88130000');
    });

    test('CNPJ inválido, inexistente ou sem internet', () async {
      final s = ServicoCnpj(buscar: (_) async => '{"message":"não achado"}');
      expect(
        (await s.consultar('11.222.333/0001-00')).mensagem,
        contains('inválido'),
      );
      expect(
        (await s.consultar('11222333000181')).mensagem,
        contains('não encontrado'),
      );
      final semRede = ServicoCnpj(
        buscar: (_) async => throw const SocketException('sem rede'),
      );
      expect(
        (await semRede.consultar('11222333000181')).mensagem,
        contains('manualmente'),
      );
    });
  });

  group('Sugestões ao digitar', () {
    test('mais usados primeiro, sem repetir maiúsculas/espaços', () async {
      final db = AquaplinDb(NativeDatabase.memory());
      addTearDown(db.close);
      final adm = await criarUsuario(db, Perfil.administrador);
      final s = ServicoClientes(db);
      for (final (nome, cidade) in [
        ('A', 'Palhoça'),
        ('B', 'palhoça '),
        ('C', 'Florianópolis'),
        ('D', null),
      ]) {
        await s.criar(
          adm,
          DadosCliente(
            nome: nome,
            tipo: TipoCliente.fixo,
            cidade: cidade,
            cep: cidade == null ? null : '88130000',
          ),
        );
      }
      final v = await ServicoSugestoes(db).valores(CampoSugestao.cidade);
      expect(v, hasLength(2));
      expect(v.first.toLowerCase(), 'palhoça');
      expect(v.last, 'Florianópolis');
      expect(
        await ServicoSugestoes(db).valores(CampoSugestao.fornecedor),
        isEmpty,
      );
    });
  });

  group('Clientes', () {
    late AquaplinDb db;
    late String adm;
    late String gestor;
    late String tecnico;
    late DateTime hoje;
    late ServicoClientes servico;

    setUp(() async {
      db = AquaplinDb(NativeDatabase.memory());
      adm = await criarUsuario(db, Perfil.administrador);
      gestor = await criarUsuario(db, Perfil.gestor);
      tecnico = await criarUsuario(db, Perfil.tecnico);
      hoje = DateTime(2026, 11, 24, 10);
      servico = ServicoClientes(db, relogio: () => hoje);
    });
    tearDown(() => db.close());

    DadosCliente dados(
      String nome, {
      TipoCliente tipo = TipoCliente.fixo,
      String? documento,
      String? telefone,
      String? cidade,
    }) => DadosCliente(
      nome: nome,
      tipo: tipo,
      documento: documento,
      telefone1: telefone,
      cidade: cidade,
    );

    test('gera código sequencial e grava o endereço principal', () async {
      final a = await servico.criar(
        gestor,
        const DadosCliente(
          nome: '  Ana Souza ',
          tipo: TipoCliente.fixo,
          documento: '529.982.247-25',
          telefone1: '(48) 99999-0000',
          email: 'ANA@Exemplo.com',
          cep: '88130-000',
          logradouro: 'Rua A',
          numero: '10',
          cidade: 'Palhoça',
          uf: 'sc',
        ),
      );
      final b = await servico.criar(gestor, dados('Bruno'));
      final fa = await servico.ficha(gestor, a);
      final fb = await servico.ficha(gestor, b);
      expect(fa.codigo, 'CLI-000001');
      expect(fb.codigo, 'CLI-000002');
      expect(fa.cliente.nome, 'Ana Souza');
      expect(fa.cliente.documento, '52998224725');
      expect(fa.cliente.telefone1, '48999990000');
      expect(fa.cliente.email, 'ana@exemplo.com');
      expect(fa.endereco!.cep, '88130000');
      expect(fa.endereco!.uf, 'SC');
      expect(fa.endereco!.numero, '10');
    });

    test('não grava dados inválidos', () async {
      expect(
        () => servico.criar(gestor, dados('Ana', documento: '123.456.789-00')),
        throwsA(isA<ErroRegra>()),
      );
      expect(
        () => servico.criar(gestor, dados(' ')),
        throwsA(isA<ErroRegra>()),
      );
    });

    test('técnico consulta mas não cadastra cliente', () async {
      expect(
        () => servico.criar(tecnico, dados('Ana')),
        throwsA(isA<AcessoNegado>()),
      );
      final id = await servico.criar(gestor, dados('Ana'));
      expect((await servico.ficha(tecnico, id)).cliente.nome, 'Ana');
      expect(() => servico.arquivar(tecnico, id), throwsA(isA<AcessoNegado>()));
    });

    test('contagem: fixos e temporários na temporada; avulsos não', () async {
      await servico.criar(gestor, dados('Fixo 1'));
      await servico.criar(gestor, dados('Fixo 2'));
      await servico.criar(
        gestor,
        dados('Temporário', tipo: TipoCliente.temporario),
      );
      await servico.criar(gestor, dados('Avulso', tipo: TipoCliente.avulso));
      final c = await servico.contagem(gestor);
      expect(c.fixos, 2);
      expect(c.temporariosNaTemporada, 1);
      expect(c.avulsos, 1);
      expect(c.ativos, 3, reason: 'avulso não entra nos ativos');
      expect(c.temporadaVigente!.nome, '2026/2027');
    });

    test('temporário cadastrado fora da temporada entra na próxima', () async {
      hoje = DateTime(2026, 7, 10);
      final id = await servico.criar(
        gestor,
        dados('Veranista', tipo: TipoCliente.temporario),
      );
      final f = await servico.ficha(gestor, id);
      expect(f.temporadas.single.temporada.nome, '2026/2027');
      expect((await servico.contagem(gestor)).temporariosNaTemporada, 0);
      hoje = DateTime(2026, 11, 1);
      expect((await servico.contagem(gestor)).temporariosNaTemporada, 1);
    });

    test(
      'fim da temporada: arquiva com confirmação e reativa o mesmo cadastro',
      () async {
        final id = await servico.criar(
          gestor,
          dados(
            'Veranista',
            tipo: TipoCliente.temporario,
            documento: '52998224725',
          ),
        );
        final codigo = (await servico.ficha(gestor, id)).codigo;

        hoje = DateTime(2027, 4, 30, 18);
        expect(await servico.temporariosAEncerrar(gestor), isEmpty);

        hoje = DateTime(2027, 5, 2);
        final pendentes = await servico.temporariosAEncerrar(gestor);
        expect(pendentes.map((c) => c.id), [id]);
        expect(
          (await servico.contagem(gestor)).temporariosAEncerrar,
          1,
          reason: 'não arquiva sozinho: aguarda confirmação',
        );
        expect((await servico.ficha(gestor, id)).arquivado, isFalse);

        expect(await servico.encerrarTemporada(adm, [id]), 1);
        final arquivado = await servico.ficha(gestor, id);
        expect(arquivado.arquivado, isTrue);
        expect(arquivado.temporadas.single.vinculo.encerradoEm, isNotNull);
        expect(
          (await servico.pesquisar(gestor)).itens,
          isEmpty,
          reason: 'arquivado sai da lista de ativos',
        );

        hoje = DateTime(2027, 11, 3);
        await servico.reativar(gestor, id);
        final reativado = await servico.ficha(gestor, id);
        expect(reativado.arquivado, isFalse);
        expect(reativado.codigo, codigo, reason: 'mesmo código');
        expect(reativado.temporadas.map((t) => t.temporada.nome), [
          '2027/2028',
          '2026/2027',
        ]);
        expect(reativado.cliente.documento, '52998224725');
        expect((await servico.contagem(gestor)).temporariosNaTemporada, 1);
        final c = await db.clientes.count().getSingle();
        expect(c, 1, reason: 'nenhum cadastro novo para a mesma pessoa');
      },
    );

    test('temporário que renovou não aparece para encerrar', () async {
      final id = await servico.criar(
        gestor,
        dados('Renovou', tipo: TipoCliente.temporario),
      );
      hoje = DateTime(2027, 11, 5);
      await servico.reativar(gestor, id);
      expect(await servico.temporariosAEncerrar(gestor), isEmpty);
    });

    test('arquivar e reativar fixo preserva o histórico', () async {
      final id = await servico.criar(gestor, dados('Fixo'));
      await servico.arquivar(gestor, id, motivo: 'Encerrou contrato');
      expect((await servico.contagem(gestor)).fixos, 0);
      expect((await servico.contagem(gestor)).arquivados, 1);
      expect(() => servico.arquivar(gestor, id), throwsA(isA<ErroRegra>()));
      await servico.reativar(gestor, id);
      expect((await servico.contagem(gestor)).fixos, 1);
      final hist = await servico.historicoAlteracoes(gestor, id);
      expect(hist.map((h) => h.registro.operacao), [
        OperacaoAuditoria.restauracao,
        OperacaoAuditoria.arquivamento,
        OperacaoAuditoria.criacao,
      ]);
    });

    test('alteração registra cada campo no histórico', () async {
      final id = await servico.criar(gestor, dados('Ana', cidade: 'Palhoça'));
      await servico.alterar(
        gestor,
        id,
        dados('Ana Souza', cidade: 'Florianópolis'),
      );
      final hist = await servico.historicoAlteracoes(gestor, id);
      final campos = {
        for (final h in hist.map((h) => h.registro))
          if (h.campo != null) h.campo: (h.valorAnterior, h.valorNovo),
      };
      expect(campos, {
        'cidade': ('Palhoça', 'Florianópolis'),
        'nome': ('Ana', 'Ana Souza'),
      });
    });

    test('mudar o tipo para temporário entra na temporada', () async {
      final id = await servico.criar(gestor, dados('Ana'));
      await servico.alterar(
        gestor,
        id,
        dados('Ana', tipo: TipoCliente.temporario),
      );
      expect((await servico.contagem(gestor)).temporariosNaTemporada, 1);
      await servico.alterar(gestor, id, dados('Ana'));
      final c = await servico.contagem(gestor);
      expect(c.temporariosNaTemporada, 0);
      expect(c.fixos, 1);
    });

    test('CPF repetido é recusado, mesmo de cliente arquivado', () async {
      final id = await servico.criar(
        gestor,
        dados('Ana', documento: '52998224725'),
      );
      await servico.arquivar(gestor, id);
      expect(
        () =>
            servico.criar(gestor, dados('Outra', documento: '529.982.247-25')),
        throwsA(
          isA<ErroRegra>().having(
            (e) => e.mensagem,
            'mensagem',
            contains('reative'),
          ),
        ),
      );
    });

    test('avisa telefone e nome parecidos antes de salvar', () async {
      final id = await servico.criar(
        gestor,
        dados('José da Silva', telefone: '48999990000'),
      );
      final porTelefone = await servico.verificarDuplicidade(
        gestor,
        dados('Outro Nome', telefone: '(48) 99999-0000'),
      );
      expect(porTelefone.single.motivo, 'Mesmo telefone');
      final porNome = await servico.verificarDuplicidade(
        gestor,
        dados('JOSE DA SILVA'),
      );
      expect(porNome.single.motivo, 'Nome muito parecido');
      expect(porNome.single.impede, isFalse);
      expect(
        await servico.verificarDuplicidade(
          gestor,
          dados('José da Silva', telefone: '48999990000'),
          ignorarId: id,
        ),
        isEmpty,
        reason: 'na edição o próprio cliente é ignorado',
      );
    });

    test(
      'pesquisa por nome sem acento, telefone, documento e código',
      () async {
        await servico.criar(
          gestor,
          dados(
            'João Conceição',
            telefone: '48999990000',
            documento: '52998224725',
            cidade: 'São José',
          ),
        );
        await servico.criar(gestor, dados('Maria', cidade: 'Palhoça'));
        Future<List<String>> buscar(String t) async => (await servico.pesquisar(
          gestor,
          FiltroClientes(texto: t),
        )).itens.map((r) => r.cliente.nome).toList();
        expect(await buscar('joao conceicao'), ['João Conceição']);
        expect(await buscar('CONCEIÇÃO'), ['João Conceição']);
        expect(await buscar('99999-0000'), ['João Conceição']);
        expect(await buscar('529.982'), ['João Conceição']);
        expect(await buscar('CLI-000002'), ['Maria']);
        expect(await buscar('palhoca'), ['Maria']);
        expect(await buscar(''), ['João Conceição', 'Maria']);
        expect(await buscar('100%'), isEmpty);
      },
    );

    test('filtra por tipo e situação e pagina', () async {
      for (var i = 0; i < 5; i++) {
        await servico.criar(gestor, dados('Fixo $i'));
      }
      final avulso = await servico.criar(
        gestor,
        dados('Avulso', tipo: TipoCliente.avulso),
      );
      await servico.arquivar(gestor, avulso);
      final pag = await servico.pesquisar(
        gestor,
        const FiltroClientes(limite: 2, deslocamento: 2),
      );
      expect(pag.total, 5);
      expect(pag.itens.map((r) => r.cliente.nome), ['Fixo 2', 'Fixo 3']);
      final arquivados = await servico.pesquisar(
        gestor,
        const FiltroClientes(
          situacao: SituacaoFiltro.arquivados,
          tipo: TipoCliente.avulso,
        ),
      );
      expect(arquivados.itens.single.cliente.nome, 'Avulso');
    });

    test('exclusão só pelo administrador e o registro fica no banco', () async {
      final id = await servico.criar(
        gestor,
        dados('Engano', documento: '52998224725'),
      );
      expect(() => servico.excluir(gestor, id), throwsA(isA<AcessoNegado>()));
      await servico.excluir(adm, id);
      expect(() => servico.ficha(gestor, id), throwsA(isA<ErroRegra>()));
      expect(await db.clientes.count().getSingle(), 1);
      // O CPF fica livre para o cadastro correto.
      await servico.criar(gestor, dados('Certo', documento: '52998224725'));
    });
  });

  test('banco da Entrega 2 é atualizado sem perder dados', () async {
    final tmp = await Directory.systemTemp.createTemp('aquaplin_migracao_');
    addTearDown(() => tmp.delete(recursive: true));
    final arquivo = File(p.join(tmp.path, 'aquaplin.sqlite'));

    // Simula o banco da versão 0.2.0 (esquema 1, sem tabelas de clientes).
    var db = AquaplinDb(NativeDatabase(arquivo));
    final adm = await criarUsuario(db, Perfil.administrador, login: 'emerson');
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
      'cliente_temporadas',
      'temporadas',
      'enderecos',
      'clientes',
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
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AquaplinDb(NativeDatabase(arquivo));
    addTearDown(db.close);
    final servico = ServicoClientes(db);
    final id = await servico.criar(
      adm,
      const DadosCliente(nome: 'Primeiro', tipo: TipoCliente.fixo),
    );
    expect((await servico.ficha(adm, id)).codigo, 'CLI-000001');
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      versaoEsquemaAtual,
    );
    expect(await db.usuarios.count().getSingle(), 1);
  });
}
