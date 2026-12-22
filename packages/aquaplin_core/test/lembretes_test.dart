import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  group('mensagem do lembrete', () {
    String msg({
      String cliente = 'Ana Castro',
      bool pj = false,
      bool parte = false,
      required DateTime hoje,
    }) => mensagemLembretePagamento(
      cliente: cliente,
      valor: 28000,
      mes: DateTime(2026, 12),
      vencimento: DateTime(2026, 12, 10),
      hoje: hoje,
      empresa: 'AquaPlin',
      pessoaJuridica: pj,
      pagaEmParte: parte,
    );

    test('atrasada: valor, mês e vencimento', () {
      expect(
        msg(hoje: DateTime(2026, 12, 21, 15)),
        'Olá, Ana! Passando para lembrar que a mensalidade de dezembro/2026, '
        'no valor de R\$ 280,00, venceu em 10/12/2026. Se já pagou, por '
        'favor desconsidere esta mensagem. Obrigado! AquaPlin',
      );
    });

    test('no dia, antes do dia, empresa e paga em parte', () {
      expect(
        msg(hoje: DateTime(2026, 12, 10, 18)),
        contains('vence hoje (10/12/2026)'),
      );
      expect(msg(hoje: DateTime(2026, 12, 9)), contains('vence em 10/12/2026'));
      expect(
        msg(cliente: 'Hotel Mar Azul', pj: true, hoje: DateTime(2026, 12, 9)),
        startsWith('Olá, Hotel Mar Azul!'),
      );
      expect(
        msg(parte: true, hoje: DateTime(2026, 12, 9)),
        contains('o restante da mensalidade'),
      );
    });
  });

  test('chave Pix: quem muda, auditoria e mensagem', () async {
    final db = AquaplinDb(NativeDatabase.memory());
    addTearDown(db.close);
    final adm = await criarUsuario(db, Perfil.administrador);
    final gestor = await criarUsuario(db, Perfil.gestor);
    final tecnico = await criarUsuario(db, Perfil.tecnico);
    final fin = ServicoFinanceiro(db);
    expect(await fin.chavePix(adm), isNull);
    await fin.salvarChavePix(adm, ' pix@exemplo.com ');
    expect(await fin.chavePix(gestor), 'pix@exemplo.com');
    await expectLater(
      fin.salvarChavePix(gestor, 'outra@exemplo.com'),
      throwsA(isA<AcessoNegado>()),
    );
    await expectLater(fin.chavePix(tecnico), throwsA(isA<AcessoNegado>()));
    await expectLater(
      fin.salvarChavePix(adm, 'pix exemplo'),
      throwsA(isA<ErroRegra>()),
    );
    // Salvar os dados do PDF não apaga a chave.
    await ServicoOrcamentos(db)
        .salvarDadosEmpresa(adm, const DadosEmpresa(nome: 'AquaPlin'));
    expect(await fin.chavePix(adm), 'pix@exemplo.com');

    await fin.salvarChavePix(adm, '');
    expect(await fin.chavePix(adm), isNull);
    final h = await ServicoAuditoria(db)
        .historico('configuracoes', ChavesConfig.empresaPix);
    expect(h.map((a) => a.valorNovo), [null, 'pix@exemplo.com']);

    String msg(String? pix) => mensagemLembretePagamento(
      cliente: 'Ana',
      valor: 28000,
      mes: DateTime(2026, 12),
      vencimento: DateTime(2026, 12, 10),
      hoje: DateTime(2026, 12, 21),
      empresa: 'AquaPlin',
      chavePix: pix,
    );
    expect(
      msg('pix@exemplo.com'),
      contains('\n\nChave Pix para pagamento: pix@exemplo.com\n\nSe já'),
    );
    expect(msg(null), isNot(contains('Pix')));
    expect(msg(' '), isNot(contains('Pix')));
  });

  test('mensalidades em aberto e registro do lembrete', () async {
    final db = AquaplinDb(NativeDatabase.memory());
    addTearDown(db.close);
    final adm = await criarUsuario(db, Perfil.administrador);
    final tecnico = await criarUsuario(db, Perfil.tecnico);
    DateTime hoje() => DateTime(2026, 12, 15, 10);
    final clientes = ServicoClientes(db, relogio: hoje);
    final fin = ServicoFinanceiro(db, relogio: hoje);
    final dez = DateTime(2026, 12);

    Future<String> cliente(String nome, int dia) async {
      final id = await clientes.criar(
        adm,
        DadosCliente(nome: nome, tipo: TipoCliente.fixo),
      );
      await clientes.reajustarMensalidade(
        adm,
        id,
        valor: 200,
        vigenteDesde: DateTime(2026),
      );
      await clientes.definirDiaVencimento(adm, id, dia);
      return id;
    }

    final ids = {
      await cliente('Ana', 5),
      await cliente('Bia', 10),
      await cliente('Caio', 15), // vence hoje: ainda não está atrasada
      await cliente('Davi', 5),
      await cliente('Eva', 5),
    };
    await fin.gerarMensalidades(adm, dez, ids);
    await fin.gerarMensalidades(adm, DateTime(2026, 11), ids);

    var abertas = await fin.mensalidadesEmAberto(adm, dez);
    MensalidadeEmAberto de(String n) =>
        abertas.firstWhere((m) => m.cliente.nome == n);
    // Bia paga uma parte, Davi paga tudo e a da Eva é cancelada.
    await fin.baixar(
      adm,
      de('Bia').parcela.id,
      DadosBaixa(data: hoje(), valor: 5000),
    );
    await fin.baixar(
      adm,
      de('Davi').parcela.id,
      DadosBaixa(data: hoje(), valor: 20000),
    );
    final pago = de('Davi').lancamento.id;
    await fin.cancelar(adm, de('Eva').lancamento.id, 'teste');

    abertas = await fin.mensalidadesEmAberto(adm, dez);
    expect(abertas.map((m) => m.cliente.nome), ['Ana', 'Bia', 'Caio']);
    expect(abertas.map((m) => m.atrasada), [true, true, false]);
    expect(de('Bia').emAberto, 15000);
    expect(de('Bia').pagaEmParte, isTrue);
    expect(await fin.mensalidadeEmAbertoDoLancamento(adm, pago), isNull);

    final ana = de('Ana');
    expect(ana.ultimoLembrete, isNull);
    await fin.registrarLembrete(adm, ana.lancamento.id);
    abertas = await fin.mensalidadesEmAberto(adm, dez);
    expect(de('Ana').ultimoLembrete, isNotNull);
    expect(de('Bia').ultimoLembrete, isNull);
    // Valor e situação não mudam; o histórico guarda o lembrete.
    expect(de('Ana').parcela, ana.parcela);
    expect(de('Ana').lancamento, ana.lancamento);
    expect(
      (await fin.historico(
        adm,
        ana.lancamento.id,
      )).map((h) => h.registro.campo),
      contains('Lembrete por WhatsApp'),
    );

    expect(
      () => fin.mensalidadesEmAberto(tecnico, dez),
      throwsA(isA<AcessoNegado>()),
    );
    expect(
      () => fin.registrarLembrete(tecnico, ana.lancamento.id),
      throwsA(isA<AcessoNegado>()),
    );
  });
}
