import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../banco/banco.dart';
import '../versao.dart';

/// Repositório do GitHub onde o GitHub Actions publica as versões.
const repositorioAtualizacoes = 'Emerson-L218/Aquaplin-Sistema';

/// Chaves da configuração de atualização guardadas no banco do PC.
abstract final class ChavesAtualizacao {
  /// Chave de leitura do GitHub (o repositório é privado). Fica só no
  /// banco do PC: não vai para os celulares.
  static const token = 'atualizacao.token';
}

/// Compara duas versões no formato `0.13.1` (aceita `v0.13.1-dev`).
/// Negativo se [a] é mais antiga que [b], zero se iguais.
int compararVersoes(String a, String b) {
  final x = _partesVersao(a), y = _partesVersao(b);
  for (var i = 0; i < 3; i++) {
    final c = x[i].compareTo(y[i]);
    if (c != 0) return c;
  }
  return 0;
}

List<int> _partesVersao(String v) {
  var t = v.trim();
  if (t.startsWith('v') || t.startsWith('V')) t = t.substring(1);
  t = t.split(RegExp('[-+ ]')).first;
  final n = [for (final s in t.split('.')) int.tryParse(s) ?? 0];
  while (n.length < 3) {
    n.add(0);
  }
  return n.sublist(0, 3);
}

/// `v0.13.1-dev` → `0.13.1`.
String versaoDaEtiqueta(String tag) => _partesVersao(tag).join('.');

/// Um arquivo de uma versão publicada (instalador do PC ou app do celular).
class ArquivoAtualizacao {
  const ArquivoAtualizacao({
    required this.nome,
    required this.tamanho,
    required this.url,
    this.sha256,
  });

  final String nome;
  final int tamanho;

  /// Endereço do arquivo na API do GitHub.
  final Uri url;

  /// Impressão digital do arquivo, para conferir o download.
  final String? sha256;
}

/// Versão aprovada publicada no GitHub.
class VersaoPublicada {
  const VersaoPublicada({
    required this.versao,
    required this.etiqueta,
    this.notas = '',
    this.publicadaEm,
    this.instaladorWindows,
    this.appAndroid,
  });

  final String versao;
  final String etiqueta;
  final String notas;
  final DateTime? publicadaEm;
  final ArquivoAtualizacao? instaladorWindows;
  final ArquivoAtualizacao? appAndroid;

  /// É mais nova que a versão instalada?
  bool maisNovaQue(String instalada) => compararVersoes(versao, instalada) > 0;

  static VersaoPublicada deJson(Map<String, Object?> j) {
    ArquivoAtualizacao? arquivo(bool Function(String nome) filtro) {
      for (final a in (j['assets'] as List? ?? const []).cast<Map>()) {
        final nome = a['name'] as String? ?? '';
        if (!filtro(nome.toLowerCase())) continue;
        final digest = a['digest'] as String?;
        return ArquivoAtualizacao(
          nome: nome,
          tamanho: (a['size'] as num?)?.toInt() ?? 0,
          url: Uri.parse(a['url']! as String),
          sha256: digest != null && digest.startsWith('sha256:')
              ? digest.substring(7)
              : null,
        );
      }
      return null;
    }

    final tag = j['tag_name']! as String;
    final quando = j['published_at'] as String?;
    return VersaoPublicada(
      versao: versaoDaEtiqueta(tag),
      etiqueta: tag,
      notas: (j['body'] as String?) ?? '',
      publicadaEm: quando == null ? null : DateTime.tryParse(quando),
      instaladorWindows: arquivo((n) => n.endsWith('.exe')),
      appAndroid: arquivo((n) => n.endsWith('.apk')),
    );
  }
}

/// Problema ao verificar ou baixar uma atualização (mensagem para o usuário).
class FalhaAtualizacao implements Exception {
  const FalhaAtualizacao(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Andamento de um download: bytes recebidos e total (0 se desconhecido).
typedef ProgressoDownload = void Function(int recebidos, int total);

/// Consulta o GitHub pela última versão aprovada e baixa os arquivos.
///
/// "Aprovada" = a versão marcada como "Latest" (as versões geradas na
/// branch `main`, depois do merge). As versões de teste dos PRs ficam como
/// pré-lançamento e não aparecem aqui.
class ServicoAtualizacao {
  ServicoAtualizacao({
    required this.pastaDownloads,
    http.Client? cliente,
    this.repositorio = repositorioAtualizacoes,
    Uri? api,
    this.tempoLimite = const Duration(seconds: 30),
  }) : _http = cliente ?? http.Client(),
       _api = api ?? Uri.parse('https://api.github.com/');

  /// Onde os arquivos baixados ficam guardados.
  final String pastaDownloads;
  final String repositorio;
  final Duration tempoLimite;
  final http.Client _http;
  final Uri _api;

  Map<String, String> _cabecalhos(String? token, {bool binario = false}) => {
    'accept': binario
        ? 'application/octet-stream'
        : 'application/vnd.github+json',
    'user-agent': 'AquaPlin-Sistemas/$versaoSistema',
    'x-github-api-version': '2022-11-28',
    if (token != null && token.trim().isNotEmpty)
      'authorization': 'Bearer ${token.trim()}',
  };

  /// Última versão aprovada, ou `null` se ainda não há nenhuma.
  Future<VersaoPublicada?> ultimaVersao({String? token}) async {
    final url = _api.resolve('repos/$repositorio/releases/latest');
    http.Response r;
    try {
      r = await _http
          .get(url, headers: _cabecalhos(token))
          .timeout(tempoLimite);
    } on TimeoutException {
      throw const FalhaAtualizacao(
        'O GitHub não respondeu. Confira a internet e tente de novo.',
      );
    } on SocketException {
      throw const FalhaAtualizacao(
        'Sem internet. Confira a conexão do computador e tente de novo.',
      );
    } on http.ClientException {
      throw const FalhaAtualizacao(
        'Sem internet. Confira a conexão do computador e tente de novo.',
      );
    }
    final semChave = token == null || token.trim().isEmpty;
    if (r.statusCode == 401) {
      throw const FalhaAtualizacao(
        'A chave de acesso do GitHub não foi aceita (pode ter vencido). '
        'Crie uma nova e cole no campo "Chave de acesso".',
      );
    }
    if (r.statusCode == 404) {
      if (semChave) {
        throw const FalhaAtualizacao(
          'Para buscar atualizações, cole a chave de acesso do GitHub no '
          'campo "Chave de acesso".',
        );
      }
      return null;
    }
    if (r.statusCode == 403) {
      throw const FalhaAtualizacao(
        'O GitHub recusou o pedido. Confira se a chave de acesso tem '
        'permissão de leitura do repositório AquaPlin.',
      );
    }
    if (r.statusCode != 200) {
      throw FalhaAtualizacao(
        'O GitHub respondeu com erro ${r.statusCode}. Tente mais tarde.',
      );
    }
    return VersaoPublicada.deJson(
      (jsonDecode(r.body) as Map).cast<String, Object?>(),
    );
  }

  /// Caminho onde [a] fica depois de baixado.
  String caminhoLocal(ArquivoAtualizacao a) =>
      p.join(pastaDownloads, p.basename(a.nome));

  /// Já baixado (e conferido)?
  Future<bool> jaBaixado(ArquivoAtualizacao a) async {
    final f = File(caminhoLocal(a));
    if (!await f.exists()) return false;
    if (await f.length() != a.tamanho) return false;
    if (a.sha256 == null) return true;
    return await sha256DoArquivo(f.path) == a.sha256;
  }

  /// Baixa [a] (se ainda não estiver baixado) e confere a impressão
  /// digital. Retorna o caminho do arquivo.
  Future<String> baixar(
    ArquivoAtualizacao a, {
    String? token,
    ProgressoDownload? progresso,
  }) async {
    final destino = caminhoLocal(a);
    if (await jaBaixado(a)) {
      progresso?.call(a.tamanho, a.tamanho);
      return destino;
    }
    await Directory(pastaDownloads).create(recursive: true);
    final parcial = File('$destino.parcial');
    try {
      var url = a.url;
      var cabecalhos = _cabecalhos(token, binario: true);
      http.StreamedResponse r;
      // O GitHub redireciona para o armazenamento de arquivos; a chave de
      // acesso não pode ir junto nesse segundo endereço.
      for (var i = 0; ; i++) {
        final pedido = http.Request('GET', url)
          ..followRedirects = false
          ..headers.addAll(cabecalhos);
        r = await _http.send(pedido).timeout(tempoLimite);
        final local = r.headers['location'];
        if (r.statusCode >= 300 && r.statusCode < 400 && local != null) {
          await r.stream.drain<void>();
          if (i >= 5) throw const FalhaAtualizacao('Muitos redirecionamentos.');
          url = url.resolve(local);
          cabecalhos = {'user-agent': cabecalhos['user-agent']!};
          continue;
        }
        break;
      }
      if (r.statusCode != 200) {
        await r.stream.drain<void>();
        throw FalhaAtualizacao(
          'Não foi possível baixar ${a.nome} (erro ${r.statusCode}).',
        );
      }
      final total = r.contentLength ?? a.tamanho;
      var recebidos = 0;
      final saida = parcial.openWrite();
      final coletor = _Coletor();
      final hash = sha256.startChunkedConversion(coletor);
      try {
        await for (final parte in r.stream) {
          saida.add(parte);
          hash.add(parte);
          recebidos += parte.length;
          progresso?.call(recebidos, total);
        }
      } finally {
        await saida.close();
        hash.close();
      }
      if (a.sha256 != null && '${coletor.valor}' != a.sha256) {
        throw FalhaAtualizacao(
          'O arquivo ${a.nome} chegou corrompido. Tente baixar de novo.',
        );
      }
      final f = File(destino);
      if (await f.exists()) await f.delete();
      await parcial.rename(destino);
      return destino;
    } on TimeoutException {
      throw const FalhaAtualizacao(
        'O download parou de responder. Confira a internet e tente de novo.',
      );
    } on SocketException {
      throw const FalhaAtualizacao(
        'A internet caiu durante o download. Tente de novo.',
      );
    } on http.ClientException {
      throw const FalhaAtualizacao(
        'A internet caiu durante o download. Tente de novo.',
      );
    } finally {
      if (await parcial.exists()) await parcial.delete();
    }
  }

  /// Apaga downloads antigos, mantendo só os arquivos em [manter].
  Future<void> limparAntigos(Iterable<String> manter) async {
    final pasta = Directory(pastaDownloads);
    if (!await pasta.exists()) return;
    final ficam = {for (final m in manter) p.basename(m).toLowerCase()};
    await for (final e in pasta.list()) {
      if (e is File && !ficam.contains(p.basename(e.path).toLowerCase())) {
        try {
          await e.delete();
        } on FileSystemException {
          // Em uso (ex.: instalador ainda aberto): fica para a próxima.
        }
      }
    }
  }
}

class _Coletor implements Sink<Digest> {
  Digest? valor;
  @override
  void add(Digest data) => valor = data;
  @override
  void close() {}
}

/// Impressão digital (SHA-256) de um arquivo, em hexadecimal.
Future<String> sha256DoArquivo(String caminho) async =>
    '${await sha256.bind(File(caminho).openRead()).first}';

/// App do técnico guardado no PC, pronto para os celulares baixarem pela
/// rede do escritório.
class ApkNoPc {
  const ApkNoPc({
    required this.versao,
    required this.caminho,
    required this.tamanho,
    required this.sha256,
  });

  final String versao;
  final String caminho;
  final int tamanho;
  final String sha256;

  Map<String, Object?> paraJson() => {
    'versao': versao,
    'tamanho': tamanho,
    'sha256': sha256,
  };
}

/// Procura, na pasta de downloads do PC, o app do técnico mais novo
/// (`AquaPlin-Tecnico-<versão>.apk`).
class PacotesAtualizacao {
  PacotesAtualizacao(this.pasta);

  final String pasta;

  static final _nomeApk = RegExp(
    r'^aquaplin-tecnico-(\d+\.\d+\.\d+)\.apk$',
    caseSensitive: false,
  );

  // Evita recalcular a impressão digital a cada pedido do celular.
  final _cache = <String, (DateTime, String)>{};

  Future<ApkNoPc?> apkMaisRecente() async {
    final dir = Directory(pasta);
    if (!await dir.exists()) return null;
    File? melhor;
    String? versao;
    await for (final e in dir.list()) {
      if (e is! File) continue;
      final m = _nomeApk.firstMatch(p.basename(e.path));
      if (m == null) continue;
      if (versao == null || compararVersoes(m.group(1)!, versao) > 0) {
        versao = m.group(1);
        melhor = e;
      }
    }
    if (melhor == null) return null;
    final st = await melhor.stat();
    final guardado = _cache[melhor.path];
    String hash;
    if (guardado != null && guardado.$1 == st.modified) {
      hash = guardado.$2;
    } else {
      hash = await sha256DoArquivo(melhor.path);
      _cache[melhor.path] = (st.modified, hash);
    }
    return ApkNoPc(
      versao: versao!,
      caminho: melhor.path,
      tamanho: st.size,
      sha256: hash,
    );
  }
}

/// Lê e grava a chave de acesso do GitHub no banco do PC.
extension ConfiguracaoAtualizacao on AquaplinDb {
  Future<String?> tokenAtualizacao() =>
      lerConfiguracao(ChavesAtualizacao.token);

  Future<void> definirTokenAtualizacao(String? token) async {
    final t = token?.trim() ?? '';
    if (t.isEmpty) {
      await (delete(
        configuracoes,
      )..where((c) => c.chave.equals(ChavesAtualizacao.token))).go();
      return;
    }
    await into(configuracoes).insertOnConflictUpdate(
      ConfiguracoesCompanion.insert(
        chave: ChavesAtualizacao.token,
        valor: t,
        atualizadoEm: DateTime.now(),
      ),
    );
  }
}
