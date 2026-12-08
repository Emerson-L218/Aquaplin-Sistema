/// Tabelas base do AquaPlin Sistemas (Entrega 1).
///
/// Convenções:
/// - nomes de tabelas e colunas em português, `snake_case` no banco;
/// - toda tabela de dados de negócio usa [ColunasPadrao]: ID UUID v7,
///   datas de criação/alteração/arquivamento/exclusão lógica, usuário
///   responsável, versão e dados de sincronização;
/// - nada é apagado fisicamente: exclusão é marcada em `excluido_em`
///   (lápide), arquivamento em `arquivado_em`.
library;

import 'package:drift/drift.dart';

/// Colunas comuns a todas as tabelas sincronizáveis.
mixin ColunasPadrao on Table {
  /// Identificador universal (UUID v7) gerado onde o registro nasce.
  TextColumn get id => text().withLength(min: 36, max: 36)();

  DateTimeColumn get criadoEm => dateTime()();
  TextColumn get criadoPor => text().nullable()();
  DateTimeColumn get atualizadoEm => dateTime()();
  TextColumn get atualizadoPor => text().nullable()();

  /// Registro arquivado continua existindo e pode ser restaurado.
  DateTimeColumn get arquivadoEm => dateTime().nullable()();

  /// Exclusão lógica (lápide) — usada pela sincronização e auditoria.
  DateTimeColumn get excluidoEm => dateTime().nullable()();

  /// Incrementada a cada alteração; base da detecção de conflitos.
  IntColumn get versao => integer().withDefault(const Constant(1))();

  /// Dispositivo onde o registro foi criado.
  TextColumn get dispositivoOrigem => text().nullable()();

  /// Ordem de gravação no banco central (preenchida pelo PC).
  IntColumn get seqServidor => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Segurança
// ---------------------------------------------------------------------------

@DataClassName('PerfilRow')
class Perfis extends Table {
  TextColumn get codigo => text()();
  TextColumn get nome => text()();

  @override
  Set<Column> get primaryKey => {codigo};
}

@DataClassName('PermissaoRow')
class Permissoes extends Table {
  TextColumn get codigo => text()();
  TextColumn get modulo => text()();
  TextColumn get descricao => text()();

  /// Dados restritos nunca vão para o celular do técnico.
  BoolColumn get restrita => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {codigo};
}

@DataClassName('PerfilPermissaoRow')
class PerfilPermissoes extends Table {
  TextColumn get perfil => text().references(Perfis, #codigo)();
  TextColumn get permissao => text().references(Permissoes, #codigo)();

  @override
  Set<Column> get primaryKey => {perfil, permissao};
}

@DataClassName('UsuarioRow')
class Usuarios extends Table with ColunasPadrao {
  TextColumn get nome => text().withLength(min: 1, max: 120)();
  TextColumn get login => text().withLength(min: 3, max: 40).unique()();

  /// Hash Argon2id da senha (formato PHC). Nunca a senha em texto.
  TextColumn get hashSenha => text()();
  TextColumn get perfil => text().references(Perfis, #codigo)();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  BoolColumn get trocarSenha => boolean().withDefault(const Constant(true))();
  IntColumn get tentativasFalhas => integer().withDefault(const Constant(0))();
  DateTimeColumn get bloqueadoAte => dateTime().nullable()();
  DateTimeColumn get ultimoAcesso => dateTime().nullable()();
}

/// Concessão ou negação individual que sobrepõe o perfil.
@DataClassName('UsuarioPermissaoRow')
class UsuarioPermissoes extends Table {
  TextColumn get usuarioId => text().references(Usuarios, #id)();
  TextColumn get permissao => text().references(Permissoes, #codigo)();
  BoolColumn get concedida => boolean()();
  DateTimeColumn get definidaEm => dateTime()();
  TextColumn get definidaPor => text().nullable()();

  @override
  Set<Column> get primaryKey => {usuarioId, permissao};
}

@DataClassName('SessaoRow')
class Sessoes extends Table {
  TextColumn get id => text()();
  TextColumn get usuarioId => text().references(Usuarios, #id)();
  TextColumn get dispositivoId => text().nullable()();
  DateTimeColumn get iniciadaEm => dateTime()();
  DateTimeColumn get expiraEm => dateTime()();
  DateTimeColumn get encerradaEm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Dispositivos e sincronização
// ---------------------------------------------------------------------------

@DataClassName('DispositivoRow')
class Dispositivos extends Table with ColunasPadrao {
  TextColumn get nome => text()();

  /// `CENTRAL` (PC da empresa) ou `TECNICO` (celular).
  TextColumn get tipo => text()();
  TextColumn get usuarioId => text().nullable().references(Usuarios, #id)();
  DateTimeColumn get ultimaSincronizacao => dateTime().nullable()();
  DateTimeColumn get revogadoEm => dateTime().nullable()();

  /// Chave secreta (base64, 32 bytes) que cifra a comunicação com este
  /// celular. Só existe no PC e no próprio celular.
  TextColumn get chave => text().nullable()();

  /// Chave temporária derivada do código de pareamento (base64), usada só
  /// até o celular se conectar pela primeira vez.
  TextColumn get chavePareamento => text().nullable()();
  DateTimeColumn get pareamentoExpiraEm => dateTime().nullable()();
}

/// Fila de envio do celular: cada ação do técnico vira uma operação com ID
/// único, gravada junto com a própria ação. Só sai da fila quando o PC
/// confirma.
@DataClassName('OperacaoFilaRow')
class FilaSincronizacao extends Table {
  TextColumn get opId => text()();
  TextColumn get tipo => text()();
  TextColumn get usuarioId => text()();

  /// Dados da operação em JSON.
  TextColumn get dados => text()();
  DateTimeColumn get criadaEm => dateTime()();

  /// `PENDENTE`, `CONFIRMADA` ou `REJEITADA`.
  TextColumn get situacao => text().withDefault(const Constant('PENDENTE'))();
  DateTimeColumn get confirmadaEm => dateTime().nullable()();
  TextColumn get erro => text().nullable()();

  @override
  Set<Column> get primaryKey => {opId};
}

/// Operações já recebidas pelo PC (reenvio do mesmo ID é ignorado).
@DataClassName('OperacaoRecebidaRow')
class OperacoesRecebidas extends Table {
  TextColumn get opId => text()();
  TextColumn get dispositivoId => text()();
  TextColumn get tipo => text()();
  DateTimeColumn get recebidaEm => dateTime()();

  /// `APLICADA` ou `REJEITADA`.
  TextColumn get situacao => text()();
  TextColumn get erro => text().nullable()();

  @override
  Set<Column> get primaryKey => {opId};
}

// ---------------------------------------------------------------------------
// Auditoria
// ---------------------------------------------------------------------------

/// Histórico de alterações — somente inclusão.
@DataClassName('AuditoriaRow')
class Auditoria extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get tabela => text()();
  TextColumn get registroId => text()();

  /// `CRIACAO`, `ALTERACAO`, `ARQUIVAMENTO`, `RESTAURACAO`, `EXCLUSAO`.
  TextColumn get operacao => text()();
  TextColumn get campo => text().nullable()();
  TextColumn get valorAnterior => text().nullable()();
  TextColumn get valorNovo => text().nullable()();
  TextColumn get usuarioId => text().nullable()();
  TextColumn get dispositivoId => text().nullable()();
  DateTimeColumn get registradoEm => dateTime()();
}

// ---------------------------------------------------------------------------
// Estrutura do sistema
// ---------------------------------------------------------------------------

/// Módulos instalados e a versão de esquema de cada um.
@DataClassName('ModuloRow')
class Modulos extends Table {
  TextColumn get codigo => text()();
  TextColumn get nome => text()();
  BoolColumn get habilitado => boolean().withDefault(const Constant(false))();
  IntColumn get versaoEsquema => integer().withDefault(const Constant(0))();
  DateTimeColumn get instaladoEm => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {codigo};
}

/// Configurações gerais (chave/valor).
@DataClassName('ConfiguracaoRow')
class Configuracoes extends Table {
  TextColumn get chave => text()();
  TextColumn get valor => text()();
  DateTimeColumn get atualizadoEm => dateTime()();

  @override
  Set<Column> get primaryKey => {chave};
}

/// Sequências para códigos legíveis (ex.: CLI-000123), geradas só no PC.
@DataClassName('SequenciaRow')
class Sequencias extends Table {
  TextColumn get nome => text()();
  IntColumn get ultimoValor => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {nome};
}
