import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../atualizacao/servico_atualizacao.dart';
import '../banco/banco.dart';
import '../ids.dart';
import '../seguranca/permissoes.dart';
import '../seguranca/servico_autenticacao.dart';
import '../seguranca/servico_permissoes.dart';
import 'cifra.dart';
import 'foto_banco.dart';
import 'operacoes.dart';

/// Celular conectado (ou aguardando o pareamento).
class DispositivoTecnico {
  DispositivoTecnico(this.dispositivo, this.tecnicoNome);

  final DispositivoRow dispositivo;
  final String? tecnicoNome;

  String get id => dispositivo.id;
  bool get revogado => dispositivo.revogadoEm != null;
  bool get pareado => dispositivo.chave != null;
  bool aguardando(DateTime agora) =>
      !pareado &&
      !revogado &&
      (dispositivo.pareamentoExpiraEm?.isAfter(agora) ?? false);
}

/// Pareamento iniciado no PC: o código aparece na tela para o técnico
/// digitar no celular.
class PareamentoIniciado {
  PareamentoIniciado(this.dispositivoId, this.codigo, this.expiraEm);

  final String dispositivoId;
  final String codigo;
  final DateTime expiraEm;
}

/// Celular desconhecido, revogado ou com chave errada.
class DispositivoNaoAutorizado implements Exception {
  const DispositivoNaoAutorizado([this.mensagem = 'Celular não autorizado.']);
  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Lado do PC da sincronização: pareia celulares, recebe as operações do
/// técnico (sem duplicar) e devolve o retrato atualizado dos dados.
class SincronizacaoCentral {
  SincronizacaoCentral(
    this._db, {
    required this.pastaAnexos,
    this.pacotes,
    DateTime Function()? relogio,
    this.validadePareamento = const Duration(minutes: 15),
  }) : _agora = relogio ?? DateTime.now;

  final AquaplinDb _db;
  final String pastaAnexos;

  /// Onde fica o app do técnico baixado pelo PC (para atualizar os
  /// celulares pela rede do escritório).
  final PacotesAtualizacao? pacotes;
  final DateTime Function() _agora;
  final Duration validadePareamento;

  final _alteracoes = StreamController<void>.broadcast();

  /// Avisa a tela do PC quando um celular conecta ou sincroniza.
  Stream<void> get alteracoes => _alteracoes.stream;

  late final _permissoes = ServicoPermissoes(_db);
  late final _executor = ExecutorOperacoes(
    _db,
    pastaAnexos: pastaAnexos,
    relogio: _agora,
  );

  // -------------------------------------------------------------------------
  // Administração (tela do PC)
  // -------------------------------------------------------------------------

  /// Técnicos ativos que podem receber um celular.
  Future<List<UsuarioRow>> tecnicos(String executorId) async {
    await _permissoes.exigir(executorId, P.dispositivosGerenciar);
    return (_db.select(_db.usuarios)
          ..where(
            (u) =>
                u.ativo.equals(true) &
                u.excluidoEm.isNull() &
                u.perfil.equals(Perfil.tecnico.codigo),
          )
          ..orderBy([(u) => OrderingTerm.asc(u.nome)]))
        .get();
  }

  Future<List<DispositivoTecnico>> dispositivos(String executorId) async {
    await _permissoes.exigir(executorId, P.dispositivosGerenciar);
    final lista =
        await (_db.select(_db.dispositivos)
              ..where((d) => d.tipo.equals('TECNICO') & d.excluidoEm.isNull())
              ..orderBy([(d) => OrderingTerm.desc(d.criadoEm)]))
            .get();
    final nomes = {
      for (final u in await _db.select(_db.usuarios).get()) u.id: u.nome,
    };
    final agora = _agora();
    return [
      for (final d in lista)
        if (d.chave != null ||
            d.revogadoEm != null ||
            (d.pareamentoExpiraEm?.isAfter(agora) ?? false))
          DispositivoTecnico(d, nomes[d.usuarioId]),
    ];
  }

  /// Começa a conexão de um celular para o técnico [tecnicoId].
  Future<PareamentoIniciado> iniciarPareamento(
    String executorId,
    String tecnicoId,
    String nomeCelular,
  ) async {
    await _permissoes.exigir(executorId, P.dispositivosGerenciar);
    final tecnico = await (_db.select(
      _db.usuarios,
    )..where((u) => u.id.equals(tecnicoId))).getSingleOrNull();
    if (tecnico == null || !tecnico.ativo) {
      throw ErroRegra('Escolha um técnico ativo.');
    }
    final nome = nomeCelular.trim().isEmpty
        ? 'Celular de ${tecnico.nome}'
        : nomeCelular.trim();
    final codigo = CifraSync.novoCodigo();
    final chave = await CifraSync.chaveDoCodigo(codigo);
    final id = novoId();
    final agora = _agora();
    final expira = agora.add(validadePareamento);
    await _db
        .into(_db.dispositivos)
        .insert(
          DispositivosCompanion.insert(
            id: id,
            criadoEm: agora,
            criadoPor: Value(executorId),
            atualizadoEm: agora,
            atualizadoPor: Value(executorId),
            nome: nome,
            tipo: 'TECNICO',
            usuarioId: Value(tecnicoId),
            chavePareamento: Value(base64Encode(chave)),
            pareamentoExpiraEm: Value(expira),
          ),
        );
    return PareamentoIniciado(id, codigo, expira);
  }

  /// Desconecta o celular: ele não sincroniza mais (os dados que já
  /// chegaram ao PC ficam).
  Future<void> revogar(String executorId, String dispositivoId) async {
    await _permissoes.exigir(executorId, P.dispositivosGerenciar);
    await (_db.update(
      _db.dispositivos,
    )..where((d) => d.id.equals(dispositivoId))).write(
      DispositivosCompanion(
        revogadoEm: Value(_agora()),
        chave: const Value(null),
        chavePareamento: const Value(null),
        atualizadoEm: Value(_agora()),
        atualizadoPor: Value(executorId),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Pedidos do celular (servidor)
  // -------------------------------------------------------------------------

  /// Primeiro contato: o pedido vem cifrado com a chave do código. Se
  /// algum pareamento pendente abrir, entrega a chave definitiva.
  Future<Uint8List> concluirPareamento(List<int> corpo) async {
    final agora = _agora();
    final pendentes =
        await (_db.select(_db.dispositivos)..where(
              (d) =>
                  d.chavePareamento.isNotNull() &
                  d.revogadoEm.isNull() &
                  d.pareamentoExpiraEm.isBiggerThanValue(agora),
            ))
            .get();
    for (final d in pendentes) {
      final chaveCodigo = base64Decode(d.chavePareamento!);
      Map<String, Object?> pedido;
      try {
        pedido = ((await CifraSync.decifrarJson(corpo, chaveCodigo))! as Map)
            .cast();
      } on ChaveInvalida {
        continue;
      }
      final chave = CifraSync.novaChave();
      final nome = (pedido['nome'] as String?)?.trim();
      await (_db.update(
        _db.dispositivos,
      )..where((x) => x.id.equals(d.id))).write(
        DispositivosCompanion(
          chave: Value(base64Encode(chave)),
          chavePareamento: const Value(null),
          pareamentoExpiraEm: const Value(null),
          nome: nome == null || nome.isEmpty
              ? const Value.absent()
              : Value(nome),
          atualizadoEm: Value(agora),
        ),
      );
      _alteracoes.add(null);
      return CifraSync.cifrarJson({
        'dispositivoId': d.id,
        'chave': base64Encode(chave),
        'usuarioId': d.usuarioId,
      }, chaveCodigo);
    }
    throw const DispositivoNaoAutorizado(
      'Código inválido ou vencido. Gere um novo código no computador.',
    );
  }

  /// Recebe as operações do celular, aplica as novas e devolve o resultado
  /// de cada uma e o retrato atualizado dos dados.
  Future<Uint8List> sincronizar(String dispositivoId, List<int> corpo) async {
    final (d, chave) = await _dispositivo(dispositivoId);
    final pedido = ((await CifraSync.decifrarJson(corpo, chave))! as Map)
        .cast<String, Object?>();
    final resultados = <Map<String, Object?>>[];
    for (final j in (pedido['operacoes'] as List? ?? const []).cast<Map>()) {
      resultados.add(await _receber(d, OperacaoSync.deJson(j.cast())));
    }
    final foto = await tirarFoto(_db, d.usuarioId!);
    final agora = _agora();
    await (_db.update(_db.dispositivos)..where((x) => x.id.equals(d.id))).write(
      DispositivosCompanion(ultimaSincronizacao: Value(agora)),
    );
    _alteracoes.add(null);
    return CifraSync.cifrarJson({
      'resultados': resultados,
      'foto': foto,
      'horario': agora.toIso8601String(),
    }, chave);
  }

  /// O PC já tem o arquivo desta foto?
  Future<bool> temArquivo(
    String dispositivoId,
    String hash,
    String extensao,
  ) async {
    await _dispositivo(dispositivoId);
    return _executor.anexos.temArquivo(hash, extensao);
  }

  /// Recebe o arquivo de uma foto (cifrado).
  Future<void> receberArquivo(
    String dispositivoId,
    String hash,
    String extensao,
    List<int> corpo,
  ) async {
    final (_, chave) = await _dispositivo(dispositivoId);
    final bytes = await CifraSync.decifrar(corpo, chave);
    await _executor.anexos.guardarArquivo(hash, extensao, bytes);
  }

  /// Foto guardada no PC para o celular ver (T4), cifrada com a chave do
  /// celular. `null` se o PC não tem o arquivo ou se ele não é de um anexo
  /// (o celular só baixa fotos e documentos dos clientes).
  Future<Uint8List?> enviarArquivo(
    String dispositivoId,
    String hash,
    String extensao,
  ) async {
    final (_, chave) = await _dispositivo(dispositivoId);
    final anexo =
        await (_db.select(_db.anexos)
              ..where(
                (a) =>
                    a.hash.equals(hash) &
                    a.extensao.equals(extensao) &
                    a.excluidoEm.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (anexo == null) return null;
    if (!await _executor.anexos.temArquivo(hash, extensao)) return null;
    final bytes = await _executor.anexos.lerArquivo(hash, extensao);
    return CifraSync.cifrar(bytes, chave);
  }

  /// Versão do app do técnico que o PC tem para entregar (resposta
  /// cifrada; `apk` nulo se o PC não tem nenhuma).
  Future<Uint8List> infoAtualizacao(String dispositivoId) async {
    final (_, chave) = await _dispositivo(dispositivoId);
    final apk = await pacotes?.apkMaisRecente();
    return CifraSync.cifrarJson({'apk': apk?.paraJson()}, chave);
  }

  /// Arquivo do app do técnico para o celular baixar.
  Future<ApkNoPc?> apkParaCelular(String dispositivoId) async {
    await _dispositivo(dispositivoId);
    return pacotes?.apkMaisRecente();
  }

  // -------------------------------------------------------------------------

  Future<(DispositivoRow, Uint8List)> _dispositivo(String id) async {
    final d = await (_db.select(
      _db.dispositivos,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (d == null || d.revogadoEm != null || d.chave == null) {
      throw const DispositivoNaoAutorizado(
        'Este celular foi desconectado no computador. Conecte de novo.',
      );
    }
    return (d, base64Decode(d.chave!));
  }

  Future<Map<String, Object?>> _receber(
    DispositivoRow d,
    OperacaoSync op,
  ) async {
    final ja = await (_db.select(
      _db.operacoesRecebidas,
    )..where((r) => r.opId.equals(op.opId))).getSingleOrNull();
    if (ja != null) {
      return {'opId': op.opId, 'situacao': ja.situacao, 'erro': ja.erro};
    }
    String situacao = 'APLICADA';
    String? erro;
    if (op.usuarioId != d.usuarioId) {
      situacao = 'REJEITADA';
      erro = 'Operação de outro usuário.';
    } else {
      try {
        await _db.transaction(() => _executor.executar(op));
      } on ArquivoFaltando {
        // A foto ainda não chegou: o celular tenta de novo depois.
        return {'opId': op.opId, 'situacao': 'PENDENTE'};
      } on ErroRegra catch (e) {
        situacao = 'REJEITADA';
        erro = e.mensagem;
      } on AcessoNegado catch (e) {
        situacao = 'REJEITADA';
        erro = '$e';
      }
    }
    await _db
        .into(_db.operacoesRecebidas)
        .insert(
          OperacoesRecebidasCompanion.insert(
            opId: op.opId,
            dispositivoId: d.id,
            tipo: op.tipo,
            recebidaEm: _agora(),
            situacao: situacao,
            erro: Value(erro),
          ),
        );
    return {'opId': op.opId, 'situacao': situacao, 'erro': erro};
  }
}
