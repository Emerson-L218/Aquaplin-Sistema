// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $PerfisTable extends Perfis with TableInfo<$PerfisTable, PerfilRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [codigo, nome];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfis';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codigo};
  @override
  PerfilRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilRow(
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
    );
  }

  @override
  $PerfisTable createAlias(String alias) {
    return $PerfisTable(attachedDatabase, alias);
  }
}

class PerfilRow extends DataClass implements Insertable<PerfilRow> {
  final String codigo;
  final String nome;
  const PerfilRow({required this.codigo, required this.nome});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['codigo'] = Variable<String>(codigo);
    map['nome'] = Variable<String>(nome);
    return map;
  }

  PerfisCompanion toCompanion(bool nullToAbsent) {
    return PerfisCompanion(codigo: Value(codigo), nome: Value(nome));
  }

  factory PerfilRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilRow(
      codigo: serializer.fromJson<String>(json['codigo']),
      nome: serializer.fromJson<String>(json['nome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'codigo': serializer.toJson<String>(codigo),
      'nome': serializer.toJson<String>(nome),
    };
  }

  PerfilRow copyWith({String? codigo, String? nome}) =>
      PerfilRow(codigo: codigo ?? this.codigo, nome: nome ?? this.nome);
  PerfilRow copyWithCompanion(PerfisCompanion data) {
    return PerfilRow(
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nome: data.nome.present ? data.nome.value : this.nome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilRow(')
          ..write('codigo: $codigo, ')
          ..write('nome: $nome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(codigo, nome);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilRow &&
          other.codigo == this.codigo &&
          other.nome == this.nome);
}

class PerfisCompanion extends UpdateCompanion<PerfilRow> {
  final Value<String> codigo;
  final Value<String> nome;
  final Value<int> rowid;
  const PerfisCompanion({
    this.codigo = const Value.absent(),
    this.nome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfisCompanion.insert({
    required String codigo,
    required String nome,
    this.rowid = const Value.absent(),
  }) : codigo = Value(codigo),
       nome = Value(nome);
  static Insertable<PerfilRow> custom({
    Expression<String>? codigo,
    Expression<String>? nome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codigo != null) 'codigo': codigo,
      if (nome != null) 'nome': nome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfisCompanion copyWith({
    Value<String>? codigo,
    Value<String>? nome,
    Value<int>? rowid,
  }) {
    return PerfisCompanion(
      codigo: codigo ?? this.codigo,
      nome: nome ?? this.nome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfisCompanion(')
          ..write('codigo: $codigo, ')
          ..write('nome: $nome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PermissoesTable extends Permissoes
    with TableInfo<$PermissoesTable, PermissaoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PermissoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduloMeta = const VerificationMeta('modulo');
  @override
  late final GeneratedColumn<String> modulo = GeneratedColumn<String>(
    'modulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restritaMeta = const VerificationMeta(
    'restrita',
  );
  @override
  late final GeneratedColumn<bool> restrita = GeneratedColumn<bool>(
    'restrita',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restrita" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [codigo, modulo, descricao, restrita];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'permissoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PermissaoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('modulo')) {
      context.handle(
        _moduloMeta,
        modulo.isAcceptableOrUnknown(data['modulo']!, _moduloMeta),
      );
    } else if (isInserting) {
      context.missing(_moduloMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('restrita')) {
      context.handle(
        _restritaMeta,
        restrita.isAcceptableOrUnknown(data['restrita']!, _restritaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codigo};
  @override
  PermissaoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PermissaoRow(
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
      modulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modulo'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      restrita: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}restrita'],
      )!,
    );
  }

  @override
  $PermissoesTable createAlias(String alias) {
    return $PermissoesTable(attachedDatabase, alias);
  }
}

class PermissaoRow extends DataClass implements Insertable<PermissaoRow> {
  final String codigo;
  final String modulo;
  final String descricao;

  /// Dados restritos nunca vão para o celular do técnico.
  final bool restrita;
  const PermissaoRow({
    required this.codigo,
    required this.modulo,
    required this.descricao,
    required this.restrita,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['codigo'] = Variable<String>(codigo);
    map['modulo'] = Variable<String>(modulo);
    map['descricao'] = Variable<String>(descricao);
    map['restrita'] = Variable<bool>(restrita);
    return map;
  }

  PermissoesCompanion toCompanion(bool nullToAbsent) {
    return PermissoesCompanion(
      codigo: Value(codigo),
      modulo: Value(modulo),
      descricao: Value(descricao),
      restrita: Value(restrita),
    );
  }

  factory PermissaoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PermissaoRow(
      codigo: serializer.fromJson<String>(json['codigo']),
      modulo: serializer.fromJson<String>(json['modulo']),
      descricao: serializer.fromJson<String>(json['descricao']),
      restrita: serializer.fromJson<bool>(json['restrita']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'codigo': serializer.toJson<String>(codigo),
      'modulo': serializer.toJson<String>(modulo),
      'descricao': serializer.toJson<String>(descricao),
      'restrita': serializer.toJson<bool>(restrita),
    };
  }

  PermissaoRow copyWith({
    String? codigo,
    String? modulo,
    String? descricao,
    bool? restrita,
  }) => PermissaoRow(
    codigo: codigo ?? this.codigo,
    modulo: modulo ?? this.modulo,
    descricao: descricao ?? this.descricao,
    restrita: restrita ?? this.restrita,
  );
  PermissaoRow copyWithCompanion(PermissoesCompanion data) {
    return PermissaoRow(
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      modulo: data.modulo.present ? data.modulo.value : this.modulo,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      restrita: data.restrita.present ? data.restrita.value : this.restrita,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PermissaoRow(')
          ..write('codigo: $codigo, ')
          ..write('modulo: $modulo, ')
          ..write('descricao: $descricao, ')
          ..write('restrita: $restrita')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(codigo, modulo, descricao, restrita);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PermissaoRow &&
          other.codigo == this.codigo &&
          other.modulo == this.modulo &&
          other.descricao == this.descricao &&
          other.restrita == this.restrita);
}

class PermissoesCompanion extends UpdateCompanion<PermissaoRow> {
  final Value<String> codigo;
  final Value<String> modulo;
  final Value<String> descricao;
  final Value<bool> restrita;
  final Value<int> rowid;
  const PermissoesCompanion({
    this.codigo = const Value.absent(),
    this.modulo = const Value.absent(),
    this.descricao = const Value.absent(),
    this.restrita = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PermissoesCompanion.insert({
    required String codigo,
    required String modulo,
    required String descricao,
    this.restrita = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : codigo = Value(codigo),
       modulo = Value(modulo),
       descricao = Value(descricao);
  static Insertable<PermissaoRow> custom({
    Expression<String>? codigo,
    Expression<String>? modulo,
    Expression<String>? descricao,
    Expression<bool>? restrita,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codigo != null) 'codigo': codigo,
      if (modulo != null) 'modulo': modulo,
      if (descricao != null) 'descricao': descricao,
      if (restrita != null) 'restrita': restrita,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PermissoesCompanion copyWith({
    Value<String>? codigo,
    Value<String>? modulo,
    Value<String>? descricao,
    Value<bool>? restrita,
    Value<int>? rowid,
  }) {
    return PermissoesCompanion(
      codigo: codigo ?? this.codigo,
      modulo: modulo ?? this.modulo,
      descricao: descricao ?? this.descricao,
      restrita: restrita ?? this.restrita,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (modulo.present) {
      map['modulo'] = Variable<String>(modulo.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (restrita.present) {
      map['restrita'] = Variable<bool>(restrita.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PermissoesCompanion(')
          ..write('codigo: $codigo, ')
          ..write('modulo: $modulo, ')
          ..write('descricao: $descricao, ')
          ..write('restrita: $restrita, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerfilPermissoesTable extends PerfilPermissoes
    with TableInfo<$PerfilPermissoesTable, PerfilPermissaoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilPermissoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _perfilMeta = const VerificationMeta('perfil');
  @override
  late final GeneratedColumn<String> perfil = GeneratedColumn<String>(
    'perfil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis (codigo)',
    ),
  );
  static const VerificationMeta _permissaoMeta = const VerificationMeta(
    'permissao',
  );
  @override
  late final GeneratedColumn<String> permissao = GeneratedColumn<String>(
    'permissao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES permissoes (codigo)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [perfil, permissao];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfil_permissoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilPermissaoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('perfil')) {
      context.handle(
        _perfilMeta,
        perfil.isAcceptableOrUnknown(data['perfil']!, _perfilMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilMeta);
    }
    if (data.containsKey('permissao')) {
      context.handle(
        _permissaoMeta,
        permissao.isAcceptableOrUnknown(data['permissao']!, _permissaoMeta),
      );
    } else if (isInserting) {
      context.missing(_permissaoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perfil, permissao};
  @override
  PerfilPermissaoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilPermissaoRow(
      perfil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil'],
      )!,
      permissao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissao'],
      )!,
    );
  }

  @override
  $PerfilPermissoesTable createAlias(String alias) {
    return $PerfilPermissoesTable(attachedDatabase, alias);
  }
}

class PerfilPermissaoRow extends DataClass
    implements Insertable<PerfilPermissaoRow> {
  final String perfil;
  final String permissao;
  const PerfilPermissaoRow({required this.perfil, required this.permissao});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['perfil'] = Variable<String>(perfil);
    map['permissao'] = Variable<String>(permissao);
    return map;
  }

  PerfilPermissoesCompanion toCompanion(bool nullToAbsent) {
    return PerfilPermissoesCompanion(
      perfil: Value(perfil),
      permissao: Value(permissao),
    );
  }

  factory PerfilPermissaoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilPermissaoRow(
      perfil: serializer.fromJson<String>(json['perfil']),
      permissao: serializer.fromJson<String>(json['permissao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'perfil': serializer.toJson<String>(perfil),
      'permissao': serializer.toJson<String>(permissao),
    };
  }

  PerfilPermissaoRow copyWith({String? perfil, String? permissao}) =>
      PerfilPermissaoRow(
        perfil: perfil ?? this.perfil,
        permissao: permissao ?? this.permissao,
      );
  PerfilPermissaoRow copyWithCompanion(PerfilPermissoesCompanion data) {
    return PerfilPermissaoRow(
      perfil: data.perfil.present ? data.perfil.value : this.perfil,
      permissao: data.permissao.present ? data.permissao.value : this.permissao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilPermissaoRow(')
          ..write('perfil: $perfil, ')
          ..write('permissao: $permissao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(perfil, permissao);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilPermissaoRow &&
          other.perfil == this.perfil &&
          other.permissao == this.permissao);
}

class PerfilPermissoesCompanion extends UpdateCompanion<PerfilPermissaoRow> {
  final Value<String> perfil;
  final Value<String> permissao;
  final Value<int> rowid;
  const PerfilPermissoesCompanion({
    this.perfil = const Value.absent(),
    this.permissao = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfilPermissoesCompanion.insert({
    required String perfil,
    required String permissao,
    this.rowid = const Value.absent(),
  }) : perfil = Value(perfil),
       permissao = Value(permissao);
  static Insertable<PerfilPermissaoRow> custom({
    Expression<String>? perfil,
    Expression<String>? permissao,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (perfil != null) 'perfil': perfil,
      if (permissao != null) 'permissao': permissao,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfilPermissoesCompanion copyWith({
    Value<String>? perfil,
    Value<String>? permissao,
    Value<int>? rowid,
  }) {
    return PerfilPermissoesCompanion(
      perfil: perfil ?? this.perfil,
      permissao: permissao ?? this.permissao,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (perfil.present) {
      map['perfil'] = Variable<String>(perfil.value);
    }
    if (permissao.present) {
      map['permissao'] = Variable<String>(permissao.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilPermissoesCompanion(')
          ..write('perfil: $perfil, ')
          ..write('permissao: $permissao, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsuariosTable extends Usuarios
    with TableInfo<$UsuariosTable, UsuarioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoPorMeta = const VerificationMeta(
    'criadoPor',
  );
  @override
  late final GeneratedColumn<String> criadoPor = GeneratedColumn<String>(
    'criado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoPorMeta = const VerificationMeta(
    'atualizadoPor',
  );
  @override
  late final GeneratedColumn<String> atualizadoPor = GeneratedColumn<String>(
    'atualizado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arquivadoEmMeta = const VerificationMeta(
    'arquivadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> arquivadoEm = GeneratedColumn<DateTime>(
    'arquivado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versaoMeta = const VerificationMeta('versao');
  @override
  late final GeneratedColumn<int> versao = GeneratedColumn<int>(
    'versao',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dispositivoOrigemMeta = const VerificationMeta(
    'dispositivoOrigem',
  );
  @override
  late final GeneratedColumn<String> dispositivoOrigem =
      GeneratedColumn<String>(
        'dispositivo_origem',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _seqServidorMeta = const VerificationMeta(
    'seqServidor',
  );
  @override
  late final GeneratedColumn<int> seqServidor = GeneratedColumn<int>(
    'seq_servidor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loginMeta = const VerificationMeta('login');
  @override
  late final GeneratedColumn<String> login = GeneratedColumn<String>(
    'login',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _hashSenhaMeta = const VerificationMeta(
    'hashSenha',
  );
  @override
  late final GeneratedColumn<String> hashSenha = GeneratedColumn<String>(
    'hash_senha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfilMeta = const VerificationMeta('perfil');
  @override
  late final GeneratedColumn<String> perfil = GeneratedColumn<String>(
    'perfil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis (codigo)',
    ),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _trocarSenhaMeta = const VerificationMeta(
    'trocarSenha',
  );
  @override
  late final GeneratedColumn<bool> trocarSenha = GeneratedColumn<bool>(
    'trocar_senha',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("trocar_senha" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _tentativasFalhasMeta = const VerificationMeta(
    'tentativasFalhas',
  );
  @override
  late final GeneratedColumn<int> tentativasFalhas = GeneratedColumn<int>(
    'tentativas_falhas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bloqueadoAteMeta = const VerificationMeta(
    'bloqueadoAte',
  );
  @override
  late final GeneratedColumn<DateTime> bloqueadoAte = GeneratedColumn<DateTime>(
    'bloqueado_ate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimoAcessoMeta = const VerificationMeta(
    'ultimoAcesso',
  );
  @override
  late final GeneratedColumn<DateTime> ultimoAcesso = GeneratedColumn<DateTime>(
    'ultimo_acesso',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    criadoEm,
    criadoPor,
    atualizadoEm,
    atualizadoPor,
    arquivadoEm,
    excluidoEm,
    versao,
    dispositivoOrigem,
    seqServidor,
    nome,
    login,
    hashSenha,
    perfil,
    ativo,
    trocarSenha,
    tentativasFalhas,
    bloqueadoAte,
    ultimoAcesso,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsuarioRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    if (data.containsKey('criado_por')) {
      context.handle(
        _criadoPorMeta,
        criadoPor.isAcceptableOrUnknown(data['criado_por']!, _criadoPorMeta),
      );
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('atualizado_por')) {
      context.handle(
        _atualizadoPorMeta,
        atualizadoPor.isAcceptableOrUnknown(
          data['atualizado_por']!,
          _atualizadoPorMeta,
        ),
      );
    }
    if (data.containsKey('arquivado_em')) {
      context.handle(
        _arquivadoEmMeta,
        arquivadoEm.isAcceptableOrUnknown(
          data['arquivado_em']!,
          _arquivadoEmMeta,
        ),
      );
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('versao')) {
      context.handle(
        _versaoMeta,
        versao.isAcceptableOrUnknown(data['versao']!, _versaoMeta),
      );
    }
    if (data.containsKey('dispositivo_origem')) {
      context.handle(
        _dispositivoOrigemMeta,
        dispositivoOrigem.isAcceptableOrUnknown(
          data['dispositivo_origem']!,
          _dispositivoOrigemMeta,
        ),
      );
    }
    if (data.containsKey('seq_servidor')) {
      context.handle(
        _seqServidorMeta,
        seqServidor.isAcceptableOrUnknown(
          data['seq_servidor']!,
          _seqServidorMeta,
        ),
      );
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('login')) {
      context.handle(
        _loginMeta,
        login.isAcceptableOrUnknown(data['login']!, _loginMeta),
      );
    } else if (isInserting) {
      context.missing(_loginMeta);
    }
    if (data.containsKey('hash_senha')) {
      context.handle(
        _hashSenhaMeta,
        hashSenha.isAcceptableOrUnknown(data['hash_senha']!, _hashSenhaMeta),
      );
    } else if (isInserting) {
      context.missing(_hashSenhaMeta);
    }
    if (data.containsKey('perfil')) {
      context.handle(
        _perfilMeta,
        perfil.isAcceptableOrUnknown(data['perfil']!, _perfilMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilMeta);
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('trocar_senha')) {
      context.handle(
        _trocarSenhaMeta,
        trocarSenha.isAcceptableOrUnknown(
          data['trocar_senha']!,
          _trocarSenhaMeta,
        ),
      );
    }
    if (data.containsKey('tentativas_falhas')) {
      context.handle(
        _tentativasFalhasMeta,
        tentativasFalhas.isAcceptableOrUnknown(
          data['tentativas_falhas']!,
          _tentativasFalhasMeta,
        ),
      );
    }
    if (data.containsKey('bloqueado_ate')) {
      context.handle(
        _bloqueadoAteMeta,
        bloqueadoAte.isAcceptableOrUnknown(
          data['bloqueado_ate']!,
          _bloqueadoAteMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_acesso')) {
      context.handle(
        _ultimoAcessoMeta,
        ultimoAcesso.isAcceptableOrUnknown(
          data['ultimo_acesso']!,
          _ultimoAcessoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsuarioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsuarioRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
      criadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}criado_por'],
      ),
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      atualizadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atualizado_por'],
      ),
      arquivadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arquivado_em'],
      ),
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      versao: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}versao'],
      )!,
      dispositivoOrigem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_origem'],
      ),
      seqServidor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq_servidor'],
      ),
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      login: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login'],
      )!,
      hashSenha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash_senha'],
      )!,
      perfil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil'],
      )!,
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
      trocarSenha: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}trocar_senha'],
      )!,
      tentativasFalhas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tentativas_falhas'],
      )!,
      bloqueadoAte: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bloqueado_ate'],
      ),
      ultimoAcesso: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultimo_acesso'],
      ),
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class UsuarioRow extends DataClass implements Insertable<UsuarioRow> {
  /// Identificador universal (UUID v7) gerado onde o registro nasce.
  final String id;
  final DateTime criadoEm;
  final String? criadoPor;
  final DateTime atualizadoEm;
  final String? atualizadoPor;

  /// Registro arquivado continua existindo e pode ser restaurado.
  final DateTime? arquivadoEm;

  /// Exclusão lógica (lápide) — usada pela sincronização e auditoria.
  final DateTime? excluidoEm;

  /// Incrementada a cada alteração; base da detecção de conflitos.
  final int versao;

  /// Dispositivo onde o registro foi criado.
  final String? dispositivoOrigem;

  /// Ordem de gravação no banco central (preenchida pelo PC).
  final int? seqServidor;
  final String nome;
  final String login;

  /// Hash Argon2id da senha (formato PHC). Nunca a senha em texto.
  final String hashSenha;
  final String perfil;
  final bool ativo;
  final bool trocarSenha;
  final int tentativasFalhas;
  final DateTime? bloqueadoAte;
  final DateTime? ultimoAcesso;
  const UsuarioRow({
    required this.id,
    required this.criadoEm,
    this.criadoPor,
    required this.atualizadoEm,
    this.atualizadoPor,
    this.arquivadoEm,
    this.excluidoEm,
    required this.versao,
    this.dispositivoOrigem,
    this.seqServidor,
    required this.nome,
    required this.login,
    required this.hashSenha,
    required this.perfil,
    required this.ativo,
    required this.trocarSenha,
    required this.tentativasFalhas,
    this.bloqueadoAte,
    this.ultimoAcesso,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    if (!nullToAbsent || criadoPor != null) {
      map['criado_por'] = Variable<String>(criadoPor);
    }
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || atualizadoPor != null) {
      map['atualizado_por'] = Variable<String>(atualizadoPor);
    }
    if (!nullToAbsent || arquivadoEm != null) {
      map['arquivado_em'] = Variable<DateTime>(arquivadoEm);
    }
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['versao'] = Variable<int>(versao);
    if (!nullToAbsent || dispositivoOrigem != null) {
      map['dispositivo_origem'] = Variable<String>(dispositivoOrigem);
    }
    if (!nullToAbsent || seqServidor != null) {
      map['seq_servidor'] = Variable<int>(seqServidor);
    }
    map['nome'] = Variable<String>(nome);
    map['login'] = Variable<String>(login);
    map['hash_senha'] = Variable<String>(hashSenha);
    map['perfil'] = Variable<String>(perfil);
    map['ativo'] = Variable<bool>(ativo);
    map['trocar_senha'] = Variable<bool>(trocarSenha);
    map['tentativas_falhas'] = Variable<int>(tentativasFalhas);
    if (!nullToAbsent || bloqueadoAte != null) {
      map['bloqueado_ate'] = Variable<DateTime>(bloqueadoAte);
    }
    if (!nullToAbsent || ultimoAcesso != null) {
      map['ultimo_acesso'] = Variable<DateTime>(ultimoAcesso);
    }
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      criadoEm: Value(criadoEm),
      criadoPor: criadoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(criadoPor),
      atualizadoEm: Value(atualizadoEm),
      atualizadoPor: atualizadoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoPor),
      arquivadoEm: arquivadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(arquivadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      versao: Value(versao),
      dispositivoOrigem: dispositivoOrigem == null && nullToAbsent
          ? const Value.absent()
          : Value(dispositivoOrigem),
      seqServidor: seqServidor == null && nullToAbsent
          ? const Value.absent()
          : Value(seqServidor),
      nome: Value(nome),
      login: Value(login),
      hashSenha: Value(hashSenha),
      perfil: Value(perfil),
      ativo: Value(ativo),
      trocarSenha: Value(trocarSenha),
      tentativasFalhas: Value(tentativasFalhas),
      bloqueadoAte: bloqueadoAte == null && nullToAbsent
          ? const Value.absent()
          : Value(bloqueadoAte),
      ultimoAcesso: ultimoAcesso == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoAcesso),
    );
  }

  factory UsuarioRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsuarioRow(
      id: serializer.fromJson<String>(json['id']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
      criadoPor: serializer.fromJson<String?>(json['criadoPor']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      atualizadoPor: serializer.fromJson<String?>(json['atualizadoPor']),
      arquivadoEm: serializer.fromJson<DateTime?>(json['arquivadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      versao: serializer.fromJson<int>(json['versao']),
      dispositivoOrigem: serializer.fromJson<String?>(
        json['dispositivoOrigem'],
      ),
      seqServidor: serializer.fromJson<int?>(json['seqServidor']),
      nome: serializer.fromJson<String>(json['nome']),
      login: serializer.fromJson<String>(json['login']),
      hashSenha: serializer.fromJson<String>(json['hashSenha']),
      perfil: serializer.fromJson<String>(json['perfil']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      trocarSenha: serializer.fromJson<bool>(json['trocarSenha']),
      tentativasFalhas: serializer.fromJson<int>(json['tentativasFalhas']),
      bloqueadoAte: serializer.fromJson<DateTime?>(json['bloqueadoAte']),
      ultimoAcesso: serializer.fromJson<DateTime?>(json['ultimoAcesso']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
      'criadoPor': serializer.toJson<String?>(criadoPor),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'atualizadoPor': serializer.toJson<String?>(atualizadoPor),
      'arquivadoEm': serializer.toJson<DateTime?>(arquivadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'versao': serializer.toJson<int>(versao),
      'dispositivoOrigem': serializer.toJson<String?>(dispositivoOrigem),
      'seqServidor': serializer.toJson<int?>(seqServidor),
      'nome': serializer.toJson<String>(nome),
      'login': serializer.toJson<String>(login),
      'hashSenha': serializer.toJson<String>(hashSenha),
      'perfil': serializer.toJson<String>(perfil),
      'ativo': serializer.toJson<bool>(ativo),
      'trocarSenha': serializer.toJson<bool>(trocarSenha),
      'tentativasFalhas': serializer.toJson<int>(tentativasFalhas),
      'bloqueadoAte': serializer.toJson<DateTime?>(bloqueadoAte),
      'ultimoAcesso': serializer.toJson<DateTime?>(ultimoAcesso),
    };
  }

  UsuarioRow copyWith({
    String? id,
    DateTime? criadoEm,
    Value<String?> criadoPor = const Value.absent(),
    DateTime? atualizadoEm,
    Value<String?> atualizadoPor = const Value.absent(),
    Value<DateTime?> arquivadoEm = const Value.absent(),
    Value<DateTime?> excluidoEm = const Value.absent(),
    int? versao,
    Value<String?> dispositivoOrigem = const Value.absent(),
    Value<int?> seqServidor = const Value.absent(),
    String? nome,
    String? login,
    String? hashSenha,
    String? perfil,
    bool? ativo,
    bool? trocarSenha,
    int? tentativasFalhas,
    Value<DateTime?> bloqueadoAte = const Value.absent(),
    Value<DateTime?> ultimoAcesso = const Value.absent(),
  }) => UsuarioRow(
    id: id ?? this.id,
    criadoEm: criadoEm ?? this.criadoEm,
    criadoPor: criadoPor.present ? criadoPor.value : this.criadoPor,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    atualizadoPor: atualizadoPor.present
        ? atualizadoPor.value
        : this.atualizadoPor,
    arquivadoEm: arquivadoEm.present ? arquivadoEm.value : this.arquivadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    versao: versao ?? this.versao,
    dispositivoOrigem: dispositivoOrigem.present
        ? dispositivoOrigem.value
        : this.dispositivoOrigem,
    seqServidor: seqServidor.present ? seqServidor.value : this.seqServidor,
    nome: nome ?? this.nome,
    login: login ?? this.login,
    hashSenha: hashSenha ?? this.hashSenha,
    perfil: perfil ?? this.perfil,
    ativo: ativo ?? this.ativo,
    trocarSenha: trocarSenha ?? this.trocarSenha,
    tentativasFalhas: tentativasFalhas ?? this.tentativasFalhas,
    bloqueadoAte: bloqueadoAte.present ? bloqueadoAte.value : this.bloqueadoAte,
    ultimoAcesso: ultimoAcesso.present ? ultimoAcesso.value : this.ultimoAcesso,
  );
  UsuarioRow copyWithCompanion(UsuariosCompanion data) {
    return UsuarioRow(
      id: data.id.present ? data.id.value : this.id,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
      criadoPor: data.criadoPor.present ? data.criadoPor.value : this.criadoPor,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      atualizadoPor: data.atualizadoPor.present
          ? data.atualizadoPor.value
          : this.atualizadoPor,
      arquivadoEm: data.arquivadoEm.present
          ? data.arquivadoEm.value
          : this.arquivadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      versao: data.versao.present ? data.versao.value : this.versao,
      dispositivoOrigem: data.dispositivoOrigem.present
          ? data.dispositivoOrigem.value
          : this.dispositivoOrigem,
      seqServidor: data.seqServidor.present
          ? data.seqServidor.value
          : this.seqServidor,
      nome: data.nome.present ? data.nome.value : this.nome,
      login: data.login.present ? data.login.value : this.login,
      hashSenha: data.hashSenha.present ? data.hashSenha.value : this.hashSenha,
      perfil: data.perfil.present ? data.perfil.value : this.perfil,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      trocarSenha: data.trocarSenha.present
          ? data.trocarSenha.value
          : this.trocarSenha,
      tentativasFalhas: data.tentativasFalhas.present
          ? data.tentativasFalhas.value
          : this.tentativasFalhas,
      bloqueadoAte: data.bloqueadoAte.present
          ? data.bloqueadoAte.value
          : this.bloqueadoAte,
      ultimoAcesso: data.ultimoAcesso.present
          ? data.ultimoAcesso.value
          : this.ultimoAcesso,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsuarioRow(')
          ..write('id: $id, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('criadoPor: $criadoPor, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('atualizadoPor: $atualizadoPor, ')
          ..write('arquivadoEm: $arquivadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('versao: $versao, ')
          ..write('dispositivoOrigem: $dispositivoOrigem, ')
          ..write('seqServidor: $seqServidor, ')
          ..write('nome: $nome, ')
          ..write('login: $login, ')
          ..write('hashSenha: $hashSenha, ')
          ..write('perfil: $perfil, ')
          ..write('ativo: $ativo, ')
          ..write('trocarSenha: $trocarSenha, ')
          ..write('tentativasFalhas: $tentativasFalhas, ')
          ..write('bloqueadoAte: $bloqueadoAte, ')
          ..write('ultimoAcesso: $ultimoAcesso')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    criadoEm,
    criadoPor,
    atualizadoEm,
    atualizadoPor,
    arquivadoEm,
    excluidoEm,
    versao,
    dispositivoOrigem,
    seqServidor,
    nome,
    login,
    hashSenha,
    perfil,
    ativo,
    trocarSenha,
    tentativasFalhas,
    bloqueadoAte,
    ultimoAcesso,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsuarioRow &&
          other.id == this.id &&
          other.criadoEm == this.criadoEm &&
          other.criadoPor == this.criadoPor &&
          other.atualizadoEm == this.atualizadoEm &&
          other.atualizadoPor == this.atualizadoPor &&
          other.arquivadoEm == this.arquivadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.versao == this.versao &&
          other.dispositivoOrigem == this.dispositivoOrigem &&
          other.seqServidor == this.seqServidor &&
          other.nome == this.nome &&
          other.login == this.login &&
          other.hashSenha == this.hashSenha &&
          other.perfil == this.perfil &&
          other.ativo == this.ativo &&
          other.trocarSenha == this.trocarSenha &&
          other.tentativasFalhas == this.tentativasFalhas &&
          other.bloqueadoAte == this.bloqueadoAte &&
          other.ultimoAcesso == this.ultimoAcesso);
}

class UsuariosCompanion extends UpdateCompanion<UsuarioRow> {
  final Value<String> id;
  final Value<DateTime> criadoEm;
  final Value<String?> criadoPor;
  final Value<DateTime> atualizadoEm;
  final Value<String?> atualizadoPor;
  final Value<DateTime?> arquivadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<int> versao;
  final Value<String?> dispositivoOrigem;
  final Value<int?> seqServidor;
  final Value<String> nome;
  final Value<String> login;
  final Value<String> hashSenha;
  final Value<String> perfil;
  final Value<bool> ativo;
  final Value<bool> trocarSenha;
  final Value<int> tentativasFalhas;
  final Value<DateTime?> bloqueadoAte;
  final Value<DateTime?> ultimoAcesso;
  final Value<int> rowid;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.criadoPor = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.atualizadoPor = const Value.absent(),
    this.arquivadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.versao = const Value.absent(),
    this.dispositivoOrigem = const Value.absent(),
    this.seqServidor = const Value.absent(),
    this.nome = const Value.absent(),
    this.login = const Value.absent(),
    this.hashSenha = const Value.absent(),
    this.perfil = const Value.absent(),
    this.ativo = const Value.absent(),
    this.trocarSenha = const Value.absent(),
    this.tentativasFalhas = const Value.absent(),
    this.bloqueadoAte = const Value.absent(),
    this.ultimoAcesso = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsuariosCompanion.insert({
    required String id,
    required DateTime criadoEm,
    this.criadoPor = const Value.absent(),
    required DateTime atualizadoEm,
    this.atualizadoPor = const Value.absent(),
    this.arquivadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.versao = const Value.absent(),
    this.dispositivoOrigem = const Value.absent(),
    this.seqServidor = const Value.absent(),
    required String nome,
    required String login,
    required String hashSenha,
    required String perfil,
    this.ativo = const Value.absent(),
    this.trocarSenha = const Value.absent(),
    this.tentativasFalhas = const Value.absent(),
    this.bloqueadoAte = const Value.absent(),
    this.ultimoAcesso = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       nome = Value(nome),
       login = Value(login),
       hashSenha = Value(hashSenha),
       perfil = Value(perfil);
  static Insertable<UsuarioRow> custom({
    Expression<String>? id,
    Expression<DateTime>? criadoEm,
    Expression<String>? criadoPor,
    Expression<DateTime>? atualizadoEm,
    Expression<String>? atualizadoPor,
    Expression<DateTime>? arquivadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<int>? versao,
    Expression<String>? dispositivoOrigem,
    Expression<int>? seqServidor,
    Expression<String>? nome,
    Expression<String>? login,
    Expression<String>? hashSenha,
    Expression<String>? perfil,
    Expression<bool>? ativo,
    Expression<bool>? trocarSenha,
    Expression<int>? tentativasFalhas,
    Expression<DateTime>? bloqueadoAte,
    Expression<DateTime>? ultimoAcesso,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (criadoPor != null) 'criado_por': criadoPor,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (atualizadoPor != null) 'atualizado_por': atualizadoPor,
      if (arquivadoEm != null) 'arquivado_em': arquivadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (versao != null) 'versao': versao,
      if (dispositivoOrigem != null) 'dispositivo_origem': dispositivoOrigem,
      if (seqServidor != null) 'seq_servidor': seqServidor,
      if (nome != null) 'nome': nome,
      if (login != null) 'login': login,
      if (hashSenha != null) 'hash_senha': hashSenha,
      if (perfil != null) 'perfil': perfil,
      if (ativo != null) 'ativo': ativo,
      if (trocarSenha != null) 'trocar_senha': trocarSenha,
      if (tentativasFalhas != null) 'tentativas_falhas': tentativasFalhas,
      if (bloqueadoAte != null) 'bloqueado_ate': bloqueadoAte,
      if (ultimoAcesso != null) 'ultimo_acesso': ultimoAcesso,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsuariosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? criadoEm,
    Value<String?>? criadoPor,
    Value<DateTime>? atualizadoEm,
    Value<String?>? atualizadoPor,
    Value<DateTime?>? arquivadoEm,
    Value<DateTime?>? excluidoEm,
    Value<int>? versao,
    Value<String?>? dispositivoOrigem,
    Value<int?>? seqServidor,
    Value<String>? nome,
    Value<String>? login,
    Value<String>? hashSenha,
    Value<String>? perfil,
    Value<bool>? ativo,
    Value<bool>? trocarSenha,
    Value<int>? tentativasFalhas,
    Value<DateTime?>? bloqueadoAte,
    Value<DateTime?>? ultimoAcesso,
    Value<int>? rowid,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      criadoEm: criadoEm ?? this.criadoEm,
      criadoPor: criadoPor ?? this.criadoPor,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      atualizadoPor: atualizadoPor ?? this.atualizadoPor,
      arquivadoEm: arquivadoEm ?? this.arquivadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      versao: versao ?? this.versao,
      dispositivoOrigem: dispositivoOrigem ?? this.dispositivoOrigem,
      seqServidor: seqServidor ?? this.seqServidor,
      nome: nome ?? this.nome,
      login: login ?? this.login,
      hashSenha: hashSenha ?? this.hashSenha,
      perfil: perfil ?? this.perfil,
      ativo: ativo ?? this.ativo,
      trocarSenha: trocarSenha ?? this.trocarSenha,
      tentativasFalhas: tentativasFalhas ?? this.tentativasFalhas,
      bloqueadoAte: bloqueadoAte ?? this.bloqueadoAte,
      ultimoAcesso: ultimoAcesso ?? this.ultimoAcesso,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (criadoPor.present) {
      map['criado_por'] = Variable<String>(criadoPor.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (atualizadoPor.present) {
      map['atualizado_por'] = Variable<String>(atualizadoPor.value);
    }
    if (arquivadoEm.present) {
      map['arquivado_em'] = Variable<DateTime>(arquivadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (versao.present) {
      map['versao'] = Variable<int>(versao.value);
    }
    if (dispositivoOrigem.present) {
      map['dispositivo_origem'] = Variable<String>(dispositivoOrigem.value);
    }
    if (seqServidor.present) {
      map['seq_servidor'] = Variable<int>(seqServidor.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (login.present) {
      map['login'] = Variable<String>(login.value);
    }
    if (hashSenha.present) {
      map['hash_senha'] = Variable<String>(hashSenha.value);
    }
    if (perfil.present) {
      map['perfil'] = Variable<String>(perfil.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (trocarSenha.present) {
      map['trocar_senha'] = Variable<bool>(trocarSenha.value);
    }
    if (tentativasFalhas.present) {
      map['tentativas_falhas'] = Variable<int>(tentativasFalhas.value);
    }
    if (bloqueadoAte.present) {
      map['bloqueado_ate'] = Variable<DateTime>(bloqueadoAte.value);
    }
    if (ultimoAcesso.present) {
      map['ultimo_acesso'] = Variable<DateTime>(ultimoAcesso.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('criadoPor: $criadoPor, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('atualizadoPor: $atualizadoPor, ')
          ..write('arquivadoEm: $arquivadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('versao: $versao, ')
          ..write('dispositivoOrigem: $dispositivoOrigem, ')
          ..write('seqServidor: $seqServidor, ')
          ..write('nome: $nome, ')
          ..write('login: $login, ')
          ..write('hashSenha: $hashSenha, ')
          ..write('perfil: $perfil, ')
          ..write('ativo: $ativo, ')
          ..write('trocarSenha: $trocarSenha, ')
          ..write('tentativasFalhas: $tentativasFalhas, ')
          ..write('bloqueadoAte: $bloqueadoAte, ')
          ..write('ultimoAcesso: $ultimoAcesso, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsuarioPermissoesTable extends UsuarioPermissoes
    with TableInfo<$UsuarioPermissoesTable, UsuarioPermissaoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuarioPermissoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id)',
    ),
  );
  static const VerificationMeta _permissaoMeta = const VerificationMeta(
    'permissao',
  );
  @override
  late final GeneratedColumn<String> permissao = GeneratedColumn<String>(
    'permissao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES permissoes (codigo)',
    ),
  );
  static const VerificationMeta _concedidaMeta = const VerificationMeta(
    'concedida',
  );
  @override
  late final GeneratedColumn<bool> concedida = GeneratedColumn<bool>(
    'concedida',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("concedida" IN (0, 1))',
    ),
  );
  static const VerificationMeta _definidaEmMeta = const VerificationMeta(
    'definidaEm',
  );
  @override
  late final GeneratedColumn<DateTime> definidaEm = GeneratedColumn<DateTime>(
    'definida_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definidaPorMeta = const VerificationMeta(
    'definidaPor',
  );
  @override
  late final GeneratedColumn<String> definidaPor = GeneratedColumn<String>(
    'definida_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    usuarioId,
    permissao,
    concedida,
    definidaEm,
    definidaPor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuario_permissoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsuarioPermissaoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('permissao')) {
      context.handle(
        _permissaoMeta,
        permissao.isAcceptableOrUnknown(data['permissao']!, _permissaoMeta),
      );
    } else if (isInserting) {
      context.missing(_permissaoMeta);
    }
    if (data.containsKey('concedida')) {
      context.handle(
        _concedidaMeta,
        concedida.isAcceptableOrUnknown(data['concedida']!, _concedidaMeta),
      );
    } else if (isInserting) {
      context.missing(_concedidaMeta);
    }
    if (data.containsKey('definida_em')) {
      context.handle(
        _definidaEmMeta,
        definidaEm.isAcceptableOrUnknown(data['definida_em']!, _definidaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_definidaEmMeta);
    }
    if (data.containsKey('definida_por')) {
      context.handle(
        _definidaPorMeta,
        definidaPor.isAcceptableOrUnknown(
          data['definida_por']!,
          _definidaPorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId, permissao};
  @override
  UsuarioPermissaoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsuarioPermissaoRow(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      )!,
      permissao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissao'],
      )!,
      concedida: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}concedida'],
      )!,
      definidaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}definida_em'],
      )!,
      definidaPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definida_por'],
      ),
    );
  }

  @override
  $UsuarioPermissoesTable createAlias(String alias) {
    return $UsuarioPermissoesTable(attachedDatabase, alias);
  }
}

class UsuarioPermissaoRow extends DataClass
    implements Insertable<UsuarioPermissaoRow> {
  final String usuarioId;
  final String permissao;
  final bool concedida;
  final DateTime definidaEm;
  final String? definidaPor;
  const UsuarioPermissaoRow({
    required this.usuarioId,
    required this.permissao,
    required this.concedida,
    required this.definidaEm,
    this.definidaPor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<String>(usuarioId);
    map['permissao'] = Variable<String>(permissao);
    map['concedida'] = Variable<bool>(concedida);
    map['definida_em'] = Variable<DateTime>(definidaEm);
    if (!nullToAbsent || definidaPor != null) {
      map['definida_por'] = Variable<String>(definidaPor);
    }
    return map;
  }

  UsuarioPermissoesCompanion toCompanion(bool nullToAbsent) {
    return UsuarioPermissoesCompanion(
      usuarioId: Value(usuarioId),
      permissao: Value(permissao),
      concedida: Value(concedida),
      definidaEm: Value(definidaEm),
      definidaPor: definidaPor == null && nullToAbsent
          ? const Value.absent()
          : Value(definidaPor),
    );
  }

  factory UsuarioPermissaoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsuarioPermissaoRow(
      usuarioId: serializer.fromJson<String>(json['usuarioId']),
      permissao: serializer.fromJson<String>(json['permissao']),
      concedida: serializer.fromJson<bool>(json['concedida']),
      definidaEm: serializer.fromJson<DateTime>(json['definidaEm']),
      definidaPor: serializer.fromJson<String?>(json['definidaPor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<String>(usuarioId),
      'permissao': serializer.toJson<String>(permissao),
      'concedida': serializer.toJson<bool>(concedida),
      'definidaEm': serializer.toJson<DateTime>(definidaEm),
      'definidaPor': serializer.toJson<String?>(definidaPor),
    };
  }

  UsuarioPermissaoRow copyWith({
    String? usuarioId,
    String? permissao,
    bool? concedida,
    DateTime? definidaEm,
    Value<String?> definidaPor = const Value.absent(),
  }) => UsuarioPermissaoRow(
    usuarioId: usuarioId ?? this.usuarioId,
    permissao: permissao ?? this.permissao,
    concedida: concedida ?? this.concedida,
    definidaEm: definidaEm ?? this.definidaEm,
    definidaPor: definidaPor.present ? definidaPor.value : this.definidaPor,
  );
  UsuarioPermissaoRow copyWithCompanion(UsuarioPermissoesCompanion data) {
    return UsuarioPermissaoRow(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      permissao: data.permissao.present ? data.permissao.value : this.permissao,
      concedida: data.concedida.present ? data.concedida.value : this.concedida,
      definidaEm: data.definidaEm.present
          ? data.definidaEm.value
          : this.definidaEm,
      definidaPor: data.definidaPor.present
          ? data.definidaPor.value
          : this.definidaPor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsuarioPermissaoRow(')
          ..write('usuarioId: $usuarioId, ')
          ..write('permissao: $permissao, ')
          ..write('concedida: $concedida, ')
          ..write('definidaEm: $definidaEm, ')
          ..write('definidaPor: $definidaPor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(usuarioId, permissao, concedida, definidaEm, definidaPor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsuarioPermissaoRow &&
          other.usuarioId == this.usuarioId &&
          other.permissao == this.permissao &&
          other.concedida == this.concedida &&
          other.definidaEm == this.definidaEm &&
          other.definidaPor == this.definidaPor);
}

class UsuarioPermissoesCompanion extends UpdateCompanion<UsuarioPermissaoRow> {
  final Value<String> usuarioId;
  final Value<String> permissao;
  final Value<bool> concedida;
  final Value<DateTime> definidaEm;
  final Value<String?> definidaPor;
  final Value<int> rowid;
  const UsuarioPermissoesCompanion({
    this.usuarioId = const Value.absent(),
    this.permissao = const Value.absent(),
    this.concedida = const Value.absent(),
    this.definidaEm = const Value.absent(),
    this.definidaPor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsuarioPermissoesCompanion.insert({
    required String usuarioId,
    required String permissao,
    required bool concedida,
    required DateTime definidaEm,
    this.definidaPor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       permissao = Value(permissao),
       concedida = Value(concedida),
       definidaEm = Value(definidaEm);
  static Insertable<UsuarioPermissaoRow> custom({
    Expression<String>? usuarioId,
    Expression<String>? permissao,
    Expression<bool>? concedida,
    Expression<DateTime>? definidaEm,
    Expression<String>? definidaPor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (permissao != null) 'permissao': permissao,
      if (concedida != null) 'concedida': concedida,
      if (definidaEm != null) 'definida_em': definidaEm,
      if (definidaPor != null) 'definida_por': definidaPor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsuarioPermissoesCompanion copyWith({
    Value<String>? usuarioId,
    Value<String>? permissao,
    Value<bool>? concedida,
    Value<DateTime>? definidaEm,
    Value<String?>? definidaPor,
    Value<int>? rowid,
  }) {
    return UsuarioPermissoesCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      permissao: permissao ?? this.permissao,
      concedida: concedida ?? this.concedida,
      definidaEm: definidaEm ?? this.definidaEm,
      definidaPor: definidaPor ?? this.definidaPor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (permissao.present) {
      map['permissao'] = Variable<String>(permissao.value);
    }
    if (concedida.present) {
      map['concedida'] = Variable<bool>(concedida.value);
    }
    if (definidaEm.present) {
      map['definida_em'] = Variable<DateTime>(definidaEm.value);
    }
    if (definidaPor.present) {
      map['definida_por'] = Variable<String>(definidaPor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuarioPermissoesCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('permissao: $permissao, ')
          ..write('concedida: $concedida, ')
          ..write('definidaEm: $definidaEm, ')
          ..write('definidaPor: $definidaPor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessoesTable extends Sessoes with TableInfo<$SessoesTable, SessaoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id)',
    ),
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iniciadaEmMeta = const VerificationMeta(
    'iniciadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> iniciadaEm = GeneratedColumn<DateTime>(
    'iniciada_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiraEmMeta = const VerificationMeta(
    'expiraEm',
  );
  @override
  late final GeneratedColumn<DateTime> expiraEm = GeneratedColumn<DateTime>(
    'expira_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encerradaEmMeta = const VerificationMeta(
    'encerradaEm',
  );
  @override
  late final GeneratedColumn<DateTime> encerradaEm = GeneratedColumn<DateTime>(
    'encerrada_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    dispositivoId,
    iniciadaEm,
    expiraEm,
    encerradaEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessaoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    }
    if (data.containsKey('iniciada_em')) {
      context.handle(
        _iniciadaEmMeta,
        iniciadaEm.isAcceptableOrUnknown(data['iniciada_em']!, _iniciadaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_iniciadaEmMeta);
    }
    if (data.containsKey('expira_em')) {
      context.handle(
        _expiraEmMeta,
        expiraEm.isAcceptableOrUnknown(data['expira_em']!, _expiraEmMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraEmMeta);
    }
    if (data.containsKey('encerrada_em')) {
      context.handle(
        _encerradaEmMeta,
        encerradaEm.isAcceptableOrUnknown(
          data['encerrada_em']!,
          _encerradaEmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessaoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessaoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      )!,
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      ),
      iniciadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}iniciada_em'],
      )!,
      expiraEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira_em'],
      )!,
      encerradaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}encerrada_em'],
      ),
    );
  }

  @override
  $SessoesTable createAlias(String alias) {
    return $SessoesTable(attachedDatabase, alias);
  }
}

class SessaoRow extends DataClass implements Insertable<SessaoRow> {
  final String id;
  final String usuarioId;
  final String? dispositivoId;
  final DateTime iniciadaEm;
  final DateTime expiraEm;
  final DateTime? encerradaEm;
  const SessaoRow({
    required this.id,
    required this.usuarioId,
    this.dispositivoId,
    required this.iniciadaEm,
    required this.expiraEm,
    this.encerradaEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['usuario_id'] = Variable<String>(usuarioId);
    if (!nullToAbsent || dispositivoId != null) {
      map['dispositivo_id'] = Variable<String>(dispositivoId);
    }
    map['iniciada_em'] = Variable<DateTime>(iniciadaEm);
    map['expira_em'] = Variable<DateTime>(expiraEm);
    if (!nullToAbsent || encerradaEm != null) {
      map['encerrada_em'] = Variable<DateTime>(encerradaEm);
    }
    return map;
  }

  SessoesCompanion toCompanion(bool nullToAbsent) {
    return SessoesCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      dispositivoId: dispositivoId == null && nullToAbsent
          ? const Value.absent()
          : Value(dispositivoId),
      iniciadaEm: Value(iniciadaEm),
      expiraEm: Value(expiraEm),
      encerradaEm: encerradaEm == null && nullToAbsent
          ? const Value.absent()
          : Value(encerradaEm),
    );
  }

  factory SessaoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessaoRow(
      id: serializer.fromJson<String>(json['id']),
      usuarioId: serializer.fromJson<String>(json['usuarioId']),
      dispositivoId: serializer.fromJson<String?>(json['dispositivoId']),
      iniciadaEm: serializer.fromJson<DateTime>(json['iniciadaEm']),
      expiraEm: serializer.fromJson<DateTime>(json['expiraEm']),
      encerradaEm: serializer.fromJson<DateTime?>(json['encerradaEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'usuarioId': serializer.toJson<String>(usuarioId),
      'dispositivoId': serializer.toJson<String?>(dispositivoId),
      'iniciadaEm': serializer.toJson<DateTime>(iniciadaEm),
      'expiraEm': serializer.toJson<DateTime>(expiraEm),
      'encerradaEm': serializer.toJson<DateTime?>(encerradaEm),
    };
  }

  SessaoRow copyWith({
    String? id,
    String? usuarioId,
    Value<String?> dispositivoId = const Value.absent(),
    DateTime? iniciadaEm,
    DateTime? expiraEm,
    Value<DateTime?> encerradaEm = const Value.absent(),
  }) => SessaoRow(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    dispositivoId: dispositivoId.present
        ? dispositivoId.value
        : this.dispositivoId,
    iniciadaEm: iniciadaEm ?? this.iniciadaEm,
    expiraEm: expiraEm ?? this.expiraEm,
    encerradaEm: encerradaEm.present ? encerradaEm.value : this.encerradaEm,
  );
  SessaoRow copyWithCompanion(SessoesCompanion data) {
    return SessaoRow(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      iniciadaEm: data.iniciadaEm.present
          ? data.iniciadaEm.value
          : this.iniciadaEm,
      expiraEm: data.expiraEm.present ? data.expiraEm.value : this.expiraEm,
      encerradaEm: data.encerradaEm.present
          ? data.encerradaEm.value
          : this.encerradaEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessaoRow(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('iniciadaEm: $iniciadaEm, ')
          ..write('expiraEm: $expiraEm, ')
          ..write('encerradaEm: $encerradaEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usuarioId,
    dispositivoId,
    iniciadaEm,
    expiraEm,
    encerradaEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessaoRow &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.dispositivoId == this.dispositivoId &&
          other.iniciadaEm == this.iniciadaEm &&
          other.expiraEm == this.expiraEm &&
          other.encerradaEm == this.encerradaEm);
}

class SessoesCompanion extends UpdateCompanion<SessaoRow> {
  final Value<String> id;
  final Value<String> usuarioId;
  final Value<String?> dispositivoId;
  final Value<DateTime> iniciadaEm;
  final Value<DateTime> expiraEm;
  final Value<DateTime?> encerradaEm;
  final Value<int> rowid;
  const SessoesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.iniciadaEm = const Value.absent(),
    this.expiraEm = const Value.absent(),
    this.encerradaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessoesCompanion.insert({
    required String id,
    required String usuarioId,
    this.dispositivoId = const Value.absent(),
    required DateTime iniciadaEm,
    required DateTime expiraEm,
    this.encerradaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       usuarioId = Value(usuarioId),
       iniciadaEm = Value(iniciadaEm),
       expiraEm = Value(expiraEm);
  static Insertable<SessaoRow> custom({
    Expression<String>? id,
    Expression<String>? usuarioId,
    Expression<String>? dispositivoId,
    Expression<DateTime>? iniciadaEm,
    Expression<DateTime>? expiraEm,
    Expression<DateTime>? encerradaEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (iniciadaEm != null) 'iniciada_em': iniciadaEm,
      if (expiraEm != null) 'expira_em': expiraEm,
      if (encerradaEm != null) 'encerrada_em': encerradaEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessoesCompanion copyWith({
    Value<String>? id,
    Value<String>? usuarioId,
    Value<String?>? dispositivoId,
    Value<DateTime>? iniciadaEm,
    Value<DateTime>? expiraEm,
    Value<DateTime?>? encerradaEm,
    Value<int>? rowid,
  }) {
    return SessoesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      iniciadaEm: iniciadaEm ?? this.iniciadaEm,
      expiraEm: expiraEm ?? this.expiraEm,
      encerradaEm: encerradaEm ?? this.encerradaEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (iniciadaEm.present) {
      map['iniciada_em'] = Variable<DateTime>(iniciadaEm.value);
    }
    if (expiraEm.present) {
      map['expira_em'] = Variable<DateTime>(expiraEm.value);
    }
    if (encerradaEm.present) {
      map['encerrada_em'] = Variable<DateTime>(encerradaEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessoesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('iniciadaEm: $iniciadaEm, ')
          ..write('expiraEm: $expiraEm, ')
          ..write('encerradaEm: $encerradaEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DispositivosTable extends Dispositivos
    with TableInfo<$DispositivosTable, DispositivoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DispositivosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoPorMeta = const VerificationMeta(
    'criadoPor',
  );
  @override
  late final GeneratedColumn<String> criadoPor = GeneratedColumn<String>(
    'criado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoPorMeta = const VerificationMeta(
    'atualizadoPor',
  );
  @override
  late final GeneratedColumn<String> atualizadoPor = GeneratedColumn<String>(
    'atualizado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arquivadoEmMeta = const VerificationMeta(
    'arquivadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> arquivadoEm = GeneratedColumn<DateTime>(
    'arquivado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versaoMeta = const VerificationMeta('versao');
  @override
  late final GeneratedColumn<int> versao = GeneratedColumn<int>(
    'versao',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dispositivoOrigemMeta = const VerificationMeta(
    'dispositivoOrigem',
  );
  @override
  late final GeneratedColumn<String> dispositivoOrigem =
      GeneratedColumn<String>(
        'dispositivo_origem',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _seqServidorMeta = const VerificationMeta(
    'seqServidor',
  );
  @override
  late final GeneratedColumn<int> seqServidor = GeneratedColumn<int>(
    'seq_servidor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id)',
    ),
  );
  static const VerificationMeta _ultimaSincronizacaoMeta =
      const VerificationMeta('ultimaSincronizacao');
  @override
  late final GeneratedColumn<DateTime> ultimaSincronizacao =
      GeneratedColumn<DateTime>(
        'ultima_sincronizacao',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _revogadoEmMeta = const VerificationMeta(
    'revogadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> revogadoEm = GeneratedColumn<DateTime>(
    'revogado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    criadoEm,
    criadoPor,
    atualizadoEm,
    atualizadoPor,
    arquivadoEm,
    excluidoEm,
    versao,
    dispositivoOrigem,
    seqServidor,
    nome,
    tipo,
    usuarioId,
    ultimaSincronizacao,
    revogadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dispositivos';
  @override
  VerificationContext validateIntegrity(
    Insertable<DispositivoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    if (data.containsKey('criado_por')) {
      context.handle(
        _criadoPorMeta,
        criadoPor.isAcceptableOrUnknown(data['criado_por']!, _criadoPorMeta),
      );
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('atualizado_por')) {
      context.handle(
        _atualizadoPorMeta,
        atualizadoPor.isAcceptableOrUnknown(
          data['atualizado_por']!,
          _atualizadoPorMeta,
        ),
      );
    }
    if (data.containsKey('arquivado_em')) {
      context.handle(
        _arquivadoEmMeta,
        arquivadoEm.isAcceptableOrUnknown(
          data['arquivado_em']!,
          _arquivadoEmMeta,
        ),
      );
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('versao')) {
      context.handle(
        _versaoMeta,
        versao.isAcceptableOrUnknown(data['versao']!, _versaoMeta),
      );
    }
    if (data.containsKey('dispositivo_origem')) {
      context.handle(
        _dispositivoOrigemMeta,
        dispositivoOrigem.isAcceptableOrUnknown(
          data['dispositivo_origem']!,
          _dispositivoOrigemMeta,
        ),
      );
    }
    if (data.containsKey('seq_servidor')) {
      context.handle(
        _seqServidorMeta,
        seqServidor.isAcceptableOrUnknown(
          data['seq_servidor']!,
          _seqServidorMeta,
        ),
      );
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('ultima_sincronizacao')) {
      context.handle(
        _ultimaSincronizacaoMeta,
        ultimaSincronizacao.isAcceptableOrUnknown(
          data['ultima_sincronizacao']!,
          _ultimaSincronizacaoMeta,
        ),
      );
    }
    if (data.containsKey('revogado_em')) {
      context.handle(
        _revogadoEmMeta,
        revogadoEm.isAcceptableOrUnknown(data['revogado_em']!, _revogadoEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DispositivoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DispositivoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
      criadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}criado_por'],
      ),
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      atualizadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atualizado_por'],
      ),
      arquivadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arquivado_em'],
      ),
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      versao: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}versao'],
      )!,
      dispositivoOrigem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_origem'],
      ),
      seqServidor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq_servidor'],
      ),
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      ultimaSincronizacao: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_sincronizacao'],
      ),
      revogadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revogado_em'],
      ),
    );
  }

  @override
  $DispositivosTable createAlias(String alias) {
    return $DispositivosTable(attachedDatabase, alias);
  }
}

class DispositivoRow extends DataClass implements Insertable<DispositivoRow> {
  /// Identificador universal (UUID v7) gerado onde o registro nasce.
  final String id;
  final DateTime criadoEm;
  final String? criadoPor;
  final DateTime atualizadoEm;
  final String? atualizadoPor;

  /// Registro arquivado continua existindo e pode ser restaurado.
  final DateTime? arquivadoEm;

  /// Exclusão lógica (lápide) — usada pela sincronização e auditoria.
  final DateTime? excluidoEm;

  /// Incrementada a cada alteração; base da detecção de conflitos.
  final int versao;

  /// Dispositivo onde o registro foi criado.
  final String? dispositivoOrigem;

  /// Ordem de gravação no banco central (preenchida pelo PC).
  final int? seqServidor;
  final String nome;

  /// `CENTRAL` (PC da empresa) ou `TECNICO` (celular).
  final String tipo;
  final String? usuarioId;
  final DateTime? ultimaSincronizacao;
  final DateTime? revogadoEm;
  const DispositivoRow({
    required this.id,
    required this.criadoEm,
    this.criadoPor,
    required this.atualizadoEm,
    this.atualizadoPor,
    this.arquivadoEm,
    this.excluidoEm,
    required this.versao,
    this.dispositivoOrigem,
    this.seqServidor,
    required this.nome,
    required this.tipo,
    this.usuarioId,
    this.ultimaSincronizacao,
    this.revogadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    if (!nullToAbsent || criadoPor != null) {
      map['criado_por'] = Variable<String>(criadoPor);
    }
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || atualizadoPor != null) {
      map['atualizado_por'] = Variable<String>(atualizadoPor);
    }
    if (!nullToAbsent || arquivadoEm != null) {
      map['arquivado_em'] = Variable<DateTime>(arquivadoEm);
    }
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['versao'] = Variable<int>(versao);
    if (!nullToAbsent || dispositivoOrigem != null) {
      map['dispositivo_origem'] = Variable<String>(dispositivoOrigem);
    }
    if (!nullToAbsent || seqServidor != null) {
      map['seq_servidor'] = Variable<int>(seqServidor);
    }
    map['nome'] = Variable<String>(nome);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || ultimaSincronizacao != null) {
      map['ultima_sincronizacao'] = Variable<DateTime>(ultimaSincronizacao);
    }
    if (!nullToAbsent || revogadoEm != null) {
      map['revogado_em'] = Variable<DateTime>(revogadoEm);
    }
    return map;
  }

  DispositivosCompanion toCompanion(bool nullToAbsent) {
    return DispositivosCompanion(
      id: Value(id),
      criadoEm: Value(criadoEm),
      criadoPor: criadoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(criadoPor),
      atualizadoEm: Value(atualizadoEm),
      atualizadoPor: atualizadoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoPor),
      arquivadoEm: arquivadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(arquivadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      versao: Value(versao),
      dispositivoOrigem: dispositivoOrigem == null && nullToAbsent
          ? const Value.absent()
          : Value(dispositivoOrigem),
      seqServidor: seqServidor == null && nullToAbsent
          ? const Value.absent()
          : Value(seqServidor),
      nome: Value(nome),
      tipo: Value(tipo),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      ultimaSincronizacao: ultimaSincronizacao == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaSincronizacao),
      revogadoEm: revogadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(revogadoEm),
    );
  }

  factory DispositivoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DispositivoRow(
      id: serializer.fromJson<String>(json['id']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
      criadoPor: serializer.fromJson<String?>(json['criadoPor']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      atualizadoPor: serializer.fromJson<String?>(json['atualizadoPor']),
      arquivadoEm: serializer.fromJson<DateTime?>(json['arquivadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      versao: serializer.fromJson<int>(json['versao']),
      dispositivoOrigem: serializer.fromJson<String?>(
        json['dispositivoOrigem'],
      ),
      seqServidor: serializer.fromJson<int?>(json['seqServidor']),
      nome: serializer.fromJson<String>(json['nome']),
      tipo: serializer.fromJson<String>(json['tipo']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      ultimaSincronizacao: serializer.fromJson<DateTime?>(
        json['ultimaSincronizacao'],
      ),
      revogadoEm: serializer.fromJson<DateTime?>(json['revogadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
      'criadoPor': serializer.toJson<String?>(criadoPor),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'atualizadoPor': serializer.toJson<String?>(atualizadoPor),
      'arquivadoEm': serializer.toJson<DateTime?>(arquivadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'versao': serializer.toJson<int>(versao),
      'dispositivoOrigem': serializer.toJson<String?>(dispositivoOrigem),
      'seqServidor': serializer.toJson<int?>(seqServidor),
      'nome': serializer.toJson<String>(nome),
      'tipo': serializer.toJson<String>(tipo),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'ultimaSincronizacao': serializer.toJson<DateTime?>(ultimaSincronizacao),
      'revogadoEm': serializer.toJson<DateTime?>(revogadoEm),
    };
  }

  DispositivoRow copyWith({
    String? id,
    DateTime? criadoEm,
    Value<String?> criadoPor = const Value.absent(),
    DateTime? atualizadoEm,
    Value<String?> atualizadoPor = const Value.absent(),
    Value<DateTime?> arquivadoEm = const Value.absent(),
    Value<DateTime?> excluidoEm = const Value.absent(),
    int? versao,
    Value<String?> dispositivoOrigem = const Value.absent(),
    Value<int?> seqServidor = const Value.absent(),
    String? nome,
    String? tipo,
    Value<String?> usuarioId = const Value.absent(),
    Value<DateTime?> ultimaSincronizacao = const Value.absent(),
    Value<DateTime?> revogadoEm = const Value.absent(),
  }) => DispositivoRow(
    id: id ?? this.id,
    criadoEm: criadoEm ?? this.criadoEm,
    criadoPor: criadoPor.present ? criadoPor.value : this.criadoPor,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    atualizadoPor: atualizadoPor.present
        ? atualizadoPor.value
        : this.atualizadoPor,
    arquivadoEm: arquivadoEm.present ? arquivadoEm.value : this.arquivadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    versao: versao ?? this.versao,
    dispositivoOrigem: dispositivoOrigem.present
        ? dispositivoOrigem.value
        : this.dispositivoOrigem,
    seqServidor: seqServidor.present ? seqServidor.value : this.seqServidor,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    ultimaSincronizacao: ultimaSincronizacao.present
        ? ultimaSincronizacao.value
        : this.ultimaSincronizacao,
    revogadoEm: revogadoEm.present ? revogadoEm.value : this.revogadoEm,
  );
  DispositivoRow copyWithCompanion(DispositivosCompanion data) {
    return DispositivoRow(
      id: data.id.present ? data.id.value : this.id,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
      criadoPor: data.criadoPor.present ? data.criadoPor.value : this.criadoPor,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      atualizadoPor: data.atualizadoPor.present
          ? data.atualizadoPor.value
          : this.atualizadoPor,
      arquivadoEm: data.arquivadoEm.present
          ? data.arquivadoEm.value
          : this.arquivadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      versao: data.versao.present ? data.versao.value : this.versao,
      dispositivoOrigem: data.dispositivoOrigem.present
          ? data.dispositivoOrigem.value
          : this.dispositivoOrigem,
      seqServidor: data.seqServidor.present
          ? data.seqServidor.value
          : this.seqServidor,
      nome: data.nome.present ? data.nome.value : this.nome,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      ultimaSincronizacao: data.ultimaSincronizacao.present
          ? data.ultimaSincronizacao.value
          : this.ultimaSincronizacao,
      revogadoEm: data.revogadoEm.present
          ? data.revogadoEm.value
          : this.revogadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DispositivoRow(')
          ..write('id: $id, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('criadoPor: $criadoPor, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('atualizadoPor: $atualizadoPor, ')
          ..write('arquivadoEm: $arquivadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('versao: $versao, ')
          ..write('dispositivoOrigem: $dispositivoOrigem, ')
          ..write('seqServidor: $seqServidor, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('ultimaSincronizacao: $ultimaSincronizacao, ')
          ..write('revogadoEm: $revogadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    criadoEm,
    criadoPor,
    atualizadoEm,
    atualizadoPor,
    arquivadoEm,
    excluidoEm,
    versao,
    dispositivoOrigem,
    seqServidor,
    nome,
    tipo,
    usuarioId,
    ultimaSincronizacao,
    revogadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DispositivoRow &&
          other.id == this.id &&
          other.criadoEm == this.criadoEm &&
          other.criadoPor == this.criadoPor &&
          other.atualizadoEm == this.atualizadoEm &&
          other.atualizadoPor == this.atualizadoPor &&
          other.arquivadoEm == this.arquivadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.versao == this.versao &&
          other.dispositivoOrigem == this.dispositivoOrigem &&
          other.seqServidor == this.seqServidor &&
          other.nome == this.nome &&
          other.tipo == this.tipo &&
          other.usuarioId == this.usuarioId &&
          other.ultimaSincronizacao == this.ultimaSincronizacao &&
          other.revogadoEm == this.revogadoEm);
}

class DispositivosCompanion extends UpdateCompanion<DispositivoRow> {
  final Value<String> id;
  final Value<DateTime> criadoEm;
  final Value<String?> criadoPor;
  final Value<DateTime> atualizadoEm;
  final Value<String?> atualizadoPor;
  final Value<DateTime?> arquivadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<int> versao;
  final Value<String?> dispositivoOrigem;
  final Value<int?> seqServidor;
  final Value<String> nome;
  final Value<String> tipo;
  final Value<String?> usuarioId;
  final Value<DateTime?> ultimaSincronizacao;
  final Value<DateTime?> revogadoEm;
  final Value<int> rowid;
  const DispositivosCompanion({
    this.id = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.criadoPor = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.atualizadoPor = const Value.absent(),
    this.arquivadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.versao = const Value.absent(),
    this.dispositivoOrigem = const Value.absent(),
    this.seqServidor = const Value.absent(),
    this.nome = const Value.absent(),
    this.tipo = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.ultimaSincronizacao = const Value.absent(),
    this.revogadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DispositivosCompanion.insert({
    required String id,
    required DateTime criadoEm,
    this.criadoPor = const Value.absent(),
    required DateTime atualizadoEm,
    this.atualizadoPor = const Value.absent(),
    this.arquivadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.versao = const Value.absent(),
    this.dispositivoOrigem = const Value.absent(),
    this.seqServidor = const Value.absent(),
    required String nome,
    required String tipo,
    this.usuarioId = const Value.absent(),
    this.ultimaSincronizacao = const Value.absent(),
    this.revogadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       nome = Value(nome),
       tipo = Value(tipo);
  static Insertable<DispositivoRow> custom({
    Expression<String>? id,
    Expression<DateTime>? criadoEm,
    Expression<String>? criadoPor,
    Expression<DateTime>? atualizadoEm,
    Expression<String>? atualizadoPor,
    Expression<DateTime>? arquivadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<int>? versao,
    Expression<String>? dispositivoOrigem,
    Expression<int>? seqServidor,
    Expression<String>? nome,
    Expression<String>? tipo,
    Expression<String>? usuarioId,
    Expression<DateTime>? ultimaSincronizacao,
    Expression<DateTime>? revogadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (criadoPor != null) 'criado_por': criadoPor,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (atualizadoPor != null) 'atualizado_por': atualizadoPor,
      if (arquivadoEm != null) 'arquivado_em': arquivadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (versao != null) 'versao': versao,
      if (dispositivoOrigem != null) 'dispositivo_origem': dispositivoOrigem,
      if (seqServidor != null) 'seq_servidor': seqServidor,
      if (nome != null) 'nome': nome,
      if (tipo != null) 'tipo': tipo,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (ultimaSincronizacao != null)
        'ultima_sincronizacao': ultimaSincronizacao,
      if (revogadoEm != null) 'revogado_em': revogadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DispositivosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? criadoEm,
    Value<String?>? criadoPor,
    Value<DateTime>? atualizadoEm,
    Value<String?>? atualizadoPor,
    Value<DateTime?>? arquivadoEm,
    Value<DateTime?>? excluidoEm,
    Value<int>? versao,
    Value<String?>? dispositivoOrigem,
    Value<int?>? seqServidor,
    Value<String>? nome,
    Value<String>? tipo,
    Value<String?>? usuarioId,
    Value<DateTime?>? ultimaSincronizacao,
    Value<DateTime?>? revogadoEm,
    Value<int>? rowid,
  }) {
    return DispositivosCompanion(
      id: id ?? this.id,
      criadoEm: criadoEm ?? this.criadoEm,
      criadoPor: criadoPor ?? this.criadoPor,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      atualizadoPor: atualizadoPor ?? this.atualizadoPor,
      arquivadoEm: arquivadoEm ?? this.arquivadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      versao: versao ?? this.versao,
      dispositivoOrigem: dispositivoOrigem ?? this.dispositivoOrigem,
      seqServidor: seqServidor ?? this.seqServidor,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      usuarioId: usuarioId ?? this.usuarioId,
      ultimaSincronizacao: ultimaSincronizacao ?? this.ultimaSincronizacao,
      revogadoEm: revogadoEm ?? this.revogadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (criadoPor.present) {
      map['criado_por'] = Variable<String>(criadoPor.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (atualizadoPor.present) {
      map['atualizado_por'] = Variable<String>(atualizadoPor.value);
    }
    if (arquivadoEm.present) {
      map['arquivado_em'] = Variable<DateTime>(arquivadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (versao.present) {
      map['versao'] = Variable<int>(versao.value);
    }
    if (dispositivoOrigem.present) {
      map['dispositivo_origem'] = Variable<String>(dispositivoOrigem.value);
    }
    if (seqServidor.present) {
      map['seq_servidor'] = Variable<int>(seqServidor.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (ultimaSincronizacao.present) {
      map['ultima_sincronizacao'] = Variable<DateTime>(
        ultimaSincronizacao.value,
      );
    }
    if (revogadoEm.present) {
      map['revogado_em'] = Variable<DateTime>(revogadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DispositivosCompanion(')
          ..write('id: $id, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('criadoPor: $criadoPor, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('atualizadoPor: $atualizadoPor, ')
          ..write('arquivadoEm: $arquivadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('versao: $versao, ')
          ..write('dispositivoOrigem: $dispositivoOrigem, ')
          ..write('seqServidor: $seqServidor, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('ultimaSincronizacao: $ultimaSincronizacao, ')
          ..write('revogadoEm: $revogadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditoriaTable extends Auditoria
    with TableInfo<$AuditoriaTable, AuditoriaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditoriaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tabelaMeta = const VerificationMeta('tabela');
  @override
  late final GeneratedColumn<String> tabela = GeneratedColumn<String>(
    'tabela',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registroIdMeta = const VerificationMeta(
    'registroId',
  );
  @override
  late final GeneratedColumn<String> registroId = GeneratedColumn<String>(
    'registro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operacaoMeta = const VerificationMeta(
    'operacao',
  );
  @override
  late final GeneratedColumn<String> operacao = GeneratedColumn<String>(
    'operacao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campoMeta = const VerificationMeta('campo');
  @override
  late final GeneratedColumn<String> campo = GeneratedColumn<String>(
    'campo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valorAnteriorMeta = const VerificationMeta(
    'valorAnterior',
  );
  @override
  late final GeneratedColumn<String> valorAnterior = GeneratedColumn<String>(
    'valor_anterior',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valorNovoMeta = const VerificationMeta(
    'valorNovo',
  );
  @override
  late final GeneratedColumn<String> valorNovo = GeneratedColumn<String>(
    'valor_novo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registradoEmMeta = const VerificationMeta(
    'registradoEm',
  );
  @override
  late final GeneratedColumn<DateTime> registradoEm = GeneratedColumn<DateTime>(
    'registrado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    tabela,
    registroId,
    operacao,
    campo,
    valorAnterior,
    valorNovo,
    usuarioId,
    dispositivoId,
    registradoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auditoria';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditoriaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('tabela')) {
      context.handle(
        _tabelaMeta,
        tabela.isAcceptableOrUnknown(data['tabela']!, _tabelaMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelaMeta);
    }
    if (data.containsKey('registro_id')) {
      context.handle(
        _registroIdMeta,
        registroId.isAcceptableOrUnknown(data['registro_id']!, _registroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_registroIdMeta);
    }
    if (data.containsKey('operacao')) {
      context.handle(
        _operacaoMeta,
        operacao.isAcceptableOrUnknown(data['operacao']!, _operacaoMeta),
      );
    } else if (isInserting) {
      context.missing(_operacaoMeta);
    }
    if (data.containsKey('campo')) {
      context.handle(
        _campoMeta,
        campo.isAcceptableOrUnknown(data['campo']!, _campoMeta),
      );
    }
    if (data.containsKey('valor_anterior')) {
      context.handle(
        _valorAnteriorMeta,
        valorAnterior.isAcceptableOrUnknown(
          data['valor_anterior']!,
          _valorAnteriorMeta,
        ),
      );
    }
    if (data.containsKey('valor_novo')) {
      context.handle(
        _valorNovoMeta,
        valorNovo.isAcceptableOrUnknown(data['valor_novo']!, _valorNovoMeta),
      );
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    }
    if (data.containsKey('registrado_em')) {
      context.handle(
        _registradoEmMeta,
        registradoEm.isAcceptableOrUnknown(
          data['registrado_em']!,
          _registradoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registradoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  AuditoriaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditoriaRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      tabela: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabela'],
      )!,
      registroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registro_id'],
      )!,
      operacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operacao'],
      )!,
      campo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campo'],
      ),
      valorAnterior: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor_anterior'],
      ),
      valorNovo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor_novo'],
      ),
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      ),
      registradoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registrado_em'],
      )!,
    );
  }

  @override
  $AuditoriaTable createAlias(String alias) {
    return $AuditoriaTable(attachedDatabase, alias);
  }
}

class AuditoriaRow extends DataClass implements Insertable<AuditoriaRow> {
  final int seq;
  final String tabela;
  final String registroId;

  /// `CRIACAO`, `ALTERACAO`, `ARQUIVAMENTO`, `RESTAURACAO`, `EXCLUSAO`.
  final String operacao;
  final String? campo;
  final String? valorAnterior;
  final String? valorNovo;
  final String? usuarioId;
  final String? dispositivoId;
  final DateTime registradoEm;
  const AuditoriaRow({
    required this.seq,
    required this.tabela,
    required this.registroId,
    required this.operacao,
    this.campo,
    this.valorAnterior,
    this.valorNovo,
    this.usuarioId,
    this.dispositivoId,
    required this.registradoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['tabela'] = Variable<String>(tabela);
    map['registro_id'] = Variable<String>(registroId);
    map['operacao'] = Variable<String>(operacao);
    if (!nullToAbsent || campo != null) {
      map['campo'] = Variable<String>(campo);
    }
    if (!nullToAbsent || valorAnterior != null) {
      map['valor_anterior'] = Variable<String>(valorAnterior);
    }
    if (!nullToAbsent || valorNovo != null) {
      map['valor_novo'] = Variable<String>(valorNovo);
    }
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || dispositivoId != null) {
      map['dispositivo_id'] = Variable<String>(dispositivoId);
    }
    map['registrado_em'] = Variable<DateTime>(registradoEm);
    return map;
  }

  AuditoriaCompanion toCompanion(bool nullToAbsent) {
    return AuditoriaCompanion(
      seq: Value(seq),
      tabela: Value(tabela),
      registroId: Value(registroId),
      operacao: Value(operacao),
      campo: campo == null && nullToAbsent
          ? const Value.absent()
          : Value(campo),
      valorAnterior: valorAnterior == null && nullToAbsent
          ? const Value.absent()
          : Value(valorAnterior),
      valorNovo: valorNovo == null && nullToAbsent
          ? const Value.absent()
          : Value(valorNovo),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      dispositivoId: dispositivoId == null && nullToAbsent
          ? const Value.absent()
          : Value(dispositivoId),
      registradoEm: Value(registradoEm),
    );
  }

  factory AuditoriaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditoriaRow(
      seq: serializer.fromJson<int>(json['seq']),
      tabela: serializer.fromJson<String>(json['tabela']),
      registroId: serializer.fromJson<String>(json['registroId']),
      operacao: serializer.fromJson<String>(json['operacao']),
      campo: serializer.fromJson<String?>(json['campo']),
      valorAnterior: serializer.fromJson<String?>(json['valorAnterior']),
      valorNovo: serializer.fromJson<String?>(json['valorNovo']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      dispositivoId: serializer.fromJson<String?>(json['dispositivoId']),
      registradoEm: serializer.fromJson<DateTime>(json['registradoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'tabela': serializer.toJson<String>(tabela),
      'registroId': serializer.toJson<String>(registroId),
      'operacao': serializer.toJson<String>(operacao),
      'campo': serializer.toJson<String?>(campo),
      'valorAnterior': serializer.toJson<String?>(valorAnterior),
      'valorNovo': serializer.toJson<String?>(valorNovo),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'dispositivoId': serializer.toJson<String?>(dispositivoId),
      'registradoEm': serializer.toJson<DateTime>(registradoEm),
    };
  }

  AuditoriaRow copyWith({
    int? seq,
    String? tabela,
    String? registroId,
    String? operacao,
    Value<String?> campo = const Value.absent(),
    Value<String?> valorAnterior = const Value.absent(),
    Value<String?> valorNovo = const Value.absent(),
    Value<String?> usuarioId = const Value.absent(),
    Value<String?> dispositivoId = const Value.absent(),
    DateTime? registradoEm,
  }) => AuditoriaRow(
    seq: seq ?? this.seq,
    tabela: tabela ?? this.tabela,
    registroId: registroId ?? this.registroId,
    operacao: operacao ?? this.operacao,
    campo: campo.present ? campo.value : this.campo,
    valorAnterior: valorAnterior.present
        ? valorAnterior.value
        : this.valorAnterior,
    valorNovo: valorNovo.present ? valorNovo.value : this.valorNovo,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    dispositivoId: dispositivoId.present
        ? dispositivoId.value
        : this.dispositivoId,
    registradoEm: registradoEm ?? this.registradoEm,
  );
  AuditoriaRow copyWithCompanion(AuditoriaCompanion data) {
    return AuditoriaRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      tabela: data.tabela.present ? data.tabela.value : this.tabela,
      registroId: data.registroId.present
          ? data.registroId.value
          : this.registroId,
      operacao: data.operacao.present ? data.operacao.value : this.operacao,
      campo: data.campo.present ? data.campo.value : this.campo,
      valorAnterior: data.valorAnterior.present
          ? data.valorAnterior.value
          : this.valorAnterior,
      valorNovo: data.valorNovo.present ? data.valorNovo.value : this.valorNovo,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      registradoEm: data.registradoEm.present
          ? data.registradoEm.value
          : this.registradoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditoriaRow(')
          ..write('seq: $seq, ')
          ..write('tabela: $tabela, ')
          ..write('registroId: $registroId, ')
          ..write('operacao: $operacao, ')
          ..write('campo: $campo, ')
          ..write('valorAnterior: $valorAnterior, ')
          ..write('valorNovo: $valorNovo, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('registradoEm: $registradoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    tabela,
    registroId,
    operacao,
    campo,
    valorAnterior,
    valorNovo,
    usuarioId,
    dispositivoId,
    registradoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditoriaRow &&
          other.seq == this.seq &&
          other.tabela == this.tabela &&
          other.registroId == this.registroId &&
          other.operacao == this.operacao &&
          other.campo == this.campo &&
          other.valorAnterior == this.valorAnterior &&
          other.valorNovo == this.valorNovo &&
          other.usuarioId == this.usuarioId &&
          other.dispositivoId == this.dispositivoId &&
          other.registradoEm == this.registradoEm);
}

class AuditoriaCompanion extends UpdateCompanion<AuditoriaRow> {
  final Value<int> seq;
  final Value<String> tabela;
  final Value<String> registroId;
  final Value<String> operacao;
  final Value<String?> campo;
  final Value<String?> valorAnterior;
  final Value<String?> valorNovo;
  final Value<String?> usuarioId;
  final Value<String?> dispositivoId;
  final Value<DateTime> registradoEm;
  const AuditoriaCompanion({
    this.seq = const Value.absent(),
    this.tabela = const Value.absent(),
    this.registroId = const Value.absent(),
    this.operacao = const Value.absent(),
    this.campo = const Value.absent(),
    this.valorAnterior = const Value.absent(),
    this.valorNovo = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.registradoEm = const Value.absent(),
  });
  AuditoriaCompanion.insert({
    this.seq = const Value.absent(),
    required String tabela,
    required String registroId,
    required String operacao,
    this.campo = const Value.absent(),
    this.valorAnterior = const Value.absent(),
    this.valorNovo = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    required DateTime registradoEm,
  }) : tabela = Value(tabela),
       registroId = Value(registroId),
       operacao = Value(operacao),
       registradoEm = Value(registradoEm);
  static Insertable<AuditoriaRow> custom({
    Expression<int>? seq,
    Expression<String>? tabela,
    Expression<String>? registroId,
    Expression<String>? operacao,
    Expression<String>? campo,
    Expression<String>? valorAnterior,
    Expression<String>? valorNovo,
    Expression<String>? usuarioId,
    Expression<String>? dispositivoId,
    Expression<DateTime>? registradoEm,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (tabela != null) 'tabela': tabela,
      if (registroId != null) 'registro_id': registroId,
      if (operacao != null) 'operacao': operacao,
      if (campo != null) 'campo': campo,
      if (valorAnterior != null) 'valor_anterior': valorAnterior,
      if (valorNovo != null) 'valor_novo': valorNovo,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (registradoEm != null) 'registrado_em': registradoEm,
    });
  }

  AuditoriaCompanion copyWith({
    Value<int>? seq,
    Value<String>? tabela,
    Value<String>? registroId,
    Value<String>? operacao,
    Value<String?>? campo,
    Value<String?>? valorAnterior,
    Value<String?>? valorNovo,
    Value<String?>? usuarioId,
    Value<String?>? dispositivoId,
    Value<DateTime>? registradoEm,
  }) {
    return AuditoriaCompanion(
      seq: seq ?? this.seq,
      tabela: tabela ?? this.tabela,
      registroId: registroId ?? this.registroId,
      operacao: operacao ?? this.operacao,
      campo: campo ?? this.campo,
      valorAnterior: valorAnterior ?? this.valorAnterior,
      valorNovo: valorNovo ?? this.valorNovo,
      usuarioId: usuarioId ?? this.usuarioId,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      registradoEm: registradoEm ?? this.registradoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (tabela.present) {
      map['tabela'] = Variable<String>(tabela.value);
    }
    if (registroId.present) {
      map['registro_id'] = Variable<String>(registroId.value);
    }
    if (operacao.present) {
      map['operacao'] = Variable<String>(operacao.value);
    }
    if (campo.present) {
      map['campo'] = Variable<String>(campo.value);
    }
    if (valorAnterior.present) {
      map['valor_anterior'] = Variable<String>(valorAnterior.value);
    }
    if (valorNovo.present) {
      map['valor_novo'] = Variable<String>(valorNovo.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (registradoEm.present) {
      map['registrado_em'] = Variable<DateTime>(registradoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditoriaCompanion(')
          ..write('seq: $seq, ')
          ..write('tabela: $tabela, ')
          ..write('registroId: $registroId, ')
          ..write('operacao: $operacao, ')
          ..write('campo: $campo, ')
          ..write('valorAnterior: $valorAnterior, ')
          ..write('valorNovo: $valorNovo, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('registradoEm: $registradoEm')
          ..write(')'))
        .toString();
  }
}

class $ModulosTable extends Modulos with TableInfo<$ModulosTable, ModuloRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModulosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habilitadoMeta = const VerificationMeta(
    'habilitado',
  );
  @override
  late final GeneratedColumn<bool> habilitado = GeneratedColumn<bool>(
    'habilitado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("habilitado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versaoEsquemaMeta = const VerificationMeta(
    'versaoEsquema',
  );
  @override
  late final GeneratedColumn<int> versaoEsquema = GeneratedColumn<int>(
    'versao_esquema',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _instaladoEmMeta = const VerificationMeta(
    'instaladoEm',
  );
  @override
  late final GeneratedColumn<DateTime> instaladoEm = GeneratedColumn<DateTime>(
    'instalado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    codigo,
    nome,
    habilitado,
    versaoEsquema,
    instaladoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'modulos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModuloRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('habilitado')) {
      context.handle(
        _habilitadoMeta,
        habilitado.isAcceptableOrUnknown(data['habilitado']!, _habilitadoMeta),
      );
    }
    if (data.containsKey('versao_esquema')) {
      context.handle(
        _versaoEsquemaMeta,
        versaoEsquema.isAcceptableOrUnknown(
          data['versao_esquema']!,
          _versaoEsquemaMeta,
        ),
      );
    }
    if (data.containsKey('instalado_em')) {
      context.handle(
        _instaladoEmMeta,
        instaladoEm.isAcceptableOrUnknown(
          data['instalado_em']!,
          _instaladoEmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codigo};
  @override
  ModuloRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModuloRow(
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      habilitado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}habilitado'],
      )!,
      versaoEsquema: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}versao_esquema'],
      )!,
      instaladoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}instalado_em'],
      ),
    );
  }

  @override
  $ModulosTable createAlias(String alias) {
    return $ModulosTable(attachedDatabase, alias);
  }
}

class ModuloRow extends DataClass implements Insertable<ModuloRow> {
  final String codigo;
  final String nome;
  final bool habilitado;
  final int versaoEsquema;
  final DateTime? instaladoEm;
  const ModuloRow({
    required this.codigo,
    required this.nome,
    required this.habilitado,
    required this.versaoEsquema,
    this.instaladoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['codigo'] = Variable<String>(codigo);
    map['nome'] = Variable<String>(nome);
    map['habilitado'] = Variable<bool>(habilitado);
    map['versao_esquema'] = Variable<int>(versaoEsquema);
    if (!nullToAbsent || instaladoEm != null) {
      map['instalado_em'] = Variable<DateTime>(instaladoEm);
    }
    return map;
  }

  ModulosCompanion toCompanion(bool nullToAbsent) {
    return ModulosCompanion(
      codigo: Value(codigo),
      nome: Value(nome),
      habilitado: Value(habilitado),
      versaoEsquema: Value(versaoEsquema),
      instaladoEm: instaladoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(instaladoEm),
    );
  }

  factory ModuloRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModuloRow(
      codigo: serializer.fromJson<String>(json['codigo']),
      nome: serializer.fromJson<String>(json['nome']),
      habilitado: serializer.fromJson<bool>(json['habilitado']),
      versaoEsquema: serializer.fromJson<int>(json['versaoEsquema']),
      instaladoEm: serializer.fromJson<DateTime?>(json['instaladoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'codigo': serializer.toJson<String>(codigo),
      'nome': serializer.toJson<String>(nome),
      'habilitado': serializer.toJson<bool>(habilitado),
      'versaoEsquema': serializer.toJson<int>(versaoEsquema),
      'instaladoEm': serializer.toJson<DateTime?>(instaladoEm),
    };
  }

  ModuloRow copyWith({
    String? codigo,
    String? nome,
    bool? habilitado,
    int? versaoEsquema,
    Value<DateTime?> instaladoEm = const Value.absent(),
  }) => ModuloRow(
    codigo: codigo ?? this.codigo,
    nome: nome ?? this.nome,
    habilitado: habilitado ?? this.habilitado,
    versaoEsquema: versaoEsquema ?? this.versaoEsquema,
    instaladoEm: instaladoEm.present ? instaladoEm.value : this.instaladoEm,
  );
  ModuloRow copyWithCompanion(ModulosCompanion data) {
    return ModuloRow(
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nome: data.nome.present ? data.nome.value : this.nome,
      habilitado: data.habilitado.present
          ? data.habilitado.value
          : this.habilitado,
      versaoEsquema: data.versaoEsquema.present
          ? data.versaoEsquema.value
          : this.versaoEsquema,
      instaladoEm: data.instaladoEm.present
          ? data.instaladoEm.value
          : this.instaladoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModuloRow(')
          ..write('codigo: $codigo, ')
          ..write('nome: $nome, ')
          ..write('habilitado: $habilitado, ')
          ..write('versaoEsquema: $versaoEsquema, ')
          ..write('instaladoEm: $instaladoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(codigo, nome, habilitado, versaoEsquema, instaladoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModuloRow &&
          other.codigo == this.codigo &&
          other.nome == this.nome &&
          other.habilitado == this.habilitado &&
          other.versaoEsquema == this.versaoEsquema &&
          other.instaladoEm == this.instaladoEm);
}

class ModulosCompanion extends UpdateCompanion<ModuloRow> {
  final Value<String> codigo;
  final Value<String> nome;
  final Value<bool> habilitado;
  final Value<int> versaoEsquema;
  final Value<DateTime?> instaladoEm;
  final Value<int> rowid;
  const ModulosCompanion({
    this.codigo = const Value.absent(),
    this.nome = const Value.absent(),
    this.habilitado = const Value.absent(),
    this.versaoEsquema = const Value.absent(),
    this.instaladoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModulosCompanion.insert({
    required String codigo,
    required String nome,
    this.habilitado = const Value.absent(),
    this.versaoEsquema = const Value.absent(),
    this.instaladoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : codigo = Value(codigo),
       nome = Value(nome);
  static Insertable<ModuloRow> custom({
    Expression<String>? codigo,
    Expression<String>? nome,
    Expression<bool>? habilitado,
    Expression<int>? versaoEsquema,
    Expression<DateTime>? instaladoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codigo != null) 'codigo': codigo,
      if (nome != null) 'nome': nome,
      if (habilitado != null) 'habilitado': habilitado,
      if (versaoEsquema != null) 'versao_esquema': versaoEsquema,
      if (instaladoEm != null) 'instalado_em': instaladoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModulosCompanion copyWith({
    Value<String>? codigo,
    Value<String>? nome,
    Value<bool>? habilitado,
    Value<int>? versaoEsquema,
    Value<DateTime?>? instaladoEm,
    Value<int>? rowid,
  }) {
    return ModulosCompanion(
      codigo: codigo ?? this.codigo,
      nome: nome ?? this.nome,
      habilitado: habilitado ?? this.habilitado,
      versaoEsquema: versaoEsquema ?? this.versaoEsquema,
      instaladoEm: instaladoEm ?? this.instaladoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (habilitado.present) {
      map['habilitado'] = Variable<bool>(habilitado.value);
    }
    if (versaoEsquema.present) {
      map['versao_esquema'] = Variable<int>(versaoEsquema.value);
    }
    if (instaladoEm.present) {
      map['instalado_em'] = Variable<DateTime>(instaladoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModulosCompanion(')
          ..write('codigo: $codigo, ')
          ..write('nome: $nome, ')
          ..write('habilitado: $habilitado, ')
          ..write('versaoEsquema: $versaoEsquema, ')
          ..write('instaladoEm: $instaladoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConfiguracoesTable extends Configuracoes
    with TableInfo<$ConfiguracoesTable, ConfiguracaoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [chave, valor, atualizadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuracoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfiguracaoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chave};
  @override
  ConfiguracaoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfiguracaoRow(
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
    );
  }

  @override
  $ConfiguracoesTable createAlias(String alias) {
    return $ConfiguracoesTable(attachedDatabase, alias);
  }
}

class ConfiguracaoRow extends DataClass implements Insertable<ConfiguracaoRow> {
  final String chave;
  final String valor;
  final DateTime atualizadoEm;
  const ConfiguracaoRow({
    required this.chave,
    required this.valor,
    required this.atualizadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chave'] = Variable<String>(chave);
    map['valor'] = Variable<String>(valor);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    return map;
  }

  ConfiguracoesCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracoesCompanion(
      chave: Value(chave),
      valor: Value(valor),
      atualizadoEm: Value(atualizadoEm),
    );
  }

  factory ConfiguracaoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfiguracaoRow(
      chave: serializer.fromJson<String>(json['chave']),
      valor: serializer.fromJson<String>(json['valor']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chave': serializer.toJson<String>(chave),
      'valor': serializer.toJson<String>(valor),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
    };
  }

  ConfiguracaoRow copyWith({
    String? chave,
    String? valor,
    DateTime? atualizadoEm,
  }) => ConfiguracaoRow(
    chave: chave ?? this.chave,
    valor: valor ?? this.valor,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
  );
  ConfiguracaoRow copyWithCompanion(ConfiguracoesCompanion data) {
    return ConfiguracaoRow(
      chave: data.chave.present ? data.chave.value : this.chave,
      valor: data.valor.present ? data.valor.value : this.valor,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracaoRow(')
          ..write('chave: $chave, ')
          ..write('valor: $valor, ')
          ..write('atualizadoEm: $atualizadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chave, valor, atualizadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfiguracaoRow &&
          other.chave == this.chave &&
          other.valor == this.valor &&
          other.atualizadoEm == this.atualizadoEm);
}

class ConfiguracoesCompanion extends UpdateCompanion<ConfiguracaoRow> {
  final Value<String> chave;
  final Value<String> valor;
  final Value<DateTime> atualizadoEm;
  final Value<int> rowid;
  const ConfiguracoesCompanion({
    this.chave = const Value.absent(),
    this.valor = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfiguracoesCompanion.insert({
    required String chave,
    required String valor,
    required DateTime atualizadoEm,
    this.rowid = const Value.absent(),
  }) : chave = Value(chave),
       valor = Value(valor),
       atualizadoEm = Value(atualizadoEm);
  static Insertable<ConfiguracaoRow> custom({
    Expression<String>? chave,
    Expression<String>? valor,
    Expression<DateTime>? atualizadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chave != null) 'chave': chave,
      if (valor != null) 'valor': valor,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfiguracoesCompanion copyWith({
    Value<String>? chave,
    Value<String>? valor,
    Value<DateTime>? atualizadoEm,
    Value<int>? rowid,
  }) {
    return ConfiguracoesCompanion(
      chave: chave ?? this.chave,
      valor: valor ?? this.valor,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracoesCompanion(')
          ..write('chave: $chave, ')
          ..write('valor: $valor, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SequenciasTable extends Sequencias
    with TableInfo<$SequenciasTable, SequenciaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SequenciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ultimoValorMeta = const VerificationMeta(
    'ultimoValor',
  );
  @override
  late final GeneratedColumn<int> ultimoValor = GeneratedColumn<int>(
    'ultimo_valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [nome, ultimoValor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sequencias';
  @override
  VerificationContext validateIntegrity(
    Insertable<SequenciaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('ultimo_valor')) {
      context.handle(
        _ultimoValorMeta,
        ultimoValor.isAcceptableOrUnknown(
          data['ultimo_valor']!,
          _ultimoValorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nome};
  @override
  SequenciaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SequenciaRow(
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      ultimoValor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ultimo_valor'],
      )!,
    );
  }

  @override
  $SequenciasTable createAlias(String alias) {
    return $SequenciasTable(attachedDatabase, alias);
  }
}

class SequenciaRow extends DataClass implements Insertable<SequenciaRow> {
  final String nome;
  final int ultimoValor;
  const SequenciaRow({required this.nome, required this.ultimoValor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nome'] = Variable<String>(nome);
    map['ultimo_valor'] = Variable<int>(ultimoValor);
    return map;
  }

  SequenciasCompanion toCompanion(bool nullToAbsent) {
    return SequenciasCompanion(
      nome: Value(nome),
      ultimoValor: Value(ultimoValor),
    );
  }

  factory SequenciaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SequenciaRow(
      nome: serializer.fromJson<String>(json['nome']),
      ultimoValor: serializer.fromJson<int>(json['ultimoValor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nome': serializer.toJson<String>(nome),
      'ultimoValor': serializer.toJson<int>(ultimoValor),
    };
  }

  SequenciaRow copyWith({String? nome, int? ultimoValor}) => SequenciaRow(
    nome: nome ?? this.nome,
    ultimoValor: ultimoValor ?? this.ultimoValor,
  );
  SequenciaRow copyWithCompanion(SequenciasCompanion data) {
    return SequenciaRow(
      nome: data.nome.present ? data.nome.value : this.nome,
      ultimoValor: data.ultimoValor.present
          ? data.ultimoValor.value
          : this.ultimoValor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SequenciaRow(')
          ..write('nome: $nome, ')
          ..write('ultimoValor: $ultimoValor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nome, ultimoValor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SequenciaRow &&
          other.nome == this.nome &&
          other.ultimoValor == this.ultimoValor);
}

class SequenciasCompanion extends UpdateCompanion<SequenciaRow> {
  final Value<String> nome;
  final Value<int> ultimoValor;
  final Value<int> rowid;
  const SequenciasCompanion({
    this.nome = const Value.absent(),
    this.ultimoValor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SequenciasCompanion.insert({
    required String nome,
    this.ultimoValor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<SequenciaRow> custom({
    Expression<String>? nome,
    Expression<int>? ultimoValor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nome != null) 'nome': nome,
      if (ultimoValor != null) 'ultimo_valor': ultimoValor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SequenciasCompanion copyWith({
    Value<String>? nome,
    Value<int>? ultimoValor,
    Value<int>? rowid,
  }) {
    return SequenciasCompanion(
      nome: nome ?? this.nome,
      ultimoValor: ultimoValor ?? this.ultimoValor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (ultimoValor.present) {
      map['ultimo_valor'] = Variable<int>(ultimoValor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SequenciasCompanion(')
          ..write('nome: $nome, ')
          ..write('ultimoValor: $ultimoValor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AquaplinDb extends GeneratedDatabase {
  _$AquaplinDb(QueryExecutor e) : super(e);
  $AquaplinDbManager get managers => $AquaplinDbManager(this);
  late final $PerfisTable perfis = $PerfisTable(this);
  late final $PermissoesTable permissoes = $PermissoesTable(this);
  late final $PerfilPermissoesTable perfilPermissoes = $PerfilPermissoesTable(
    this,
  );
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $UsuarioPermissoesTable usuarioPermissoes =
      $UsuarioPermissoesTable(this);
  late final $SessoesTable sessoes = $SessoesTable(this);
  late final $DispositivosTable dispositivos = $DispositivosTable(this);
  late final $AuditoriaTable auditoria = $AuditoriaTable(this);
  late final $ModulosTable modulos = $ModulosTable(this);
  late final $ConfiguracoesTable configuracoes = $ConfiguracoesTable(this);
  late final $SequenciasTable sequencias = $SequenciasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    perfis,
    permissoes,
    perfilPermissoes,
    usuarios,
    usuarioPermissoes,
    sessoes,
    dispositivos,
    auditoria,
    modulos,
    configuracoes,
    sequencias,
  ];
}

typedef $$PerfisTableCreateCompanionBuilder = PerfisCompanion Function({
  required String codigo,
  required String nome,
  Value<int> rowid,
});
typedef $$PerfisTableUpdateCompanionBuilder = PerfisCompanion Function({
  Value<String> codigo,
  Value<String> nome,
  Value<int> rowid,
});

final class $$PerfisTableReferences
    extends BaseReferences<_$AquaplinDb, $PerfisTable, PerfilRow> {
  $$PerfisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PerfilPermissoesTable, List<PerfilPermissaoRow>>
  _perfilPermissoesRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.perfilPermissoes,
    aliasName: 'perfis__codigo__perfil_permissoes__perfil',
  );

  $$PerfilPermissoesTableProcessedTableManager get perfilPermissoesRefs {
    final manager = $$PerfilPermissoesTableTableManager(
      $_db,
      $_db.perfilPermissoes,
    ).filter((f) => f.perfil.codigo.sqlEquals($_itemColumn<String>('codigo')!));

    final cache = $_typedResult.readTableOrNull(
      _perfilPermissoesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UsuariosTable, List<UsuarioRow>>
  _usuariosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.usuarios,
    aliasName: 'perfis__codigo__usuarios__perfil',
  );

  $$UsuariosTableProcessedTableManager get usuariosRefs {
    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.perfil.codigo.sqlEquals($_itemColumn<String>('codigo')!));

    final cache = $_typedResult.readTableOrNull(_usuariosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PerfisTableFilterComposer extends Composer<_$AquaplinDb, $PerfisTable> {
  $$PerfisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> perfilPermissoesRefs(
    Expression<bool> Function($$PerfilPermissoesTableFilterComposer f) f,
  ) {
    final $$PerfilPermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.perfilPermissoes,
      getReferencedColumn: (t) => t.perfil,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilPermissoesTableFilterComposer(
            $db: $db,
            $table: $db.perfilPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> usuariosRefs(
    Expression<bool> Function($$UsuariosTableFilterComposer f) f,
  ) {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.perfil,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisTableOrderingComposer
    extends Composer<_$AquaplinDb, $PerfisTable> {
  $$PerfisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerfisTableAnnotationComposer
    extends Composer<_$AquaplinDb, $PerfisTable> {
  $$PerfisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  Expression<T> perfilPermissoesRefs<T extends Object>(
    Expression<T> Function($$PerfilPermissoesTableAnnotationComposer a) f,
  ) {
    final $$PerfilPermissoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.perfilPermissoes,
      getReferencedColumn: (t) => t.perfil,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilPermissoesTableAnnotationComposer(
            $db: $db,
            $table: $db.perfilPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> usuariosRefs<T extends Object>(
    Expression<T> Function($$UsuariosTableAnnotationComposer a) f,
  ) {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.perfil,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $PerfisTable,
          PerfilRow,
          $$PerfisTableFilterComposer,
          $$PerfisTableOrderingComposer,
          $$PerfisTableAnnotationComposer,
          $$PerfisTableCreateCompanionBuilder,
          $$PerfisTableUpdateCompanionBuilder,
          (PerfilRow, $$PerfisTableReferences),
          PerfilRow,
          PrefetchHooks Function({bool perfilPermissoesRefs, bool usuariosRefs})
        > {
  $$PerfisTableTableManager(_$AquaplinDb db, $PerfisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> codigo = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PerfisCompanion(codigo: codigo, nome: nome, rowid: rowid),
          createCompanionCallback:
              ({
                required String codigo,
                required String nome,
                Value<int> rowid = const Value.absent(),
              }) => PerfisCompanion.insert(
                codigo: codigo,
                nome: nome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfisTable, PerfilRow>(table),
                  $$PerfisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({perfilPermissoesRefs = false, usuariosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (perfilPermissoesRefs) db.perfilPermissoes,
                    if (usuariosRefs) db.usuarios,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (perfilPermissoesRefs)
                        await $_getPrefetchedDataByColumns<
                          PerfilRow,
                          $PerfisTable,
                          PerfilPermissaoRow,
                          $PerfilPermissoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisTableReferences
                              ._perfilPermissoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisTableReferences(
                                db,
                                table,
                                p0,
                              ).perfilPermissoesRefs,
                          currentColumn: 'codigo',
                          referencedColumn: 'perfil',
                          typedResults: items,
                        ),
                      if (usuariosRefs)
                        await $_getPrefetchedDataByColumns<
                          PerfilRow,
                          $PerfisTable,
                          UsuarioRow,
                          $UsuariosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisTableReferences
                              ._usuariosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisTableReferences(
                                db,
                                table,
                                p0,
                              ).usuariosRefs,
                          currentColumn: 'codigo',
                          referencedColumn: 'perfil',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PerfisTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $PerfisTable,
      PerfilRow,
      $$PerfisTableFilterComposer,
      $$PerfisTableOrderingComposer,
      $$PerfisTableAnnotationComposer,
      $$PerfisTableCreateCompanionBuilder,
      $$PerfisTableUpdateCompanionBuilder,
      (PerfilRow, $$PerfisTableReferences),
      PerfilRow,
      PrefetchHooks Function({bool perfilPermissoesRefs, bool usuariosRefs})
    >;
typedef $$PermissoesTableCreateCompanionBuilder = PermissoesCompanion Function({
  required String codigo,
  required String modulo,
  required String descricao,
  Value<bool> restrita,
  Value<int> rowid,
});
typedef $$PermissoesTableUpdateCompanionBuilder = PermissoesCompanion Function({
  Value<String> codigo,
  Value<String> modulo,
  Value<String> descricao,
  Value<bool> restrita,
  Value<int> rowid,
});

final class $$PermissoesTableReferences
    extends BaseReferences<_$AquaplinDb, $PermissoesTable, PermissaoRow> {
  $$PermissoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PerfilPermissoesTable, List<PerfilPermissaoRow>>
  _perfilPermissoesRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.perfilPermissoes,
    aliasName: 'permissoes__codigo__perfil_permissoes__permissao',
  );

  $$PerfilPermissoesTableProcessedTableManager get perfilPermissoesRefs {
    final manager =
        $$PerfilPermissoesTableTableManager($_db, $_db.perfilPermissoes).filter(
          (f) => f.permissao.codigo.sqlEquals($_itemColumn<String>('codigo')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _perfilPermissoesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UsuarioPermissoesTable, List<UsuarioPermissaoRow>>
  _usuarioPermissoesRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.usuarioPermissoes,
    aliasName: 'permissoes__codigo__usuario_permissoes__permissao',
  );

  $$UsuarioPermissoesTableProcessedTableManager get usuarioPermissoesRefs {
    final manager =
        $$UsuarioPermissoesTableTableManager(
          $_db,
          $_db.usuarioPermissoes,
        ).filter(
          (f) => f.permissao.codigo.sqlEquals($_itemColumn<String>('codigo')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _usuarioPermissoesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PermissoesTableFilterComposer
    extends Composer<_$AquaplinDb, $PermissoesTable> {
  $$PermissoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modulo => $composableBuilder(
    column: $table.modulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restrita => $composableBuilder(
    column: $table.restrita,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> perfilPermissoesRefs(
    Expression<bool> Function($$PerfilPermissoesTableFilterComposer f) f,
  ) {
    final $$PerfilPermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.perfilPermissoes,
      getReferencedColumn: (t) => t.permissao,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilPermissoesTableFilterComposer(
            $db: $db,
            $table: $db.perfilPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> usuarioPermissoesRefs(
    Expression<bool> Function($$UsuarioPermissoesTableFilterComposer f) f,
  ) {
    final $$UsuarioPermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.usuarioPermissoes,
      getReferencedColumn: (t) => t.permissao,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuarioPermissoesTableFilterComposer(
            $db: $db,
            $table: $db.usuarioPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PermissoesTableOrderingComposer
    extends Composer<_$AquaplinDb, $PermissoesTable> {
  $$PermissoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modulo => $composableBuilder(
    column: $table.modulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restrita => $composableBuilder(
    column: $table.restrita,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PermissoesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $PermissoesTable> {
  $$PermissoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get modulo =>
      $composableBuilder(column: $table.modulo, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<bool> get restrita =>
      $composableBuilder(column: $table.restrita, builder: (column) => column);

  Expression<T> perfilPermissoesRefs<T extends Object>(
    Expression<T> Function($$PerfilPermissoesTableAnnotationComposer a) f,
  ) {
    final $$PerfilPermissoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.codigo,
      referencedTable: $db.perfilPermissoes,
      getReferencedColumn: (t) => t.permissao,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilPermissoesTableAnnotationComposer(
            $db: $db,
            $table: $db.perfilPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> usuarioPermissoesRefs<T extends Object>(
    Expression<T> Function($$UsuarioPermissoesTableAnnotationComposer a) f,
  ) {
    final $$UsuarioPermissoesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.codigo,
          referencedTable: $db.usuarioPermissoes,
          getReferencedColumn: (t) => t.permissao,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UsuarioPermissoesTableAnnotationComposer(
                $db: $db,
                $table: $db.usuarioPermissoes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PermissoesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $PermissoesTable,
          PermissaoRow,
          $$PermissoesTableFilterComposer,
          $$PermissoesTableOrderingComposer,
          $$PermissoesTableAnnotationComposer,
          $$PermissoesTableCreateCompanionBuilder,
          $$PermissoesTableUpdateCompanionBuilder,
          (PermissaoRow, $$PermissoesTableReferences),
          PermissaoRow,
          PrefetchHooks Function({
            bool perfilPermissoesRefs,
            bool usuarioPermissoesRefs,
          })
        > {
  $$PermissoesTableTableManager(_$AquaplinDb db, $PermissoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PermissoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PermissoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PermissoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> codigo = const Value.absent(),
                Value<String> modulo = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<bool> restrita = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PermissoesCompanion(
                codigo: codigo,
                modulo: modulo,
                descricao: descricao,
                restrita: restrita,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String codigo,
                required String modulo,
                required String descricao,
                Value<bool> restrita = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PermissoesCompanion.insert(
                codigo: codigo,
                modulo: modulo,
                descricao: descricao,
                restrita: restrita,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PermissoesTable, PermissaoRow>(table),
                  $$PermissoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({perfilPermissoesRefs = false, usuarioPermissoesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (perfilPermissoesRefs) db.perfilPermissoes,
                    if (usuarioPermissoesRefs) db.usuarioPermissoes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (perfilPermissoesRefs)
                        await $_getPrefetchedDataByColumns<
                          PermissaoRow,
                          $PermissoesTable,
                          PerfilPermissaoRow,
                          $PerfilPermissoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PermissoesTableReferences
                              ._perfilPermissoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PermissoesTableReferences(
                                db,
                                table,
                                p0,
                              ).perfilPermissoesRefs,
                          currentColumn: 'codigo',
                          referencedColumn: 'permissao',
                          typedResults: items,
                        ),
                      if (usuarioPermissoesRefs)
                        await $_getPrefetchedDataByColumns<
                          PermissaoRow,
                          $PermissoesTable,
                          UsuarioPermissaoRow,
                          $UsuarioPermissoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PermissoesTableReferences
                              ._usuarioPermissoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PermissoesTableReferences(
                                db,
                                table,
                                p0,
                              ).usuarioPermissoesRefs,
                          currentColumn: 'codigo',
                          referencedColumn: 'permissao',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PermissoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $PermissoesTable,
      PermissaoRow,
      $$PermissoesTableFilterComposer,
      $$PermissoesTableOrderingComposer,
      $$PermissoesTableAnnotationComposer,
      $$PermissoesTableCreateCompanionBuilder,
      $$PermissoesTableUpdateCompanionBuilder,
      (PermissaoRow, $$PermissoesTableReferences),
      PermissaoRow,
      PrefetchHooks Function({
        bool perfilPermissoesRefs,
        bool usuarioPermissoesRefs,
      })
    >;
typedef $$PerfilPermissoesTableCreateCompanionBuilder =
    PerfilPermissoesCompanion Function({
      required String perfil,
      required String permissao,
      Value<int> rowid,
    });
typedef $$PerfilPermissoesTableUpdateCompanionBuilder =
    PerfilPermissoesCompanion Function({
      Value<String> perfil,
      Value<String> permissao,
      Value<int> rowid,
    });

final class $$PerfilPermissoesTableReferences
    extends
        BaseReferences<
          _$AquaplinDb,
          $PerfilPermissoesTable,
          PerfilPermissaoRow
        > {
  $$PerfilPermissoesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisTable _perfilTable(_$AquaplinDb db) =>
      db.perfis.createAlias('perfil_permissoes__perfil__perfis__codigo');

  $$PerfisTableProcessedTableManager get perfil {
    final $_column = $_itemColumn<String>('perfil')!;

    final manager = $$PerfisTableTableManager(
      $_db,
      $_db.perfis,
    ).filter((f) => f.codigo.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PermissoesTable _permissaoTable(_$AquaplinDb db) => db.permissoes
      .createAlias('perfil_permissoes__permissao__permissoes__codigo');

  $$PermissoesTableProcessedTableManager get permissao {
    final $_column = $_itemColumn<String>('permissao')!;

    final manager = $$PermissoesTableTableManager(
      $_db,
      $_db.permissoes,
    ).filter((f) => f.codigo.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_permissaoTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PerfilPermissoesTableFilterComposer
    extends Composer<_$AquaplinDb, $PerfilPermissoesTable> {
  $$PerfilPermissoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PerfisTableFilterComposer get perfil {
    final $$PerfisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableFilterComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableFilterComposer get permissao {
    final $$PermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableFilterComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilPermissoesTableOrderingComposer
    extends Composer<_$AquaplinDb, $PerfilPermissoesTable> {
  $$PerfilPermissoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PerfisTableOrderingComposer get perfil {
    final $$PerfisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableOrderingComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableOrderingComposer get permissao {
    final $$PermissoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableOrderingComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilPermissoesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $PerfilPermissoesTable> {
  $$PerfilPermissoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PerfisTableAnnotationComposer get perfil {
    final $$PerfisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableAnnotationComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableAnnotationComposer get permissao {
    final $$PermissoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableAnnotationComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilPermissoesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $PerfilPermissoesTable,
          PerfilPermissaoRow,
          $$PerfilPermissoesTableFilterComposer,
          $$PerfilPermissoesTableOrderingComposer,
          $$PerfilPermissoesTableAnnotationComposer,
          $$PerfilPermissoesTableCreateCompanionBuilder,
          $$PerfilPermissoesTableUpdateCompanionBuilder,
          (PerfilPermissaoRow, $$PerfilPermissoesTableReferences),
          PerfilPermissaoRow,
          PrefetchHooks Function({bool perfil, bool permissao})
        > {
  $$PerfilPermissoesTableTableManager(
    _$AquaplinDb db,
    $PerfilPermissoesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfilPermissoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfilPermissoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilPermissoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> perfil = const Value.absent(),
                Value<String> permissao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilPermissoesCompanion(
                perfil: perfil,
                permissao: permissao,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String perfil,
                required String permissao,
                Value<int> rowid = const Value.absent(),
              }) => PerfilPermissoesCompanion.insert(
                perfil: perfil,
                permissao: permissao,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfilPermissoesTable, PerfilPermissaoRow>(
                    table,
                  ),
                  $$PerfilPermissoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfil = false, permissao = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfil) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfil,
                        referencedTable: $$PerfilPermissoesTableReferences
                            ._perfilTable(db),
                        referencedColumn: $$PerfilPermissoesTableReferences
                            ._perfilTable(db)
                            .codigo,
                      ) as T;
                    }
                    if (permissao) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.permissao,
                        referencedTable: $$PerfilPermissoesTableReferences
                            ._permissaoTable(db),
                        referencedColumn: $$PerfilPermissoesTableReferences
                            ._permissaoTable(db)
                            .codigo,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PerfilPermissoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $PerfilPermissoesTable,
      PerfilPermissaoRow,
      $$PerfilPermissoesTableFilterComposer,
      $$PerfilPermissoesTableOrderingComposer,
      $$PerfilPermissoesTableAnnotationComposer,
      $$PerfilPermissoesTableCreateCompanionBuilder,
      $$PerfilPermissoesTableUpdateCompanionBuilder,
      (PerfilPermissaoRow, $$PerfilPermissoesTableReferences),
      PerfilPermissaoRow,
      PrefetchHooks Function({bool perfil, bool permissao})
    >;
typedef $$UsuariosTableCreateCompanionBuilder = UsuariosCompanion Function({
  required String id,
  required DateTime criadoEm,
  Value<String?> criadoPor,
  required DateTime atualizadoEm,
  Value<String?> atualizadoPor,
  Value<DateTime?> arquivadoEm,
  Value<DateTime?> excluidoEm,
  Value<int> versao,
  Value<String?> dispositivoOrigem,
  Value<int?> seqServidor,
  required String nome,
  required String login,
  required String hashSenha,
  required String perfil,
  Value<bool> ativo,
  Value<bool> trocarSenha,
  Value<int> tentativasFalhas,
  Value<DateTime?> bloqueadoAte,
  Value<DateTime?> ultimoAcesso,
  Value<int> rowid,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<String> id,
  Value<DateTime> criadoEm,
  Value<String?> criadoPor,
  Value<DateTime> atualizadoEm,
  Value<String?> atualizadoPor,
  Value<DateTime?> arquivadoEm,
  Value<DateTime?> excluidoEm,
  Value<int> versao,
  Value<String?> dispositivoOrigem,
  Value<int?> seqServidor,
  Value<String> nome,
  Value<String> login,
  Value<String> hashSenha,
  Value<String> perfil,
  Value<bool> ativo,
  Value<bool> trocarSenha,
  Value<int> tentativasFalhas,
  Value<DateTime?> bloqueadoAte,
  Value<DateTime?> ultimoAcesso,
  Value<int> rowid,
});

final class $$UsuariosTableReferences
    extends BaseReferences<_$AquaplinDb, $UsuariosTable, UsuarioRow> {
  $$UsuariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PerfisTable _perfilTable(_$AquaplinDb db) =>
      db.perfis.createAlias('usuarios__perfil__perfis__codigo');

  $$PerfisTableProcessedTableManager get perfil {
    final $_column = $_itemColumn<String>('perfil')!;

    final manager = $$PerfisTableTableManager(
      $_db,
      $_db.perfis,
    ).filter((f) => f.codigo.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$UsuarioPermissoesTable, List<UsuarioPermissaoRow>>
  _usuarioPermissoesRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.usuarioPermissoes,
    aliasName: 'usuarios__id__usuario_permissoes__usuario_id',
  );

  $$UsuarioPermissoesTableProcessedTableManager get usuarioPermissoesRefs {
    final manager = $$UsuarioPermissoesTableTableManager(
      $_db,
      $_db.usuarioPermissoes,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _usuarioPermissoesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessoesTable, List<SessaoRow>> _sessoesRefsTable(
    _$AquaplinDb db,
  ) => MultiTypedResultKey.fromTable(
    db.sessoes,
    aliasName: 'usuarios__id__sessoes__usuario_id',
  );

  $$SessoesTableProcessedTableManager get sessoesRefs {
    final manager = $$SessoesTableTableManager(
      $_db,
      $_db.sessoes,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessoesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DispositivosTable, List<DispositivoRow>>
  _dispositivosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.dispositivos,
    aliasName: 'usuarios__id__dispositivos__usuario_id',
  );

  $$DispositivosTableProcessedTableManager get dispositivosRefs {
    final manager = $$DispositivosTableTableManager(
      $_db,
      $_db.dispositivos,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dispositivosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsuariosTableFilterComposer
    extends Composer<_$AquaplinDb, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get criadoPor => $composableBuilder(
    column: $table.criadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versao => $composableBuilder(
    column: $table.versao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get login => $composableBuilder(
    column: $table.login,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hashSenha => $composableBuilder(
    column: $table.hashSenha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trocarSenha => $composableBuilder(
    column: $table.trocarSenha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tentativasFalhas => $composableBuilder(
    column: $table.tentativasFalhas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimoAcesso => $composableBuilder(
    column: $table.ultimoAcesso,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisTableFilterComposer get perfil {
    final $$PerfisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableFilterComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> usuarioPermissoesRefs(
    Expression<bool> Function($$UsuarioPermissoesTableFilterComposer f) f,
  ) {
    final $$UsuarioPermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usuarioPermissoes,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuarioPermissoesTableFilterComposer(
            $db: $db,
            $table: $db.usuarioPermissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessoesRefs(
    Expression<bool> Function($$SessoesTableFilterComposer f) f,
  ) {
    final $$SessoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessoes,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessoesTableFilterComposer(
            $db: $db,
            $table: $db.sessoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dispositivosRefs(
    Expression<bool> Function($$DispositivosTableFilterComposer f) f,
  ) {
    final $$DispositivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableFilterComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AquaplinDb, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get criadoPor => $composableBuilder(
    column: $table.criadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versao => $composableBuilder(
    column: $table.versao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get login => $composableBuilder(
    column: $table.login,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hashSenha => $composableBuilder(
    column: $table.hashSenha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trocarSenha => $composableBuilder(
    column: $table.trocarSenha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tentativasFalhas => $composableBuilder(
    column: $table.tentativasFalhas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimoAcesso => $composableBuilder(
    column: $table.ultimoAcesso,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisTableOrderingComposer get perfil {
    final $$PerfisTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableOrderingComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AquaplinDb, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  GeneratedColumn<String> get criadoPor =>
      $composableBuilder(column: $table.criadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versao =>
      $composableBuilder(column: $table.versao, builder: (column) => column);

  GeneratedColumn<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get login =>
      $composableBuilder(column: $table.login, builder: (column) => column);

  GeneratedColumn<String> get hashSenha =>
      $composableBuilder(column: $table.hashSenha, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<bool> get trocarSenha => $composableBuilder(
    column: $table.trocarSenha,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tentativasFalhas => $composableBuilder(
    column: $table.tentativasFalhas,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimoAcesso => $composableBuilder(
    column: $table.ultimoAcesso,
    builder: (column) => column,
  );

  $$PerfisTableAnnotationComposer get perfil {
    final $$PerfisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfil,
      referencedTable: $db.perfis,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisTableAnnotationComposer(
            $db: $db,
            $table: $db.perfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> usuarioPermissoesRefs<T extends Object>(
    Expression<T> Function($$UsuarioPermissoesTableAnnotationComposer a) f,
  ) {
    final $$UsuarioPermissoesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.usuarioPermissoes,
          getReferencedColumn: (t) => t.usuarioId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UsuarioPermissoesTableAnnotationComposer(
                $db: $db,
                $table: $db.usuarioPermissoes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessoesRefs<T extends Object>(
    Expression<T> Function($$SessoesTableAnnotationComposer a) f,
  ) {
    final $$SessoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessoes,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessoesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dispositivosRefs<T extends Object>(
    Expression<T> Function($$DispositivosTableAnnotationComposer a) f,
  ) {
    final $$DispositivosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dispositivos,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DispositivosTableAnnotationComposer(
            $db: $db,
            $table: $db.dispositivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $UsuariosTable,
          UsuarioRow,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (UsuarioRow, $$UsuariosTableReferences),
          UsuarioRow,
          PrefetchHooks Function({
            bool perfil,
            bool usuarioPermissoesRefs,
            bool sessoesRefs,
            bool dispositivosRefs,
          })
        > {
  $$UsuariosTableTableManager(_$AquaplinDb db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<String?> criadoPor = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<String?> atualizadoPor = const Value.absent(),
                Value<DateTime?> arquivadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<int> versao = const Value.absent(),
                Value<String?> dispositivoOrigem = const Value.absent(),
                Value<int?> seqServidor = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> login = const Value.absent(),
                Value<String> hashSenha = const Value.absent(),
                Value<String> perfil = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<bool> trocarSenha = const Value.absent(),
                Value<int> tentativasFalhas = const Value.absent(),
                Value<DateTime?> bloqueadoAte = const Value.absent(),
                Value<DateTime?> ultimoAcesso = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                criadoEm: criadoEm,
                criadoPor: criadoPor,
                atualizadoEm: atualizadoEm,
                atualizadoPor: atualizadoPor,
                arquivadoEm: arquivadoEm,
                excluidoEm: excluidoEm,
                versao: versao,
                dispositivoOrigem: dispositivoOrigem,
                seqServidor: seqServidor,
                nome: nome,
                login: login,
                hashSenha: hashSenha,
                perfil: perfil,
                ativo: ativo,
                trocarSenha: trocarSenha,
                tentativasFalhas: tentativasFalhas,
                bloqueadoAte: bloqueadoAte,
                ultimoAcesso: ultimoAcesso,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime criadoEm,
                Value<String?> criadoPor = const Value.absent(),
                required DateTime atualizadoEm,
                Value<String?> atualizadoPor = const Value.absent(),
                Value<DateTime?> arquivadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<int> versao = const Value.absent(),
                Value<String?> dispositivoOrigem = const Value.absent(),
                Value<int?> seqServidor = const Value.absent(),
                required String nome,
                required String login,
                required String hashSenha,
                required String perfil,
                Value<bool> ativo = const Value.absent(),
                Value<bool> trocarSenha = const Value.absent(),
                Value<int> tentativasFalhas = const Value.absent(),
                Value<DateTime?> bloqueadoAte = const Value.absent(),
                Value<DateTime?> ultimoAcesso = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                criadoEm: criadoEm,
                criadoPor: criadoPor,
                atualizadoEm: atualizadoEm,
                atualizadoPor: atualizadoPor,
                arquivadoEm: arquivadoEm,
                excluidoEm: excluidoEm,
                versao: versao,
                dispositivoOrigem: dispositivoOrigem,
                seqServidor: seqServidor,
                nome: nome,
                login: login,
                hashSenha: hashSenha,
                perfil: perfil,
                ativo: ativo,
                trocarSenha: trocarSenha,
                tentativasFalhas: tentativasFalhas,
                bloqueadoAte: bloqueadoAte,
                ultimoAcesso: ultimoAcesso,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, UsuarioRow>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                perfil = false,
                usuarioPermissoesRefs = false,
                sessoesRefs = false,
                dispositivosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (usuarioPermissoesRefs) db.usuarioPermissoes,
                    if (sessoesRefs) db.sessoes,
                    if (dispositivosRefs) db.dispositivos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (perfil) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.perfil,
                            referencedTable: $$UsuariosTableReferences
                                ._perfilTable(db),
                            referencedColumn: $$UsuariosTableReferences
                                ._perfilTable(db)
                                .codigo,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (usuarioPermissoesRefs)
                        await $_getPrefetchedDataByColumns<
                          UsuarioRow,
                          $UsuariosTable,
                          UsuarioPermissaoRow,
                          $UsuarioPermissoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._usuarioPermissoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).usuarioPermissoesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (sessoesRefs)
                        await $_getPrefetchedDataByColumns<
                          UsuarioRow,
                          $UsuariosTable,
                          SessaoRow,
                          $SessoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._sessoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).sessoesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (dispositivosRefs)
                        await $_getPrefetchedDataByColumns<
                          UsuarioRow,
                          $UsuariosTable,
                          DispositivoRow,
                          $DispositivosTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._dispositivosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).dispositivosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $UsuariosTable,
      UsuarioRow,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (UsuarioRow, $$UsuariosTableReferences),
      UsuarioRow,
      PrefetchHooks Function({
        bool perfil,
        bool usuarioPermissoesRefs,
        bool sessoesRefs,
        bool dispositivosRefs,
      })
    >;
typedef $$UsuarioPermissoesTableCreateCompanionBuilder =
    UsuarioPermissoesCompanion Function({
      required String usuarioId,
      required String permissao,
      required bool concedida,
      required DateTime definidaEm,
      Value<String?> definidaPor,
      Value<int> rowid,
    });
typedef $$UsuarioPermissoesTableUpdateCompanionBuilder =
    UsuarioPermissoesCompanion Function({
      Value<String> usuarioId,
      Value<String> permissao,
      Value<bool> concedida,
      Value<DateTime> definidaEm,
      Value<String?> definidaPor,
      Value<int> rowid,
    });

final class $$UsuarioPermissoesTableReferences
    extends
        BaseReferences<
          _$AquaplinDb,
          $UsuarioPermissoesTable,
          UsuarioPermissaoRow
        > {
  $$UsuarioPermissoesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsuariosTable _usuarioIdTable(_$AquaplinDb db) =>
      db.usuarios.createAlias('usuario_permissoes__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<String>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PermissoesTable _permissaoTable(_$AquaplinDb db) => db.permissoes
      .createAlias('usuario_permissoes__permissao__permissoes__codigo');

  $$PermissoesTableProcessedTableManager get permissao {
    final $_column = $_itemColumn<String>('permissao')!;

    final manager = $$PermissoesTableTableManager(
      $_db,
      $_db.permissoes,
    ).filter((f) => f.codigo.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_permissaoTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UsuarioPermissoesTableFilterComposer
    extends Composer<_$AquaplinDb, $UsuarioPermissoesTable> {
  $$UsuarioPermissoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get concedida => $composableBuilder(
    column: $table.concedida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get definidaEm => $composableBuilder(
    column: $table.definidaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definidaPor => $composableBuilder(
    column: $table.definidaPor,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableFilterComposer get permissao {
    final $$PermissoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableFilterComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsuarioPermissoesTableOrderingComposer
    extends Composer<_$AquaplinDb, $UsuarioPermissoesTable> {
  $$UsuarioPermissoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get concedida => $composableBuilder(
    column: $table.concedida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get definidaEm => $composableBuilder(
    column: $table.definidaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definidaPor => $composableBuilder(
    column: $table.definidaPor,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableOrderingComposer get permissao {
    final $$PermissoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableOrderingComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsuarioPermissoesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $UsuarioPermissoesTable> {
  $$UsuarioPermissoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get concedida =>
      $composableBuilder(column: $table.concedida, builder: (column) => column);

  GeneratedColumn<DateTime> get definidaEm => $composableBuilder(
    column: $table.definidaEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definidaPor => $composableBuilder(
    column: $table.definidaPor,
    builder: (column) => column,
  );

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PermissoesTableAnnotationComposer get permissao {
    final $$PermissoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.permissao,
      referencedTable: $db.permissoes,
      getReferencedColumn: (t) => t.codigo,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PermissoesTableAnnotationComposer(
            $db: $db,
            $table: $db.permissoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsuarioPermissoesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $UsuarioPermissoesTable,
          UsuarioPermissaoRow,
          $$UsuarioPermissoesTableFilterComposer,
          $$UsuarioPermissoesTableOrderingComposer,
          $$UsuarioPermissoesTableAnnotationComposer,
          $$UsuarioPermissoesTableCreateCompanionBuilder,
          $$UsuarioPermissoesTableUpdateCompanionBuilder,
          (UsuarioPermissaoRow, $$UsuarioPermissoesTableReferences),
          UsuarioPermissaoRow,
          PrefetchHooks Function({bool usuarioId, bool permissao})
        > {
  $$UsuarioPermissoesTableTableManager(
    _$AquaplinDb db,
    $UsuarioPermissoesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuarioPermissoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuarioPermissoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuarioPermissoesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> usuarioId = const Value.absent(),
                Value<String> permissao = const Value.absent(),
                Value<bool> concedida = const Value.absent(),
                Value<DateTime> definidaEm = const Value.absent(),
                Value<String?> definidaPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuarioPermissoesCompanion(
                usuarioId: usuarioId,
                permissao: permissao,
                concedida: concedida,
                definidaEm: definidaEm,
                definidaPor: definidaPor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String usuarioId,
                required String permissao,
                required bool concedida,
                required DateTime definidaEm,
                Value<String?> definidaPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuarioPermissoesCompanion.insert(
                usuarioId: usuarioId,
                permissao: permissao,
                concedida: concedida,
                definidaEm: definidaEm,
                definidaPor: definidaPor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuarioPermissoesTable, UsuarioPermissaoRow>(
                    table,
                  ),
                  $$UsuarioPermissoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false, permissao = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$UsuarioPermissoesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$UsuarioPermissoesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (permissao) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.permissao,
                        referencedTable: $$UsuarioPermissoesTableReferences
                            ._permissaoTable(db),
                        referencedColumn: $$UsuarioPermissoesTableReferences
                            ._permissaoTable(db)
                            .codigo,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UsuarioPermissoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $UsuarioPermissoesTable,
      UsuarioPermissaoRow,
      $$UsuarioPermissoesTableFilterComposer,
      $$UsuarioPermissoesTableOrderingComposer,
      $$UsuarioPermissoesTableAnnotationComposer,
      $$UsuarioPermissoesTableCreateCompanionBuilder,
      $$UsuarioPermissoesTableUpdateCompanionBuilder,
      (UsuarioPermissaoRow, $$UsuarioPermissoesTableReferences),
      UsuarioPermissaoRow,
      PrefetchHooks Function({bool usuarioId, bool permissao})
    >;
typedef $$SessoesTableCreateCompanionBuilder = SessoesCompanion Function({
  required String id,
  required String usuarioId,
  Value<String?> dispositivoId,
  required DateTime iniciadaEm,
  required DateTime expiraEm,
  Value<DateTime?> encerradaEm,
  Value<int> rowid,
});
typedef $$SessoesTableUpdateCompanionBuilder = SessoesCompanion Function({
  Value<String> id,
  Value<String> usuarioId,
  Value<String?> dispositivoId,
  Value<DateTime> iniciadaEm,
  Value<DateTime> expiraEm,
  Value<DateTime?> encerradaEm,
  Value<int> rowid,
});

final class $$SessoesTableReferences
    extends BaseReferences<_$AquaplinDb, $SessoesTable, SessaoRow> {
  $$SessoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AquaplinDb db) =>
      db.usuarios.createAlias('sessoes__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<String>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessoesTableFilterComposer
    extends Composer<_$AquaplinDb, $SessoesTable> {
  $$SessoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get iniciadaEm => $composableBuilder(
    column: $table.iniciadaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiraEm => $composableBuilder(
    column: $table.expiraEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get encerradaEm => $composableBuilder(
    column: $table.encerradaEm,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableOrderingComposer
    extends Composer<_$AquaplinDb, $SessoesTable> {
  $$SessoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get iniciadaEm => $composableBuilder(
    column: $table.iniciadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiraEm => $composableBuilder(
    column: $table.expiraEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get encerradaEm => $composableBuilder(
    column: $table.encerradaEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $SessoesTable> {
  $$SessoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get iniciadaEm => $composableBuilder(
    column: $table.iniciadaEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiraEm =>
      $composableBuilder(column: $table.expiraEm, builder: (column) => column);

  GeneratedColumn<DateTime> get encerradaEm => $composableBuilder(
    column: $table.encerradaEm,
    builder: (column) => column,
  );

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessoesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $SessoesTable,
          SessaoRow,
          $$SessoesTableFilterComposer,
          $$SessoesTableOrderingComposer,
          $$SessoesTableAnnotationComposer,
          $$SessoesTableCreateCompanionBuilder,
          $$SessoesTableUpdateCompanionBuilder,
          (SessaoRow, $$SessoesTableReferences),
          SessaoRow,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$SessoesTableTableManager(_$AquaplinDb db, $SessoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> usuarioId = const Value.absent(),
                Value<String?> dispositivoId = const Value.absent(),
                Value<DateTime> iniciadaEm = const Value.absent(),
                Value<DateTime> expiraEm = const Value.absent(),
                Value<DateTime?> encerradaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessoesCompanion(
                id: id,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                iniciadaEm: iniciadaEm,
                expiraEm: expiraEm,
                encerradaEm: encerradaEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String usuarioId,
                Value<String?> dispositivoId = const Value.absent(),
                required DateTime iniciadaEm,
                required DateTime expiraEm,
                Value<DateTime?> encerradaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessoesCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                iniciadaEm: iniciadaEm,
                expiraEm: expiraEm,
                encerradaEm: encerradaEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessoesTable, SessaoRow>(table),
                  $$SessoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$SessoesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$SessoesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $SessoesTable,
      SessaoRow,
      $$SessoesTableFilterComposer,
      $$SessoesTableOrderingComposer,
      $$SessoesTableAnnotationComposer,
      $$SessoesTableCreateCompanionBuilder,
      $$SessoesTableUpdateCompanionBuilder,
      (SessaoRow, $$SessoesTableReferences),
      SessaoRow,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$DispositivosTableCreateCompanionBuilder =
    DispositivosCompanion Function({
      required String id,
      required DateTime criadoEm,
      Value<String?> criadoPor,
      required DateTime atualizadoEm,
      Value<String?> atualizadoPor,
      Value<DateTime?> arquivadoEm,
      Value<DateTime?> excluidoEm,
      Value<int> versao,
      Value<String?> dispositivoOrigem,
      Value<int?> seqServidor,
      required String nome,
      required String tipo,
      Value<String?> usuarioId,
      Value<DateTime?> ultimaSincronizacao,
      Value<DateTime?> revogadoEm,
      Value<int> rowid,
    });
typedef $$DispositivosTableUpdateCompanionBuilder =
    DispositivosCompanion Function({
      Value<String> id,
      Value<DateTime> criadoEm,
      Value<String?> criadoPor,
      Value<DateTime> atualizadoEm,
      Value<String?> atualizadoPor,
      Value<DateTime?> arquivadoEm,
      Value<DateTime?> excluidoEm,
      Value<int> versao,
      Value<String?> dispositivoOrigem,
      Value<int?> seqServidor,
      Value<String> nome,
      Value<String> tipo,
      Value<String?> usuarioId,
      Value<DateTime?> ultimaSincronizacao,
      Value<DateTime?> revogadoEm,
      Value<int> rowid,
    });

final class $$DispositivosTableReferences
    extends BaseReferences<_$AquaplinDb, $DispositivosTable, DispositivoRow> {
  $$DispositivosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AquaplinDb db) =>
      db.usuarios.createAlias('dispositivos__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager? get usuarioId {
    final $_column = $_itemColumn<String>('usuario_id');
    if ($_column == null) return null;
    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DispositivosTableFilterComposer
    extends Composer<_$AquaplinDb, $DispositivosTable> {
  $$DispositivosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get criadoPor => $composableBuilder(
    column: $table.criadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versao => $composableBuilder(
    column: $table.versao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaSincronizacao => $composableBuilder(
    column: $table.ultimaSincronizacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revogadoEm => $composableBuilder(
    column: $table.revogadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DispositivosTableOrderingComposer
    extends Composer<_$AquaplinDb, $DispositivosTable> {
  $$DispositivosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get criadoPor => $composableBuilder(
    column: $table.criadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versao => $composableBuilder(
    column: $table.versao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaSincronizacao => $composableBuilder(
    column: $table.ultimaSincronizacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revogadoEm => $composableBuilder(
    column: $table.revogadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DispositivosTableAnnotationComposer
    extends Composer<_$AquaplinDb, $DispositivosTable> {
  $$DispositivosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  GeneratedColumn<String> get criadoPor =>
      $composableBuilder(column: $table.criadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get atualizadoPor => $composableBuilder(
    column: $table.atualizadoPor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get arquivadoEm => $composableBuilder(
    column: $table.arquivadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versao =>
      $composableBuilder(column: $table.versao, builder: (column) => column);

  GeneratedColumn<String> get dispositivoOrigem => $composableBuilder(
    column: $table.dispositivoOrigem,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seqServidor => $composableBuilder(
    column: $table.seqServidor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimaSincronizacao => $composableBuilder(
    column: $table.ultimaSincronizacao,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get revogadoEm => $composableBuilder(
    column: $table.revogadoEm,
    builder: (column) => column,
  );

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DispositivosTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $DispositivosTable,
          DispositivoRow,
          $$DispositivosTableFilterComposer,
          $$DispositivosTableOrderingComposer,
          $$DispositivosTableAnnotationComposer,
          $$DispositivosTableCreateCompanionBuilder,
          $$DispositivosTableUpdateCompanionBuilder,
          (DispositivoRow, $$DispositivosTableReferences),
          DispositivoRow,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$DispositivosTableTableManager(_$AquaplinDb db, $DispositivosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DispositivosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DispositivosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DispositivosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<String?> criadoPor = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<String?> atualizadoPor = const Value.absent(),
                Value<DateTime?> arquivadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<int> versao = const Value.absent(),
                Value<String?> dispositivoOrigem = const Value.absent(),
                Value<int?> seqServidor = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<DateTime?> ultimaSincronizacao = const Value.absent(),
                Value<DateTime?> revogadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DispositivosCompanion(
                id: id,
                criadoEm: criadoEm,
                criadoPor: criadoPor,
                atualizadoEm: atualizadoEm,
                atualizadoPor: atualizadoPor,
                arquivadoEm: arquivadoEm,
                excluidoEm: excluidoEm,
                versao: versao,
                dispositivoOrigem: dispositivoOrigem,
                seqServidor: seqServidor,
                nome: nome,
                tipo: tipo,
                usuarioId: usuarioId,
                ultimaSincronizacao: ultimaSincronizacao,
                revogadoEm: revogadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime criadoEm,
                Value<String?> criadoPor = const Value.absent(),
                required DateTime atualizadoEm,
                Value<String?> atualizadoPor = const Value.absent(),
                Value<DateTime?> arquivadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<int> versao = const Value.absent(),
                Value<String?> dispositivoOrigem = const Value.absent(),
                Value<int?> seqServidor = const Value.absent(),
                required String nome,
                required String tipo,
                Value<String?> usuarioId = const Value.absent(),
                Value<DateTime?> ultimaSincronizacao = const Value.absent(),
                Value<DateTime?> revogadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DispositivosCompanion.insert(
                id: id,
                criadoEm: criadoEm,
                criadoPor: criadoPor,
                atualizadoEm: atualizadoEm,
                atualizadoPor: atualizadoPor,
                arquivadoEm: arquivadoEm,
                excluidoEm: excluidoEm,
                versao: versao,
                dispositivoOrigem: dispositivoOrigem,
                seqServidor: seqServidor,
                nome: nome,
                tipo: tipo,
                usuarioId: usuarioId,
                ultimaSincronizacao: ultimaSincronizacao,
                revogadoEm: revogadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DispositivosTable, DispositivoRow>(table),
                  $$DispositivosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$DispositivosTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$DispositivosTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DispositivosTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $DispositivosTable,
      DispositivoRow,
      $$DispositivosTableFilterComposer,
      $$DispositivosTableOrderingComposer,
      $$DispositivosTableAnnotationComposer,
      $$DispositivosTableCreateCompanionBuilder,
      $$DispositivosTableUpdateCompanionBuilder,
      (DispositivoRow, $$DispositivosTableReferences),
      DispositivoRow,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$AuditoriaTableCreateCompanionBuilder = AuditoriaCompanion Function({
  Value<int> seq,
  required String tabela,
  required String registroId,
  required String operacao,
  Value<String?> campo,
  Value<String?> valorAnterior,
  Value<String?> valorNovo,
  Value<String?> usuarioId,
  Value<String?> dispositivoId,
  required DateTime registradoEm,
});
typedef $$AuditoriaTableUpdateCompanionBuilder = AuditoriaCompanion Function({
  Value<int> seq,
  Value<String> tabela,
  Value<String> registroId,
  Value<String> operacao,
  Value<String?> campo,
  Value<String?> valorAnterior,
  Value<String?> valorNovo,
  Value<String?> usuarioId,
  Value<String?> dispositivoId,
  Value<DateTime> registradoEm,
});

class $$AuditoriaTableFilterComposer
    extends Composer<_$AquaplinDb, $AuditoriaTable> {
  $$AuditoriaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tabela => $composableBuilder(
    column: $table.tabela,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registroId => $composableBuilder(
    column: $table.registroId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operacao => $composableBuilder(
    column: $table.operacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campo => $composableBuilder(
    column: $table.campo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valorAnterior => $composableBuilder(
    column: $table.valorAnterior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valorNovo => $composableBuilder(
    column: $table.valorNovo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditoriaTableOrderingComposer
    extends Composer<_$AquaplinDb, $AuditoriaTable> {
  $$AuditoriaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tabela => $composableBuilder(
    column: $table.tabela,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registroId => $composableBuilder(
    column: $table.registroId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operacao => $composableBuilder(
    column: $table.operacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campo => $composableBuilder(
    column: $table.campo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valorAnterior => $composableBuilder(
    column: $table.valorAnterior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valorNovo => $composableBuilder(
    column: $table.valorNovo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditoriaTableAnnotationComposer
    extends Composer<_$AquaplinDb, $AuditoriaTable> {
  $$AuditoriaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get tabela =>
      $composableBuilder(column: $table.tabela, builder: (column) => column);

  GeneratedColumn<String> get registroId => $composableBuilder(
    column: $table.registroId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operacao =>
      $composableBuilder(column: $table.operacao, builder: (column) => column);

  GeneratedColumn<String> get campo =>
      $composableBuilder(column: $table.campo, builder: (column) => column);

  GeneratedColumn<String> get valorAnterior => $composableBuilder(
    column: $table.valorAnterior,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valorNovo =>
      $composableBuilder(column: $table.valorNovo, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get registradoEm => $composableBuilder(
    column: $table.registradoEm,
    builder: (column) => column,
  );
}

class $$AuditoriaTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $AuditoriaTable,
          AuditoriaRow,
          $$AuditoriaTableFilterComposer,
          $$AuditoriaTableOrderingComposer,
          $$AuditoriaTableAnnotationComposer,
          $$AuditoriaTableCreateCompanionBuilder,
          $$AuditoriaTableUpdateCompanionBuilder,
          (
            AuditoriaRow,
            BaseReferences<_$AquaplinDb, $AuditoriaTable, AuditoriaRow>,
          ),
          AuditoriaRow,
          PrefetchHooks Function()
        > {
  $$AuditoriaTableTableManager(_$AquaplinDb db, $AuditoriaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditoriaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditoriaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditoriaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> tabela = const Value.absent(),
                Value<String> registroId = const Value.absent(),
                Value<String> operacao = const Value.absent(),
                Value<String?> campo = const Value.absent(),
                Value<String?> valorAnterior = const Value.absent(),
                Value<String?> valorNovo = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> dispositivoId = const Value.absent(),
                Value<DateTime> registradoEm = const Value.absent(),
              }) => AuditoriaCompanion(
                seq: seq,
                tabela: tabela,
                registroId: registroId,
                operacao: operacao,
                campo: campo,
                valorAnterior: valorAnterior,
                valorNovo: valorNovo,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                registradoEm: registradoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String tabela,
                required String registroId,
                required String operacao,
                Value<String?> campo = const Value.absent(),
                Value<String?> valorAnterior = const Value.absent(),
                Value<String?> valorNovo = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> dispositivoId = const Value.absent(),
                required DateTime registradoEm,
              }) => AuditoriaCompanion.insert(
                seq: seq,
                tabela: tabela,
                registroId: registroId,
                operacao: operacao,
                campo: campo,
                valorAnterior: valorAnterior,
                valorNovo: valorNovo,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                registradoEm: registradoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditoriaTable, AuditoriaRow>(table),
                  BaseReferences<_$AquaplinDb, $AuditoriaTable, AuditoriaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditoriaTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $AuditoriaTable,
      AuditoriaRow,
      $$AuditoriaTableFilterComposer,
      $$AuditoriaTableOrderingComposer,
      $$AuditoriaTableAnnotationComposer,
      $$AuditoriaTableCreateCompanionBuilder,
      $$AuditoriaTableUpdateCompanionBuilder,
      (
        AuditoriaRow,
        BaseReferences<_$AquaplinDb, $AuditoriaTable, AuditoriaRow>,
      ),
      AuditoriaRow,
      PrefetchHooks Function()
    >;
typedef $$ModulosTableCreateCompanionBuilder = ModulosCompanion Function({
  required String codigo,
  required String nome,
  Value<bool> habilitado,
  Value<int> versaoEsquema,
  Value<DateTime?> instaladoEm,
  Value<int> rowid,
});
typedef $$ModulosTableUpdateCompanionBuilder = ModulosCompanion Function({
  Value<String> codigo,
  Value<String> nome,
  Value<bool> habilitado,
  Value<int> versaoEsquema,
  Value<DateTime?> instaladoEm,
  Value<int> rowid,
});

class $$ModulosTableFilterComposer
    extends Composer<_$AquaplinDb, $ModulosTable> {
  $$ModulosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get habilitado => $composableBuilder(
    column: $table.habilitado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versaoEsquema => $composableBuilder(
    column: $table.versaoEsquema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get instaladoEm => $composableBuilder(
    column: $table.instaladoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModulosTableOrderingComposer
    extends Composer<_$AquaplinDb, $ModulosTable> {
  $$ModulosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get habilitado => $composableBuilder(
    column: $table.habilitado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versaoEsquema => $composableBuilder(
    column: $table.versaoEsquema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get instaladoEm => $composableBuilder(
    column: $table.instaladoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModulosTableAnnotationComposer
    extends Composer<_$AquaplinDb, $ModulosTable> {
  $$ModulosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<bool> get habilitado => $composableBuilder(
    column: $table.habilitado,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versaoEsquema => $composableBuilder(
    column: $table.versaoEsquema,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get instaladoEm => $composableBuilder(
    column: $table.instaladoEm,
    builder: (column) => column,
  );
}

class $$ModulosTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $ModulosTable,
          ModuloRow,
          $$ModulosTableFilterComposer,
          $$ModulosTableOrderingComposer,
          $$ModulosTableAnnotationComposer,
          $$ModulosTableCreateCompanionBuilder,
          $$ModulosTableUpdateCompanionBuilder,
          (ModuloRow, BaseReferences<_$AquaplinDb, $ModulosTable, ModuloRow>),
          ModuloRow,
          PrefetchHooks Function()
        > {
  $$ModulosTableTableManager(_$AquaplinDb db, $ModulosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModulosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModulosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModulosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> codigo = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<bool> habilitado = const Value.absent(),
                Value<int> versaoEsquema = const Value.absent(),
                Value<DateTime?> instaladoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModulosCompanion(
                codigo: codigo,
                nome: nome,
                habilitado: habilitado,
                versaoEsquema: versaoEsquema,
                instaladoEm: instaladoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String codigo,
                required String nome,
                Value<bool> habilitado = const Value.absent(),
                Value<int> versaoEsquema = const Value.absent(),
                Value<DateTime?> instaladoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModulosCompanion.insert(
                codigo: codigo,
                nome: nome,
                habilitado: habilitado,
                versaoEsquema: versaoEsquema,
                instaladoEm: instaladoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModulosTable, ModuloRow>(table),
                  BaseReferences<_$AquaplinDb, $ModulosTable, ModuloRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModulosTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $ModulosTable,
      ModuloRow,
      $$ModulosTableFilterComposer,
      $$ModulosTableOrderingComposer,
      $$ModulosTableAnnotationComposer,
      $$ModulosTableCreateCompanionBuilder,
      $$ModulosTableUpdateCompanionBuilder,
      (ModuloRow, BaseReferences<_$AquaplinDb, $ModulosTable, ModuloRow>),
      ModuloRow,
      PrefetchHooks Function()
    >;
typedef $$ConfiguracoesTableCreateCompanionBuilder =
    ConfiguracoesCompanion Function({
      required String chave,
      required String valor,
      required DateTime atualizadoEm,
      Value<int> rowid,
    });
typedef $$ConfiguracoesTableUpdateCompanionBuilder =
    ConfiguracoesCompanion Function({
      Value<String> chave,
      Value<String> valor,
      Value<DateTime> atualizadoEm,
      Value<int> rowid,
    });

class $$ConfiguracoesTableFilterComposer
    extends Composer<_$AquaplinDb, $ConfiguracoesTable> {
  $$ConfiguracoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfiguracoesTableOrderingComposer
    extends Composer<_$AquaplinDb, $ConfiguracoesTable> {
  $$ConfiguracoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracoesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $ConfiguracoesTable> {
  $$ConfiguracoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );
}

class $$ConfiguracoesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $ConfiguracoesTable,
          ConfiguracaoRow,
          $$ConfiguracoesTableFilterComposer,
          $$ConfiguracoesTableOrderingComposer,
          $$ConfiguracoesTableAnnotationComposer,
          $$ConfiguracoesTableCreateCompanionBuilder,
          $$ConfiguracoesTableUpdateCompanionBuilder,
          (
            ConfiguracaoRow,
            BaseReferences<_$AquaplinDb, $ConfiguracoesTable, ConfiguracaoRow>,
          ),
          ConfiguracaoRow,
          PrefetchHooks Function()
        > {
  $$ConfiguracoesTableTableManager(_$AquaplinDb db, $ConfiguracoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfiguracoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfiguracoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfiguracoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chave = const Value.absent(),
                Value<String> valor = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracoesCompanion(
                chave: chave,
                valor: valor,
                atualizadoEm: atualizadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chave,
                required String valor,
                required DateTime atualizadoEm,
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracoesCompanion.insert(
                chave: chave,
                valor: valor,
                atualizadoEm: atualizadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConfiguracoesTable, ConfiguracaoRow>(table),
                  BaseReferences<
                    _$AquaplinDb,
                    $ConfiguracoesTable,
                    ConfiguracaoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $ConfiguracoesTable,
      ConfiguracaoRow,
      $$ConfiguracoesTableFilterComposer,
      $$ConfiguracoesTableOrderingComposer,
      $$ConfiguracoesTableAnnotationComposer,
      $$ConfiguracoesTableCreateCompanionBuilder,
      $$ConfiguracoesTableUpdateCompanionBuilder,
      (
        ConfiguracaoRow,
        BaseReferences<_$AquaplinDb, $ConfiguracoesTable, ConfiguracaoRow>,
      ),
      ConfiguracaoRow,
      PrefetchHooks Function()
    >;
typedef $$SequenciasTableCreateCompanionBuilder = SequenciasCompanion Function({
  required String nome,
  Value<int> ultimoValor,
  Value<int> rowid,
});
typedef $$SequenciasTableUpdateCompanionBuilder = SequenciasCompanion Function({
  Value<String> nome,
  Value<int> ultimoValor,
  Value<int> rowid,
});

class $$SequenciasTableFilterComposer
    extends Composer<_$AquaplinDb, $SequenciasTable> {
  $$SequenciasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ultimoValor => $composableBuilder(
    column: $table.ultimoValor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SequenciasTableOrderingComposer
    extends Composer<_$AquaplinDb, $SequenciasTable> {
  $$SequenciasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ultimoValor => $composableBuilder(
    column: $table.ultimoValor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SequenciasTableAnnotationComposer
    extends Composer<_$AquaplinDb, $SequenciasTable> {
  $$SequenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<int> get ultimoValor => $composableBuilder(
    column: $table.ultimoValor,
    builder: (column) => column,
  );
}

class $$SequenciasTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $SequenciasTable,
          SequenciaRow,
          $$SequenciasTableFilterComposer,
          $$SequenciasTableOrderingComposer,
          $$SequenciasTableAnnotationComposer,
          $$SequenciasTableCreateCompanionBuilder,
          $$SequenciasTableUpdateCompanionBuilder,
          (
            SequenciaRow,
            BaseReferences<_$AquaplinDb, $SequenciasTable, SequenciaRow>,
          ),
          SequenciaRow,
          PrefetchHooks Function()
        > {
  $$SequenciasTableTableManager(_$AquaplinDb db, $SequenciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SequenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SequenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SequenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nome = const Value.absent(),
                Value<int> ultimoValor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SequenciasCompanion(
                nome: nome,
                ultimoValor: ultimoValor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nome,
                Value<int> ultimoValor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SequenciasCompanion.insert(
                nome: nome,
                ultimoValor: ultimoValor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SequenciasTable, SequenciaRow>(table),
                  BaseReferences<_$AquaplinDb, $SequenciasTable, SequenciaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SequenciasTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $SequenciasTable,
      SequenciaRow,
      $$SequenciasTableFilterComposer,
      $$SequenciasTableOrderingComposer,
      $$SequenciasTableAnnotationComposer,
      $$SequenciasTableCreateCompanionBuilder,
      $$SequenciasTableUpdateCompanionBuilder,
      (
        SequenciaRow,
        BaseReferences<_$AquaplinDb, $SequenciasTable, SequenciaRow>,
      ),
      SequenciaRow,
      PrefetchHooks Function()
    >;

class $AquaplinDbManager {
  final _$AquaplinDb _db;
  $AquaplinDbManager(this._db);
  $$PerfisTableTableManager get perfis =>
      $$PerfisTableTableManager(_db, _db.perfis);
  $$PermissoesTableTableManager get permissoes =>
      $$PermissoesTableTableManager(_db, _db.permissoes);
  $$PerfilPermissoesTableTableManager get perfilPermissoes =>
      $$PerfilPermissoesTableTableManager(_db, _db.perfilPermissoes);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$UsuarioPermissoesTableTableManager get usuarioPermissoes =>
      $$UsuarioPermissoesTableTableManager(_db, _db.usuarioPermissoes);
  $$SessoesTableTableManager get sessoes =>
      $$SessoesTableTableManager(_db, _db.sessoes);
  $$DispositivosTableTableManager get dispositivos =>
      $$DispositivosTableTableManager(_db, _db.dispositivos);
  $$AuditoriaTableTableManager get auditoria =>
      $$AuditoriaTableTableManager(_db, _db.auditoria);
  $$ModulosTableTableManager get modulos =>
      $$ModulosTableTableManager(_db, _db.modulos);
  $$ConfiguracoesTableTableManager get configuracoes =>
      $$ConfiguracoesTableTableManager(_db, _db.configuracoes);
  $$SequenciasTableTableManager get sequencias =>
      $$SequenciasTableTableManager(_db, _db.sequencias);
}
