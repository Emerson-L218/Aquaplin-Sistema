import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../auditoria/servico_auditoria.dart';
import '../banco/banco.dart';
import '../clientes/validacoes.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';

/// A que parte da ficha o anexo pertence.
enum EntidadeAnexo {
  cliente('CLIENTE', 'Cliente'),
  piscina('PISCINA', 'Piscina'),
  equipamento('EQUIPAMENTO', 'Equipamento'),
  servico('SERVICO', 'Serviço'),
  manutencao('MANUTENCAO', 'Manutenção');

  const EntidadeAnexo(this.codigo, this.nome);
  final String codigo;
  final String nome;

  static EntidadeAnexo doCodigo(String c) =>
      values.firstWhere((e) => e.codigo == c);
}

/// Extensões tratadas como foto (o resto é documento).
const extensoesFoto = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic'};

/// Tamanho máximo de um anexo (30 MB).
const tamanhoMaximoAnexo = 30 * 1024 * 1024;

/// Fotos e documentos dos clientes. Os arquivos ficam em [pasta], com o
/// nome pelo SHA-256 do conteúdo; o banco guarda os dados de cada anexo.
/// Excluir um anexo só o esconde (o arquivo continua guardado).
class ServicoAnexos {
  ServicoAnexos(
    this._db, {
    required this.pasta,
    DateTime Function()? relogio,
    this.dispositivoId,
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final String pasta;
  final DateTime Function() _agora;
  final String? dispositivoId;

  late final _permissoes = ServicoPermissoes(_db);
  late final _auditoria = ServicoAuditoria(_db);

  static const _tabela = 'anexos';

  /// Guarda um arquivo e o liga à ficha.
  Future<String> adicionar(
    String executorId, {
    required String clienteId,
    required EntidadeAnexo entidade,
    required String entidadeId,
    required String nomeArquivo,
    required List<int> bytes,
    String? legenda,
    String? id,
  }) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    // Mesmo ID de novo (ex.: reenvio do celular): não duplica.
    if (id != null &&
        await (_db.select(
              _db.anexos,
            )..where((a) => a.id.equals(id))).getSingleOrNull() !=
            null) {
      return id;
    }
    if (bytes.isEmpty) throw ErroRegra('O arquivo está vazio.');
    if (bytes.length > tamanhoMaximoAnexo) {
      throw ErroRegra('O arquivo passa de 30 MB. Reduza o tamanho da foto.');
    }
    final cliente = await (_db.select(
      _db.clientes,
    )..where((c) => c.id.equals(clienteId))).getSingleOrNull();
    if (cliente == null || cliente.excluidoEm != null) {
      throw ErroRegra('Cliente não encontrado.');
    }
    final nome = nomeArquivo.split(RegExp(r'[\\/]')).last;
    final ponto = nome.lastIndexOf('.');
    final extensao = ponto < 0
        ? ''
        : nome
              .substring(ponto + 1)
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final hash = sha256.convert(bytes).toString();
    final destino = File(_caminho(hash, extensao));
    if (!await destino.exists()) {
      await destino.parent.create(recursive: true);
      final temp = File('${destino.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(destino.path);
    }
    final novo = id ?? novoId();
    final agora = _agora();
    await _db
        .into(_db.anexos)
        .insert(
          AnexosCompanion.insert(
            id: novo,
            criadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoEm: agora,
            atualizadoPor: Value(executorId),
            dispositivoOrigem: Value(dispositivoId),
            clienteId: clienteId,
            entidade: entidade.codigo,
            entidadeId: entidadeId,
            tipo: extensoesFoto.contains(extensao) ? 'FOTO' : 'DOCUMENTO',
            nomeOriginal: nome,
            hash: hash,
            extensao: extensao,
            tamanho: bytes.length,
            legenda: Value(textoOuNulo(legenda)),
          ),
        );
    await _auditoria.registrarOperacao(
      tabela: _tabela,
      registroId: novo,
      operacao: OperacaoAuditoria.criacao,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
    return novo;
  }

  /// O arquivo com este conteúdo já está guardado?
  Future<bool> temArquivo(String hash, String extensao) =>
      File(_caminho(hash, extensao)).exists();

  /// Lê um arquivo guardado pelo conteúdo (hash).
  Future<List<int>> lerArquivo(String hash, String extensao) =>
      File(_caminho(hash, extensao)).readAsBytes();

  /// Guarda um arquivo recebido do celular, conferindo o conteúdo.
  Future<void> guardarArquivo(
    String hash,
    String extensao,
    List<int> bytes,
  ) async {
    if (sha256.convert(bytes).toString() != hash) {
      throw ErroRegra('Arquivo recebido incompleto. Tente de novo.');
    }
    final destino = File(_caminho(hash, extensao));
    if (await destino.exists()) return;
    await destino.parent.create(recursive: true);
    final temp = File('${destino.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(destino.path);
  }

  /// Anexos do cliente (mais recentes primeiro), opcionalmente só os de uma
  /// parte da ficha.
  Future<List<AnexoRow>> listar(
    String executorId,
    String clienteId, {
    EntidadeAnexo? entidade,
    String? entidadeId,
  }) async {
    await _permissoes.exigir(executorId, P.clientesVer);
    return (_db.select(_db.anexos)
          ..where(
            (a) =>
                a.clienteId.equals(clienteId) &
                a.excluidoEm.isNull() &
                (entidade == null
                    ? const Constant(true)
                    : a.entidade.equals(entidade.codigo)) &
                (entidadeId == null
                    ? const Constant(true)
                    : a.entidadeId.equals(entidadeId)),
          )
          ..orderBy([
            (a) => OrderingTerm.desc(a.criadoEm),
            (a) => OrderingTerm.desc(a.id),
          ]))
        .get();
  }

  /// Arquivo do anexo no disco.
  File arquivo(AnexoRow a) => File(_caminho(a.hash, a.extensao));

  /// Arquivo pelo conteúdo (hash).
  File arquivoPorHash(String hash, String extensao) =>
      File(_caminho(hash, extensao));

  Future<void> alterarLegenda(
    String executorId,
    String anexoId,
    String? legenda,
  ) async {
    await _permissoes.exigir(executorId, P.servicosRegistrar);
    final a = await _anexo(anexoId);
    final nova = textoOuNulo(legenda);
    await (_db.update(_db.anexos)..where((t) => t.id.equals(anexoId))).write(
      AnexosCompanion(
        legenda: Value(nova),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(a.versao + 1),
      ),
    );
    await _auditoria.registrarAlteracoes(
      tabela: _tabela,
      registroId: anexoId,
      antes: {'legenda': a.legenda},
      depois: {'legenda': nova},
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  /// Tira o anexo da ficha (o arquivo continua guardado).
  Future<void> excluir(String executorId, String anexoId) async {
    await _permissoes.exigir(executorId, P.clientesEditar);
    final a = await _anexo(anexoId);
    await (_db.update(_db.anexos)..where((t) => t.id.equals(anexoId))).write(
      AnexosCompanion(
        excluidoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
        versao: Value(a.versao + 1),
      ),
    );
    await _auditoria.registrarOperacao(
      tabela: _tabela,
      registroId: anexoId,
      operacao: OperacaoAuditoria.exclusao,
      usuarioId: executorId,
      dispositivoId: dispositivoId,
    );
  }

  Future<AnexoRow> _anexo(String id) async {
    final a = await (_db.select(
      _db.anexos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (a == null || a.excluidoEm != null) {
      throw ErroRegra('Anexo não encontrado.');
    }
    return a;
  }

  String _caminho(String hash, String extensao) {
    final sep = Platform.pathSeparator;
    final nome = extensao.isEmpty ? hash : '$hash.$extensao';
    return '$pasta$sep${hash.substring(0, 2)}$sep$nome';
  }
}
