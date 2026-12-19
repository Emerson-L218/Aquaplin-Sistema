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
/// - `PUT  /v1/arquivos/<hash>.<ext>` envia a foto;
/// - `GET  /v1/arquivos/<hash>.<ext>` baixa uma foto antiga do PC (T4);
/// - `POST /v1/atualizacao`         versão do app que o PC tem (cifrada);
/// - `GET  /v1/atualizacao/apk`     baixa o app (conferido pelo SHA-256).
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
      if (req.method == 'POST' && caminho == 'v1/atualizacao') {
        return _binario(await central.infoAtualizacao(dispositivo));
      }
      if (req.method == 'GET' && caminho == 'v1/atualizacao/apk') {
        final apk = await central.apkParaCelular(dispositivo);
        if (apk == null) return Response.notFound('Sem atualização no PC.');
        return Response.ok(
          File(apk.caminho).openRead(),
          headers: {
            'content-type': 'application/vnd.android.package-archive',
            'content-length': '${apk.tamanho}',
          },
        );
      }
      final arquivo = RegExp(r'^v1/arquivos/([0-9a-f]{64})\.?([a-z0-9]*)$')
          .firstMatch(caminho);
      if (arquivo != null) {
        final hash = arquivo.group(1)!;
        final ext = arquivo.group(2)!;
        if (req.method == 'HEAD') {
          final tem = await central.temArquivo(dispositivo, hash, ext);
          return tem ? Response.ok(null) : Response.notFound(null);
        }
        if (req.method == 'GET') {
          final dados = await central.enviarArquivo(dispositivo, hash, ext);
          return dados == null ? Response.notFound(null) : _binario(dados);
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

Response _binario(List<int> dados) =>
    Response.ok(dados, headers: {'content-type': 'application/octet-stream'});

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

/// Endereços IPv4 deste computador na rede local (para mostrar ao técnico),
/// o mais provável primeiro: Wi-Fi/Ethernet com endereço de rede doméstica
/// ou de escritório (192.168.x.x, 10.x.x.x, 172.16–31.x.x). Adaptadores
/// virtuais (Hyper-V, VirtualBox, VMware, WSL, VPN) e endereços sem rede
/// (169.254.x.x) ficam por último ou de fora.
Future<List<String>> enderecosLocais() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  return ordenarEnderecos([
    for (final i in interfaces)
      for (final a in i.addresses)
        if (!a.isLoopback) (interface: i.name, endereco: a.address),
  ]);
}

final _virtual = RegExp(
  r'vethernet|virtual|vmware|vbox|hyper-v|wsl|docker|loopback|bluetooth|'
  r'tailscale|zerotier|vpn|tap-|tun|hamachi|npcap',
  caseSensitive: false,
);

/// Ordena (e filtra) os endereços: ver [enderecosLocais].
List<String> ordenarEnderecos(
  List<({String interface, String endereco})> lista,
) {
  int nota(({String interface, String endereco}) e) {
    final p = e.endereco.split('.').map(int.tryParse).toList();
    if (p.length != 4 || p.contains(null)) return -1;
    final a = p[0]!, b = p[1]!;
    if (a == 169 && b == 254) return -1; // sem rede (APIPA)
    if (a == 127) return -1;
    final privado =
        (a == 192 && b == 168) || a == 10 || (a == 172 && b >= 16 && b <= 31);
    var n = privado ? 10 : 2;
    if (_virtual.hasMatch(e.interface)) {
      n -= 8;
    } else if (RegExp(
      r'wi-?fi|wlan|wireless|ethernet|eth|en\d|wl',
      caseSensitive: false,
    ).hasMatch(e.interface)) {
      n += 3;
    }
    if (a == 192 && b == 168) n += 1;
    return n;
  }

  final validos = [
    for (final e in lista)
      if (nota(e) >= 0) e,
  ]..sort((x, y) => nota(y).compareTo(nota(x)));
  final vistos = <String>{};
  return [
    for (final e in validos)
      if (vistos.add(e.endereco)) e.endereco,
  ];
}
