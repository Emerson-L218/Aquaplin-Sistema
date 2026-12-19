import 'package:aquaplin_core/aquaplin_core.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Nome do arquivo do banco de dados local.
const nomeArquivoBanco = 'aquaplin.sqlite';

/// Pasta de dados do AquaPlin no dispositivo.
///
/// Windows: `%APPDATA%\br.com.aquaplin\aquaplin` (pasta do usuário, fora da
/// pasta de instalação — atualizar ou reinstalar o programa não apaga dados).
Future<String> pastaDados() async =>
    (await getApplicationSupportDirectory()).path;

/// Abre (ou cria) o banco de dados local. No celular vem a [chave] que
/// destrava o banco cifrado.
Future<({AquaplinDb db, String caminho})> abrirBancoLocal({
  String? chave,
}) async {
  final caminho = p.join(await pastaDados(), nomeArquivoBanco);
  final executor = driftDatabase(
    name: 'aquaplin',
    native: DriftNativeOptions(
      databasePath: () async => caminho,
      setup: (db) {
        // A chave tem de ser o primeiro comando.
        if (chave != null) db.execute(CifraBanco.comandoChave(chave));
        // WAL: leituras não bloqueiam gravações e o arquivo resiste melhor a
        // quedas de energia.
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
      },
    ),
  );
  final db = AquaplinDb(executor);
  // Força a abertura agora, para que falhas apareçam na inicialização.
  await db.customSelect('SELECT 1').get();
  return (db: db, caminho: caminho);
}

/// Chave do banco do celular, guardada no cofre do Android (Keystore).
/// Criada na primeira vez; nunca sai do aparelho.
Future<String> chaveBancoCelular() async {
  const cofre = FlutterSecureStorage();
  const nome = 'aquaplin.chave_banco';
  final atual = await cofre.read(key: nome);
  if (atual != null) return atual;
  final nova = CifraBanco.gerarChave();
  await cofre.write(key: nome, value: nova);
  return nova;
}

/// O banco deste aparelho está cifrado (celular)?
final bancoCifradoProvider = Provider<bool>((ref) => false);

/// Banco de dados aberto pelo aplicativo (definido em `main`).
final bancoProvider = Provider<AquaplinDb>(
  (ref) => throw UnimplementedError('bancoProvider não inicializado'),
);

/// Caminho do arquivo do banco (definido em `main`).
final caminhoBancoProvider = Provider<String>((ref) => '');

/// Informações reais do banco exibidas na tela inicial.
class InfoBanco {
  const InfoBanco({
    required this.caminho,
    required this.versaoEsquema,
    required this.idInstalacao,
    required this.criadoEm,
    required this.usuarios,
    required this.permissoes,
    required this.modulosHabilitados,
  });

  final String caminho;
  final int versaoEsquema;
  final String? idInstalacao;
  final DateTime? criadoEm;
  final int usuarios;
  final int permissoes;
  final int modulosHabilitados;
}

final infoBancoProvider = FutureProvider<InfoBanco>((ref) async {
  final db = ref.watch(bancoProvider);
  final criado = await db.lerConfiguracao(ChavesConfig.criadoEm);
  final usuarios = await db.usuarios.count().getSingle();
  final permissoes = await db.permissoes.count().getSingle();
  final habilitados = await db.modulos
      .count(where: (m) => m.habilitado.equals(true))
      .getSingle();
  return InfoBanco(
    caminho: ref.watch(caminhoBancoProvider),
    versaoEsquema: db.schemaVersion,
    idInstalacao: await db.lerConfiguracao(ChavesConfig.idInstalacao),
    criadoEm: criado == null ? null : DateTime.parse(criado).toLocal(),
    usuarios: usuarios,
    permissoes: permissoes,
    modulosHabilitados: habilitados,
  );
});
