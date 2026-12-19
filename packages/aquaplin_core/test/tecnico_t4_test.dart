import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:http/http.dart' as http;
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
  late String limpeza;

  Future<ClienteSincronizacao> novoSync() async {
    final s = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
    return s;
  }

  setUp(() async {
    pc = AquaplinDb(NativeDatabase.memory());
    celular = AquaplinDb(NativeDatabase.memory());
    pastaPc = await Directory.systemTemp.createTemp('pc');
    pastaCel = await Directory.systemTemp.createTemp('cel');
    adm = await criarUsuario(pc, Perfil.administrador);
    tecnico = await criarUsuario(pc, Perfil.tecnico, login: 'tec');
    clienteId = await ServicoClientes(pc)
        .criar(adm, const DadosCliente(nome: 'João', tipo: TipoCliente.fixo));
    limpeza = (await ServicoAtendimentos(pc).tipos(adm))
        .firstWhere((t) => t.nome == 'Limpeza')
        .id;
    final central = SincronizacaoCentral(pc, pastaAnexos: pastaPc.path);
    servidor = await ServidorSincronizacao.iniciar(
      central,
      porta: 0,
      endereco: InternetAddress.loopbackIPv4,
    );
    sync = await novoSync();
    final par = await central.iniciarPareamento(adm, tecnico, 'Celular');
    await sync.parear('127.0.0.1:${servidor.porta}', par.codigo, 'Moto');
  });

  tearDown(() async {
    await servidor.parar();
    await pc.close();
    await celular.close();
    await pastaPc.delete(recursive: true);
    await pastaCel.delete(recursive: true);
  });

  /// Foto anexada no PC (só existe lá).
  Future<AnexoRow> fotoNoPc(String nome, List<int> bytes) async {
    final anexos = ServicoAnexos(pc, pasta: pastaPc.path);
    final id = await anexos.adicionar(
      adm,
      clienteId: clienteId,
      entidade: EntidadeAnexo.cliente,
      entidadeId: clienteId,
      nomeArquivo: nome,
      bytes: bytes,
    );
    return (pc.select(pc.anexos)..where((a) => a.id.equals(id))).getSingle();
  }

  test('foto antiga do PC é baixada pelo celular e fica guardada', () async {
    await sync.definirFotosDaAgenda(false);
    final bytes = List<int>.generate(5000, (i) => i % 251);
    final foto = await fotoNoPc('piscina.jpg', bytes);
    await sync.sincronizar();
    final anexosCel = ServicoAnexos(celular, pasta: pastaCel.path);
    expect(await anexosCel.temArquivo(foto.hash, foto.extensao), isFalse);

    expect(await sync.baixarArquivo(foto.hash, foto.extensao), isTrue);
    expect(await anexosCel.lerArquivo(foto.hash, foto.extensao), bytes);
    expect(await sync.espacoFotosBaixadas(), 5000);
    // De novo: já está no celular, não baixa outra vez.
    expect(await sync.baixarArquivo(foto.hash, foto.extensao), isTrue);
    expect(await sync.espacoFotosBaixadas(), 5000);

    // Hash que o PC não conhece.
    final outro = sha256.convert([1, 2, 3]).toString();
    expect(await sync.baixarArquivo(outro, 'jpg'), isFalse);
  });

  test('a rota de fotos exige um celular autorizado', () async {
    final foto = await fotoNoPc('a.jpg', [9, 9, 9]);
    final r = await http.get(
      Uri.parse(
        'http://127.0.0.1:${servidor.porta}/v1/arquivos/'
        '${foto.hash}.${foto.extensao}',
      ),
    );
    expect(r.statusCode, isNot(200));
  });

  test(
    'limite de espaço apaga só as fotos baixadas, as menos vistas primeiro',
    () async {
      var agora = DateTime(2026, 12, 19, 8);
      sync = ClienteSincronizacao(
        celular,
        pastaAnexos: pastaCel.path,
        relogio: () => agora,
      );
      await sync.definirFotosDaAgenda(false);
      final f1 = await fotoNoPc('1.jpg', List.filled(1000, 1));
      final f2 = await fotoNoPc('2.jpg', List.filled(1000, 2));
      final f3 = await fotoNoPc('3.jpg', List.filled(1000, 3));
      await sync.sincronizar();
      for (final f in [f1, f2, f3]) {
        agora = agora.add(const Duration(minutes: 1));
        await sync.baixarArquivo(f.hash, f.extensao);
      }
      // Foto tirada no próprio celular: nunca entra na conta.
      final anexosCel = ServicoAnexosComFila(celular, pasta: pastaCel.path);
      await anexosCel.adicionar(
        tecnico,
        clienteId: clienteId,
        entidade: EntidadeAnexo.cliente,
        entidadeId: clienteId,
        nomeArquivo: 'cel.jpg',
        bytes: List.filled(4000, 7),
      );
      final daqui = (await (celular.select(
        celular.anexos,
      )..where((a) => a.nomeOriginal.equals('cel.jpg'))).getSingle());

      // A 1ª foto foi aberta agora: passa a ser a mais recente.
      agora = agora.add(const Duration(minutes: 1));
      await sync.marcarFotoVista(f1.hash, f1.extensao);

      expect(await sync.limitarFotosBaixadas(limite: 1500), 2);
      final leitor = ServicoAnexos(celular, pasta: pastaCel.path);
      expect(await leitor.temArquivo(f1.hash, f1.extensao), isTrue);
      expect(await leitor.temArquivo(f2.hash, f2.extensao), isFalse);
      expect(await leitor.temArquivo(f3.hash, f3.extensao), isFalse);
      expect(await leitor.temArquivo(daqui.hash, daqui.extensao), isTrue);
      expect(await sync.espacoFotosBaixadas(), 1000);
      // No PC nada foi apagado.
      final noPc = ServicoAnexos(pc, pasta: pastaPc.path);
      for (final f in [f1, f2, f3]) {
        expect(await noPc.temArquivo(f.hash, f.extensao), isTrue);
      }
    },
  );

  test('sincronizar já traz as fotos dos clientes da agenda', () async {
    final outro = await ServicoClientes(pc)
        .criar(adm, const DadosCliente(nome: 'Maria', tipo: TipoCliente.fixo));
    final foto = await fotoNoPc('casa.jpg', [4, 5, 6, 7]);
    final anexosPc = ServicoAnexos(pc, pasta: pastaPc.path);
    final idOutra = await anexosPc.adicionar(
      adm,
      clienteId: outro,
      entidade: EntidadeAnexo.cliente,
      entidadeId: outro,
      nomeArquivo: 'maria.jpg',
      bytes: [8, 8, 8],
    );
    final daMaria = await (pc.select(
      pc.anexos,
    )..where((a) => a.id.equals(idOutra))).getSingle();
    final hoje = DateTime.now();
    await ServicoAtendimentos(pc).registrar(
      adm,
      clienteId,
      DadosServico(
        tipoId: limpeza,
        natureza: NaturezaServico.rotina,
        data: DateTime(hoje.year, hoje.month, hoje.day, 9),
        situacao: SituacaoServico.agendado,
        tecnicoId: tecnico,
      ),
    );

    final r = await sync.sincronizar();
    expect(r.fotosBaixadas, 1);
    final leitor = ServicoAnexos(celular, pasta: pastaCel.path);
    expect(await leitor.temArquivo(foto.hash, foto.extensao), isTrue);
    // Maria não tem visita hoje nem amanhã.
    expect(await leitor.temArquivo(daMaria.hash, daMaria.extensao), isFalse);

    // Desligado: não baixa sozinho.
    await sync.definirFotosDaAgenda(false);
    expect(await sync.fotosDaAgendaLigado(), isFalse);
    final r2 = await sync.sincronizar();
    expect(r2.fotosBaixadas, 0);
  });
}
