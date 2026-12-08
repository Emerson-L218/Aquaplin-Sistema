import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import '../seguranca/servico_autenticacao.dart';
import 'cifra.dart';
import 'sincronizacao_central.dart';

/// Porta padrão do servidor de sincronização no PC.
const portaSincronizacao = 47321;

/// Rotas HTTP do servidor de sincronização (todas com corpo cifrado):
/// - `POST /v1/parear`              primeiro contato do celular;
/// - `POST /v1/sincronizar`         envia operações e recebe os dados;
/// - `HEAD /v1/arquivos/<hash>.<ext>` o PC já tem a foto?
/// - `PUT  /v1/arquivos/<hash>.<ext>` envia a foto.
Handler criarHandlerSincronizacao(SincronizacaoCentral central) {
  return (Request req) async {
    final caminho = req.url.path;
    try {
      if (req.method == 'GET' && caminho == 'v1/ping') {
        return Response.ok('AquaPlin');
      }
      if (req.method == 'POST' && caminho == 'v1/parear') {
        return _binario(await central.concluirPareamento(await _corpo(req)));
      }
      final dispositivo = req.headers['x-dispositivo'];
      if (dispositivo == null) return Response.forbidden('Sem dispositivo.');
      if (req.method == 'POST' && caminho == 'v1/sincronizar') {
        return _binario(
          await central.sincronizar(dispositivo, await _corpo(req)),
        );
      }
      final arquivo = RegExp(
        r'^v1/arquivos/([0-9a-f]{64})\.?([a-z0-9]*)$',
      ).firstMatch(caminho);
      if (arquivo != null) {
        final hash = arquivo.group(1)!;
        final ext = arquivo.group(2)!;
        if (req.method == 'HEAD') {
          final tem = await central.temArquivo(dispositivo, hash, ext);
          return tem ? Response.ok(null) : Response.notFound(null);
        }
        if (req.method == 'PUT') {
          await central.receberArquivo(
            dispositivo,
            hash,
            ext,
            await _corpo(req),
          );
          return Response.ok(null);
        }
      }
      return Response.notFound('Rota desconhecida.');
    } on DispositivoNaoAutorizado catch (e) {
      return Response.forbidden(e.mensagem);
    } on ChaveInvalida catch (e) {
      return Response.forbidden('$e');
    } on ErroRegra catch (e) {
      return Response.badRequest(body: e.mensagem);
    }
  };
}

Future<List<int>> _corpo(Request req) async {
  final partes = <int>[];
  await for (final p in req.read()) {
    partes.addAll(p);
    if (partes.length > 64 * 1024 * 1024) {
      throw ErroRegra('Pedido grande demais.');
    }
  }
  return partes;
}

Response _binario(List<int> dados) => Response.ok(
  dados,
  headers: {'content-type': 'application/octet-stream'},
);

/// Servidor de sincronização rodando no PC.
class ServidorSincronizacao {
  ServidorSincronizacao._(this._servidor);

  final HttpServer _servidor;

  int get porta => _servidor.port;

  /// Liga o servidor em todas as interfaces da rede local.
  static Future<ServidorSincronizacao> iniciar(
    SincronizacaoCentral central, {
    int porta = portaSincronizacao,
    Object? endereco,
  }) async {
    final s = await io.serve(
      criarHandlerSincronizacao(central),
      endereco ?? InternetAddress.anyIPv4,
      porta,
    );
    return ServidorSincronizacao._(s);
  }

  Future<void> parar() => _servidor.close(force: true);
}

/// Endereços IPv4 deste computador na rede local (para mostrar ao técnico).
Future<List<String>> enderecosLocais() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  return [
    for (final i in interfaces)
      for (final a in i.addresses)
        if (!a.isLoopback) a.address,
  ];
}
