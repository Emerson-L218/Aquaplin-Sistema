import 'dart:convert';
import 'dart:io';

import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'nucleo_test.dart' show criarUsuario;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('versões', () {
    test('compara versões numericamente e ignora o sufixo', () {
      expect(compararVersoes('0.13.1', '0.13.0'), greaterThan(0));
      expect(compararVersoes('v0.13.0-dev', '0.13.0'), 0);
      expect(compararVersoes('0.9.0', '0.13.0'), lessThan(0));
      expect(compararVersoes('1.0', '0.99.9'), greaterThan(0));
      expect(versaoDaEtiqueta('v0.14.2-dev'), '0.14.2');
    });
  });

  group('GitHub', () {
    late Directory pasta;
    final conteudo = utf8.encode('instalador de mentira');
    final digest = sha256.convert(conteudo).toString();

    Map<String, Object?> release({String? sha}) => {
      'tag_name': 'v0.14.0-dev',
      'body': 'Novidades',
      'published_at': '2026-12-11T10:00:00Z',
      'assets': [
        {
          'name': 'AquaPlin-Sistemas-Setup-0.14.0.exe',
          'size': conteudo.length,
          'url': 'https://api.github.com/repos/x/y/releases/assets/1',
          'digest': 'sha256:${sha ?? digest}',
        },
        {
          'name': 'AquaPlin-Tecnico-0.14.0.apk',
          'size': 3,
          'url': 'https://api.github.com/repos/x/y/releases/assets/2',
        },
      ],
    };

    setUp(() async => pasta = await Directory.systemTemp.createTemp('atu'));
    tearDown(() => pasta.delete(recursive: true));

    test('lê a última versão aprovada e seus arquivos', () async {
      String? auth;
      final s = ServicoAtualizacao(
        pastaDownloads: pasta.path,
        cliente: MockClient((r) async {
          expect(r.url.path, '/repos/$repositorioAtualizacoes/releases/latest');
          auth = r.headers['authorization'];
          return http.Response(jsonEncode(release()), 200);
        }),
      );
      final v = (await s.ultimaVersao(token: ' abc '))!;
      expect(auth, 'Bearer abc');
      expect(v.versao, '0.14.0');
      expect(v.maisNovaQue('0.13.0'), isTrue);
      expect(v.maisNovaQue('0.14.0'), isFalse);
      expect(v.instaladorWindows!.sha256, digest);
      expect(v.appAndroid!.nome, 'AquaPlin-Tecnico-0.14.0.apk');
      expect(v.appAndroid!.sha256, isNull);
    });

    test('sem chave, repositório privado pede a chave', () async {
      final s = ServicoAtualizacao(
        pastaDownloads: pasta.path,
        cliente: MockClient((_) async => http.Response('', 404)),
      );
      expect(
        () => s.ultimaVersao(),
        throwsA(
          isA<FalhaAtualizacao>().having(
            (f) => f.mensagem,
            'mensagem',
            contains('chave de acesso'),
          ),
        ),
      );
      expect(await s.ultimaVersao(token: 'x'), isNull);
    });

    test('chave vencida tem mensagem clara', () async {
      final s = ServicoAtualizacao(
        pastaDownloads: pasta.path,
        cliente: MockClient((_) async => http.Response('', 401)),
      );
      expect(
        () => s.ultimaVersao(token: 'x'),
        throwsA(isA<FalhaAtualizacao>()),
      );
    });

    test('baixa seguindo o redirecionamento sem levar a chave', () async {
      final pedidos = <(Uri, String?)>[];
      final s = ServicoAtualizacao(
        pastaDownloads: pasta.path,
        cliente: MockClient.streaming((r, _) async {
          pedidos.add((r.url, r.headers['authorization']));
          if (r.url.host == 'api.github.com') {
            return http.StreamedResponse(
              const Stream.empty(),
              302,
              headers: {'location': 'https://arquivos.exemplo/setup.exe'},
            );
          }
          return http.StreamedResponse(
            Stream.value(conteudo),
            200,
            contentLength: conteudo.length,
          );
        }),
      );
      final v = VersaoPublicada.deJson(release());
      final andamento = <int>[];
      final caminho = await s.baixar(
        v.instaladorWindows!,
        token: 'segredo',
        progresso: (r, _) => andamento.add(r),
      );
      expect(await File(caminho).readAsBytes(), conteudo);
      expect(pedidos.first.$2, 'Bearer segredo');
      expect(pedidos.last.$1.host, 'arquivos.exemplo');
      expect(pedidos.last.$2, isNull);
      expect(andamento.last, conteudo.length);
      // Já baixado: não baixa de novo.
      pedidos.clear();
      await s.baixar(v.instaladorWindows!, token: 'segredo');
      expect(pedidos, isEmpty);
    });

    test('arquivo corrompido é descartado', () async {
      final s = ServicoAtualizacao(
        pastaDownloads: pasta.path,
        cliente: MockClient.streaming(
          (r, _) async => http.StreamedResponse(Stream.value(conteudo), 200),
        ),
      );
      final v = VersaoPublicada.deJson(release(sha: 'f' * 64));
      await expectLater(
        s.baixar(v.instaladorWindows!),
        throwsA(isA<FalhaAtualizacao>()),
      );
      expect(pasta.listSync(), isEmpty);
    });

    test('limpa downloads antigos', () async {
      for (final n in ['a.exe', 'b.apk', 'c.apk']) {
        await File(p.join(pasta.path, n)).writeAsString('x');
      }
      await ServicoAtualizacao(pastaDownloads: pasta.path)
          .limparAntigos([p.join(pasta.path, 'B.apk'), 'c.apk']);
      expect(pasta.listSync().map((e) => p.basename(e.path)).toSet(), {
        'b.apk',
        'c.apk',
      });
    });
  });

  group('celular baixa o app pelo PC', () {
    late AquaplinDb pc;
    late AquaplinDb celular;
    late Directory pastaPc;
    late Directory pastaCel;
    late Directory pastaApk;
    late ServidorSincronizacao servidor;
    late SincronizacaoCentral central;
    late ClienteSincronizacao cliente;
    late String adm;
    late String tecnico;

    setUp(() async {
      pc = AquaplinDb(NativeDatabase.memory());
      celular = AquaplinDb(NativeDatabase.memory());
      pastaPc = await Directory.systemTemp.createTemp('pc');
      pastaCel = await Directory.systemTemp.createTemp('cel');
      pastaApk = await Directory.systemTemp.createTemp('apk');
      adm = await criarUsuario(pc, Perfil.administrador);
      tecnico = await criarUsuario(pc, Perfil.tecnico, login: 'tec');
      central = SincronizacaoCentral(
        pc,
        pastaAnexos: pastaPc.path,
        pacotes: PacotesAtualizacao(pastaApk.path),
      );
      servidor = await ServidorSincronizacao.iniciar(
        central,
        porta: 0,
        endereco: InternetAddress.loopbackIPv4,
      );
      cliente = ClienteSincronizacao(celular, pastaAnexos: pastaCel.path);
    });

    tearDown(() async {
      await servidor.parar();
      await pc.close();
      await celular.close();
      for (final d in [pastaPc, pastaCel, pastaApk]) {
        await d.delete(recursive: true);
      }
    });

    test('sem app no PC, não há atualização', () async {
      final p0 = await central.iniciarPareamento(adm, tecnico, 'Cel');
      await cliente.parear('127.0.0.1:${servidor.porta}', p0.codigo, 'Cel');
      expect(await cliente.verificarAtualizacao(), isNull);
    });

    test('baixa a versão mais nova e confere o arquivo', () async {
      final p0 = await central.iniciarPareamento(adm, tecnico, 'Cel');
      await cliente.parear('127.0.0.1:${servidor.porta}', p0.codigo, 'Cel');
      await File(p.join(pastaApk.path, 'AquaPlin-Tecnico-0.9.0.apk'))
          .writeAsString('velho');
      final bytes = List.generate(300000, (i) => i % 251);
      await File(p.join(pastaApk.path, 'AquaPlin-Tecnico-0.14.0.apk'))
          .writeAsBytes(bytes);
      await File(p.join(pastaApk.path, 'Setup.exe')).writeAsString('x');

      final a = (await cliente.verificarAtualizacao())!;
      expect(a.versao, '0.14.0');
      expect(a.tamanho, bytes.length);
      expect(a.maisNovaQue('0.13.0'), isTrue);

      final destino = p.join(pastaCel.path, 'atualizacoes');
      final caminho = await cliente.baixarAtualizacao(a, destino);
      expect(await File(caminho).readAsBytes(), bytes);
      expect(p.basename(caminho), 'AquaPlin-Tecnico-0.14.0.apk');
    });

    test('celular desconectado não baixa', () async {
      final p0 = await central.iniciarPareamento(adm, tecnico, 'Cel');
      await cliente.parear('127.0.0.1:${servidor.porta}', p0.codigo, 'Cel');
      await central.revogar(adm, (await central.dispositivos(adm)).first.id);
      expect(
        () => cliente.verificarAtualizacao(),
        throwsA(
          isA<FalhaSincronizacao>().having((f) => f.revogado, 'revogado', true),
        ),
      );
    });
  });

  test('chave de acesso fica guardada no banco do PC', () async {
    final db = AquaplinDb(NativeDatabase.memory());
    expect(await db.tokenAtualizacao(), isNull);
    await db.definirTokenAtualizacao('  ghp_x ');
    expect(await db.tokenAtualizacao(), 'ghp_x');
    await db.definirTokenAtualizacao('');
    expect(await db.tokenAtualizacao(), isNull);
    await db.close();
  });
}
