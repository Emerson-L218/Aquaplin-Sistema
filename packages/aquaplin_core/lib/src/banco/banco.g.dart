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

class $ClientesTable extends Clientes
    with TableInfo<$ClientesTable, ClienteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<int> codigo = GeneratedColumn<int>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 160,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentoMeta = const VerificationMeta(
    'documento',
  );
  @override
  late final GeneratedColumn<String> documento = GeneratedColumn<String>(
    'documento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _telefone1Meta = const VerificationMeta(
    'telefone1',
  );
  @override
  late final GeneratedColumn<String> telefone1 = GeneratedColumn<String>(
    'telefone1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telefone2Meta = const VerificationMeta(
    'telefone2',
  );
  @override
  late final GeneratedColumn<String> telefone2 = GeneratedColumn<String>(
    'telefone2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _whatsappMeta = const VerificationMeta(
    'whatsapp',
  );
  @override
  late final GeneratedColumn<String> whatsapp = GeneratedColumn<String>(
    'whatsapp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motivoArquivamentoMeta =
      const VerificationMeta('motivoArquivamento');
  @override
  late final GeneratedColumn<String> motivoArquivamento =
      GeneratedColumn<String>(
        'motivo_arquivamento',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _indiceBuscaMeta = const VerificationMeta(
    'indiceBusca',
  );
  @override
  late final GeneratedColumn<String> indiceBusca = GeneratedColumn<String>(
    'indice_busca',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    codigo,
    nome,
    documento,
    tipo,
    telefone1,
    telefone2,
    whatsapp,
    email,
    observacoes,
    motivoArquivamento,
    indiceBusca,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClienteRow> instance, {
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
    if (data.containsKey('documento')) {
      context.handle(
        _documentoMeta,
        documento.isAcceptableOrUnknown(data['documento']!, _documentoMeta),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('telefone1')) {
      context.handle(
        _telefone1Meta,
        telefone1.isAcceptableOrUnknown(data['telefone1']!, _telefone1Meta),
      );
    }
    if (data.containsKey('telefone2')) {
      context.handle(
        _telefone2Meta,
        telefone2.isAcceptableOrUnknown(data['telefone2']!, _telefone2Meta),
      );
    }
    if (data.containsKey('whatsapp')) {
      context.handle(
        _whatsappMeta,
        whatsapp.isAcceptableOrUnknown(data['whatsapp']!, _whatsappMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('motivo_arquivamento')) {
      context.handle(
        _motivoArquivamentoMeta,
        motivoArquivamento.isAcceptableOrUnknown(
          data['motivo_arquivamento']!,
          _motivoArquivamentoMeta,
        ),
      );
    }
    if (data.containsKey('indice_busca')) {
      context.handle(
        _indiceBuscaMeta,
        indiceBusca.isAcceptableOrUnknown(
          data['indice_busca']!,
          _indiceBuscaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_indiceBuscaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClienteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClienteRow(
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
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}codigo'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      documento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}documento'],
      ),
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      telefone1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone1'],
      ),
      telefone2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefone2'],
      ),
      whatsapp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}whatsapp'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      motivoArquivamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_arquivamento'],
      ),
      indiceBusca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}indice_busca'],
      )!,
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class ClienteRow extends DataClass implements Insertable<ClienteRow> {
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

  /// Código legível e sequencial (exibido como CLI-000123). Gerado no PC.
  final int codigo;

  /// Nome completo ou razão social.
  final String nome;

  /// CPF ou CNPJ só com dígitos. Único quando informado.
  final String? documento;

  /// `FIXO`, `TEMPORARIO` ou `AVULSO`.
  final String tipo;
  final String? telefone1;
  final String? telefone2;
  final String? whatsapp;
  final String? email;
  final String? observacoes;

  /// Motivo informado ao arquivar.
  final String? motivoArquivamento;

  /// Texto normalizado (sem acentos, minúsculo, dígitos dos documentos e
  /// telefones) usado na pesquisa rápida.
  final String indiceBusca;
  const ClienteRow({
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
    required this.codigo,
    required this.nome,
    this.documento,
    required this.tipo,
    this.telefone1,
    this.telefone2,
    this.whatsapp,
    this.email,
    this.observacoes,
    this.motivoArquivamento,
    required this.indiceBusca,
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
    map['codigo'] = Variable<int>(codigo);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || documento != null) {
      map['documento'] = Variable<String>(documento);
    }
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || telefone1 != null) {
      map['telefone1'] = Variable<String>(telefone1);
    }
    if (!nullToAbsent || telefone2 != null) {
      map['telefone2'] = Variable<String>(telefone2);
    }
    if (!nullToAbsent || whatsapp != null) {
      map['whatsapp'] = Variable<String>(whatsapp);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    if (!nullToAbsent || motivoArquivamento != null) {
      map['motivo_arquivamento'] = Variable<String>(motivoArquivamento);
    }
    map['indice_busca'] = Variable<String>(indiceBusca);
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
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
      codigo: Value(codigo),
      nome: Value(nome),
      documento: documento == null && nullToAbsent
          ? const Value.absent()
          : Value(documento),
      tipo: Value(tipo),
      telefone1: telefone1 == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone1),
      telefone2: telefone2 == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone2),
      whatsapp: whatsapp == null && nullToAbsent
          ? const Value.absent()
          : Value(whatsapp),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      observacoes: observacoes == null && nullToAbsent
          ? const Value.absent()
          : Value(observacoes),
      motivoArquivamento: motivoArquivamento == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoArquivamento),
      indiceBusca: Value(indiceBusca),
    );
  }

  factory ClienteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClienteRow(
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
      codigo: serializer.fromJson<int>(json['codigo']),
      nome: serializer.fromJson<String>(json['nome']),
      documento: serializer.fromJson<String?>(json['documento']),
      tipo: serializer.fromJson<String>(json['tipo']),
      telefone1: serializer.fromJson<String?>(json['telefone1']),
      telefone2: serializer.fromJson<String?>(json['telefone2']),
      whatsapp: serializer.fromJson<String?>(json['whatsapp']),
      email: serializer.fromJson<String?>(json['email']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      motivoArquivamento: serializer.fromJson<String?>(
        json['motivoArquivamento'],
      ),
      indiceBusca: serializer.fromJson<String>(json['indiceBusca']),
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
      'codigo': serializer.toJson<int>(codigo),
      'nome': serializer.toJson<String>(nome),
      'documento': serializer.toJson<String?>(documento),
      'tipo': serializer.toJson<String>(tipo),
      'telefone1': serializer.toJson<String?>(telefone1),
      'telefone2': serializer.toJson<String?>(telefone2),
      'whatsapp': serializer.toJson<String?>(whatsapp),
      'email': serializer.toJson<String?>(email),
      'observacoes': serializer.toJson<String?>(observacoes),
      'motivoArquivamento': serializer.toJson<String?>(motivoArquivamento),
      'indiceBusca': serializer.toJson<String>(indiceBusca),
    };
  }

  ClienteRow copyWith({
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
    int? codigo,
    String? nome,
    Value<String?> documento = const Value.absent(),
    String? tipo,
    Value<String?> telefone1 = const Value.absent(),
    Value<String?> telefone2 = const Value.absent(),
    Value<String?> whatsapp = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> observacoes = const Value.absent(),
    Value<String?> motivoArquivamento = const Value.absent(),
    String? indiceBusca,
  }) => ClienteRow(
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
    codigo: codigo ?? this.codigo,
    nome: nome ?? this.nome,
    documento: documento.present ? documento.value : this.documento,
    tipo: tipo ?? this.tipo,
    telefone1: telefone1.present ? telefone1.value : this.telefone1,
    telefone2: telefone2.present ? telefone2.value : this.telefone2,
    whatsapp: whatsapp.present ? whatsapp.value : this.whatsapp,
    email: email.present ? email.value : this.email,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    motivoArquivamento: motivoArquivamento.present
        ? motivoArquivamento.value
        : this.motivoArquivamento,
    indiceBusca: indiceBusca ?? this.indiceBusca,
  );
  ClienteRow copyWithCompanion(ClientesCompanion data) {
    return ClienteRow(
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
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nome: data.nome.present ? data.nome.value : this.nome,
      documento: data.documento.present ? data.documento.value : this.documento,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      telefone1: data.telefone1.present ? data.telefone1.value : this.telefone1,
      telefone2: data.telefone2.present ? data.telefone2.value : this.telefone2,
      whatsapp: data.whatsapp.present ? data.whatsapp.value : this.whatsapp,
      email: data.email.present ? data.email.value : this.email,
      observacoes: data.observacoes.present
          ? data.observacoes.value
          : this.observacoes,
      motivoArquivamento: data.motivoArquivamento.present
          ? data.motivoArquivamento.value
          : this.motivoArquivamento,
      indiceBusca: data.indiceBusca.present
          ? data.indiceBusca.value
          : this.indiceBusca,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClienteRow(')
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
          ..write('codigo: $codigo, ')
          ..write('nome: $nome, ')
          ..write('documento: $documento, ')
          ..write('tipo: $tipo, ')
          ..write('telefone1: $telefone1, ')
          ..write('telefone2: $telefone2, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('email: $email, ')
          ..write('observacoes: $observacoes, ')
          ..write('motivoArquivamento: $motivoArquivamento, ')
          ..write('indiceBusca: $indiceBusca')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    codigo,
    nome,
    documento,
    tipo,
    telefone1,
    telefone2,
    whatsapp,
    email,
    observacoes,
    motivoArquivamento,
    indiceBusca,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClienteRow &&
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
          other.codigo == this.codigo &&
          other.nome == this.nome &&
          other.documento == this.documento &&
          other.tipo == this.tipo &&
          other.telefone1 == this.telefone1 &&
          other.telefone2 == this.telefone2 &&
          other.whatsapp == this.whatsapp &&
          other.email == this.email &&
          other.observacoes == this.observacoes &&
          other.motivoArquivamento == this.motivoArquivamento &&
          other.indiceBusca == this.indiceBusca);
}

class ClientesCompanion extends UpdateCompanion<ClienteRow> {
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
  final Value<int> codigo;
  final Value<String> nome;
  final Value<String?> documento;
  final Value<String> tipo;
  final Value<String?> telefone1;
  final Value<String?> telefone2;
  final Value<String?> whatsapp;
  final Value<String?> email;
  final Value<String?> observacoes;
  final Value<String?> motivoArquivamento;
  final Value<String> indiceBusca;
  final Value<int> rowid;
  const ClientesCompanion({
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
    this.codigo = const Value.absent(),
    this.nome = const Value.absent(),
    this.documento = const Value.absent(),
    this.tipo = const Value.absent(),
    this.telefone1 = const Value.absent(),
    this.telefone2 = const Value.absent(),
    this.whatsapp = const Value.absent(),
    this.email = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.motivoArquivamento = const Value.absent(),
    this.indiceBusca = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientesCompanion.insert({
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
    required int codigo,
    required String nome,
    this.documento = const Value.absent(),
    required String tipo,
    this.telefone1 = const Value.absent(),
    this.telefone2 = const Value.absent(),
    this.whatsapp = const Value.absent(),
    this.email = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.motivoArquivamento = const Value.absent(),
    required String indiceBusca,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       codigo = Value(codigo),
       nome = Value(nome),
       tipo = Value(tipo),
       indiceBusca = Value(indiceBusca);
  static Insertable<ClienteRow> custom({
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
    Expression<int>? codigo,
    Expression<String>? nome,
    Expression<String>? documento,
    Expression<String>? tipo,
    Expression<String>? telefone1,
    Expression<String>? telefone2,
    Expression<String>? whatsapp,
    Expression<String>? email,
    Expression<String>? observacoes,
    Expression<String>? motivoArquivamento,
    Expression<String>? indiceBusca,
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
      if (codigo != null) 'codigo': codigo,
      if (nome != null) 'nome': nome,
      if (documento != null) 'documento': documento,
      if (tipo != null) 'tipo': tipo,
      if (telefone1 != null) 'telefone1': telefone1,
      if (telefone2 != null) 'telefone2': telefone2,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (email != null) 'email': email,
      if (observacoes != null) 'observacoes': observacoes,
      if (motivoArquivamento != null) 'motivo_arquivamento': motivoArquivamento,
      if (indiceBusca != null) 'indice_busca': indiceBusca,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientesCompanion copyWith({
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
    Value<int>? codigo,
    Value<String>? nome,
    Value<String?>? documento,
    Value<String>? tipo,
    Value<String?>? telefone1,
    Value<String?>? telefone2,
    Value<String?>? whatsapp,
    Value<String?>? email,
    Value<String?>? observacoes,
    Value<String?>? motivoArquivamento,
    Value<String>? indiceBusca,
    Value<int>? rowid,
  }) {
    return ClientesCompanion(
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
      codigo: codigo ?? this.codigo,
      nome: nome ?? this.nome,
      documento: documento ?? this.documento,
      tipo: tipo ?? this.tipo,
      telefone1: telefone1 ?? this.telefone1,
      telefone2: telefone2 ?? this.telefone2,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      observacoes: observacoes ?? this.observacoes,
      motivoArquivamento: motivoArquivamento ?? this.motivoArquivamento,
      indiceBusca: indiceBusca ?? this.indiceBusca,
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
    if (codigo.present) {
      map['codigo'] = Variable<int>(codigo.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (documento.present) {
      map['documento'] = Variable<String>(documento.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (telefone1.present) {
      map['telefone1'] = Variable<String>(telefone1.value);
    }
    if (telefone2.present) {
      map['telefone2'] = Variable<String>(telefone2.value);
    }
    if (whatsapp.present) {
      map['whatsapp'] = Variable<String>(whatsapp.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (motivoArquivamento.present) {
      map['motivo_arquivamento'] = Variable<String>(motivoArquivamento.value);
    }
    if (indiceBusca.present) {
      map['indice_busca'] = Variable<String>(indiceBusca.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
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
          ..write('codigo: $codigo, ')
          ..write('nome: $nome, ')
          ..write('documento: $documento, ')
          ..write('tipo: $tipo, ')
          ..write('telefone1: $telefone1, ')
          ..write('telefone2: $telefone2, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('email: $email, ')
          ..write('observacoes: $observacoes, ')
          ..write('motivoArquivamento: $motivoArquivamento, ')
          ..write('indiceBusca: $indiceBusca, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnderecosTable extends Enderecos
    with TableInfo<$EnderecosTable, EnderecoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnderecosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _cepMeta = const VerificationMeta('cep');
  @override
  late final GeneratedColumn<String> cep = GeneratedColumn<String>(
    'cep',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logradouroMeta = const VerificationMeta(
    'logradouro',
  );
  @override
  late final GeneratedColumn<String> logradouro = GeneratedColumn<String>(
    'logradouro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _complementoMeta = const VerificationMeta(
    'complemento',
  );
  @override
  late final GeneratedColumn<String> complemento = GeneratedColumn<String>(
    'complemento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bairroMeta = const VerificationMeta('bairro');
  @override
  late final GeneratedColumn<String> bairro = GeneratedColumn<String>(
    'bairro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cidadeMeta = const VerificationMeta('cidade');
  @override
  late final GeneratedColumn<String> cidade = GeneratedColumn<String>(
    'cidade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ufMeta = const VerificationMeta('uf');
  @override
  late final GeneratedColumn<String> uf = GeneratedColumn<String>(
    'uf',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenciaMeta = const VerificationMeta(
    'referencia',
  );
  @override
  late final GeneratedColumn<String> referencia = GeneratedColumn<String>(
    'referencia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _principalMeta = const VerificationMeta(
    'principal',
  );
  @override
  late final GeneratedColumn<bool> principal = GeneratedColumn<bool>(
    'principal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("principal" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    clienteId,
    cep,
    logradouro,
    numero,
    complemento,
    bairro,
    cidade,
    uf,
    referencia,
    principal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'enderecos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnderecoRow> instance, {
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
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('cep')) {
      context.handle(
        _cepMeta,
        cep.isAcceptableOrUnknown(data['cep']!, _cepMeta),
      );
    }
    if (data.containsKey('logradouro')) {
      context.handle(
        _logradouroMeta,
        logradouro.isAcceptableOrUnknown(data['logradouro']!, _logradouroMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('complemento')) {
      context.handle(
        _complementoMeta,
        complemento.isAcceptableOrUnknown(
          data['complemento']!,
          _complementoMeta,
        ),
      );
    }
    if (data.containsKey('bairro')) {
      context.handle(
        _bairroMeta,
        bairro.isAcceptableOrUnknown(data['bairro']!, _bairroMeta),
      );
    }
    if (data.containsKey('cidade')) {
      context.handle(
        _cidadeMeta,
        cidade.isAcceptableOrUnknown(data['cidade']!, _cidadeMeta),
      );
    }
    if (data.containsKey('uf')) {
      context.handle(_ufMeta, uf.isAcceptableOrUnknown(data['uf']!, _ufMeta));
    }
    if (data.containsKey('referencia')) {
      context.handle(
        _referenciaMeta,
        referencia.isAcceptableOrUnknown(data['referencia']!, _referenciaMeta),
      );
    }
    if (data.containsKey('principal')) {
      context.handle(
        _principalMeta,
        principal.isAcceptableOrUnknown(data['principal']!, _principalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnderecoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnderecoRow(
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
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      cep: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cep'],
      ),
      logradouro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logradouro'],
      ),
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      ),
      complemento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}complemento'],
      ),
      bairro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bairro'],
      ),
      cidade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cidade'],
      ),
      uf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uf'],
      ),
      referencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referencia'],
      ),
      principal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}principal'],
      )!,
    );
  }

  @override
  $EnderecosTable createAlias(String alias) {
    return $EnderecosTable(attachedDatabase, alias);
  }
}

class EnderecoRow extends DataClass implements Insertable<EnderecoRow> {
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
  final String clienteId;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final String? cidade;
  final String? uf;
  final String? referencia;
  final bool principal;
  const EnderecoRow({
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
    required this.clienteId,
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.cidade,
    this.uf,
    this.referencia,
    required this.principal,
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
    map['cliente_id'] = Variable<String>(clienteId);
    if (!nullToAbsent || cep != null) {
      map['cep'] = Variable<String>(cep);
    }
    if (!nullToAbsent || logradouro != null) {
      map['logradouro'] = Variable<String>(logradouro);
    }
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    if (!nullToAbsent || complemento != null) {
      map['complemento'] = Variable<String>(complemento);
    }
    if (!nullToAbsent || bairro != null) {
      map['bairro'] = Variable<String>(bairro);
    }
    if (!nullToAbsent || cidade != null) {
      map['cidade'] = Variable<String>(cidade);
    }
    if (!nullToAbsent || uf != null) {
      map['uf'] = Variable<String>(uf);
    }
    if (!nullToAbsent || referencia != null) {
      map['referencia'] = Variable<String>(referencia);
    }
    map['principal'] = Variable<bool>(principal);
    return map;
  }

  EnderecosCompanion toCompanion(bool nullToAbsent) {
    return EnderecosCompanion(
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
      clienteId: Value(clienteId),
      cep: cep == null && nullToAbsent ? const Value.absent() : Value(cep),
      logradouro: logradouro == null && nullToAbsent
          ? const Value.absent()
          : Value(logradouro),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      complemento: complemento == null && nullToAbsent
          ? const Value.absent()
          : Value(complemento),
      bairro: bairro == null && nullToAbsent
          ? const Value.absent()
          : Value(bairro),
      cidade: cidade == null && nullToAbsent
          ? const Value.absent()
          : Value(cidade),
      uf: uf == null && nullToAbsent ? const Value.absent() : Value(uf),
      referencia: referencia == null && nullToAbsent
          ? const Value.absent()
          : Value(referencia),
      principal: Value(principal),
    );
  }

  factory EnderecoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnderecoRow(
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
      clienteId: serializer.fromJson<String>(json['clienteId']),
      cep: serializer.fromJson<String?>(json['cep']),
      logradouro: serializer.fromJson<String?>(json['logradouro']),
      numero: serializer.fromJson<String?>(json['numero']),
      complemento: serializer.fromJson<String?>(json['complemento']),
      bairro: serializer.fromJson<String?>(json['bairro']),
      cidade: serializer.fromJson<String?>(json['cidade']),
      uf: serializer.fromJson<String?>(json['uf']),
      referencia: serializer.fromJson<String?>(json['referencia']),
      principal: serializer.fromJson<bool>(json['principal']),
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
      'clienteId': serializer.toJson<String>(clienteId),
      'cep': serializer.toJson<String?>(cep),
      'logradouro': serializer.toJson<String?>(logradouro),
      'numero': serializer.toJson<String?>(numero),
      'complemento': serializer.toJson<String?>(complemento),
      'bairro': serializer.toJson<String?>(bairro),
      'cidade': serializer.toJson<String?>(cidade),
      'uf': serializer.toJson<String?>(uf),
      'referencia': serializer.toJson<String?>(referencia),
      'principal': serializer.toJson<bool>(principal),
    };
  }

  EnderecoRow copyWith({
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
    String? clienteId,
    Value<String?> cep = const Value.absent(),
    Value<String?> logradouro = const Value.absent(),
    Value<String?> numero = const Value.absent(),
    Value<String?> complemento = const Value.absent(),
    Value<String?> bairro = const Value.absent(),
    Value<String?> cidade = const Value.absent(),
    Value<String?> uf = const Value.absent(),
    Value<String?> referencia = const Value.absent(),
    bool? principal,
  }) => EnderecoRow(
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
    clienteId: clienteId ?? this.clienteId,
    cep: cep.present ? cep.value : this.cep,
    logradouro: logradouro.present ? logradouro.value : this.logradouro,
    numero: numero.present ? numero.value : this.numero,
    complemento: complemento.present ? complemento.value : this.complemento,
    bairro: bairro.present ? bairro.value : this.bairro,
    cidade: cidade.present ? cidade.value : this.cidade,
    uf: uf.present ? uf.value : this.uf,
    referencia: referencia.present ? referencia.value : this.referencia,
    principal: principal ?? this.principal,
  );
  EnderecoRow copyWithCompanion(EnderecosCompanion data) {
    return EnderecoRow(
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
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      cep: data.cep.present ? data.cep.value : this.cep,
      logradouro: data.logradouro.present
          ? data.logradouro.value
          : this.logradouro,
      numero: data.numero.present ? data.numero.value : this.numero,
      complemento: data.complemento.present
          ? data.complemento.value
          : this.complemento,
      bairro: data.bairro.present ? data.bairro.value : this.bairro,
      cidade: data.cidade.present ? data.cidade.value : this.cidade,
      uf: data.uf.present ? data.uf.value : this.uf,
      referencia: data.referencia.present
          ? data.referencia.value
          : this.referencia,
      principal: data.principal.present ? data.principal.value : this.principal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnderecoRow(')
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
          ..write('clienteId: $clienteId, ')
          ..write('cep: $cep, ')
          ..write('logradouro: $logradouro, ')
          ..write('numero: $numero, ')
          ..write('complemento: $complemento, ')
          ..write('bairro: $bairro, ')
          ..write('cidade: $cidade, ')
          ..write('uf: $uf, ')
          ..write('referencia: $referencia, ')
          ..write('principal: $principal')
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
    clienteId,
    cep,
    logradouro,
    numero,
    complemento,
    bairro,
    cidade,
    uf,
    referencia,
    principal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnderecoRow &&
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
          other.clienteId == this.clienteId &&
          other.cep == this.cep &&
          other.logradouro == this.logradouro &&
          other.numero == this.numero &&
          other.complemento == this.complemento &&
          other.bairro == this.bairro &&
          other.cidade == this.cidade &&
          other.uf == this.uf &&
          other.referencia == this.referencia &&
          other.principal == this.principal);
}

class EnderecosCompanion extends UpdateCompanion<EnderecoRow> {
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
  final Value<String> clienteId;
  final Value<String?> cep;
  final Value<String?> logradouro;
  final Value<String?> numero;
  final Value<String?> complemento;
  final Value<String?> bairro;
  final Value<String?> cidade;
  final Value<String?> uf;
  final Value<String?> referencia;
  final Value<bool> principal;
  final Value<int> rowid;
  const EnderecosCompanion({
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
    this.clienteId = const Value.absent(),
    this.cep = const Value.absent(),
    this.logradouro = const Value.absent(),
    this.numero = const Value.absent(),
    this.complemento = const Value.absent(),
    this.bairro = const Value.absent(),
    this.cidade = const Value.absent(),
    this.uf = const Value.absent(),
    this.referencia = const Value.absent(),
    this.principal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnderecosCompanion.insert({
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
    required String clienteId,
    this.cep = const Value.absent(),
    this.logradouro = const Value.absent(),
    this.numero = const Value.absent(),
    this.complemento = const Value.absent(),
    this.bairro = const Value.absent(),
    this.cidade = const Value.absent(),
    this.uf = const Value.absent(),
    this.referencia = const Value.absent(),
    this.principal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       clienteId = Value(clienteId);
  static Insertable<EnderecoRow> custom({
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
    Expression<String>? clienteId,
    Expression<String>? cep,
    Expression<String>? logradouro,
    Expression<String>? numero,
    Expression<String>? complemento,
    Expression<String>? bairro,
    Expression<String>? cidade,
    Expression<String>? uf,
    Expression<String>? referencia,
    Expression<bool>? principal,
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
      if (clienteId != null) 'cliente_id': clienteId,
      if (cep != null) 'cep': cep,
      if (logradouro != null) 'logradouro': logradouro,
      if (numero != null) 'numero': numero,
      if (complemento != null) 'complemento': complemento,
      if (bairro != null) 'bairro': bairro,
      if (cidade != null) 'cidade': cidade,
      if (uf != null) 'uf': uf,
      if (referencia != null) 'referencia': referencia,
      if (principal != null) 'principal': principal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnderecosCompanion copyWith({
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
    Value<String>? clienteId,
    Value<String?>? cep,
    Value<String?>? logradouro,
    Value<String?>? numero,
    Value<String?>? complemento,
    Value<String?>? bairro,
    Value<String?>? cidade,
    Value<String?>? uf,
    Value<String?>? referencia,
    Value<bool>? principal,
    Value<int>? rowid,
  }) {
    return EnderecosCompanion(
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
      clienteId: clienteId ?? this.clienteId,
      cep: cep ?? this.cep,
      logradouro: logradouro ?? this.logradouro,
      numero: numero ?? this.numero,
      complemento: complemento ?? this.complemento,
      bairro: bairro ?? this.bairro,
      cidade: cidade ?? this.cidade,
      uf: uf ?? this.uf,
      referencia: referencia ?? this.referencia,
      principal: principal ?? this.principal,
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
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (cep.present) {
      map['cep'] = Variable<String>(cep.value);
    }
    if (logradouro.present) {
      map['logradouro'] = Variable<String>(logradouro.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (complemento.present) {
      map['complemento'] = Variable<String>(complemento.value);
    }
    if (bairro.present) {
      map['bairro'] = Variable<String>(bairro.value);
    }
    if (cidade.present) {
      map['cidade'] = Variable<String>(cidade.value);
    }
    if (uf.present) {
      map['uf'] = Variable<String>(uf.value);
    }
    if (referencia.present) {
      map['referencia'] = Variable<String>(referencia.value);
    }
    if (principal.present) {
      map['principal'] = Variable<bool>(principal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnderecosCompanion(')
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
          ..write('clienteId: $clienteId, ')
          ..write('cep: $cep, ')
          ..write('logradouro: $logradouro, ')
          ..write('numero: $numero, ')
          ..write('complemento: $complemento, ')
          ..write('bairro: $bairro, ')
          ..write('cidade: $cidade, ')
          ..write('uf: $uf, ')
          ..write('referencia: $referencia, ')
          ..write('principal: $principal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TemporadasTable extends Temporadas
    with TableInfo<$TemporadasTable, TemporadaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemporadasTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _inicioMeta = const VerificationMeta('inicio');
  @override
  late final GeneratedColumn<DateTime> inicio = GeneratedColumn<DateTime>(
    'inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fimMeta = const VerificationMeta('fim');
  @override
  late final GeneratedColumn<DateTime> fim = GeneratedColumn<DateTime>(
    'fim',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    inicio,
    fim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'temporadas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemporadaRow> instance, {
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
    if (data.containsKey('inicio')) {
      context.handle(
        _inicioMeta,
        inicio.isAcceptableOrUnknown(data['inicio']!, _inicioMeta),
      );
    } else if (isInserting) {
      context.missing(_inicioMeta);
    }
    if (data.containsKey('fim')) {
      context.handle(
        _fimMeta,
        fim.isAcceptableOrUnknown(data['fim']!, _fimMeta),
      );
    } else if (isInserting) {
      context.missing(_fimMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemporadaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemporadaRow(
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
      inicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}inicio'],
      )!,
      fim: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fim'],
      )!,
    );
  }

  @override
  $TemporadasTable createAlias(String alias) {
    return $TemporadasTable(attachedDatabase, alias);
  }
}

class TemporadaRow extends DataClass implements Insertable<TemporadaRow> {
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
  final DateTime inicio;
  final DateTime fim;
  const TemporadaRow({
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
    required this.inicio,
    required this.fim,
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
    map['inicio'] = Variable<DateTime>(inicio);
    map['fim'] = Variable<DateTime>(fim);
    return map;
  }

  TemporadasCompanion toCompanion(bool nullToAbsent) {
    return TemporadasCompanion(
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
      inicio: Value(inicio),
      fim: Value(fim),
    );
  }

  factory TemporadaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemporadaRow(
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
      inicio: serializer.fromJson<DateTime>(json['inicio']),
      fim: serializer.fromJson<DateTime>(json['fim']),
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
      'inicio': serializer.toJson<DateTime>(inicio),
      'fim': serializer.toJson<DateTime>(fim),
    };
  }

  TemporadaRow copyWith({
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
    DateTime? inicio,
    DateTime? fim,
  }) => TemporadaRow(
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
    inicio: inicio ?? this.inicio,
    fim: fim ?? this.fim,
  );
  TemporadaRow copyWithCompanion(TemporadasCompanion data) {
    return TemporadaRow(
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
      inicio: data.inicio.present ? data.inicio.value : this.inicio,
      fim: data.fim.present ? data.fim.value : this.fim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemporadaRow(')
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
          ..write('inicio: $inicio, ')
          ..write('fim: $fim')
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
    inicio,
    fim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemporadaRow &&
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
          other.inicio == this.inicio &&
          other.fim == this.fim);
}

class TemporadasCompanion extends UpdateCompanion<TemporadaRow> {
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
  final Value<DateTime> inicio;
  final Value<DateTime> fim;
  final Value<int> rowid;
  const TemporadasCompanion({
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
    this.inicio = const Value.absent(),
    this.fim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemporadasCompanion.insert({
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
    required DateTime inicio,
    required DateTime fim,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       nome = Value(nome),
       inicio = Value(inicio),
       fim = Value(fim);
  static Insertable<TemporadaRow> custom({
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
    Expression<DateTime>? inicio,
    Expression<DateTime>? fim,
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
      if (inicio != null) 'inicio': inicio,
      if (fim != null) 'fim': fim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemporadasCompanion copyWith({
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
    Value<DateTime>? inicio,
    Value<DateTime>? fim,
    Value<int>? rowid,
  }) {
    return TemporadasCompanion(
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
      inicio: inicio ?? this.inicio,
      fim: fim ?? this.fim,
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
    if (inicio.present) {
      map['inicio'] = Variable<DateTime>(inicio.value);
    }
    if (fim.present) {
      map['fim'] = Variable<DateTime>(fim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemporadasCompanion(')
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
          ..write('inicio: $inicio, ')
          ..write('fim: $fim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClienteTemporadasTable extends ClienteTemporadas
    with TableInfo<$ClienteTemporadasTable, ClienteTemporadaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClienteTemporadasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _temporadaIdMeta = const VerificationMeta(
    'temporadaId',
  );
  @override
  late final GeneratedColumn<String> temporadaId = GeneratedColumn<String>(
    'temporada_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES temporadas (id)',
    ),
  );
  static const VerificationMeta _ativadoEmMeta = const VerificationMeta(
    'ativadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> ativadoEm = GeneratedColumn<DateTime>(
    'ativado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encerradoEmMeta = const VerificationMeta(
    'encerradoEm',
  );
  @override
  late final GeneratedColumn<DateTime> encerradoEm = GeneratedColumn<DateTime>(
    'encerrado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _encerradoPorMeta = const VerificationMeta(
    'encerradoPor',
  );
  @override
  late final GeneratedColumn<String> encerradoPor = GeneratedColumn<String>(
    'encerrado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    clienteId,
    temporadaId,
    ativadoEm,
    encerradoEm,
    encerradoPor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cliente_temporadas';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClienteTemporadaRow> instance, {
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
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('temporada_id')) {
      context.handle(
        _temporadaIdMeta,
        temporadaId.isAcceptableOrUnknown(
          data['temporada_id']!,
          _temporadaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_temporadaIdMeta);
    }
    if (data.containsKey('ativado_em')) {
      context.handle(
        _ativadoEmMeta,
        ativadoEm.isAcceptableOrUnknown(data['ativado_em']!, _ativadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_ativadoEmMeta);
    }
    if (data.containsKey('encerrado_em')) {
      context.handle(
        _encerradoEmMeta,
        encerradoEm.isAcceptableOrUnknown(
          data['encerrado_em']!,
          _encerradoEmMeta,
        ),
      );
    }
    if (data.containsKey('encerrado_por')) {
      context.handle(
        _encerradoPorMeta,
        encerradoPor.isAcceptableOrUnknown(
          data['encerrado_por']!,
          _encerradoPorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClienteTemporadaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClienteTemporadaRow(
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
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      temporadaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temporada_id'],
      )!,
      ativadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ativado_em'],
      )!,
      encerradoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}encerrado_em'],
      ),
      encerradoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encerrado_por'],
      ),
    );
  }

  @override
  $ClienteTemporadasTable createAlias(String alias) {
    return $ClienteTemporadasTable(attachedDatabase, alias);
  }
}

class ClienteTemporadaRow extends DataClass
    implements Insertable<ClienteTemporadaRow> {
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
  final String clienteId;
  final String temporadaId;
  final DateTime ativadoEm;
  final DateTime? encerradoEm;
  final String? encerradoPor;
  const ClienteTemporadaRow({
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
    required this.clienteId,
    required this.temporadaId,
    required this.ativadoEm,
    this.encerradoEm,
    this.encerradoPor,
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
    map['cliente_id'] = Variable<String>(clienteId);
    map['temporada_id'] = Variable<String>(temporadaId);
    map['ativado_em'] = Variable<DateTime>(ativadoEm);
    if (!nullToAbsent || encerradoEm != null) {
      map['encerrado_em'] = Variable<DateTime>(encerradoEm);
    }
    if (!nullToAbsent || encerradoPor != null) {
      map['encerrado_por'] = Variable<String>(encerradoPor);
    }
    return map;
  }

  ClienteTemporadasCompanion toCompanion(bool nullToAbsent) {
    return ClienteTemporadasCompanion(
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
      clienteId: Value(clienteId),
      temporadaId: Value(temporadaId),
      ativadoEm: Value(ativadoEm),
      encerradoEm: encerradoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(encerradoEm),
      encerradoPor: encerradoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(encerradoPor),
    );
  }

  factory ClienteTemporadaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClienteTemporadaRow(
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
      clienteId: serializer.fromJson<String>(json['clienteId']),
      temporadaId: serializer.fromJson<String>(json['temporadaId']),
      ativadoEm: serializer.fromJson<DateTime>(json['ativadoEm']),
      encerradoEm: serializer.fromJson<DateTime?>(json['encerradoEm']),
      encerradoPor: serializer.fromJson<String?>(json['encerradoPor']),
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
      'clienteId': serializer.toJson<String>(clienteId),
      'temporadaId': serializer.toJson<String>(temporadaId),
      'ativadoEm': serializer.toJson<DateTime>(ativadoEm),
      'encerradoEm': serializer.toJson<DateTime?>(encerradoEm),
      'encerradoPor': serializer.toJson<String?>(encerradoPor),
    };
  }

  ClienteTemporadaRow copyWith({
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
    String? clienteId,
    String? temporadaId,
    DateTime? ativadoEm,
    Value<DateTime?> encerradoEm = const Value.absent(),
    Value<String?> encerradoPor = const Value.absent(),
  }) => ClienteTemporadaRow(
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
    clienteId: clienteId ?? this.clienteId,
    temporadaId: temporadaId ?? this.temporadaId,
    ativadoEm: ativadoEm ?? this.ativadoEm,
    encerradoEm: encerradoEm.present ? encerradoEm.value : this.encerradoEm,
    encerradoPor: encerradoPor.present ? encerradoPor.value : this.encerradoPor,
  );
  ClienteTemporadaRow copyWithCompanion(ClienteTemporadasCompanion data) {
    return ClienteTemporadaRow(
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
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      temporadaId: data.temporadaId.present
          ? data.temporadaId.value
          : this.temporadaId,
      ativadoEm: data.ativadoEm.present ? data.ativadoEm.value : this.ativadoEm,
      encerradoEm: data.encerradoEm.present
          ? data.encerradoEm.value
          : this.encerradoEm,
      encerradoPor: data.encerradoPor.present
          ? data.encerradoPor.value
          : this.encerradoPor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClienteTemporadaRow(')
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
          ..write('clienteId: $clienteId, ')
          ..write('temporadaId: $temporadaId, ')
          ..write('ativadoEm: $ativadoEm, ')
          ..write('encerradoEm: $encerradoEm, ')
          ..write('encerradoPor: $encerradoPor')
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
    clienteId,
    temporadaId,
    ativadoEm,
    encerradoEm,
    encerradoPor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClienteTemporadaRow &&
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
          other.clienteId == this.clienteId &&
          other.temporadaId == this.temporadaId &&
          other.ativadoEm == this.ativadoEm &&
          other.encerradoEm == this.encerradoEm &&
          other.encerradoPor == this.encerradoPor);
}

class ClienteTemporadasCompanion extends UpdateCompanion<ClienteTemporadaRow> {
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
  final Value<String> clienteId;
  final Value<String> temporadaId;
  final Value<DateTime> ativadoEm;
  final Value<DateTime?> encerradoEm;
  final Value<String?> encerradoPor;
  final Value<int> rowid;
  const ClienteTemporadasCompanion({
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
    this.clienteId = const Value.absent(),
    this.temporadaId = const Value.absent(),
    this.ativadoEm = const Value.absent(),
    this.encerradoEm = const Value.absent(),
    this.encerradoPor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClienteTemporadasCompanion.insert({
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
    required String clienteId,
    required String temporadaId,
    required DateTime ativadoEm,
    this.encerradoEm = const Value.absent(),
    this.encerradoPor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       clienteId = Value(clienteId),
       temporadaId = Value(temporadaId),
       ativadoEm = Value(ativadoEm);
  static Insertable<ClienteTemporadaRow> custom({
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
    Expression<String>? clienteId,
    Expression<String>? temporadaId,
    Expression<DateTime>? ativadoEm,
    Expression<DateTime>? encerradoEm,
    Expression<String>? encerradoPor,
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
      if (clienteId != null) 'cliente_id': clienteId,
      if (temporadaId != null) 'temporada_id': temporadaId,
      if (ativadoEm != null) 'ativado_em': ativadoEm,
      if (encerradoEm != null) 'encerrado_em': encerradoEm,
      if (encerradoPor != null) 'encerrado_por': encerradoPor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClienteTemporadasCompanion copyWith({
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
    Value<String>? clienteId,
    Value<String>? temporadaId,
    Value<DateTime>? ativadoEm,
    Value<DateTime?>? encerradoEm,
    Value<String?>? encerradoPor,
    Value<int>? rowid,
  }) {
    return ClienteTemporadasCompanion(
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
      clienteId: clienteId ?? this.clienteId,
      temporadaId: temporadaId ?? this.temporadaId,
      ativadoEm: ativadoEm ?? this.ativadoEm,
      encerradoEm: encerradoEm ?? this.encerradoEm,
      encerradoPor: encerradoPor ?? this.encerradoPor,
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
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (temporadaId.present) {
      map['temporada_id'] = Variable<String>(temporadaId.value);
    }
    if (ativadoEm.present) {
      map['ativado_em'] = Variable<DateTime>(ativadoEm.value);
    }
    if (encerradoEm.present) {
      map['encerrado_em'] = Variable<DateTime>(encerradoEm.value);
    }
    if (encerradoPor.present) {
      map['encerrado_por'] = Variable<String>(encerradoPor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClienteTemporadasCompanion(')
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
          ..write('clienteId: $clienteId, ')
          ..write('temporadaId: $temporadaId, ')
          ..write('ativadoEm: $ativadoEm, ')
          ..write('encerradoEm: $encerradoEm, ')
          ..write('encerradoPor: $encerradoPor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PiscinasTable extends Piscinas
    with TableInfo<$PiscinasTable, PiscinaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PiscinasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _enderecoIdMeta = const VerificationMeta(
    'enderecoId',
  );
  @override
  late final GeneratedColumn<String> enderecoId = GeneratedColumn<String>(
    'endereco_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES enderecos (id)',
    ),
  );
  static const VerificationMeta _identificacaoMeta = const VerificationMeta(
    'identificacao',
  );
  @override
  late final GeneratedColumn<String> identificacao = GeneratedColumn<String>(
    'identificacao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fabricanteMeta = const VerificationMeta(
    'fabricante',
  );
  @override
  late final GeneratedColumn<String> fabricante = GeneratedColumn<String>(
    'fabricante',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatoMeta = const VerificationMeta(
    'formato',
  );
  @override
  late final GeneratedColumn<String> formato = GeneratedColumn<String>(
    'formato',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comprimentoMeta = const VerificationMeta(
    'comprimento',
  );
  @override
  late final GeneratedColumn<double> comprimento = GeneratedColumn<double>(
    'comprimento',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _larguraMeta = const VerificationMeta(
    'largura',
  );
  @override
  late final GeneratedColumn<double> largura = GeneratedColumn<double>(
    'largura',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diametroMeta = const VerificationMeta(
    'diametro',
  );
  @override
  late final GeneratedColumn<double> diametro = GeneratedColumn<double>(
    'diametro',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _profundidadeMinimaMeta =
      const VerificationMeta('profundidadeMinima');
  @override
  late final GeneratedColumn<double> profundidadeMinima =
      GeneratedColumn<double>(
        'profundidade_minima',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _profundidadeMaximaMeta =
      const VerificationMeta('profundidadeMaxima');
  @override
  late final GeneratedColumn<double> profundidadeMaxima =
      GeneratedColumn<double>(
        'profundidade_maxima',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _profundidadeMediaMeta = const VerificationMeta(
    'profundidadeMedia',
  );
  @override
  late final GeneratedColumn<double> profundidadeMedia =
      GeneratedColumn<double>(
        'profundidade_media',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _profundidadeMediaManualMeta =
      const VerificationMeta('profundidadeMediaManual');
  @override
  late final GeneratedColumn<bool> profundidadeMediaManual =
      GeneratedColumn<bool>(
        'profundidade_media_manual',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("profundidade_media_manual" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _volumeM3Meta = const VerificationMeta(
    'volumeM3',
  );
  @override
  late final GeneratedColumn<double> volumeM3 = GeneratedColumn<double>(
    'volume_m3',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoriaCalculoMeta = const VerificationMeta(
    'memoriaCalculo',
  );
  @override
  late final GeneratedColumn<String> memoriaCalculo = GeneratedColumn<String>(
    'memoria_calculo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sistemaTratamentoMeta = const VerificationMeta(
    'sistemaTratamento',
  );
  @override
  late final GeneratedColumn<String> sistemaTratamento =
      GeneratedColumn<String>(
        'sistema_tratamento',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _revestimentoMeta = const VerificationMeta(
    'revestimento',
  );
  @override
  late final GeneratedColumn<String> revestimento = GeneratedColumn<String>(
    'revestimento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoAguaMeta = const VerificationMeta(
    'tipoAgua',
  );
  @override
  late final GeneratedColumn<String> tipoAgua = GeneratedColumn<String>(
    'tipo_agua',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filtragemMeta = const VerificationMeta(
    'filtragem',
  );
  @override
  late final GeneratedColumn<String> filtragem = GeneratedColumn<String>(
    'filtragem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cloracaoMeta = const VerificationMeta(
    'cloracao',
  );
  @override
  late final GeneratedColumn<String> cloracao = GeneratedColumn<String>(
    'cloracao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aquecimentoMeta = const VerificationMeta(
    'aquecimento',
  );
  @override
  late final GeneratedColumn<String> aquecimento = GeneratedColumn<String>(
    'aquecimento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hidromassagemMeta = const VerificationMeta(
    'hidromassagem',
  );
  @override
  late final GeneratedColumn<bool> hidromassagem = GeneratedColumn<bool>(
    'hidromassagem',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidromassagem" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cascataMeta = const VerificationMeta(
    'cascata',
  );
  @override
  late final GeneratedColumn<bool> cascata = GeneratedColumn<bool>(
    'cascata',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cascata" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _iluminacaoMeta = const VerificationMeta(
    'iluminacao',
  );
  @override
  late final GeneratedColumn<bool> iluminacao = GeneratedColumn<bool>(
    'iluminacao',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("iluminacao" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _geradorMeta = const VerificationMeta(
    'gerador',
  );
  @override
  late final GeneratedColumn<bool> gerador = GeneratedColumn<bool>(
    'gerador',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gerador" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _outrosAcessoriosMeta = const VerificationMeta(
    'outrosAcessorios',
  );
  @override
  late final GeneratedColumn<String> outrosAcessorios = GeneratedColumn<String>(
    'outros_acessorios',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motivoArquivamentoMeta =
      const VerificationMeta('motivoArquivamento');
  @override
  late final GeneratedColumn<String> motivoArquivamento =
      GeneratedColumn<String>(
        'motivo_arquivamento',
        aliasedName,
        true,
        type: DriftSqlType.string,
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
    clienteId,
    enderecoId,
    identificacao,
    tipo,
    fabricante,
    material,
    formato,
    comprimento,
    largura,
    diametro,
    profundidadeMinima,
    profundidadeMaxima,
    profundidadeMedia,
    profundidadeMediaManual,
    volumeM3,
    memoriaCalculo,
    sistemaTratamento,
    revestimento,
    tipoAgua,
    filtragem,
    cloracao,
    aquecimento,
    hidromassagem,
    cascata,
    iluminacao,
    gerador,
    outrosAcessorios,
    observacoes,
    motivoArquivamento,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'piscinas';
  @override
  VerificationContext validateIntegrity(
    Insertable<PiscinaRow> instance, {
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
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('endereco_id')) {
      context.handle(
        _enderecoIdMeta,
        enderecoId.isAcceptableOrUnknown(data['endereco_id']!, _enderecoIdMeta),
      );
    }
    if (data.containsKey('identificacao')) {
      context.handle(
        _identificacaoMeta,
        identificacao.isAcceptableOrUnknown(
          data['identificacao']!,
          _identificacaoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identificacaoMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    }
    if (data.containsKey('fabricante')) {
      context.handle(
        _fabricanteMeta,
        fabricante.isAcceptableOrUnknown(data['fabricante']!, _fabricanteMeta),
      );
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    }
    if (data.containsKey('formato')) {
      context.handle(
        _formatoMeta,
        formato.isAcceptableOrUnknown(data['formato']!, _formatoMeta),
      );
    } else if (isInserting) {
      context.missing(_formatoMeta);
    }
    if (data.containsKey('comprimento')) {
      context.handle(
        _comprimentoMeta,
        comprimento.isAcceptableOrUnknown(
          data['comprimento']!,
          _comprimentoMeta,
        ),
      );
    }
    if (data.containsKey('largura')) {
      context.handle(
        _larguraMeta,
        largura.isAcceptableOrUnknown(data['largura']!, _larguraMeta),
      );
    }
    if (data.containsKey('diametro')) {
      context.handle(
        _diametroMeta,
        diametro.isAcceptableOrUnknown(data['diametro']!, _diametroMeta),
      );
    }
    if (data.containsKey('profundidade_minima')) {
      context.handle(
        _profundidadeMinimaMeta,
        profundidadeMinima.isAcceptableOrUnknown(
          data['profundidade_minima']!,
          _profundidadeMinimaMeta,
        ),
      );
    }
    if (data.containsKey('profundidade_maxima')) {
      context.handle(
        _profundidadeMaximaMeta,
        profundidadeMaxima.isAcceptableOrUnknown(
          data['profundidade_maxima']!,
          _profundidadeMaximaMeta,
        ),
      );
    }
    if (data.containsKey('profundidade_media')) {
      context.handle(
        _profundidadeMediaMeta,
        profundidadeMedia.isAcceptableOrUnknown(
          data['profundidade_media']!,
          _profundidadeMediaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profundidadeMediaMeta);
    }
    if (data.containsKey('profundidade_media_manual')) {
      context.handle(
        _profundidadeMediaManualMeta,
        profundidadeMediaManual.isAcceptableOrUnknown(
          data['profundidade_media_manual']!,
          _profundidadeMediaManualMeta,
        ),
      );
    }
    if (data.containsKey('volume_m3')) {
      context.handle(
        _volumeM3Meta,
        volumeM3.isAcceptableOrUnknown(data['volume_m3']!, _volumeM3Meta),
      );
    } else if (isInserting) {
      context.missing(_volumeM3Meta);
    }
    if (data.containsKey('memoria_calculo')) {
      context.handle(
        _memoriaCalculoMeta,
        memoriaCalculo.isAcceptableOrUnknown(
          data['memoria_calculo']!,
          _memoriaCalculoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_memoriaCalculoMeta);
    }
    if (data.containsKey('sistema_tratamento')) {
      context.handle(
        _sistemaTratamentoMeta,
        sistemaTratamento.isAcceptableOrUnknown(
          data['sistema_tratamento']!,
          _sistemaTratamentoMeta,
        ),
      );
    }
    if (data.containsKey('revestimento')) {
      context.handle(
        _revestimentoMeta,
        revestimento.isAcceptableOrUnknown(
          data['revestimento']!,
          _revestimentoMeta,
        ),
      );
    }
    if (data.containsKey('tipo_agua')) {
      context.handle(
        _tipoAguaMeta,
        tipoAgua.isAcceptableOrUnknown(data['tipo_agua']!, _tipoAguaMeta),
      );
    }
    if (data.containsKey('filtragem')) {
      context.handle(
        _filtragemMeta,
        filtragem.isAcceptableOrUnknown(data['filtragem']!, _filtragemMeta),
      );
    }
    if (data.containsKey('cloracao')) {
      context.handle(
        _cloracaoMeta,
        cloracao.isAcceptableOrUnknown(data['cloracao']!, _cloracaoMeta),
      );
    }
    if (data.containsKey('aquecimento')) {
      context.handle(
        _aquecimentoMeta,
        aquecimento.isAcceptableOrUnknown(
          data['aquecimento']!,
          _aquecimentoMeta,
        ),
      );
    }
    if (data.containsKey('hidromassagem')) {
      context.handle(
        _hidromassagemMeta,
        hidromassagem.isAcceptableOrUnknown(
          data['hidromassagem']!,
          _hidromassagemMeta,
        ),
      );
    }
    if (data.containsKey('cascata')) {
      context.handle(
        _cascataMeta,
        cascata.isAcceptableOrUnknown(data['cascata']!, _cascataMeta),
      );
    }
    if (data.containsKey('iluminacao')) {
      context.handle(
        _iluminacaoMeta,
        iluminacao.isAcceptableOrUnknown(data['iluminacao']!, _iluminacaoMeta),
      );
    }
    if (data.containsKey('gerador')) {
      context.handle(
        _geradorMeta,
        gerador.isAcceptableOrUnknown(data['gerador']!, _geradorMeta),
      );
    }
    if (data.containsKey('outros_acessorios')) {
      context.handle(
        _outrosAcessoriosMeta,
        outrosAcessorios.isAcceptableOrUnknown(
          data['outros_acessorios']!,
          _outrosAcessoriosMeta,
        ),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('motivo_arquivamento')) {
      context.handle(
        _motivoArquivamentoMeta,
        motivoArquivamento.isAcceptableOrUnknown(
          data['motivo_arquivamento']!,
          _motivoArquivamentoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PiscinaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PiscinaRow(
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
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      enderecoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endereco_id'],
      ),
      identificacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identificacao'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      ),
      fabricante: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fabricante'],
      ),
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      ),
      formato: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formato'],
      )!,
      comprimento: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}comprimento'],
      ),
      largura: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}largura'],
      ),
      diametro: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}diametro'],
      ),
      profundidadeMinima: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}profundidade_minima'],
      ),
      profundidadeMaxima: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}profundidade_maxima'],
      ),
      profundidadeMedia: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}profundidade_media'],
      )!,
      profundidadeMediaManual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}profundidade_media_manual'],
      )!,
      volumeM3: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume_m3'],
      )!,
      memoriaCalculo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memoria_calculo'],
      )!,
      sistemaTratamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sistema_tratamento'],
      ),
      revestimento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revestimento'],
      ),
      tipoAgua: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_agua'],
      ),
      filtragem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filtragem'],
      ),
      cloracao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloracao'],
      ),
      aquecimento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aquecimento'],
      ),
      hidromassagem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidromassagem'],
      )!,
      cascata: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cascata'],
      )!,
      iluminacao: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}iluminacao'],
      )!,
      gerador: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gerador'],
      )!,
      outrosAcessorios: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outros_acessorios'],
      ),
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      motivoArquivamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_arquivamento'],
      ),
    );
  }

  @override
  $PiscinasTable createAlias(String alias) {
    return $PiscinasTable(attachedDatabase, alias);
  }
}

class PiscinaRow extends DataClass implements Insertable<PiscinaRow> {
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
  final String clienteId;

  /// Endereço onde fica a piscina, quando não é o endereço principal do
  /// cliente (ex.: casa de praia). Nulo = endereço principal.
  final String? enderecoId;

  /// Nome da piscina dentro do cliente (ex.: "Piscina principal").
  final String identificacao;
  final String? tipo;
  final String? fabricante;
  final String? material;

  /// `RETANGULAR`, `QUADRADA`, `CIRCULAR` ou `OVAL`.
  final String formato;

  /// Comprimento (na quadrada, o lado), em metros.
  final double? comprimento;
  final double? largura;
  final double? diametro;
  final double? profundidadeMinima;
  final double? profundidadeMaxima;

  /// Profundidade média usada no cálculo (calculada ou informada).
  final double profundidadeMedia;

  /// Verdadeiro quando a profundidade média foi informada manualmente.
  final bool profundidadeMediaManual;

  /// Volume calculado, em m³.
  final double volumeM3;

  /// Conta mostrada ao usuário para conferência.
  final String memoriaCalculo;
  final String? sistemaTratamento;
  final String? revestimento;
  final String? tipoAgua;
  final String? filtragem;
  final String? cloracao;
  final String? aquecimento;
  final bool hidromassagem;
  final bool cascata;
  final bool iluminacao;
  final bool gerador;
  final String? outrosAcessorios;
  final String? observacoes;

  /// Motivo informado ao desativar.
  final String? motivoArquivamento;
  const PiscinaRow({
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
    required this.clienteId,
    this.enderecoId,
    required this.identificacao,
    this.tipo,
    this.fabricante,
    this.material,
    required this.formato,
    this.comprimento,
    this.largura,
    this.diametro,
    this.profundidadeMinima,
    this.profundidadeMaxima,
    required this.profundidadeMedia,
    required this.profundidadeMediaManual,
    required this.volumeM3,
    required this.memoriaCalculo,
    this.sistemaTratamento,
    this.revestimento,
    this.tipoAgua,
    this.filtragem,
    this.cloracao,
    this.aquecimento,
    required this.hidromassagem,
    required this.cascata,
    required this.iluminacao,
    required this.gerador,
    this.outrosAcessorios,
    this.observacoes,
    this.motivoArquivamento,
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
    map['cliente_id'] = Variable<String>(clienteId);
    if (!nullToAbsent || enderecoId != null) {
      map['endereco_id'] = Variable<String>(enderecoId);
    }
    map['identificacao'] = Variable<String>(identificacao);
    if (!nullToAbsent || tipo != null) {
      map['tipo'] = Variable<String>(tipo);
    }
    if (!nullToAbsent || fabricante != null) {
      map['fabricante'] = Variable<String>(fabricante);
    }
    if (!nullToAbsent || material != null) {
      map['material'] = Variable<String>(material);
    }
    map['formato'] = Variable<String>(formato);
    if (!nullToAbsent || comprimento != null) {
      map['comprimento'] = Variable<double>(comprimento);
    }
    if (!nullToAbsent || largura != null) {
      map['largura'] = Variable<double>(largura);
    }
    if (!nullToAbsent || diametro != null) {
      map['diametro'] = Variable<double>(diametro);
    }
    if (!nullToAbsent || profundidadeMinima != null) {
      map['profundidade_minima'] = Variable<double>(profundidadeMinima);
    }
    if (!nullToAbsent || profundidadeMaxima != null) {
      map['profundidade_maxima'] = Variable<double>(profundidadeMaxima);
    }
    map['profundidade_media'] = Variable<double>(profundidadeMedia);
    map['profundidade_media_manual'] = Variable<bool>(profundidadeMediaManual);
    map['volume_m3'] = Variable<double>(volumeM3);
    map['memoria_calculo'] = Variable<String>(memoriaCalculo);
    if (!nullToAbsent || sistemaTratamento != null) {
      map['sistema_tratamento'] = Variable<String>(sistemaTratamento);
    }
    if (!nullToAbsent || revestimento != null) {
      map['revestimento'] = Variable<String>(revestimento);
    }
    if (!nullToAbsent || tipoAgua != null) {
      map['tipo_agua'] = Variable<String>(tipoAgua);
    }
    if (!nullToAbsent || filtragem != null) {
      map['filtragem'] = Variable<String>(filtragem);
    }
    if (!nullToAbsent || cloracao != null) {
      map['cloracao'] = Variable<String>(cloracao);
    }
    if (!nullToAbsent || aquecimento != null) {
      map['aquecimento'] = Variable<String>(aquecimento);
    }
    map['hidromassagem'] = Variable<bool>(hidromassagem);
    map['cascata'] = Variable<bool>(cascata);
    map['iluminacao'] = Variable<bool>(iluminacao);
    map['gerador'] = Variable<bool>(gerador);
    if (!nullToAbsent || outrosAcessorios != null) {
      map['outros_acessorios'] = Variable<String>(outrosAcessorios);
    }
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    if (!nullToAbsent || motivoArquivamento != null) {
      map['motivo_arquivamento'] = Variable<String>(motivoArquivamento);
    }
    return map;
  }

  PiscinasCompanion toCompanion(bool nullToAbsent) {
    return PiscinasCompanion(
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
      clienteId: Value(clienteId),
      enderecoId: enderecoId == null && nullToAbsent
          ? const Value.absent()
          : Value(enderecoId),
      identificacao: Value(identificacao),
      tipo: tipo == null && nullToAbsent ? const Value.absent() : Value(tipo),
      fabricante: fabricante == null && nullToAbsent
          ? const Value.absent()
          : Value(fabricante),
      material: material == null && nullToAbsent
          ? const Value.absent()
          : Value(material),
      formato: Value(formato),
      comprimento: comprimento == null && nullToAbsent
          ? const Value.absent()
          : Value(comprimento),
      largura: largura == null && nullToAbsent
          ? const Value.absent()
          : Value(largura),
      diametro: diametro == null && nullToAbsent
          ? const Value.absent()
          : Value(diametro),
      profundidadeMinima: profundidadeMinima == null && nullToAbsent
          ? const Value.absent()
          : Value(profundidadeMinima),
      profundidadeMaxima: profundidadeMaxima == null && nullToAbsent
          ? const Value.absent()
          : Value(profundidadeMaxima),
      profundidadeMedia: Value(profundidadeMedia),
      profundidadeMediaManual: Value(profundidadeMediaManual),
      volumeM3: Value(volumeM3),
      memoriaCalculo: Value(memoriaCalculo),
      sistemaTratamento: sistemaTratamento == null && nullToAbsent
          ? const Value.absent()
          : Value(sistemaTratamento),
      revestimento: revestimento == null && nullToAbsent
          ? const Value.absent()
          : Value(revestimento),
      tipoAgua: tipoAgua == null && nullToAbsent
          ? const Value.absent()
          : Value(tipoAgua),
      filtragem: filtragem == null && nullToAbsent
          ? const Value.absent()
          : Value(filtragem),
      cloracao: cloracao == null && nullToAbsent
          ? const Value.absent()
          : Value(cloracao),
      aquecimento: aquecimento == null && nullToAbsent
          ? const Value.absent()
          : Value(aquecimento),
      hidromassagem: Value(hidromassagem),
      cascata: Value(cascata),
      iluminacao: Value(iluminacao),
      gerador: Value(gerador),
      outrosAcessorios: outrosAcessorios == null && nullToAbsent
          ? const Value.absent()
          : Value(outrosAcessorios),
      observacoes: observacoes == null && nullToAbsent
          ? const Value.absent()
          : Value(observacoes),
      motivoArquivamento: motivoArquivamento == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoArquivamento),
    );
  }

  factory PiscinaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PiscinaRow(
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
      clienteId: serializer.fromJson<String>(json['clienteId']),
      enderecoId: serializer.fromJson<String?>(json['enderecoId']),
      identificacao: serializer.fromJson<String>(json['identificacao']),
      tipo: serializer.fromJson<String?>(json['tipo']),
      fabricante: serializer.fromJson<String?>(json['fabricante']),
      material: serializer.fromJson<String?>(json['material']),
      formato: serializer.fromJson<String>(json['formato']),
      comprimento: serializer.fromJson<double?>(json['comprimento']),
      largura: serializer.fromJson<double?>(json['largura']),
      diametro: serializer.fromJson<double?>(json['diametro']),
      profundidadeMinima: serializer.fromJson<double?>(
        json['profundidadeMinima'],
      ),
      profundidadeMaxima: serializer.fromJson<double?>(
        json['profundidadeMaxima'],
      ),
      profundidadeMedia: serializer.fromJson<double>(json['profundidadeMedia']),
      profundidadeMediaManual: serializer.fromJson<bool>(
        json['profundidadeMediaManual'],
      ),
      volumeM3: serializer.fromJson<double>(json['volumeM3']),
      memoriaCalculo: serializer.fromJson<String>(json['memoriaCalculo']),
      sistemaTratamento: serializer.fromJson<String?>(
        json['sistemaTratamento'],
      ),
      revestimento: serializer.fromJson<String?>(json['revestimento']),
      tipoAgua: serializer.fromJson<String?>(json['tipoAgua']),
      filtragem: serializer.fromJson<String?>(json['filtragem']),
      cloracao: serializer.fromJson<String?>(json['cloracao']),
      aquecimento: serializer.fromJson<String?>(json['aquecimento']),
      hidromassagem: serializer.fromJson<bool>(json['hidromassagem']),
      cascata: serializer.fromJson<bool>(json['cascata']),
      iluminacao: serializer.fromJson<bool>(json['iluminacao']),
      gerador: serializer.fromJson<bool>(json['gerador']),
      outrosAcessorios: serializer.fromJson<String?>(json['outrosAcessorios']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      motivoArquivamento: serializer.fromJson<String?>(
        json['motivoArquivamento'],
      ),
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
      'clienteId': serializer.toJson<String>(clienteId),
      'enderecoId': serializer.toJson<String?>(enderecoId),
      'identificacao': serializer.toJson<String>(identificacao),
      'tipo': serializer.toJson<String?>(tipo),
      'fabricante': serializer.toJson<String?>(fabricante),
      'material': serializer.toJson<String?>(material),
      'formato': serializer.toJson<String>(formato),
      'comprimento': serializer.toJson<double?>(comprimento),
      'largura': serializer.toJson<double?>(largura),
      'diametro': serializer.toJson<double?>(diametro),
      'profundidadeMinima': serializer.toJson<double?>(profundidadeMinima),
      'profundidadeMaxima': serializer.toJson<double?>(profundidadeMaxima),
      'profundidadeMedia': serializer.toJson<double>(profundidadeMedia),
      'profundidadeMediaManual': serializer.toJson<bool>(
        profundidadeMediaManual,
      ),
      'volumeM3': serializer.toJson<double>(volumeM3),
      'memoriaCalculo': serializer.toJson<String>(memoriaCalculo),
      'sistemaTratamento': serializer.toJson<String?>(sistemaTratamento),
      'revestimento': serializer.toJson<String?>(revestimento),
      'tipoAgua': serializer.toJson<String?>(tipoAgua),
      'filtragem': serializer.toJson<String?>(filtragem),
      'cloracao': serializer.toJson<String?>(cloracao),
      'aquecimento': serializer.toJson<String?>(aquecimento),
      'hidromassagem': serializer.toJson<bool>(hidromassagem),
      'cascata': serializer.toJson<bool>(cascata),
      'iluminacao': serializer.toJson<bool>(iluminacao),
      'gerador': serializer.toJson<bool>(gerador),
      'outrosAcessorios': serializer.toJson<String?>(outrosAcessorios),
      'observacoes': serializer.toJson<String?>(observacoes),
      'motivoArquivamento': serializer.toJson<String?>(motivoArquivamento),
    };
  }

  PiscinaRow copyWith({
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
    String? clienteId,
    Value<String?> enderecoId = const Value.absent(),
    String? identificacao,
    Value<String?> tipo = const Value.absent(),
    Value<String?> fabricante = const Value.absent(),
    Value<String?> material = const Value.absent(),
    String? formato,
    Value<double?> comprimento = const Value.absent(),
    Value<double?> largura = const Value.absent(),
    Value<double?> diametro = const Value.absent(),
    Value<double?> profundidadeMinima = const Value.absent(),
    Value<double?> profundidadeMaxima = const Value.absent(),
    double? profundidadeMedia,
    bool? profundidadeMediaManual,
    double? volumeM3,
    String? memoriaCalculo,
    Value<String?> sistemaTratamento = const Value.absent(),
    Value<String?> revestimento = const Value.absent(),
    Value<String?> tipoAgua = const Value.absent(),
    Value<String?> filtragem = const Value.absent(),
    Value<String?> cloracao = const Value.absent(),
    Value<String?> aquecimento = const Value.absent(),
    bool? hidromassagem,
    bool? cascata,
    bool? iluminacao,
    bool? gerador,
    Value<String?> outrosAcessorios = const Value.absent(),
    Value<String?> observacoes = const Value.absent(),
    Value<String?> motivoArquivamento = const Value.absent(),
  }) => PiscinaRow(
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
    clienteId: clienteId ?? this.clienteId,
    enderecoId: enderecoId.present ? enderecoId.value : this.enderecoId,
    identificacao: identificacao ?? this.identificacao,
    tipo: tipo.present ? tipo.value : this.tipo,
    fabricante: fabricante.present ? fabricante.value : this.fabricante,
    material: material.present ? material.value : this.material,
    formato: formato ?? this.formato,
    comprimento: comprimento.present ? comprimento.value : this.comprimento,
    largura: largura.present ? largura.value : this.largura,
    diametro: diametro.present ? diametro.value : this.diametro,
    profundidadeMinima: profundidadeMinima.present
        ? profundidadeMinima.value
        : this.profundidadeMinima,
    profundidadeMaxima: profundidadeMaxima.present
        ? profundidadeMaxima.value
        : this.profundidadeMaxima,
    profundidadeMedia: profundidadeMedia ?? this.profundidadeMedia,
    profundidadeMediaManual:
        profundidadeMediaManual ?? this.profundidadeMediaManual,
    volumeM3: volumeM3 ?? this.volumeM3,
    memoriaCalculo: memoriaCalculo ?? this.memoriaCalculo,
    sistemaTratamento: sistemaTratamento.present
        ? sistemaTratamento.value
        : this.sistemaTratamento,
    revestimento: revestimento.present ? revestimento.value : this.revestimento,
    tipoAgua: tipoAgua.present ? tipoAgua.value : this.tipoAgua,
    filtragem: filtragem.present ? filtragem.value : this.filtragem,
    cloracao: cloracao.present ? cloracao.value : this.cloracao,
    aquecimento: aquecimento.present ? aquecimento.value : this.aquecimento,
    hidromassagem: hidromassagem ?? this.hidromassagem,
    cascata: cascata ?? this.cascata,
    iluminacao: iluminacao ?? this.iluminacao,
    gerador: gerador ?? this.gerador,
    outrosAcessorios: outrosAcessorios.present
        ? outrosAcessorios.value
        : this.outrosAcessorios,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    motivoArquivamento: motivoArquivamento.present
        ? motivoArquivamento.value
        : this.motivoArquivamento,
  );
  PiscinaRow copyWithCompanion(PiscinasCompanion data) {
    return PiscinaRow(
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
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      enderecoId: data.enderecoId.present
          ? data.enderecoId.value
          : this.enderecoId,
      identificacao: data.identificacao.present
          ? data.identificacao.value
          : this.identificacao,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      fabricante: data.fabricante.present
          ? data.fabricante.value
          : this.fabricante,
      material: data.material.present ? data.material.value : this.material,
      formato: data.formato.present ? data.formato.value : this.formato,
      comprimento: data.comprimento.present
          ? data.comprimento.value
          : this.comprimento,
      largura: data.largura.present ? data.largura.value : this.largura,
      diametro: data.diametro.present ? data.diametro.value : this.diametro,
      profundidadeMinima: data.profundidadeMinima.present
          ? data.profundidadeMinima.value
          : this.profundidadeMinima,
      profundidadeMaxima: data.profundidadeMaxima.present
          ? data.profundidadeMaxima.value
          : this.profundidadeMaxima,
      profundidadeMedia: data.profundidadeMedia.present
          ? data.profundidadeMedia.value
          : this.profundidadeMedia,
      profundidadeMediaManual: data.profundidadeMediaManual.present
          ? data.profundidadeMediaManual.value
          : this.profundidadeMediaManual,
      volumeM3: data.volumeM3.present ? data.volumeM3.value : this.volumeM3,
      memoriaCalculo: data.memoriaCalculo.present
          ? data.memoriaCalculo.value
          : this.memoriaCalculo,
      sistemaTratamento: data.sistemaTratamento.present
          ? data.sistemaTratamento.value
          : this.sistemaTratamento,
      revestimento: data.revestimento.present
          ? data.revestimento.value
          : this.revestimento,
      tipoAgua: data.tipoAgua.present ? data.tipoAgua.value : this.tipoAgua,
      filtragem: data.filtragem.present ? data.filtragem.value : this.filtragem,
      cloracao: data.cloracao.present ? data.cloracao.value : this.cloracao,
      aquecimento: data.aquecimento.present
          ? data.aquecimento.value
          : this.aquecimento,
      hidromassagem: data.hidromassagem.present
          ? data.hidromassagem.value
          : this.hidromassagem,
      cascata: data.cascata.present ? data.cascata.value : this.cascata,
      iluminacao: data.iluminacao.present
          ? data.iluminacao.value
          : this.iluminacao,
      gerador: data.gerador.present ? data.gerador.value : this.gerador,
      outrosAcessorios: data.outrosAcessorios.present
          ? data.outrosAcessorios.value
          : this.outrosAcessorios,
      observacoes: data.observacoes.present
          ? data.observacoes.value
          : this.observacoes,
      motivoArquivamento: data.motivoArquivamento.present
          ? data.motivoArquivamento.value
          : this.motivoArquivamento,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PiscinaRow(')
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
          ..write('clienteId: $clienteId, ')
          ..write('enderecoId: $enderecoId, ')
          ..write('identificacao: $identificacao, ')
          ..write('tipo: $tipo, ')
          ..write('fabricante: $fabricante, ')
          ..write('material: $material, ')
          ..write('formato: $formato, ')
          ..write('comprimento: $comprimento, ')
          ..write('largura: $largura, ')
          ..write('diametro: $diametro, ')
          ..write('profundidadeMinima: $profundidadeMinima, ')
          ..write('profundidadeMaxima: $profundidadeMaxima, ')
          ..write('profundidadeMedia: $profundidadeMedia, ')
          ..write('profundidadeMediaManual: $profundidadeMediaManual, ')
          ..write('volumeM3: $volumeM3, ')
          ..write('memoriaCalculo: $memoriaCalculo, ')
          ..write('sistemaTratamento: $sistemaTratamento, ')
          ..write('revestimento: $revestimento, ')
          ..write('tipoAgua: $tipoAgua, ')
          ..write('filtragem: $filtragem, ')
          ..write('cloracao: $cloracao, ')
          ..write('aquecimento: $aquecimento, ')
          ..write('hidromassagem: $hidromassagem, ')
          ..write('cascata: $cascata, ')
          ..write('iluminacao: $iluminacao, ')
          ..write('gerador: $gerador, ')
          ..write('outrosAcessorios: $outrosAcessorios, ')
          ..write('observacoes: $observacoes, ')
          ..write('motivoArquivamento: $motivoArquivamento')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    clienteId,
    enderecoId,
    identificacao,
    tipo,
    fabricante,
    material,
    formato,
    comprimento,
    largura,
    diametro,
    profundidadeMinima,
    profundidadeMaxima,
    profundidadeMedia,
    profundidadeMediaManual,
    volumeM3,
    memoriaCalculo,
    sistemaTratamento,
    revestimento,
    tipoAgua,
    filtragem,
    cloracao,
    aquecimento,
    hidromassagem,
    cascata,
    iluminacao,
    gerador,
    outrosAcessorios,
    observacoes,
    motivoArquivamento,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PiscinaRow &&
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
          other.clienteId == this.clienteId &&
          other.enderecoId == this.enderecoId &&
          other.identificacao == this.identificacao &&
          other.tipo == this.tipo &&
          other.fabricante == this.fabricante &&
          other.material == this.material &&
          other.formato == this.formato &&
          other.comprimento == this.comprimento &&
          other.largura == this.largura &&
          other.diametro == this.diametro &&
          other.profundidadeMinima == this.profundidadeMinima &&
          other.profundidadeMaxima == this.profundidadeMaxima &&
          other.profundidadeMedia == this.profundidadeMedia &&
          other.profundidadeMediaManual == this.profundidadeMediaManual &&
          other.volumeM3 == this.volumeM3 &&
          other.memoriaCalculo == this.memoriaCalculo &&
          other.sistemaTratamento == this.sistemaTratamento &&
          other.revestimento == this.revestimento &&
          other.tipoAgua == this.tipoAgua &&
          other.filtragem == this.filtragem &&
          other.cloracao == this.cloracao &&
          other.aquecimento == this.aquecimento &&
          other.hidromassagem == this.hidromassagem &&
          other.cascata == this.cascata &&
          other.iluminacao == this.iluminacao &&
          other.gerador == this.gerador &&
          other.outrosAcessorios == this.outrosAcessorios &&
          other.observacoes == this.observacoes &&
          other.motivoArquivamento == this.motivoArquivamento);
}

class PiscinasCompanion extends UpdateCompanion<PiscinaRow> {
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
  final Value<String> clienteId;
  final Value<String?> enderecoId;
  final Value<String> identificacao;
  final Value<String?> tipo;
  final Value<String?> fabricante;
  final Value<String?> material;
  final Value<String> formato;
  final Value<double?> comprimento;
  final Value<double?> largura;
  final Value<double?> diametro;
  final Value<double?> profundidadeMinima;
  final Value<double?> profundidadeMaxima;
  final Value<double> profundidadeMedia;
  final Value<bool> profundidadeMediaManual;
  final Value<double> volumeM3;
  final Value<String> memoriaCalculo;
  final Value<String?> sistemaTratamento;
  final Value<String?> revestimento;
  final Value<String?> tipoAgua;
  final Value<String?> filtragem;
  final Value<String?> cloracao;
  final Value<String?> aquecimento;
  final Value<bool> hidromassagem;
  final Value<bool> cascata;
  final Value<bool> iluminacao;
  final Value<bool> gerador;
  final Value<String?> outrosAcessorios;
  final Value<String?> observacoes;
  final Value<String?> motivoArquivamento;
  final Value<int> rowid;
  const PiscinasCompanion({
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
    this.clienteId = const Value.absent(),
    this.enderecoId = const Value.absent(),
    this.identificacao = const Value.absent(),
    this.tipo = const Value.absent(),
    this.fabricante = const Value.absent(),
    this.material = const Value.absent(),
    this.formato = const Value.absent(),
    this.comprimento = const Value.absent(),
    this.largura = const Value.absent(),
    this.diametro = const Value.absent(),
    this.profundidadeMinima = const Value.absent(),
    this.profundidadeMaxima = const Value.absent(),
    this.profundidadeMedia = const Value.absent(),
    this.profundidadeMediaManual = const Value.absent(),
    this.volumeM3 = const Value.absent(),
    this.memoriaCalculo = const Value.absent(),
    this.sistemaTratamento = const Value.absent(),
    this.revestimento = const Value.absent(),
    this.tipoAgua = const Value.absent(),
    this.filtragem = const Value.absent(),
    this.cloracao = const Value.absent(),
    this.aquecimento = const Value.absent(),
    this.hidromassagem = const Value.absent(),
    this.cascata = const Value.absent(),
    this.iluminacao = const Value.absent(),
    this.gerador = const Value.absent(),
    this.outrosAcessorios = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.motivoArquivamento = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PiscinasCompanion.insert({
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
    required String clienteId,
    this.enderecoId = const Value.absent(),
    required String identificacao,
    this.tipo = const Value.absent(),
    this.fabricante = const Value.absent(),
    this.material = const Value.absent(),
    required String formato,
    this.comprimento = const Value.absent(),
    this.largura = const Value.absent(),
    this.diametro = const Value.absent(),
    this.profundidadeMinima = const Value.absent(),
    this.profundidadeMaxima = const Value.absent(),
    required double profundidadeMedia,
    this.profundidadeMediaManual = const Value.absent(),
    required double volumeM3,
    required String memoriaCalculo,
    this.sistemaTratamento = const Value.absent(),
    this.revestimento = const Value.absent(),
    this.tipoAgua = const Value.absent(),
    this.filtragem = const Value.absent(),
    this.cloracao = const Value.absent(),
    this.aquecimento = const Value.absent(),
    this.hidromassagem = const Value.absent(),
    this.cascata = const Value.absent(),
    this.iluminacao = const Value.absent(),
    this.gerador = const Value.absent(),
    this.outrosAcessorios = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.motivoArquivamento = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       clienteId = Value(clienteId),
       identificacao = Value(identificacao),
       formato = Value(formato),
       profundidadeMedia = Value(profundidadeMedia),
       volumeM3 = Value(volumeM3),
       memoriaCalculo = Value(memoriaCalculo);
  static Insertable<PiscinaRow> custom({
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
    Expression<String>? clienteId,
    Expression<String>? enderecoId,
    Expression<String>? identificacao,
    Expression<String>? tipo,
    Expression<String>? fabricante,
    Expression<String>? material,
    Expression<String>? formato,
    Expression<double>? comprimento,
    Expression<double>? largura,
    Expression<double>? diametro,
    Expression<double>? profundidadeMinima,
    Expression<double>? profundidadeMaxima,
    Expression<double>? profundidadeMedia,
    Expression<bool>? profundidadeMediaManual,
    Expression<double>? volumeM3,
    Expression<String>? memoriaCalculo,
    Expression<String>? sistemaTratamento,
    Expression<String>? revestimento,
    Expression<String>? tipoAgua,
    Expression<String>? filtragem,
    Expression<String>? cloracao,
    Expression<String>? aquecimento,
    Expression<bool>? hidromassagem,
    Expression<bool>? cascata,
    Expression<bool>? iluminacao,
    Expression<bool>? gerador,
    Expression<String>? outrosAcessorios,
    Expression<String>? observacoes,
    Expression<String>? motivoArquivamento,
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
      if (clienteId != null) 'cliente_id': clienteId,
      if (enderecoId != null) 'endereco_id': enderecoId,
      if (identificacao != null) 'identificacao': identificacao,
      if (tipo != null) 'tipo': tipo,
      if (fabricante != null) 'fabricante': fabricante,
      if (material != null) 'material': material,
      if (formato != null) 'formato': formato,
      if (comprimento != null) 'comprimento': comprimento,
      if (largura != null) 'largura': largura,
      if (diametro != null) 'diametro': diametro,
      if (profundidadeMinima != null) 'profundidade_minima': profundidadeMinima,
      if (profundidadeMaxima != null) 'profundidade_maxima': profundidadeMaxima,
      if (profundidadeMedia != null) 'profundidade_media': profundidadeMedia,
      if (profundidadeMediaManual != null)
        'profundidade_media_manual': profundidadeMediaManual,
      if (volumeM3 != null) 'volume_m3': volumeM3,
      if (memoriaCalculo != null) 'memoria_calculo': memoriaCalculo,
      if (sistemaTratamento != null) 'sistema_tratamento': sistemaTratamento,
      if (revestimento != null) 'revestimento': revestimento,
      if (tipoAgua != null) 'tipo_agua': tipoAgua,
      if (filtragem != null) 'filtragem': filtragem,
      if (cloracao != null) 'cloracao': cloracao,
      if (aquecimento != null) 'aquecimento': aquecimento,
      if (hidromassagem != null) 'hidromassagem': hidromassagem,
      if (cascata != null) 'cascata': cascata,
      if (iluminacao != null) 'iluminacao': iluminacao,
      if (gerador != null) 'gerador': gerador,
      if (outrosAcessorios != null) 'outros_acessorios': outrosAcessorios,
      if (observacoes != null) 'observacoes': observacoes,
      if (motivoArquivamento != null) 'motivo_arquivamento': motivoArquivamento,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PiscinasCompanion copyWith({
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
    Value<String>? clienteId,
    Value<String?>? enderecoId,
    Value<String>? identificacao,
    Value<String?>? tipo,
    Value<String?>? fabricante,
    Value<String?>? material,
    Value<String>? formato,
    Value<double?>? comprimento,
    Value<double?>? largura,
    Value<double?>? diametro,
    Value<double?>? profundidadeMinima,
    Value<double?>? profundidadeMaxima,
    Value<double>? profundidadeMedia,
    Value<bool>? profundidadeMediaManual,
    Value<double>? volumeM3,
    Value<String>? memoriaCalculo,
    Value<String?>? sistemaTratamento,
    Value<String?>? revestimento,
    Value<String?>? tipoAgua,
    Value<String?>? filtragem,
    Value<String?>? cloracao,
    Value<String?>? aquecimento,
    Value<bool>? hidromassagem,
    Value<bool>? cascata,
    Value<bool>? iluminacao,
    Value<bool>? gerador,
    Value<String?>? outrosAcessorios,
    Value<String?>? observacoes,
    Value<String?>? motivoArquivamento,
    Value<int>? rowid,
  }) {
    return PiscinasCompanion(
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
      clienteId: clienteId ?? this.clienteId,
      enderecoId: enderecoId ?? this.enderecoId,
      identificacao: identificacao ?? this.identificacao,
      tipo: tipo ?? this.tipo,
      fabricante: fabricante ?? this.fabricante,
      material: material ?? this.material,
      formato: formato ?? this.formato,
      comprimento: comprimento ?? this.comprimento,
      largura: largura ?? this.largura,
      diametro: diametro ?? this.diametro,
      profundidadeMinima: profundidadeMinima ?? this.profundidadeMinima,
      profundidadeMaxima: profundidadeMaxima ?? this.profundidadeMaxima,
      profundidadeMedia: profundidadeMedia ?? this.profundidadeMedia,
      profundidadeMediaManual:
          profundidadeMediaManual ?? this.profundidadeMediaManual,
      volumeM3: volumeM3 ?? this.volumeM3,
      memoriaCalculo: memoriaCalculo ?? this.memoriaCalculo,
      sistemaTratamento: sistemaTratamento ?? this.sistemaTratamento,
      revestimento: revestimento ?? this.revestimento,
      tipoAgua: tipoAgua ?? this.tipoAgua,
      filtragem: filtragem ?? this.filtragem,
      cloracao: cloracao ?? this.cloracao,
      aquecimento: aquecimento ?? this.aquecimento,
      hidromassagem: hidromassagem ?? this.hidromassagem,
      cascata: cascata ?? this.cascata,
      iluminacao: iluminacao ?? this.iluminacao,
      gerador: gerador ?? this.gerador,
      outrosAcessorios: outrosAcessorios ?? this.outrosAcessorios,
      observacoes: observacoes ?? this.observacoes,
      motivoArquivamento: motivoArquivamento ?? this.motivoArquivamento,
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
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (enderecoId.present) {
      map['endereco_id'] = Variable<String>(enderecoId.value);
    }
    if (identificacao.present) {
      map['identificacao'] = Variable<String>(identificacao.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (fabricante.present) {
      map['fabricante'] = Variable<String>(fabricante.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    if (formato.present) {
      map['formato'] = Variable<String>(formato.value);
    }
    if (comprimento.present) {
      map['comprimento'] = Variable<double>(comprimento.value);
    }
    if (largura.present) {
      map['largura'] = Variable<double>(largura.value);
    }
    if (diametro.present) {
      map['diametro'] = Variable<double>(diametro.value);
    }
    if (profundidadeMinima.present) {
      map['profundidade_minima'] = Variable<double>(profundidadeMinima.value);
    }
    if (profundidadeMaxima.present) {
      map['profundidade_maxima'] = Variable<double>(profundidadeMaxima.value);
    }
    if (profundidadeMedia.present) {
      map['profundidade_media'] = Variable<double>(profundidadeMedia.value);
    }
    if (profundidadeMediaManual.present) {
      map['profundidade_media_manual'] = Variable<bool>(
        profundidadeMediaManual.value,
      );
    }
    if (volumeM3.present) {
      map['volume_m3'] = Variable<double>(volumeM3.value);
    }
    if (memoriaCalculo.present) {
      map['memoria_calculo'] = Variable<String>(memoriaCalculo.value);
    }
    if (sistemaTratamento.present) {
      map['sistema_tratamento'] = Variable<String>(sistemaTratamento.value);
    }
    if (revestimento.present) {
      map['revestimento'] = Variable<String>(revestimento.value);
    }
    if (tipoAgua.present) {
      map['tipo_agua'] = Variable<String>(tipoAgua.value);
    }
    if (filtragem.present) {
      map['filtragem'] = Variable<String>(filtragem.value);
    }
    if (cloracao.present) {
      map['cloracao'] = Variable<String>(cloracao.value);
    }
    if (aquecimento.present) {
      map['aquecimento'] = Variable<String>(aquecimento.value);
    }
    if (hidromassagem.present) {
      map['hidromassagem'] = Variable<bool>(hidromassagem.value);
    }
    if (cascata.present) {
      map['cascata'] = Variable<bool>(cascata.value);
    }
    if (iluminacao.present) {
      map['iluminacao'] = Variable<bool>(iluminacao.value);
    }
    if (gerador.present) {
      map['gerador'] = Variable<bool>(gerador.value);
    }
    if (outrosAcessorios.present) {
      map['outros_acessorios'] = Variable<String>(outrosAcessorios.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (motivoArquivamento.present) {
      map['motivo_arquivamento'] = Variable<String>(motivoArquivamento.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PiscinasCompanion(')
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
          ..write('clienteId: $clienteId, ')
          ..write('enderecoId: $enderecoId, ')
          ..write('identificacao: $identificacao, ')
          ..write('tipo: $tipo, ')
          ..write('fabricante: $fabricante, ')
          ..write('material: $material, ')
          ..write('formato: $formato, ')
          ..write('comprimento: $comprimento, ')
          ..write('largura: $largura, ')
          ..write('diametro: $diametro, ')
          ..write('profundidadeMinima: $profundidadeMinima, ')
          ..write('profundidadeMaxima: $profundidadeMaxima, ')
          ..write('profundidadeMedia: $profundidadeMedia, ')
          ..write('profundidadeMediaManual: $profundidadeMediaManual, ')
          ..write('volumeM3: $volumeM3, ')
          ..write('memoriaCalculo: $memoriaCalculo, ')
          ..write('sistemaTratamento: $sistemaTratamento, ')
          ..write('revestimento: $revestimento, ')
          ..write('tipoAgua: $tipoAgua, ')
          ..write('filtragem: $filtragem, ')
          ..write('cloracao: $cloracao, ')
          ..write('aquecimento: $aquecimento, ')
          ..write('hidromassagem: $hidromassagem, ')
          ..write('cascata: $cascata, ')
          ..write('iluminacao: $iluminacao, ')
          ..write('gerador: $gerador, ')
          ..write('outrosAcessorios: $outrosAcessorios, ')
          ..write('observacoes: $observacoes, ')
          ..write('motivoArquivamento: $motivoArquivamento, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasEquipamentoTable extends CategoriasEquipamento
    with TableInfo<$CategoriasEquipamentoTable, CategoriaEquipamentoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasEquipamentoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _grupoMeta = const VerificationMeta('grupo');
  @override
  late final GeneratedColumn<String> grupo = GeneratedColumn<String>(
    'grupo',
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _padraoMeta = const VerificationMeta('padrao');
  @override
  late final GeneratedColumn<bool> padrao = GeneratedColumn<bool>(
    'padrao',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("padrao" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    grupo,
    nome,
    padrao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias_equipamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoriaEquipamentoRow> instance, {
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
    if (data.containsKey('grupo')) {
      context.handle(
        _grupoMeta,
        grupo.isAcceptableOrUnknown(data['grupo']!, _grupoMeta),
      );
    } else if (isInserting) {
      context.missing(_grupoMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('padrao')) {
      context.handle(
        _padraoMeta,
        padrao.isAcceptableOrUnknown(data['padrao']!, _padraoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoriaEquipamentoRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoriaEquipamentoRow(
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
      grupo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      padrao: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}padrao'],
      )!,
    );
  }

  @override
  $CategoriasEquipamentoTable createAlias(String alias) {
    return $CategoriasEquipamentoTable(attachedDatabase, alias);
  }
}

class CategoriaEquipamentoRow extends DataClass
    implements Insertable<CategoriaEquipamentoRow> {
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

  /// `HIDRAULICO`, `ELETRICO`, `TRATAMENTO` ou `ACESSORIO`.
  final String grupo;
  final String nome;

  /// Verdadeiro para as categorias que vêm com o sistema.
  final bool padrao;
  const CategoriaEquipamentoRow({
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
    required this.grupo,
    required this.nome,
    required this.padrao,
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
    map['grupo'] = Variable<String>(grupo);
    map['nome'] = Variable<String>(nome);
    map['padrao'] = Variable<bool>(padrao);
    return map;
  }

  CategoriasEquipamentoCompanion toCompanion(bool nullToAbsent) {
    return CategoriasEquipamentoCompanion(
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
      grupo: Value(grupo),
      nome: Value(nome),
      padrao: Value(padrao),
    );
  }

  factory CategoriaEquipamentoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoriaEquipamentoRow(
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
      grupo: serializer.fromJson<String>(json['grupo']),
      nome: serializer.fromJson<String>(json['nome']),
      padrao: serializer.fromJson<bool>(json['padrao']),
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
      'grupo': serializer.toJson<String>(grupo),
      'nome': serializer.toJson<String>(nome),
      'padrao': serializer.toJson<bool>(padrao),
    };
  }

  CategoriaEquipamentoRow copyWith({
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
    String? grupo,
    String? nome,
    bool? padrao,
  }) => CategoriaEquipamentoRow(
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
    grupo: grupo ?? this.grupo,
    nome: nome ?? this.nome,
    padrao: padrao ?? this.padrao,
  );
  CategoriaEquipamentoRow copyWithCompanion(
    CategoriasEquipamentoCompanion data,
  ) {
    return CategoriaEquipamentoRow(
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
      grupo: data.grupo.present ? data.grupo.value : this.grupo,
      nome: data.nome.present ? data.nome.value : this.nome,
      padrao: data.padrao.present ? data.padrao.value : this.padrao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoriaEquipamentoRow(')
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
          ..write('grupo: $grupo, ')
          ..write('nome: $nome, ')
          ..write('padrao: $padrao')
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
    grupo,
    nome,
    padrao,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoriaEquipamentoRow &&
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
          other.grupo == this.grupo &&
          other.nome == this.nome &&
          other.padrao == this.padrao);
}

class CategoriasEquipamentoCompanion
    extends UpdateCompanion<CategoriaEquipamentoRow> {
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
  final Value<String> grupo;
  final Value<String> nome;
  final Value<bool> padrao;
  final Value<int> rowid;
  const CategoriasEquipamentoCompanion({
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
    this.grupo = const Value.absent(),
    this.nome = const Value.absent(),
    this.padrao = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasEquipamentoCompanion.insert({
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
    required String grupo,
    required String nome,
    this.padrao = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       grupo = Value(grupo),
       nome = Value(nome);
  static Insertable<CategoriaEquipamentoRow> custom({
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
    Expression<String>? grupo,
    Expression<String>? nome,
    Expression<bool>? padrao,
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
      if (grupo != null) 'grupo': grupo,
      if (nome != null) 'nome': nome,
      if (padrao != null) 'padrao': padrao,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasEquipamentoCompanion copyWith({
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
    Value<String>? grupo,
    Value<String>? nome,
    Value<bool>? padrao,
    Value<int>? rowid,
  }) {
    return CategoriasEquipamentoCompanion(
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
      grupo: grupo ?? this.grupo,
      nome: nome ?? this.nome,
      padrao: padrao ?? this.padrao,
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
    if (grupo.present) {
      map['grupo'] = Variable<String>(grupo.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (padrao.present) {
      map['padrao'] = Variable<bool>(padrao.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasEquipamentoCompanion(')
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
          ..write('grupo: $grupo, ')
          ..write('nome: $nome, ')
          ..write('padrao: $padrao, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EquipamentosTable extends Equipamentos
    with TableInfo<$EquipamentosTable, EquipamentoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquipamentosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _piscinaIdMeta = const VerificationMeta(
    'piscinaId',
  );
  @override
  late final GeneratedColumn<String> piscinaId = GeneratedColumn<String>(
    'piscina_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES piscinas (id)',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias_equipamento (id)',
    ),
  );
  static const VerificationMeta _identificacaoMeta = const VerificationMeta(
    'identificacao',
  );
  @override
  late final GeneratedColumn<String> identificacao = GeneratedColumn<String>(
    'identificacao',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _marcaMeta = const VerificationMeta('marca');
  @override
  late final GeneratedColumn<String> marca = GeneratedColumn<String>(
    'marca',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeloMeta = const VerificationMeta('modelo');
  @override
  late final GeneratedColumn<String> modelo = GeneratedColumn<String>(
    'modelo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numeroSerieMeta = const VerificationMeta(
    'numeroSerie',
  );
  @override
  late final GeneratedColumn<String> numeroSerie = GeneratedColumn<String>(
    'numero_serie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potenciaValorMeta = const VerificationMeta(
    'potenciaValor',
  );
  @override
  late final GeneratedColumn<double> potenciaValor = GeneratedColumn<double>(
    'potencia_valor',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potenciaUnidadeMeta = const VerificationMeta(
    'potenciaUnidade',
  );
  @override
  late final GeneratedColumn<String> potenciaUnidade = GeneratedColumn<String>(
    'potencia_unidade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tensaoMeta = const VerificationMeta('tensao');
  @override
  late final GeneratedColumn<String> tensao = GeneratedColumn<String>(
    'tensao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataInstalacaoMeta = const VerificationMeta(
    'dataInstalacao',
  );
  @override
  late final GeneratedColumn<DateTime> dataInstalacao =
      GeneratedColumn<DateTime>(
        'data_instalacao',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _estadoConservacaoMeta = const VerificationMeta(
    'estadoConservacao',
  );
  @override
  late final GeneratedColumn<String> estadoConservacao =
      GeneratedColumn<String>(
        'estado_conservacao',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _situacaoMeta = const VerificationMeta(
    'situacao',
  );
  @override
  late final GeneratedColumn<String> situacao = GeneratedColumn<String>(
    'situacao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EM_USO'),
  );
  static const VerificationMeta _retiradoEmMeta = const VerificationMeta(
    'retiradoEm',
  );
  @override
  late final GeneratedColumn<DateTime> retiradoEm = GeneratedColumn<DateTime>(
    'retirado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motivoRetiradaMeta = const VerificationMeta(
    'motivoRetirada',
  );
  @override
  late final GeneratedColumn<String> motivoRetirada = GeneratedColumn<String>(
    'motivo_retirada',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _substituidoPorIdMeta = const VerificationMeta(
    'substituidoPorId',
  );
  @override
  late final GeneratedColumn<String> substituidoPorId = GeneratedColumn<String>(
    'substituido_por_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    clienteId,
    piscinaId,
    categoriaId,
    identificacao,
    nome,
    marca,
    modelo,
    numeroSerie,
    potenciaValor,
    potenciaUnidade,
    tensao,
    dataInstalacao,
    estadoConservacao,
    situacao,
    retiradoEm,
    motivoRetirada,
    substituidoPorId,
    observacoes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipamentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EquipamentoRow> instance, {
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
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('piscina_id')) {
      context.handle(
        _piscinaIdMeta,
        piscinaId.isAcceptableOrUnknown(data['piscina_id']!, _piscinaIdMeta),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('identificacao')) {
      context.handle(
        _identificacaoMeta,
        identificacao.isAcceptableOrUnknown(
          data['identificacao']!,
          _identificacaoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identificacaoMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    }
    if (data.containsKey('marca')) {
      context.handle(
        _marcaMeta,
        marca.isAcceptableOrUnknown(data['marca']!, _marcaMeta),
      );
    }
    if (data.containsKey('modelo')) {
      context.handle(
        _modeloMeta,
        modelo.isAcceptableOrUnknown(data['modelo']!, _modeloMeta),
      );
    }
    if (data.containsKey('numero_serie')) {
      context.handle(
        _numeroSerieMeta,
        numeroSerie.isAcceptableOrUnknown(
          data['numero_serie']!,
          _numeroSerieMeta,
        ),
      );
    }
    if (data.containsKey('potencia_valor')) {
      context.handle(
        _potenciaValorMeta,
        potenciaValor.isAcceptableOrUnknown(
          data['potencia_valor']!,
          _potenciaValorMeta,
        ),
      );
    }
    if (data.containsKey('potencia_unidade')) {
      context.handle(
        _potenciaUnidadeMeta,
        potenciaUnidade.isAcceptableOrUnknown(
          data['potencia_unidade']!,
          _potenciaUnidadeMeta,
        ),
      );
    }
    if (data.containsKey('tensao')) {
      context.handle(
        _tensaoMeta,
        tensao.isAcceptableOrUnknown(data['tensao']!, _tensaoMeta),
      );
    }
    if (data.containsKey('data_instalacao')) {
      context.handle(
        _dataInstalacaoMeta,
        dataInstalacao.isAcceptableOrUnknown(
          data['data_instalacao']!,
          _dataInstalacaoMeta,
        ),
      );
    }
    if (data.containsKey('estado_conservacao')) {
      context.handle(
        _estadoConservacaoMeta,
        estadoConservacao.isAcceptableOrUnknown(
          data['estado_conservacao']!,
          _estadoConservacaoMeta,
        ),
      );
    }
    if (data.containsKey('situacao')) {
      context.handle(
        _situacaoMeta,
        situacao.isAcceptableOrUnknown(data['situacao']!, _situacaoMeta),
      );
    }
    if (data.containsKey('retirado_em')) {
      context.handle(
        _retiradoEmMeta,
        retiradoEm.isAcceptableOrUnknown(data['retirado_em']!, _retiradoEmMeta),
      );
    }
    if (data.containsKey('motivo_retirada')) {
      context.handle(
        _motivoRetiradaMeta,
        motivoRetirada.isAcceptableOrUnknown(
          data['motivo_retirada']!,
          _motivoRetiradaMeta,
        ),
      );
    }
    if (data.containsKey('substituido_por_id')) {
      context.handle(
        _substituidoPorIdMeta,
        substituidoPorId.isAcceptableOrUnknown(
          data['substituido_por_id']!,
          _substituidoPorIdMeta,
        ),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EquipamentoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EquipamentoRow(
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
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      piscinaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piscina_id'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      )!,
      identificacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identificacao'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      ),
      marca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marca'],
      ),
      modelo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modelo'],
      ),
      numeroSerie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_serie'],
      ),
      potenciaValor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potencia_valor'],
      ),
      potenciaUnidade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}potencia_unidade'],
      ),
      tensao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tensao'],
      ),
      dataInstalacao: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_instalacao'],
      ),
      estadoConservacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado_conservacao'],
      ),
      situacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}situacao'],
      )!,
      retiradoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}retirado_em'],
      ),
      motivoRetirada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_retirada'],
      ),
      substituidoPorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}substituido_por_id'],
      ),
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
    );
  }

  @override
  $EquipamentosTable createAlias(String alias) {
    return $EquipamentosTable(attachedDatabase, alias);
  }
}

class EquipamentoRow extends DataClass implements Insertable<EquipamentoRow> {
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
  final String clienteId;
  final String? piscinaId;
  final String categoriaId;

  /// Identificação única no cliente (ex.: "Motor da cascata").
  final String identificacao;
  final String? nome;
  final String? marca;
  final String? modelo;
  final String? numeroSerie;

  /// Potência nominal (da placa), na unidade de [potenciaUnidade].
  final double? potenciaValor;

  /// `W`, `KW` ou `CV`.
  final String? potenciaUnidade;
  final String? tensao;
  final DateTime? dataInstalacao;

  /// `NOVO`, `BOM`, `REGULAR` ou `RUIM`.
  final String? estadoConservacao;

  /// `EM_USO`, `RETIRADO` ou `SUBSTITUIDO`.
  final String situacao;

  /// Data em que foi retirado ou substituído.
  final DateTime? retiradoEm;
  final String? motivoRetirada;

  /// Equipamento que entrou no lugar deste.
  final String? substituidoPorId;
  final String? observacoes;
  const EquipamentoRow({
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
    required this.clienteId,
    this.piscinaId,
    required this.categoriaId,
    required this.identificacao,
    this.nome,
    this.marca,
    this.modelo,
    this.numeroSerie,
    this.potenciaValor,
    this.potenciaUnidade,
    this.tensao,
    this.dataInstalacao,
    this.estadoConservacao,
    required this.situacao,
    this.retiradoEm,
    this.motivoRetirada,
    this.substituidoPorId,
    this.observacoes,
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
    map['cliente_id'] = Variable<String>(clienteId);
    if (!nullToAbsent || piscinaId != null) {
      map['piscina_id'] = Variable<String>(piscinaId);
    }
    map['categoria_id'] = Variable<String>(categoriaId);
    map['identificacao'] = Variable<String>(identificacao);
    if (!nullToAbsent || nome != null) {
      map['nome'] = Variable<String>(nome);
    }
    if (!nullToAbsent || marca != null) {
      map['marca'] = Variable<String>(marca);
    }
    if (!nullToAbsent || modelo != null) {
      map['modelo'] = Variable<String>(modelo);
    }
    if (!nullToAbsent || numeroSerie != null) {
      map['numero_serie'] = Variable<String>(numeroSerie);
    }
    if (!nullToAbsent || potenciaValor != null) {
      map['potencia_valor'] = Variable<double>(potenciaValor);
    }
    if (!nullToAbsent || potenciaUnidade != null) {
      map['potencia_unidade'] = Variable<String>(potenciaUnidade);
    }
    if (!nullToAbsent || tensao != null) {
      map['tensao'] = Variable<String>(tensao);
    }
    if (!nullToAbsent || dataInstalacao != null) {
      map['data_instalacao'] = Variable<DateTime>(dataInstalacao);
    }
    if (!nullToAbsent || estadoConservacao != null) {
      map['estado_conservacao'] = Variable<String>(estadoConservacao);
    }
    map['situacao'] = Variable<String>(situacao);
    if (!nullToAbsent || retiradoEm != null) {
      map['retirado_em'] = Variable<DateTime>(retiradoEm);
    }
    if (!nullToAbsent || motivoRetirada != null) {
      map['motivo_retirada'] = Variable<String>(motivoRetirada);
    }
    if (!nullToAbsent || substituidoPorId != null) {
      map['substituido_por_id'] = Variable<String>(substituidoPorId);
    }
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    return map;
  }

  EquipamentosCompanion toCompanion(bool nullToAbsent) {
    return EquipamentosCompanion(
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
      clienteId: Value(clienteId),
      piscinaId: piscinaId == null && nullToAbsent
          ? const Value.absent()
          : Value(piscinaId),
      categoriaId: Value(categoriaId),
      identificacao: Value(identificacao),
      nome: nome == null && nullToAbsent ? const Value.absent() : Value(nome),
      marca: marca == null && nullToAbsent
          ? const Value.absent()
          : Value(marca),
      modelo: modelo == null && nullToAbsent
          ? const Value.absent()
          : Value(modelo),
      numeroSerie: numeroSerie == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroSerie),
      potenciaValor: potenciaValor == null && nullToAbsent
          ? const Value.absent()
          : Value(potenciaValor),
      potenciaUnidade: potenciaUnidade == null && nullToAbsent
          ? const Value.absent()
          : Value(potenciaUnidade),
      tensao: tensao == null && nullToAbsent
          ? const Value.absent()
          : Value(tensao),
      dataInstalacao: dataInstalacao == null && nullToAbsent
          ? const Value.absent()
          : Value(dataInstalacao),
      estadoConservacao: estadoConservacao == null && nullToAbsent
          ? const Value.absent()
          : Value(estadoConservacao),
      situacao: Value(situacao),
      retiradoEm: retiradoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(retiradoEm),
      motivoRetirada: motivoRetirada == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoRetirada),
      substituidoPorId: substituidoPorId == null && nullToAbsent
          ? const Value.absent()
          : Value(substituidoPorId),
      observacoes: observacoes == null && nullToAbsent
          ? const Value.absent()
          : Value(observacoes),
    );
  }

  factory EquipamentoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EquipamentoRow(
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
      clienteId: serializer.fromJson<String>(json['clienteId']),
      piscinaId: serializer.fromJson<String?>(json['piscinaId']),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      identificacao: serializer.fromJson<String>(json['identificacao']),
      nome: serializer.fromJson<String?>(json['nome']),
      marca: serializer.fromJson<String?>(json['marca']),
      modelo: serializer.fromJson<String?>(json['modelo']),
      numeroSerie: serializer.fromJson<String?>(json['numeroSerie']),
      potenciaValor: serializer.fromJson<double?>(json['potenciaValor']),
      potenciaUnidade: serializer.fromJson<String?>(json['potenciaUnidade']),
      tensao: serializer.fromJson<String?>(json['tensao']),
      dataInstalacao: serializer.fromJson<DateTime?>(json['dataInstalacao']),
      estadoConservacao: serializer.fromJson<String?>(
        json['estadoConservacao'],
      ),
      situacao: serializer.fromJson<String>(json['situacao']),
      retiradoEm: serializer.fromJson<DateTime?>(json['retiradoEm']),
      motivoRetirada: serializer.fromJson<String?>(json['motivoRetirada']),
      substituidoPorId: serializer.fromJson<String?>(json['substituidoPorId']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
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
      'clienteId': serializer.toJson<String>(clienteId),
      'piscinaId': serializer.toJson<String?>(piscinaId),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'identificacao': serializer.toJson<String>(identificacao),
      'nome': serializer.toJson<String?>(nome),
      'marca': serializer.toJson<String?>(marca),
      'modelo': serializer.toJson<String?>(modelo),
      'numeroSerie': serializer.toJson<String?>(numeroSerie),
      'potenciaValor': serializer.toJson<double?>(potenciaValor),
      'potenciaUnidade': serializer.toJson<String?>(potenciaUnidade),
      'tensao': serializer.toJson<String?>(tensao),
      'dataInstalacao': serializer.toJson<DateTime?>(dataInstalacao),
      'estadoConservacao': serializer.toJson<String?>(estadoConservacao),
      'situacao': serializer.toJson<String>(situacao),
      'retiradoEm': serializer.toJson<DateTime?>(retiradoEm),
      'motivoRetirada': serializer.toJson<String?>(motivoRetirada),
      'substituidoPorId': serializer.toJson<String?>(substituidoPorId),
      'observacoes': serializer.toJson<String?>(observacoes),
    };
  }

  EquipamentoRow copyWith({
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
    String? clienteId,
    Value<String?> piscinaId = const Value.absent(),
    String? categoriaId,
    String? identificacao,
    Value<String?> nome = const Value.absent(),
    Value<String?> marca = const Value.absent(),
    Value<String?> modelo = const Value.absent(),
    Value<String?> numeroSerie = const Value.absent(),
    Value<double?> potenciaValor = const Value.absent(),
    Value<String?> potenciaUnidade = const Value.absent(),
    Value<String?> tensao = const Value.absent(),
    Value<DateTime?> dataInstalacao = const Value.absent(),
    Value<String?> estadoConservacao = const Value.absent(),
    String? situacao,
    Value<DateTime?> retiradoEm = const Value.absent(),
    Value<String?> motivoRetirada = const Value.absent(),
    Value<String?> substituidoPorId = const Value.absent(),
    Value<String?> observacoes = const Value.absent(),
  }) => EquipamentoRow(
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
    clienteId: clienteId ?? this.clienteId,
    piscinaId: piscinaId.present ? piscinaId.value : this.piscinaId,
    categoriaId: categoriaId ?? this.categoriaId,
    identificacao: identificacao ?? this.identificacao,
    nome: nome.present ? nome.value : this.nome,
    marca: marca.present ? marca.value : this.marca,
    modelo: modelo.present ? modelo.value : this.modelo,
    numeroSerie: numeroSerie.present ? numeroSerie.value : this.numeroSerie,
    potenciaValor: potenciaValor.present
        ? potenciaValor.value
        : this.potenciaValor,
    potenciaUnidade: potenciaUnidade.present
        ? potenciaUnidade.value
        : this.potenciaUnidade,
    tensao: tensao.present ? tensao.value : this.tensao,
    dataInstalacao: dataInstalacao.present
        ? dataInstalacao.value
        : this.dataInstalacao,
    estadoConservacao: estadoConservacao.present
        ? estadoConservacao.value
        : this.estadoConservacao,
    situacao: situacao ?? this.situacao,
    retiradoEm: retiradoEm.present ? retiradoEm.value : this.retiradoEm,
    motivoRetirada: motivoRetirada.present
        ? motivoRetirada.value
        : this.motivoRetirada,
    substituidoPorId: substituidoPorId.present
        ? substituidoPorId.value
        : this.substituidoPorId,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
  );
  EquipamentoRow copyWithCompanion(EquipamentosCompanion data) {
    return EquipamentoRow(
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
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      piscinaId: data.piscinaId.present ? data.piscinaId.value : this.piscinaId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      identificacao: data.identificacao.present
          ? data.identificacao.value
          : this.identificacao,
      nome: data.nome.present ? data.nome.value : this.nome,
      marca: data.marca.present ? data.marca.value : this.marca,
      modelo: data.modelo.present ? data.modelo.value : this.modelo,
      numeroSerie: data.numeroSerie.present
          ? data.numeroSerie.value
          : this.numeroSerie,
      potenciaValor: data.potenciaValor.present
          ? data.potenciaValor.value
          : this.potenciaValor,
      potenciaUnidade: data.potenciaUnidade.present
          ? data.potenciaUnidade.value
          : this.potenciaUnidade,
      tensao: data.tensao.present ? data.tensao.value : this.tensao,
      dataInstalacao: data.dataInstalacao.present
          ? data.dataInstalacao.value
          : this.dataInstalacao,
      estadoConservacao: data.estadoConservacao.present
          ? data.estadoConservacao.value
          : this.estadoConservacao,
      situacao: data.situacao.present ? data.situacao.value : this.situacao,
      retiradoEm: data.retiradoEm.present
          ? data.retiradoEm.value
          : this.retiradoEm,
      motivoRetirada: data.motivoRetirada.present
          ? data.motivoRetirada.value
          : this.motivoRetirada,
      substituidoPorId: data.substituidoPorId.present
          ? data.substituidoPorId.value
          : this.substituidoPorId,
      observacoes: data.observacoes.present
          ? data.observacoes.value
          : this.observacoes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EquipamentoRow(')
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
          ..write('clienteId: $clienteId, ')
          ..write('piscinaId: $piscinaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('identificacao: $identificacao, ')
          ..write('nome: $nome, ')
          ..write('marca: $marca, ')
          ..write('modelo: $modelo, ')
          ..write('numeroSerie: $numeroSerie, ')
          ..write('potenciaValor: $potenciaValor, ')
          ..write('potenciaUnidade: $potenciaUnidade, ')
          ..write('tensao: $tensao, ')
          ..write('dataInstalacao: $dataInstalacao, ')
          ..write('estadoConservacao: $estadoConservacao, ')
          ..write('situacao: $situacao, ')
          ..write('retiradoEm: $retiradoEm, ')
          ..write('motivoRetirada: $motivoRetirada, ')
          ..write('substituidoPorId: $substituidoPorId, ')
          ..write('observacoes: $observacoes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    clienteId,
    piscinaId,
    categoriaId,
    identificacao,
    nome,
    marca,
    modelo,
    numeroSerie,
    potenciaValor,
    potenciaUnidade,
    tensao,
    dataInstalacao,
    estadoConservacao,
    situacao,
    retiradoEm,
    motivoRetirada,
    substituidoPorId,
    observacoes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EquipamentoRow &&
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
          other.clienteId == this.clienteId &&
          other.piscinaId == this.piscinaId &&
          other.categoriaId == this.categoriaId &&
          other.identificacao == this.identificacao &&
          other.nome == this.nome &&
          other.marca == this.marca &&
          other.modelo == this.modelo &&
          other.numeroSerie == this.numeroSerie &&
          other.potenciaValor == this.potenciaValor &&
          other.potenciaUnidade == this.potenciaUnidade &&
          other.tensao == this.tensao &&
          other.dataInstalacao == this.dataInstalacao &&
          other.estadoConservacao == this.estadoConservacao &&
          other.situacao == this.situacao &&
          other.retiradoEm == this.retiradoEm &&
          other.motivoRetirada == this.motivoRetirada &&
          other.substituidoPorId == this.substituidoPorId &&
          other.observacoes == this.observacoes);
}

class EquipamentosCompanion extends UpdateCompanion<EquipamentoRow> {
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
  final Value<String> clienteId;
  final Value<String?> piscinaId;
  final Value<String> categoriaId;
  final Value<String> identificacao;
  final Value<String?> nome;
  final Value<String?> marca;
  final Value<String?> modelo;
  final Value<String?> numeroSerie;
  final Value<double?> potenciaValor;
  final Value<String?> potenciaUnidade;
  final Value<String?> tensao;
  final Value<DateTime?> dataInstalacao;
  final Value<String?> estadoConservacao;
  final Value<String> situacao;
  final Value<DateTime?> retiradoEm;
  final Value<String?> motivoRetirada;
  final Value<String?> substituidoPorId;
  final Value<String?> observacoes;
  final Value<int> rowid;
  const EquipamentosCompanion({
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
    this.clienteId = const Value.absent(),
    this.piscinaId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.identificacao = const Value.absent(),
    this.nome = const Value.absent(),
    this.marca = const Value.absent(),
    this.modelo = const Value.absent(),
    this.numeroSerie = const Value.absent(),
    this.potenciaValor = const Value.absent(),
    this.potenciaUnidade = const Value.absent(),
    this.tensao = const Value.absent(),
    this.dataInstalacao = const Value.absent(),
    this.estadoConservacao = const Value.absent(),
    this.situacao = const Value.absent(),
    this.retiradoEm = const Value.absent(),
    this.motivoRetirada = const Value.absent(),
    this.substituidoPorId = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EquipamentosCompanion.insert({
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
    required String clienteId,
    this.piscinaId = const Value.absent(),
    required String categoriaId,
    required String identificacao,
    this.nome = const Value.absent(),
    this.marca = const Value.absent(),
    this.modelo = const Value.absent(),
    this.numeroSerie = const Value.absent(),
    this.potenciaValor = const Value.absent(),
    this.potenciaUnidade = const Value.absent(),
    this.tensao = const Value.absent(),
    this.dataInstalacao = const Value.absent(),
    this.estadoConservacao = const Value.absent(),
    this.situacao = const Value.absent(),
    this.retiradoEm = const Value.absent(),
    this.motivoRetirada = const Value.absent(),
    this.substituidoPorId = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       clienteId = Value(clienteId),
       categoriaId = Value(categoriaId),
       identificacao = Value(identificacao);
  static Insertable<EquipamentoRow> custom({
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
    Expression<String>? clienteId,
    Expression<String>? piscinaId,
    Expression<String>? categoriaId,
    Expression<String>? identificacao,
    Expression<String>? nome,
    Expression<String>? marca,
    Expression<String>? modelo,
    Expression<String>? numeroSerie,
    Expression<double>? potenciaValor,
    Expression<String>? potenciaUnidade,
    Expression<String>? tensao,
    Expression<DateTime>? dataInstalacao,
    Expression<String>? estadoConservacao,
    Expression<String>? situacao,
    Expression<DateTime>? retiradoEm,
    Expression<String>? motivoRetirada,
    Expression<String>? substituidoPorId,
    Expression<String>? observacoes,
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
      if (clienteId != null) 'cliente_id': clienteId,
      if (piscinaId != null) 'piscina_id': piscinaId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (identificacao != null) 'identificacao': identificacao,
      if (nome != null) 'nome': nome,
      if (marca != null) 'marca': marca,
      if (modelo != null) 'modelo': modelo,
      if (numeroSerie != null) 'numero_serie': numeroSerie,
      if (potenciaValor != null) 'potencia_valor': potenciaValor,
      if (potenciaUnidade != null) 'potencia_unidade': potenciaUnidade,
      if (tensao != null) 'tensao': tensao,
      if (dataInstalacao != null) 'data_instalacao': dataInstalacao,
      if (estadoConservacao != null) 'estado_conservacao': estadoConservacao,
      if (situacao != null) 'situacao': situacao,
      if (retiradoEm != null) 'retirado_em': retiradoEm,
      if (motivoRetirada != null) 'motivo_retirada': motivoRetirada,
      if (substituidoPorId != null) 'substituido_por_id': substituidoPorId,
      if (observacoes != null) 'observacoes': observacoes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EquipamentosCompanion copyWith({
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
    Value<String>? clienteId,
    Value<String?>? piscinaId,
    Value<String>? categoriaId,
    Value<String>? identificacao,
    Value<String?>? nome,
    Value<String?>? marca,
    Value<String?>? modelo,
    Value<String?>? numeroSerie,
    Value<double?>? potenciaValor,
    Value<String?>? potenciaUnidade,
    Value<String?>? tensao,
    Value<DateTime?>? dataInstalacao,
    Value<String?>? estadoConservacao,
    Value<String>? situacao,
    Value<DateTime?>? retiradoEm,
    Value<String?>? motivoRetirada,
    Value<String?>? substituidoPorId,
    Value<String?>? observacoes,
    Value<int>? rowid,
  }) {
    return EquipamentosCompanion(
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
      clienteId: clienteId ?? this.clienteId,
      piscinaId: piscinaId ?? this.piscinaId,
      categoriaId: categoriaId ?? this.categoriaId,
      identificacao: identificacao ?? this.identificacao,
      nome: nome ?? this.nome,
      marca: marca ?? this.marca,
      modelo: modelo ?? this.modelo,
      numeroSerie: numeroSerie ?? this.numeroSerie,
      potenciaValor: potenciaValor ?? this.potenciaValor,
      potenciaUnidade: potenciaUnidade ?? this.potenciaUnidade,
      tensao: tensao ?? this.tensao,
      dataInstalacao: dataInstalacao ?? this.dataInstalacao,
      estadoConservacao: estadoConservacao ?? this.estadoConservacao,
      situacao: situacao ?? this.situacao,
      retiradoEm: retiradoEm ?? this.retiradoEm,
      motivoRetirada: motivoRetirada ?? this.motivoRetirada,
      substituidoPorId: substituidoPorId ?? this.substituidoPorId,
      observacoes: observacoes ?? this.observacoes,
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
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (piscinaId.present) {
      map['piscina_id'] = Variable<String>(piscinaId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (identificacao.present) {
      map['identificacao'] = Variable<String>(identificacao.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (marca.present) {
      map['marca'] = Variable<String>(marca.value);
    }
    if (modelo.present) {
      map['modelo'] = Variable<String>(modelo.value);
    }
    if (numeroSerie.present) {
      map['numero_serie'] = Variable<String>(numeroSerie.value);
    }
    if (potenciaValor.present) {
      map['potencia_valor'] = Variable<double>(potenciaValor.value);
    }
    if (potenciaUnidade.present) {
      map['potencia_unidade'] = Variable<String>(potenciaUnidade.value);
    }
    if (tensao.present) {
      map['tensao'] = Variable<String>(tensao.value);
    }
    if (dataInstalacao.present) {
      map['data_instalacao'] = Variable<DateTime>(dataInstalacao.value);
    }
    if (estadoConservacao.present) {
      map['estado_conservacao'] = Variable<String>(estadoConservacao.value);
    }
    if (situacao.present) {
      map['situacao'] = Variable<String>(situacao.value);
    }
    if (retiradoEm.present) {
      map['retirado_em'] = Variable<DateTime>(retiradoEm.value);
    }
    if (motivoRetirada.present) {
      map['motivo_retirada'] = Variable<String>(motivoRetirada.value);
    }
    if (substituidoPorId.present) {
      map['substituido_por_id'] = Variable<String>(substituidoPorId.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquipamentosCompanion(')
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
          ..write('clienteId: $clienteId, ')
          ..write('piscinaId: $piscinaId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('identificacao: $identificacao, ')
          ..write('nome: $nome, ')
          ..write('marca: $marca, ')
          ..write('modelo: $modelo, ')
          ..write('numeroSerie: $numeroSerie, ')
          ..write('potenciaValor: $potenciaValor, ')
          ..write('potenciaUnidade: $potenciaUnidade, ')
          ..write('tensao: $tensao, ')
          ..write('dataInstalacao: $dataInstalacao, ')
          ..write('estadoConservacao: $estadoConservacao, ')
          ..write('situacao: $situacao, ')
          ..write('retiradoEm: $retiradoEm, ')
          ..write('motivoRetirada: $motivoRetirada, ')
          ..write('substituidoPorId: $substituidoPorId, ')
          ..write('observacoes: $observacoes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegimesFuncionamentoTable extends RegimesFuncionamento
    with TableInfo<$RegimesFuncionamentoTable, RegimeFuncionamentoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegimesFuncionamentoTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _equipamentoIdMeta = const VerificationMeta(
    'equipamentoId',
  );
  @override
  late final GeneratedColumn<String> equipamentoId = GeneratedColumn<String>(
    'equipamento_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES equipamentos (id)',
    ),
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<int> quantidade = GeneratedColumn<int>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _horasDiaMeta = const VerificationMeta(
    'horasDia',
  );
  @override
  late final GeneratedColumn<double> horasDia = GeneratedColumn<double>(
    'horas_dia',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diasMesMeta = const VerificationMeta(
    'diasMes',
  );
  @override
  late final GeneratedColumn<double> diasMes = GeneratedColumn<double>(
    'dias_mes',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vigenteDesdeMeta = const VerificationMeta(
    'vigenteDesde',
  );
  @override
  late final GeneratedColumn<DateTime> vigenteDesde = GeneratedColumn<DateTime>(
    'vigente_desde',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vigenteAteMeta = const VerificationMeta(
    'vigenteAte',
  );
  @override
  late final GeneratedColumn<DateTime> vigenteAte = GeneratedColumn<DateTime>(
    'vigente_ate',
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
    equipamentoId,
    quantidade,
    horasDia,
    diasMes,
    vigenteDesde,
    vigenteAte,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'regimes_funcionamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegimeFuncionamentoRow> instance, {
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
    if (data.containsKey('equipamento_id')) {
      context.handle(
        _equipamentoIdMeta,
        equipamentoId.isAcceptableOrUnknown(
          data['equipamento_id']!,
          _equipamentoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_equipamentoIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    }
    if (data.containsKey('horas_dia')) {
      context.handle(
        _horasDiaMeta,
        horasDia.isAcceptableOrUnknown(data['horas_dia']!, _horasDiaMeta),
      );
    } else if (isInserting) {
      context.missing(_horasDiaMeta);
    }
    if (data.containsKey('dias_mes')) {
      context.handle(
        _diasMesMeta,
        diasMes.isAcceptableOrUnknown(data['dias_mes']!, _diasMesMeta),
      );
    } else if (isInserting) {
      context.missing(_diasMesMeta);
    }
    if (data.containsKey('vigente_desde')) {
      context.handle(
        _vigenteDesdeMeta,
        vigenteDesde.isAcceptableOrUnknown(
          data['vigente_desde']!,
          _vigenteDesdeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vigenteDesdeMeta);
    }
    if (data.containsKey('vigente_ate')) {
      context.handle(
        _vigenteAteMeta,
        vigenteAte.isAcceptableOrUnknown(data['vigente_ate']!, _vigenteAteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegimeFuncionamentoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegimeFuncionamentoRow(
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
      equipamentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipamento_id'],
      )!,
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantidade'],
      )!,
      horasDia: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}horas_dia'],
      )!,
      diasMes: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dias_mes'],
      )!,
      vigenteDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vigente_desde'],
      )!,
      vigenteAte: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vigente_ate'],
      ),
    );
  }

  @override
  $RegimesFuncionamentoTable createAlias(String alias) {
    return $RegimesFuncionamentoTable(attachedDatabase, alias);
  }
}

class RegimeFuncionamentoRow extends DataClass
    implements Insertable<RegimeFuncionamentoRow> {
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
  final String equipamentoId;
  final int quantidade;
  final double horasDia;
  final double diasMes;
  final DateTime vigenteDesde;
  final DateTime? vigenteAte;
  const RegimeFuncionamentoRow({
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
    required this.equipamentoId,
    required this.quantidade,
    required this.horasDia,
    required this.diasMes,
    required this.vigenteDesde,
    this.vigenteAte,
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
    map['equipamento_id'] = Variable<String>(equipamentoId);
    map['quantidade'] = Variable<int>(quantidade);
    map['horas_dia'] = Variable<double>(horasDia);
    map['dias_mes'] = Variable<double>(diasMes);
    map['vigente_desde'] = Variable<DateTime>(vigenteDesde);
    if (!nullToAbsent || vigenteAte != null) {
      map['vigente_ate'] = Variable<DateTime>(vigenteAte);
    }
    return map;
  }

  RegimesFuncionamentoCompanion toCompanion(bool nullToAbsent) {
    return RegimesFuncionamentoCompanion(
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
      equipamentoId: Value(equipamentoId),
      quantidade: Value(quantidade),
      horasDia: Value(horasDia),
      diasMes: Value(diasMes),
      vigenteDesde: Value(vigenteDesde),
      vigenteAte: vigenteAte == null && nullToAbsent
          ? const Value.absent()
          : Value(vigenteAte),
    );
  }

  factory RegimeFuncionamentoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegimeFuncionamentoRow(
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
      equipamentoId: serializer.fromJson<String>(json['equipamentoId']),
      quantidade: serializer.fromJson<int>(json['quantidade']),
      horasDia: serializer.fromJson<double>(json['horasDia']),
      diasMes: serializer.fromJson<double>(json['diasMes']),
      vigenteDesde: serializer.fromJson<DateTime>(json['vigenteDesde']),
      vigenteAte: serializer.fromJson<DateTime?>(json['vigenteAte']),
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
      'equipamentoId': serializer.toJson<String>(equipamentoId),
      'quantidade': serializer.toJson<int>(quantidade),
      'horasDia': serializer.toJson<double>(horasDia),
      'diasMes': serializer.toJson<double>(diasMes),
      'vigenteDesde': serializer.toJson<DateTime>(vigenteDesde),
      'vigenteAte': serializer.toJson<DateTime?>(vigenteAte),
    };
  }

  RegimeFuncionamentoRow copyWith({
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
    String? equipamentoId,
    int? quantidade,
    double? horasDia,
    double? diasMes,
    DateTime? vigenteDesde,
    Value<DateTime?> vigenteAte = const Value.absent(),
  }) => RegimeFuncionamentoRow(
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
    equipamentoId: equipamentoId ?? this.equipamentoId,
    quantidade: quantidade ?? this.quantidade,
    horasDia: horasDia ?? this.horasDia,
    diasMes: diasMes ?? this.diasMes,
    vigenteDesde: vigenteDesde ?? this.vigenteDesde,
    vigenteAte: vigenteAte.present ? vigenteAte.value : this.vigenteAte,
  );
  RegimeFuncionamentoRow copyWithCompanion(RegimesFuncionamentoCompanion data) {
    return RegimeFuncionamentoRow(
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
      equipamentoId: data.equipamentoId.present
          ? data.equipamentoId.value
          : this.equipamentoId,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      horasDia: data.horasDia.present ? data.horasDia.value : this.horasDia,
      diasMes: data.diasMes.present ? data.diasMes.value : this.diasMes,
      vigenteDesde: data.vigenteDesde.present
          ? data.vigenteDesde.value
          : this.vigenteDesde,
      vigenteAte: data.vigenteAte.present
          ? data.vigenteAte.value
          : this.vigenteAte,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegimeFuncionamentoRow(')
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
          ..write('equipamentoId: $equipamentoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('horasDia: $horasDia, ')
          ..write('diasMes: $diasMes, ')
          ..write('vigenteDesde: $vigenteDesde, ')
          ..write('vigenteAte: $vigenteAte')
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
    equipamentoId,
    quantidade,
    horasDia,
    diasMes,
    vigenteDesde,
    vigenteAte,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegimeFuncionamentoRow &&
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
          other.equipamentoId == this.equipamentoId &&
          other.quantidade == this.quantidade &&
          other.horasDia == this.horasDia &&
          other.diasMes == this.diasMes &&
          other.vigenteDesde == this.vigenteDesde &&
          other.vigenteAte == this.vigenteAte);
}

class RegimesFuncionamentoCompanion
    extends UpdateCompanion<RegimeFuncionamentoRow> {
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
  final Value<String> equipamentoId;
  final Value<int> quantidade;
  final Value<double> horasDia;
  final Value<double> diasMes;
  final Value<DateTime> vigenteDesde;
  final Value<DateTime?> vigenteAte;
  final Value<int> rowid;
  const RegimesFuncionamentoCompanion({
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
    this.equipamentoId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.horasDia = const Value.absent(),
    this.diasMes = const Value.absent(),
    this.vigenteDesde = const Value.absent(),
    this.vigenteAte = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegimesFuncionamentoCompanion.insert({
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
    required String equipamentoId,
    this.quantidade = const Value.absent(),
    required double horasDia,
    required double diasMes,
    required DateTime vigenteDesde,
    this.vigenteAte = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       equipamentoId = Value(equipamentoId),
       horasDia = Value(horasDia),
       diasMes = Value(diasMes),
       vigenteDesde = Value(vigenteDesde);
  static Insertable<RegimeFuncionamentoRow> custom({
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
    Expression<String>? equipamentoId,
    Expression<int>? quantidade,
    Expression<double>? horasDia,
    Expression<double>? diasMes,
    Expression<DateTime>? vigenteDesde,
    Expression<DateTime>? vigenteAte,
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
      if (equipamentoId != null) 'equipamento_id': equipamentoId,
      if (quantidade != null) 'quantidade': quantidade,
      if (horasDia != null) 'horas_dia': horasDia,
      if (diasMes != null) 'dias_mes': diasMes,
      if (vigenteDesde != null) 'vigente_desde': vigenteDesde,
      if (vigenteAte != null) 'vigente_ate': vigenteAte,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegimesFuncionamentoCompanion copyWith({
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
    Value<String>? equipamentoId,
    Value<int>? quantidade,
    Value<double>? horasDia,
    Value<double>? diasMes,
    Value<DateTime>? vigenteDesde,
    Value<DateTime?>? vigenteAte,
    Value<int>? rowid,
  }) {
    return RegimesFuncionamentoCompanion(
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
      equipamentoId: equipamentoId ?? this.equipamentoId,
      quantidade: quantidade ?? this.quantidade,
      horasDia: horasDia ?? this.horasDia,
      diasMes: diasMes ?? this.diasMes,
      vigenteDesde: vigenteDesde ?? this.vigenteDesde,
      vigenteAte: vigenteAte ?? this.vigenteAte,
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
    if (equipamentoId.present) {
      map['equipamento_id'] = Variable<String>(equipamentoId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<int>(quantidade.value);
    }
    if (horasDia.present) {
      map['horas_dia'] = Variable<double>(horasDia.value);
    }
    if (diasMes.present) {
      map['dias_mes'] = Variable<double>(diasMes.value);
    }
    if (vigenteDesde.present) {
      map['vigente_desde'] = Variable<DateTime>(vigenteDesde.value);
    }
    if (vigenteAte.present) {
      map['vigente_ate'] = Variable<DateTime>(vigenteAte.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegimesFuncionamentoCompanion(')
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
          ..write('equipamentoId: $equipamentoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('horasDia: $horasDia, ')
          ..write('diasMes: $diasMes, ')
          ..write('vigenteDesde: $vigenteDesde, ')
          ..write('vigenteAte: $vigenteAte, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TarifasEnergiaTable extends TarifasEnergia
    with TableInfo<$TarifasEnergiaTable, TarifaEnergiaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TarifasEnergiaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clientes (id)',
    ),
  );
  static const VerificationMeta _valorKwhMeta = const VerificationMeta(
    'valorKwh',
  );
  @override
  late final GeneratedColumn<double> valorKwh = GeneratedColumn<double>(
    'valor_kwh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vigenteDesdeMeta = const VerificationMeta(
    'vigenteDesde',
  );
  @override
  late final GeneratedColumn<DateTime> vigenteDesde = GeneratedColumn<DateTime>(
    'vigente_desde',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    clienteId,
    valorKwh,
    vigenteDesde,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tarifas_energia';
  @override
  VerificationContext validateIntegrity(
    Insertable<TarifaEnergiaRow> instance, {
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
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('valor_kwh')) {
      context.handle(
        _valorKwhMeta,
        valorKwh.isAcceptableOrUnknown(data['valor_kwh']!, _valorKwhMeta),
      );
    } else if (isInserting) {
      context.missing(_valorKwhMeta);
    }
    if (data.containsKey('vigente_desde')) {
      context.handle(
        _vigenteDesdeMeta,
        vigenteDesde.isAcceptableOrUnknown(
          data['vigente_desde']!,
          _vigenteDesdeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vigenteDesdeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TarifaEnergiaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TarifaEnergiaRow(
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
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      valorKwh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor_kwh'],
      )!,
      vigenteDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vigente_desde'],
      )!,
    );
  }

  @override
  $TarifasEnergiaTable createAlias(String alias) {
    return $TarifasEnergiaTable(attachedDatabase, alias);
  }
}

class TarifaEnergiaRow extends DataClass
    implements Insertable<TarifaEnergiaRow> {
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
  final String clienteId;
  final double valorKwh;
  final DateTime vigenteDesde;
  const TarifaEnergiaRow({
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
    required this.clienteId,
    required this.valorKwh,
    required this.vigenteDesde,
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
    map['cliente_id'] = Variable<String>(clienteId);
    map['valor_kwh'] = Variable<double>(valorKwh);
    map['vigente_desde'] = Variable<DateTime>(vigenteDesde);
    return map;
  }

  TarifasEnergiaCompanion toCompanion(bool nullToAbsent) {
    return TarifasEnergiaCompanion(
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
      clienteId: Value(clienteId),
      valorKwh: Value(valorKwh),
      vigenteDesde: Value(vigenteDesde),
    );
  }

  factory TarifaEnergiaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TarifaEnergiaRow(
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
      clienteId: serializer.fromJson<String>(json['clienteId']),
      valorKwh: serializer.fromJson<double>(json['valorKwh']),
      vigenteDesde: serializer.fromJson<DateTime>(json['vigenteDesde']),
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
      'clienteId': serializer.toJson<String>(clienteId),
      'valorKwh': serializer.toJson<double>(valorKwh),
      'vigenteDesde': serializer.toJson<DateTime>(vigenteDesde),
    };
  }

  TarifaEnergiaRow copyWith({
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
    String? clienteId,
    double? valorKwh,
    DateTime? vigenteDesde,
  }) => TarifaEnergiaRow(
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
    clienteId: clienteId ?? this.clienteId,
    valorKwh: valorKwh ?? this.valorKwh,
    vigenteDesde: vigenteDesde ?? this.vigenteDesde,
  );
  TarifaEnergiaRow copyWithCompanion(TarifasEnergiaCompanion data) {
    return TarifaEnergiaRow(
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
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      valorKwh: data.valorKwh.present ? data.valorKwh.value : this.valorKwh,
      vigenteDesde: data.vigenteDesde.present
          ? data.vigenteDesde.value
          : this.vigenteDesde,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TarifaEnergiaRow(')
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
          ..write('clienteId: $clienteId, ')
          ..write('valorKwh: $valorKwh, ')
          ..write('vigenteDesde: $vigenteDesde')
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
    clienteId,
    valorKwh,
    vigenteDesde,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TarifaEnergiaRow &&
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
          other.clienteId == this.clienteId &&
          other.valorKwh == this.valorKwh &&
          other.vigenteDesde == this.vigenteDesde);
}

class TarifasEnergiaCompanion extends UpdateCompanion<TarifaEnergiaRow> {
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
  final Value<String> clienteId;
  final Value<double> valorKwh;
  final Value<DateTime> vigenteDesde;
  final Value<int> rowid;
  const TarifasEnergiaCompanion({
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
    this.clienteId = const Value.absent(),
    this.valorKwh = const Value.absent(),
    this.vigenteDesde = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TarifasEnergiaCompanion.insert({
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
    required String clienteId,
    required double valorKwh,
    required DateTime vigenteDesde,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm),
       clienteId = Value(clienteId),
       valorKwh = Value(valorKwh),
       vigenteDesde = Value(vigenteDesde);
  static Insertable<TarifaEnergiaRow> custom({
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
    Expression<String>? clienteId,
    Expression<double>? valorKwh,
    Expression<DateTime>? vigenteDesde,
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
      if (clienteId != null) 'cliente_id': clienteId,
      if (valorKwh != null) 'valor_kwh': valorKwh,
      if (vigenteDesde != null) 'vigente_desde': vigenteDesde,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TarifasEnergiaCompanion copyWith({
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
    Value<String>? clienteId,
    Value<double>? valorKwh,
    Value<DateTime>? vigenteDesde,
    Value<int>? rowid,
  }) {
    return TarifasEnergiaCompanion(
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
      clienteId: clienteId ?? this.clienteId,
      valorKwh: valorKwh ?? this.valorKwh,
      vigenteDesde: vigenteDesde ?? this.vigenteDesde,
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
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (valorKwh.present) {
      map['valor_kwh'] = Variable<double>(valorKwh.value);
    }
    if (vigenteDesde.present) {
      map['vigente_desde'] = Variable<DateTime>(vigenteDesde.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TarifasEnergiaCompanion(')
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
          ..write('clienteId: $clienteId, ')
          ..write('valorKwh: $valorKwh, ')
          ..write('vigenteDesde: $vigenteDesde, ')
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
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $EnderecosTable enderecos = $EnderecosTable(this);
  late final $TemporadasTable temporadas = $TemporadasTable(this);
  late final $ClienteTemporadasTable clienteTemporadas =
      $ClienteTemporadasTable(this);
  late final $PiscinasTable piscinas = $PiscinasTable(this);
  late final $CategoriasEquipamentoTable categoriasEquipamento =
      $CategoriasEquipamentoTable(this);
  late final $EquipamentosTable equipamentos = $EquipamentosTable(this);
  late final $RegimesFuncionamentoTable regimesFuncionamento =
      $RegimesFuncionamentoTable(this);
  late final $TarifasEnergiaTable tarifasEnergia = $TarifasEnergiaTable(this);
  late final Index idxClientesBusca = Index(
    'idx_clientes_busca',
    'CREATE INDEX idx_clientes_busca ON clientes (indice_busca)',
  );
  late final Index idxEnderecosCliente = Index(
    'idx_enderecos_cliente',
    'CREATE INDEX idx_enderecos_cliente ON enderecos (cliente_id)',
  );
  late final Index idxClienteTemporada = Index(
    'idx_cliente_temporada',
    'CREATE UNIQUE INDEX idx_cliente_temporada ON cliente_temporadas (cliente_id, temporada_id)',
  );
  late final Index idxPiscinasCliente = Index(
    'idx_piscinas_cliente',
    'CREATE INDEX idx_piscinas_cliente ON piscinas (cliente_id)',
  );
  late final Index idxCategoriasEquipamentoNome = Index(
    'idx_categorias_equipamento_nome',
    'CREATE UNIQUE INDEX idx_categorias_equipamento_nome ON categorias_equipamento (grupo, nome)',
  );
  late final Index idxEquipamentosCliente = Index(
    'idx_equipamentos_cliente',
    'CREATE INDEX idx_equipamentos_cliente ON equipamentos (cliente_id)',
  );
  late final Index idxRegimesEquipamento = Index(
    'idx_regimes_equipamento',
    'CREATE INDEX idx_regimes_equipamento ON regimes_funcionamento (equipamento_id)',
  );
  late final Index idxTarifasCliente = Index(
    'idx_tarifas_cliente',
    'CREATE INDEX idx_tarifas_cliente ON tarifas_energia (cliente_id)',
  );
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
    clientes,
    enderecos,
    temporadas,
    clienteTemporadas,
    piscinas,
    categoriasEquipamento,
    equipamentos,
    regimesFuncionamento,
    tarifasEnergia,
    idxClientesBusca,
    idxEnderecosCliente,
    idxClienteTemporada,
    idxPiscinasCliente,
    idxCategoriasEquipamentoNome,
    idxEquipamentosCliente,
    idxRegimesEquipamento,
    idxTarifasCliente,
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
typedef $$ClientesTableCreateCompanionBuilder = ClientesCompanion Function({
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
  required int codigo,
  required String nome,
  Value<String?> documento,
  required String tipo,
  Value<String?> telefone1,
  Value<String?> telefone2,
  Value<String?> whatsapp,
  Value<String?> email,
  Value<String?> observacoes,
  Value<String?> motivoArquivamento,
  required String indiceBusca,
  Value<int> rowid,
});
typedef $$ClientesTableUpdateCompanionBuilder = ClientesCompanion Function({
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
  Value<int> codigo,
  Value<String> nome,
  Value<String?> documento,
  Value<String> tipo,
  Value<String?> telefone1,
  Value<String?> telefone2,
  Value<String?> whatsapp,
  Value<String?> email,
  Value<String?> observacoes,
  Value<String?> motivoArquivamento,
  Value<String> indiceBusca,
  Value<int> rowid,
});

final class $$ClientesTableReferences
    extends BaseReferences<_$AquaplinDb, $ClientesTable, ClienteRow> {
  $$ClientesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EnderecosTable, List<EnderecoRow>>
  _enderecosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.enderecos,
    aliasName: 'clientes__id__enderecos__cliente_id',
  );

  $$EnderecosTableProcessedTableManager get enderecosRefs {
    final manager = $$EnderecosTableTableManager(
      $_db,
      $_db.enderecos,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_enderecosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClienteTemporadasTable, List<ClienteTemporadaRow>>
  _clienteTemporadasRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.clienteTemporadas,
    aliasName: 'clientes__id__cliente_temporadas__cliente_id',
  );

  $$ClienteTemporadasTableProcessedTableManager get clienteTemporadasRefs {
    final manager = $$ClienteTemporadasTableTableManager(
      $_db,
      $_db.clienteTemporadas,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _clienteTemporadasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PiscinasTable, List<PiscinaRow>>
  _piscinasRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.piscinas,
    aliasName: 'clientes__id__piscinas__cliente_id',
  );

  $$PiscinasTableProcessedTableManager get piscinasRefs {
    final manager = $$PiscinasTableTableManager(
      $_db,
      $_db.piscinas,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_piscinasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EquipamentosTable, List<EquipamentoRow>>
  _equipamentosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.equipamentos,
    aliasName: 'clientes__id__equipamentos__cliente_id',
  );

  $$EquipamentosTableProcessedTableManager get equipamentosRefs {
    final manager = $$EquipamentosTableTableManager(
      $_db,
      $_db.equipamentos,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_equipamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TarifasEnergiaTable, List<TarifaEnergiaRow>>
  _tarifasEnergiaRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.tarifasEnergia,
    aliasName: 'clientes__id__tarifas_energia__cliente_id',
  );

  $$TarifasEnergiaTableProcessedTableManager get tarifasEnergiaRefs {
    final manager = $$TarifasEnergiaTableTableManager(
      $_db,
      $_db.tarifasEnergia,
    ).filter((f) => f.clienteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tarifasEnergiaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientesTableFilterComposer
    extends Composer<_$AquaplinDb, $ClientesTable> {
  $$ClientesTableFilterComposer({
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

  ColumnFilters<int> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documento => $composableBuilder(
    column: $table.documento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone1 => $composableBuilder(
    column: $table.telefone1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefone2 => $composableBuilder(
    column: $table.telefone2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatsapp => $composableBuilder(
    column: $table.whatsapp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indiceBusca => $composableBuilder(
    column: $table.indiceBusca,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> enderecosRefs(
    Expression<bool> Function($$EnderecosTableFilterComposer f) f,
  ) {
    final $$EnderecosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.enderecos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnderecosTableFilterComposer(
            $db: $db,
            $table: $db.enderecos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> clienteTemporadasRefs(
    Expression<bool> Function($$ClienteTemporadasTableFilterComposer f) f,
  ) {
    final $$ClienteTemporadasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clienteTemporadas,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClienteTemporadasTableFilterComposer(
            $db: $db,
            $table: $db.clienteTemporadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> piscinasRefs(
    Expression<bool> Function($$PiscinasTableFilterComposer f) f,
  ) {
    final $$PiscinasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableFilterComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> equipamentosRefs(
    Expression<bool> Function($$EquipamentosTableFilterComposer f) f,
  ) {
    final $$EquipamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableFilterComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tarifasEnergiaRefs(
    Expression<bool> Function($$TarifasEnergiaTableFilterComposer f) f,
  ) {
    final $$TarifasEnergiaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tarifasEnergia,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TarifasEnergiaTableFilterComposer(
            $db: $db,
            $table: $db.tarifasEnergia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableOrderingComposer
    extends Composer<_$AquaplinDb, $ClientesTable> {
  $$ClientesTableOrderingComposer({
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

  ColumnOrderings<int> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documento => $composableBuilder(
    column: $table.documento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone1 => $composableBuilder(
    column: $table.telefone1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefone2 => $composableBuilder(
    column: $table.telefone2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatsapp => $composableBuilder(
    column: $table.whatsapp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indiceBusca => $composableBuilder(
    column: $table.indiceBusca,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$AquaplinDb, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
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

  GeneratedColumn<int> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get documento =>
      $composableBuilder(column: $table.documento, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get telefone1 =>
      $composableBuilder(column: $table.telefone1, builder: (column) => column);

  GeneratedColumn<String> get telefone2 =>
      $composableBuilder(column: $table.telefone2, builder: (column) => column);

  GeneratedColumn<String> get whatsapp =>
      $composableBuilder(column: $table.whatsapp, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get indiceBusca => $composableBuilder(
    column: $table.indiceBusca,
    builder: (column) => column,
  );

  Expression<T> enderecosRefs<T extends Object>(
    Expression<T> Function($$EnderecosTableAnnotationComposer a) f,
  ) {
    final $$EnderecosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.enderecos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnderecosTableAnnotationComposer(
            $db: $db,
            $table: $db.enderecos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> clienteTemporadasRefs<T extends Object>(
    Expression<T> Function($$ClienteTemporadasTableAnnotationComposer a) f,
  ) {
    final $$ClienteTemporadasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.clienteTemporadas,
          getReferencedColumn: (t) => t.clienteId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ClienteTemporadasTableAnnotationComposer(
                $db: $db,
                $table: $db.clienteTemporadas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> piscinasRefs<T extends Object>(
    Expression<T> Function($$PiscinasTableAnnotationComposer a) f,
  ) {
    final $$PiscinasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableAnnotationComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> equipamentosRefs<T extends Object>(
    Expression<T> Function($$EquipamentosTableAnnotationComposer a) f,
  ) {
    final $$EquipamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tarifasEnergiaRefs<T extends Object>(
    Expression<T> Function($$TarifasEnergiaTableAnnotationComposer a) f,
  ) {
    final $$TarifasEnergiaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tarifasEnergia,
      getReferencedColumn: (t) => t.clienteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TarifasEnergiaTableAnnotationComposer(
            $db: $db,
            $table: $db.tarifasEnergia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $ClientesTable,
          ClienteRow,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (ClienteRow, $$ClientesTableReferences),
          ClienteRow,
          PrefetchHooks Function({
            bool enderecosRefs,
            bool clienteTemporadasRefs,
            bool piscinasRefs,
            bool equipamentosRefs,
            bool tarifasEnergiaRefs,
          })
        > {
  $$ClientesTableTableManager(_$AquaplinDb db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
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
                Value<int> codigo = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> documento = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> telefone1 = const Value.absent(),
                Value<String?> telefone2 = const Value.absent(),
                Value<String?> whatsapp = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<String?> motivoArquivamento = const Value.absent(),
                Value<String> indiceBusca = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientesCompanion(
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
                codigo: codigo,
                nome: nome,
                documento: documento,
                tipo: tipo,
                telefone1: telefone1,
                telefone2: telefone2,
                whatsapp: whatsapp,
                email: email,
                observacoes: observacoes,
                motivoArquivamento: motivoArquivamento,
                indiceBusca: indiceBusca,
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
                required int codigo,
                required String nome,
                Value<String?> documento = const Value.absent(),
                required String tipo,
                Value<String?> telefone1 = const Value.absent(),
                Value<String?> telefone2 = const Value.absent(),
                Value<String?> whatsapp = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<String?> motivoArquivamento = const Value.absent(),
                required String indiceBusca,
                Value<int> rowid = const Value.absent(),
              }) => ClientesCompanion.insert(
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
                codigo: codigo,
                nome: nome,
                documento: documento,
                tipo: tipo,
                telefone1: telefone1,
                telefone2: telefone2,
                whatsapp: whatsapp,
                email: email,
                observacoes: observacoes,
                motivoArquivamento: motivoArquivamento,
                indiceBusca: indiceBusca,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientesTable, ClienteRow>(table),
                  $$ClientesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                enderecosRefs = false,
                clienteTemporadasRefs = false,
                piscinasRefs = false,
                equipamentosRefs = false,
                tarifasEnergiaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (enderecosRefs) db.enderecos,
                    if (clienteTemporadasRefs) db.clienteTemporadas,
                    if (piscinasRefs) db.piscinas,
                    if (equipamentosRefs) db.equipamentos,
                    if (tarifasEnergiaRefs) db.tarifasEnergia,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (enderecosRefs)
                        await $_getPrefetchedDataByColumns<
                          ClienteRow,
                          $ClientesTable,
                          EnderecoRow,
                          $EnderecosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClientesTableReferences
                              ._enderecosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClientesTableReferences(
                                db,
                                table,
                                p0,
                              ).enderecosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cliente_id',
                          typedResults: items,
                        ),
                      if (clienteTemporadasRefs)
                        await $_getPrefetchedDataByColumns<
                          ClienteRow,
                          $ClientesTable,
                          ClienteTemporadaRow,
                          $ClienteTemporadasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClientesTableReferences
                              ._clienteTemporadasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClientesTableReferences(
                                db,
                                table,
                                p0,
                              ).clienteTemporadasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cliente_id',
                          typedResults: items,
                        ),
                      if (piscinasRefs)
                        await $_getPrefetchedDataByColumns<
                          ClienteRow,
                          $ClientesTable,
                          PiscinaRow,
                          $PiscinasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClientesTableReferences
                              ._piscinasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClientesTableReferences(
                                db,
                                table,
                                p0,
                              ).piscinasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cliente_id',
                          typedResults: items,
                        ),
                      if (equipamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          ClienteRow,
                          $ClientesTable,
                          EquipamentoRow,
                          $EquipamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClientesTableReferences
                              ._equipamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClientesTableReferences(
                                db,
                                table,
                                p0,
                              ).equipamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cliente_id',
                          typedResults: items,
                        ),
                      if (tarifasEnergiaRefs)
                        await $_getPrefetchedDataByColumns<
                          ClienteRow,
                          $ClientesTable,
                          TarifaEnergiaRow,
                          $TarifasEnergiaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClientesTableReferences
                              ._tarifasEnergiaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClientesTableReferences(
                                db,
                                table,
                                p0,
                              ).tarifasEnergiaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cliente_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $ClientesTable,
      ClienteRow,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (ClienteRow, $$ClientesTableReferences),
      ClienteRow,
      PrefetchHooks Function({
        bool enderecosRefs,
        bool clienteTemporadasRefs,
        bool piscinasRefs,
        bool equipamentosRefs,
        bool tarifasEnergiaRefs,
      })
    >;
typedef $$EnderecosTableCreateCompanionBuilder = EnderecosCompanion Function({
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
  required String clienteId,
  Value<String?> cep,
  Value<String?> logradouro,
  Value<String?> numero,
  Value<String?> complemento,
  Value<String?> bairro,
  Value<String?> cidade,
  Value<String?> uf,
  Value<String?> referencia,
  Value<bool> principal,
  Value<int> rowid,
});
typedef $$EnderecosTableUpdateCompanionBuilder = EnderecosCompanion Function({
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
  Value<String> clienteId,
  Value<String?> cep,
  Value<String?> logradouro,
  Value<String?> numero,
  Value<String?> complemento,
  Value<String?> bairro,
  Value<String?> cidade,
  Value<String?> uf,
  Value<String?> referencia,
  Value<bool> principal,
  Value<int> rowid,
});

final class $$EnderecosTableReferences
    extends BaseReferences<_$AquaplinDb, $EnderecosTable, EnderecoRow> {
  $$EnderecosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$AquaplinDb db) =>
      db.clientes.createAlias('enderecos__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<String>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PiscinasTable, List<PiscinaRow>>
  _piscinasRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.piscinas,
    aliasName: 'enderecos__id__piscinas__endereco_id',
  );

  $$PiscinasTableProcessedTableManager get piscinasRefs {
    final manager = $$PiscinasTableTableManager(
      $_db,
      $_db.piscinas,
    ).filter((f) => f.enderecoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_piscinasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EnderecosTableFilterComposer
    extends Composer<_$AquaplinDb, $EnderecosTable> {
  $$EnderecosTableFilterComposer({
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

  ColumnFilters<String> get cep => $composableBuilder(
    column: $table.cep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logradouro => $composableBuilder(
    column: $table.logradouro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get complemento => $composableBuilder(
    column: $table.complemento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bairro => $composableBuilder(
    column: $table.bairro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cidade => $composableBuilder(
    column: $table.cidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uf => $composableBuilder(
    column: $table.uf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> piscinasRefs(
    Expression<bool> Function($$PiscinasTableFilterComposer f) f,
  ) {
    final $$PiscinasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.enderecoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableFilterComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnderecosTableOrderingComposer
    extends Composer<_$AquaplinDb, $EnderecosTable> {
  $$EnderecosTableOrderingComposer({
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

  ColumnOrderings<String> get cep => $composableBuilder(
    column: $table.cep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logradouro => $composableBuilder(
    column: $table.logradouro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get complemento => $composableBuilder(
    column: $table.complemento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bairro => $composableBuilder(
    column: $table.bairro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cidade => $composableBuilder(
    column: $table.cidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uf => $composableBuilder(
    column: $table.uf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnderecosTableAnnotationComposer
    extends Composer<_$AquaplinDb, $EnderecosTable> {
  $$EnderecosTableAnnotationComposer({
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

  GeneratedColumn<String> get cep =>
      $composableBuilder(column: $table.cep, builder: (column) => column);

  GeneratedColumn<String> get logradouro => $composableBuilder(
    column: $table.logradouro,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<String> get complemento => $composableBuilder(
    column: $table.complemento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bairro =>
      $composableBuilder(column: $table.bairro, builder: (column) => column);

  GeneratedColumn<String> get cidade =>
      $composableBuilder(column: $table.cidade, builder: (column) => column);

  GeneratedColumn<String> get uf =>
      $composableBuilder(column: $table.uf, builder: (column) => column);

  GeneratedColumn<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> piscinasRefs<T extends Object>(
    Expression<T> Function($$PiscinasTableAnnotationComposer a) f,
  ) {
    final $$PiscinasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.enderecoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableAnnotationComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnderecosTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $EnderecosTable,
          EnderecoRow,
          $$EnderecosTableFilterComposer,
          $$EnderecosTableOrderingComposer,
          $$EnderecosTableAnnotationComposer,
          $$EnderecosTableCreateCompanionBuilder,
          $$EnderecosTableUpdateCompanionBuilder,
          (EnderecoRow, $$EnderecosTableReferences),
          EnderecoRow,
          PrefetchHooks Function({bool clienteId, bool piscinasRefs})
        > {
  $$EnderecosTableTableManager(_$AquaplinDb db, $EnderecosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnderecosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnderecosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnderecosTableAnnotationComposer($db: db, $table: table),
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
                Value<String> clienteId = const Value.absent(),
                Value<String?> cep = const Value.absent(),
                Value<String?> logradouro = const Value.absent(),
                Value<String?> numero = const Value.absent(),
                Value<String?> complemento = const Value.absent(),
                Value<String?> bairro = const Value.absent(),
                Value<String?> cidade = const Value.absent(),
                Value<String?> uf = const Value.absent(),
                Value<String?> referencia = const Value.absent(),
                Value<bool> principal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnderecosCompanion(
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
                clienteId: clienteId,
                cep: cep,
                logradouro: logradouro,
                numero: numero,
                complemento: complemento,
                bairro: bairro,
                cidade: cidade,
                uf: uf,
                referencia: referencia,
                principal: principal,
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
                required String clienteId,
                Value<String?> cep = const Value.absent(),
                Value<String?> logradouro = const Value.absent(),
                Value<String?> numero = const Value.absent(),
                Value<String?> complemento = const Value.absent(),
                Value<String?> bairro = const Value.absent(),
                Value<String?> cidade = const Value.absent(),
                Value<String?> uf = const Value.absent(),
                Value<String?> referencia = const Value.absent(),
                Value<bool> principal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnderecosCompanion.insert(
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
                clienteId: clienteId,
                cep: cep,
                logradouro: logradouro,
                numero: numero,
                complemento: complemento,
                bairro: bairro,
                cidade: cidade,
                uf: uf,
                referencia: referencia,
                principal: principal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnderecosTable, EnderecoRow>(table),
                  $$EnderecosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({clienteId = false, piscinasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (piscinasRefs) db.piscinas],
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
                    if (clienteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.clienteId,
                        referencedTable: $$EnderecosTableReferences
                            ._clienteIdTable(db),
                        referencedColumn: $$EnderecosTableReferences
                            ._clienteIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (piscinasRefs)
                    await $_getPrefetchedDataByColumns<
                      EnderecoRow,
                      $EnderecosTable,
                      PiscinaRow,
                      $PiscinasTable
                    >(
                      currentTable: table,
                      referencedTable: $$EnderecosTableReferences
                          ._piscinasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EnderecosTableReferences(
                            db,
                            table,
                            p0,
                          ).piscinasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'endereco_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EnderecosTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $EnderecosTable,
      EnderecoRow,
      $$EnderecosTableFilterComposer,
      $$EnderecosTableOrderingComposer,
      $$EnderecosTableAnnotationComposer,
      $$EnderecosTableCreateCompanionBuilder,
      $$EnderecosTableUpdateCompanionBuilder,
      (EnderecoRow, $$EnderecosTableReferences),
      EnderecoRow,
      PrefetchHooks Function({bool clienteId, bool piscinasRefs})
    >;
typedef $$TemporadasTableCreateCompanionBuilder = TemporadasCompanion Function({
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
  required DateTime inicio,
  required DateTime fim,
  Value<int> rowid,
});
typedef $$TemporadasTableUpdateCompanionBuilder = TemporadasCompanion Function({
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
  Value<DateTime> inicio,
  Value<DateTime> fim,
  Value<int> rowid,
});

final class $$TemporadasTableReferences
    extends BaseReferences<_$AquaplinDb, $TemporadasTable, TemporadaRow> {
  $$TemporadasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ClienteTemporadasTable, List<ClienteTemporadaRow>>
  _clienteTemporadasRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.clienteTemporadas,
    aliasName: 'temporadas__id__cliente_temporadas__temporada_id',
  );

  $$ClienteTemporadasTableProcessedTableManager get clienteTemporadasRefs {
    final manager = $$ClienteTemporadasTableTableManager(
      $_db,
      $_db.clienteTemporadas,
    ).filter((f) => f.temporadaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _clienteTemporadasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemporadasTableFilterComposer
    extends Composer<_$AquaplinDb, $TemporadasTable> {
  $$TemporadasTableFilterComposer({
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

  ColumnFilters<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fim => $composableBuilder(
    column: $table.fim,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> clienteTemporadasRefs(
    Expression<bool> Function($$ClienteTemporadasTableFilterComposer f) f,
  ) {
    final $$ClienteTemporadasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clienteTemporadas,
      getReferencedColumn: (t) => t.temporadaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClienteTemporadasTableFilterComposer(
            $db: $db,
            $table: $db.clienteTemporadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemporadasTableOrderingComposer
    extends Composer<_$AquaplinDb, $TemporadasTable> {
  $$TemporadasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fim => $composableBuilder(
    column: $table.fim,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemporadasTableAnnotationComposer
    extends Composer<_$AquaplinDb, $TemporadasTable> {
  $$TemporadasTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get inicio =>
      $composableBuilder(column: $table.inicio, builder: (column) => column);

  GeneratedColumn<DateTime> get fim =>
      $composableBuilder(column: $table.fim, builder: (column) => column);

  Expression<T> clienteTemporadasRefs<T extends Object>(
    Expression<T> Function($$ClienteTemporadasTableAnnotationComposer a) f,
  ) {
    final $$ClienteTemporadasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.clienteTemporadas,
          getReferencedColumn: (t) => t.temporadaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ClienteTemporadasTableAnnotationComposer(
                $db: $db,
                $table: $db.clienteTemporadas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TemporadasTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $TemporadasTable,
          TemporadaRow,
          $$TemporadasTableFilterComposer,
          $$TemporadasTableOrderingComposer,
          $$TemporadasTableAnnotationComposer,
          $$TemporadasTableCreateCompanionBuilder,
          $$TemporadasTableUpdateCompanionBuilder,
          (TemporadaRow, $$TemporadasTableReferences),
          TemporadaRow,
          PrefetchHooks Function({bool clienteTemporadasRefs})
        > {
  $$TemporadasTableTableManager(_$AquaplinDb db, $TemporadasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemporadasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemporadasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemporadasTableAnnotationComposer($db: db, $table: table),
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
                Value<DateTime> inicio = const Value.absent(),
                Value<DateTime> fim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemporadasCompanion(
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
                inicio: inicio,
                fim: fim,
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
                required DateTime inicio,
                required DateTime fim,
                Value<int> rowid = const Value.absent(),
              }) => TemporadasCompanion.insert(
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
                inicio: inicio,
                fim: fim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemporadasTable, TemporadaRow>(table),
                  $$TemporadasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({clienteTemporadasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (clienteTemporadasRefs) db.clienteTemporadas,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (clienteTemporadasRefs)
                    await $_getPrefetchedDataByColumns<
                      TemporadaRow,
                      $TemporadasTable,
                      ClienteTemporadaRow,
                      $ClienteTemporadasTable
                    >(
                      currentTable: table,
                      referencedTable: $$TemporadasTableReferences
                          ._clienteTemporadasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TemporadasTableReferences(
                            db,
                            table,
                            p0,
                          ).clienteTemporadasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'temporada_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TemporadasTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $TemporadasTable,
      TemporadaRow,
      $$TemporadasTableFilterComposer,
      $$TemporadasTableOrderingComposer,
      $$TemporadasTableAnnotationComposer,
      $$TemporadasTableCreateCompanionBuilder,
      $$TemporadasTableUpdateCompanionBuilder,
      (TemporadaRow, $$TemporadasTableReferences),
      TemporadaRow,
      PrefetchHooks Function({bool clienteTemporadasRefs})
    >;
typedef $$ClienteTemporadasTableCreateCompanionBuilder =
    ClienteTemporadasCompanion Function({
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
      required String clienteId,
      required String temporadaId,
      required DateTime ativadoEm,
      Value<DateTime?> encerradoEm,
      Value<String?> encerradoPor,
      Value<int> rowid,
    });
typedef $$ClienteTemporadasTableUpdateCompanionBuilder =
    ClienteTemporadasCompanion Function({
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
      Value<String> clienteId,
      Value<String> temporadaId,
      Value<DateTime> ativadoEm,
      Value<DateTime?> encerradoEm,
      Value<String?> encerradoPor,
      Value<int> rowid,
    });

final class $$ClienteTemporadasTableReferences
    extends
        BaseReferences<
          _$AquaplinDb,
          $ClienteTemporadasTable,
          ClienteTemporadaRow
        > {
  $$ClienteTemporadasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClientesTable _clienteIdTable(_$AquaplinDb db) =>
      db.clientes.createAlias('cliente_temporadas__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<String>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TemporadasTable _temporadaIdTable(_$AquaplinDb db) => db.temporadas
      .createAlias('cliente_temporadas__temporada_id__temporadas__id');

  $$TemporadasTableProcessedTableManager get temporadaId {
    final $_column = $_itemColumn<String>('temporada_id')!;

    final manager = $$TemporadasTableTableManager(
      $_db,
      $_db.temporadas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_temporadaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ClienteTemporadasTableFilterComposer
    extends Composer<_$AquaplinDb, $ClienteTemporadasTable> {
  $$ClienteTemporadasTableFilterComposer({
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

  ColumnFilters<DateTime> get ativadoEm => $composableBuilder(
    column: $table.ativadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get encerradoEm => $composableBuilder(
    column: $table.encerradoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encerradoPor => $composableBuilder(
    column: $table.encerradoPor,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TemporadasTableFilterComposer get temporadaId {
    final $$TemporadasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.temporadaId,
      referencedTable: $db.temporadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemporadasTableFilterComposer(
            $db: $db,
            $table: $db.temporadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClienteTemporadasTableOrderingComposer
    extends Composer<_$AquaplinDb, $ClienteTemporadasTable> {
  $$ClienteTemporadasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get ativadoEm => $composableBuilder(
    column: $table.ativadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get encerradoEm => $composableBuilder(
    column: $table.encerradoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encerradoPor => $composableBuilder(
    column: $table.encerradoPor,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TemporadasTableOrderingComposer get temporadaId {
    final $$TemporadasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.temporadaId,
      referencedTable: $db.temporadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemporadasTableOrderingComposer(
            $db: $db,
            $table: $db.temporadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClienteTemporadasTableAnnotationComposer
    extends Composer<_$AquaplinDb, $ClienteTemporadasTable> {
  $$ClienteTemporadasTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get ativadoEm =>
      $composableBuilder(column: $table.ativadoEm, builder: (column) => column);

  GeneratedColumn<DateTime> get encerradoEm => $composableBuilder(
    column: $table.encerradoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get encerradoPor => $composableBuilder(
    column: $table.encerradoPor,
    builder: (column) => column,
  );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TemporadasTableAnnotationComposer get temporadaId {
    final $$TemporadasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.temporadaId,
      referencedTable: $db.temporadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemporadasTableAnnotationComposer(
            $db: $db,
            $table: $db.temporadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClienteTemporadasTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $ClienteTemporadasTable,
          ClienteTemporadaRow,
          $$ClienteTemporadasTableFilterComposer,
          $$ClienteTemporadasTableOrderingComposer,
          $$ClienteTemporadasTableAnnotationComposer,
          $$ClienteTemporadasTableCreateCompanionBuilder,
          $$ClienteTemporadasTableUpdateCompanionBuilder,
          (ClienteTemporadaRow, $$ClienteTemporadasTableReferences),
          ClienteTemporadaRow,
          PrefetchHooks Function({bool clienteId, bool temporadaId})
        > {
  $$ClienteTemporadasTableTableManager(
    _$AquaplinDb db,
    $ClienteTemporadasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClienteTemporadasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClienteTemporadasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClienteTemporadasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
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
                Value<String> clienteId = const Value.absent(),
                Value<String> temporadaId = const Value.absent(),
                Value<DateTime> ativadoEm = const Value.absent(),
                Value<DateTime?> encerradoEm = const Value.absent(),
                Value<String?> encerradoPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClienteTemporadasCompanion(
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
                clienteId: clienteId,
                temporadaId: temporadaId,
                ativadoEm: ativadoEm,
                encerradoEm: encerradoEm,
                encerradoPor: encerradoPor,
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
                required String clienteId,
                required String temporadaId,
                required DateTime ativadoEm,
                Value<DateTime?> encerradoEm = const Value.absent(),
                Value<String?> encerradoPor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClienteTemporadasCompanion.insert(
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
                clienteId: clienteId,
                temporadaId: temporadaId,
                ativadoEm: ativadoEm,
                encerradoEm: encerradoEm,
                encerradoPor: encerradoPor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClienteTemporadasTable, ClienteTemporadaRow>(
                    table,
                  ),
                  $$ClienteTemporadasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({clienteId = false, temporadaId = false}) {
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
                    if (clienteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.clienteId,
                        referencedTable: $$ClienteTemporadasTableReferences
                            ._clienteIdTable(db),
                        referencedColumn: $$ClienteTemporadasTableReferences
                            ._clienteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (temporadaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.temporadaId,
                        referencedTable: $$ClienteTemporadasTableReferences
                            ._temporadaIdTable(db),
                        referencedColumn: $$ClienteTemporadasTableReferences
                            ._temporadaIdTable(db)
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

typedef $$ClienteTemporadasTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $ClienteTemporadasTable,
      ClienteTemporadaRow,
      $$ClienteTemporadasTableFilterComposer,
      $$ClienteTemporadasTableOrderingComposer,
      $$ClienteTemporadasTableAnnotationComposer,
      $$ClienteTemporadasTableCreateCompanionBuilder,
      $$ClienteTemporadasTableUpdateCompanionBuilder,
      (ClienteTemporadaRow, $$ClienteTemporadasTableReferences),
      ClienteTemporadaRow,
      PrefetchHooks Function({bool clienteId, bool temporadaId})
    >;
typedef $$PiscinasTableCreateCompanionBuilder = PiscinasCompanion Function({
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
  required String clienteId,
  Value<String?> enderecoId,
  required String identificacao,
  Value<String?> tipo,
  Value<String?> fabricante,
  Value<String?> material,
  required String formato,
  Value<double?> comprimento,
  Value<double?> largura,
  Value<double?> diametro,
  Value<double?> profundidadeMinima,
  Value<double?> profundidadeMaxima,
  required double profundidadeMedia,
  Value<bool> profundidadeMediaManual,
  required double volumeM3,
  required String memoriaCalculo,
  Value<String?> sistemaTratamento,
  Value<String?> revestimento,
  Value<String?> tipoAgua,
  Value<String?> filtragem,
  Value<String?> cloracao,
  Value<String?> aquecimento,
  Value<bool> hidromassagem,
  Value<bool> cascata,
  Value<bool> iluminacao,
  Value<bool> gerador,
  Value<String?> outrosAcessorios,
  Value<String?> observacoes,
  Value<String?> motivoArquivamento,
  Value<int> rowid,
});
typedef $$PiscinasTableUpdateCompanionBuilder = PiscinasCompanion Function({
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
  Value<String> clienteId,
  Value<String?> enderecoId,
  Value<String> identificacao,
  Value<String?> tipo,
  Value<String?> fabricante,
  Value<String?> material,
  Value<String> formato,
  Value<double?> comprimento,
  Value<double?> largura,
  Value<double?> diametro,
  Value<double?> profundidadeMinima,
  Value<double?> profundidadeMaxima,
  Value<double> profundidadeMedia,
  Value<bool> profundidadeMediaManual,
  Value<double> volumeM3,
  Value<String> memoriaCalculo,
  Value<String?> sistemaTratamento,
  Value<String?> revestimento,
  Value<String?> tipoAgua,
  Value<String?> filtragem,
  Value<String?> cloracao,
  Value<String?> aquecimento,
  Value<bool> hidromassagem,
  Value<bool> cascata,
  Value<bool> iluminacao,
  Value<bool> gerador,
  Value<String?> outrosAcessorios,
  Value<String?> observacoes,
  Value<String?> motivoArquivamento,
  Value<int> rowid,
});

final class $$PiscinasTableReferences
    extends BaseReferences<_$AquaplinDb, $PiscinasTable, PiscinaRow> {
  $$PiscinasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$AquaplinDb db) =>
      db.clientes.createAlias('piscinas__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<String>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EnderecosTable _enderecoIdTable(_$AquaplinDb db) =>
      db.enderecos.createAlias('piscinas__endereco_id__enderecos__id');

  $$EnderecosTableProcessedTableManager? get enderecoId {
    final $_column = $_itemColumn<String>('endereco_id');
    if ($_column == null) return null;
    final manager = $$EnderecosTableTableManager(
      $_db,
      $_db.enderecos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_enderecoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EquipamentosTable, List<EquipamentoRow>>
  _equipamentosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.equipamentos,
    aliasName: 'piscinas__id__equipamentos__piscina_id',
  );

  $$EquipamentosTableProcessedTableManager get equipamentosRefs {
    final manager = $$EquipamentosTableTableManager(
      $_db,
      $_db.equipamentos,
    ).filter((f) => f.piscinaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_equipamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PiscinasTableFilterComposer
    extends Composer<_$AquaplinDb, $PiscinasTable> {
  $$PiscinasTableFilterComposer({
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

  ColumnFilters<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fabricante => $composableBuilder(
    column: $table.fabricante,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formato => $composableBuilder(
    column: $table.formato,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get comprimento => $composableBuilder(
    column: $table.comprimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get largura => $composableBuilder(
    column: $table.largura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diametro => $composableBuilder(
    column: $table.diametro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get profundidadeMinima => $composableBuilder(
    column: $table.profundidadeMinima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get profundidadeMaxima => $composableBuilder(
    column: $table.profundidadeMaxima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get profundidadeMedia => $composableBuilder(
    column: $table.profundidadeMedia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get profundidadeMediaManual => $composableBuilder(
    column: $table.profundidadeMediaManual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volumeM3 => $composableBuilder(
    column: $table.volumeM3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoriaCalculo => $composableBuilder(
    column: $table.memoriaCalculo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sistemaTratamento => $composableBuilder(
    column: $table.sistemaTratamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revestimento => $composableBuilder(
    column: $table.revestimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoAgua => $composableBuilder(
    column: $table.tipoAgua,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filtragem => $composableBuilder(
    column: $table.filtragem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloracao => $composableBuilder(
    column: $table.cloracao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aquecimento => $composableBuilder(
    column: $table.aquecimento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidromassagem => $composableBuilder(
    column: $table.hidromassagem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cascata => $composableBuilder(
    column: $table.cascata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get iluminacao => $composableBuilder(
    column: $table.iluminacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gerador => $composableBuilder(
    column: $table.gerador,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outrosAcessorios => $composableBuilder(
    column: $table.outrosAcessorios,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnderecosTableFilterComposer get enderecoId {
    final $$EnderecosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.enderecoId,
      referencedTable: $db.enderecos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnderecosTableFilterComposer(
            $db: $db,
            $table: $db.enderecos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> equipamentosRefs(
    Expression<bool> Function($$EquipamentosTableFilterComposer f) f,
  ) {
    final $$EquipamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.piscinaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableFilterComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PiscinasTableOrderingComposer
    extends Composer<_$AquaplinDb, $PiscinasTable> {
  $$PiscinasTableOrderingComposer({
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

  ColumnOrderings<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fabricante => $composableBuilder(
    column: $table.fabricante,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formato => $composableBuilder(
    column: $table.formato,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get comprimento => $composableBuilder(
    column: $table.comprimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get largura => $composableBuilder(
    column: $table.largura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diametro => $composableBuilder(
    column: $table.diametro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get profundidadeMinima => $composableBuilder(
    column: $table.profundidadeMinima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get profundidadeMaxima => $composableBuilder(
    column: $table.profundidadeMaxima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get profundidadeMedia => $composableBuilder(
    column: $table.profundidadeMedia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get profundidadeMediaManual => $composableBuilder(
    column: $table.profundidadeMediaManual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volumeM3 => $composableBuilder(
    column: $table.volumeM3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoriaCalculo => $composableBuilder(
    column: $table.memoriaCalculo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sistemaTratamento => $composableBuilder(
    column: $table.sistemaTratamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revestimento => $composableBuilder(
    column: $table.revestimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoAgua => $composableBuilder(
    column: $table.tipoAgua,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filtragem => $composableBuilder(
    column: $table.filtragem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloracao => $composableBuilder(
    column: $table.cloracao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aquecimento => $composableBuilder(
    column: $table.aquecimento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidromassagem => $composableBuilder(
    column: $table.hidromassagem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cascata => $composableBuilder(
    column: $table.cascata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get iluminacao => $composableBuilder(
    column: $table.iluminacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gerador => $composableBuilder(
    column: $table.gerador,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outrosAcessorios => $composableBuilder(
    column: $table.outrosAcessorios,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnderecosTableOrderingComposer get enderecoId {
    final $$EnderecosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.enderecoId,
      referencedTable: $db.enderecos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnderecosTableOrderingComposer(
            $db: $db,
            $table: $db.enderecos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PiscinasTableAnnotationComposer
    extends Composer<_$AquaplinDb, $PiscinasTable> {
  $$PiscinasTableAnnotationComposer({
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

  GeneratedColumn<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get fabricante => $composableBuilder(
    column: $table.fabricante,
    builder: (column) => column,
  );

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);

  GeneratedColumn<String> get formato =>
      $composableBuilder(column: $table.formato, builder: (column) => column);

  GeneratedColumn<double> get comprimento => $composableBuilder(
    column: $table.comprimento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get largura =>
      $composableBuilder(column: $table.largura, builder: (column) => column);

  GeneratedColumn<double> get diametro =>
      $composableBuilder(column: $table.diametro, builder: (column) => column);

  GeneratedColumn<double> get profundidadeMinima => $composableBuilder(
    column: $table.profundidadeMinima,
    builder: (column) => column,
  );

  GeneratedColumn<double> get profundidadeMaxima => $composableBuilder(
    column: $table.profundidadeMaxima,
    builder: (column) => column,
  );

  GeneratedColumn<double> get profundidadeMedia => $composableBuilder(
    column: $table.profundidadeMedia,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get profundidadeMediaManual => $composableBuilder(
    column: $table.profundidadeMediaManual,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volumeM3 =>
      $composableBuilder(column: $table.volumeM3, builder: (column) => column);

  GeneratedColumn<String> get memoriaCalculo => $composableBuilder(
    column: $table.memoriaCalculo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sistemaTratamento => $composableBuilder(
    column: $table.sistemaTratamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revestimento => $composableBuilder(
    column: $table.revestimento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoAgua =>
      $composableBuilder(column: $table.tipoAgua, builder: (column) => column);

  GeneratedColumn<String> get filtragem =>
      $composableBuilder(column: $table.filtragem, builder: (column) => column);

  GeneratedColumn<String> get cloracao =>
      $composableBuilder(column: $table.cloracao, builder: (column) => column);

  GeneratedColumn<String> get aquecimento => $composableBuilder(
    column: $table.aquecimento,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidromassagem => $composableBuilder(
    column: $table.hidromassagem,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get cascata =>
      $composableBuilder(column: $table.cascata, builder: (column) => column);

  GeneratedColumn<bool> get iluminacao => $composableBuilder(
    column: $table.iluminacao,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gerador =>
      $composableBuilder(column: $table.gerador, builder: (column) => column);

  GeneratedColumn<String> get outrosAcessorios => $composableBuilder(
    column: $table.outrosAcessorios,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivoArquivamento => $composableBuilder(
    column: $table.motivoArquivamento,
    builder: (column) => column,
  );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnderecosTableAnnotationComposer get enderecoId {
    final $$EnderecosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.enderecoId,
      referencedTable: $db.enderecos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnderecosTableAnnotationComposer(
            $db: $db,
            $table: $db.enderecos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> equipamentosRefs<T extends Object>(
    Expression<T> Function($$EquipamentosTableAnnotationComposer a) f,
  ) {
    final $$EquipamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.piscinaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PiscinasTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $PiscinasTable,
          PiscinaRow,
          $$PiscinasTableFilterComposer,
          $$PiscinasTableOrderingComposer,
          $$PiscinasTableAnnotationComposer,
          $$PiscinasTableCreateCompanionBuilder,
          $$PiscinasTableUpdateCompanionBuilder,
          (PiscinaRow, $$PiscinasTableReferences),
          PiscinaRow,
          PrefetchHooks Function({
            bool clienteId,
            bool enderecoId,
            bool equipamentosRefs,
          })
        > {
  $$PiscinasTableTableManager(_$AquaplinDb db, $PiscinasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PiscinasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PiscinasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PiscinasTableAnnotationComposer($db: db, $table: table),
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
                Value<String> clienteId = const Value.absent(),
                Value<String?> enderecoId = const Value.absent(),
                Value<String> identificacao = const Value.absent(),
                Value<String?> tipo = const Value.absent(),
                Value<String?> fabricante = const Value.absent(),
                Value<String?> material = const Value.absent(),
                Value<String> formato = const Value.absent(),
                Value<double?> comprimento = const Value.absent(),
                Value<double?> largura = const Value.absent(),
                Value<double?> diametro = const Value.absent(),
                Value<double?> profundidadeMinima = const Value.absent(),
                Value<double?> profundidadeMaxima = const Value.absent(),
                Value<double> profundidadeMedia = const Value.absent(),
                Value<bool> profundidadeMediaManual = const Value.absent(),
                Value<double> volumeM3 = const Value.absent(),
                Value<String> memoriaCalculo = const Value.absent(),
                Value<String?> sistemaTratamento = const Value.absent(),
                Value<String?> revestimento = const Value.absent(),
                Value<String?> tipoAgua = const Value.absent(),
                Value<String?> filtragem = const Value.absent(),
                Value<String?> cloracao = const Value.absent(),
                Value<String?> aquecimento = const Value.absent(),
                Value<bool> hidromassagem = const Value.absent(),
                Value<bool> cascata = const Value.absent(),
                Value<bool> iluminacao = const Value.absent(),
                Value<bool> gerador = const Value.absent(),
                Value<String?> outrosAcessorios = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<String?> motivoArquivamento = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PiscinasCompanion(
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
                clienteId: clienteId,
                enderecoId: enderecoId,
                identificacao: identificacao,
                tipo: tipo,
                fabricante: fabricante,
                material: material,
                formato: formato,
                comprimento: comprimento,
                largura: largura,
                diametro: diametro,
                profundidadeMinima: profundidadeMinima,
                profundidadeMaxima: profundidadeMaxima,
                profundidadeMedia: profundidadeMedia,
                profundidadeMediaManual: profundidadeMediaManual,
                volumeM3: volumeM3,
                memoriaCalculo: memoriaCalculo,
                sistemaTratamento: sistemaTratamento,
                revestimento: revestimento,
                tipoAgua: tipoAgua,
                filtragem: filtragem,
                cloracao: cloracao,
                aquecimento: aquecimento,
                hidromassagem: hidromassagem,
                cascata: cascata,
                iluminacao: iluminacao,
                gerador: gerador,
                outrosAcessorios: outrosAcessorios,
                observacoes: observacoes,
                motivoArquivamento: motivoArquivamento,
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
                required String clienteId,
                Value<String?> enderecoId = const Value.absent(),
                required String identificacao,
                Value<String?> tipo = const Value.absent(),
                Value<String?> fabricante = const Value.absent(),
                Value<String?> material = const Value.absent(),
                required String formato,
                Value<double?> comprimento = const Value.absent(),
                Value<double?> largura = const Value.absent(),
                Value<double?> diametro = const Value.absent(),
                Value<double?> profundidadeMinima = const Value.absent(),
                Value<double?> profundidadeMaxima = const Value.absent(),
                required double profundidadeMedia,
                Value<bool> profundidadeMediaManual = const Value.absent(),
                required double volumeM3,
                required String memoriaCalculo,
                Value<String?> sistemaTratamento = const Value.absent(),
                Value<String?> revestimento = const Value.absent(),
                Value<String?> tipoAgua = const Value.absent(),
                Value<String?> filtragem = const Value.absent(),
                Value<String?> cloracao = const Value.absent(),
                Value<String?> aquecimento = const Value.absent(),
                Value<bool> hidromassagem = const Value.absent(),
                Value<bool> cascata = const Value.absent(),
                Value<bool> iluminacao = const Value.absent(),
                Value<bool> gerador = const Value.absent(),
                Value<String?> outrosAcessorios = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<String?> motivoArquivamento = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PiscinasCompanion.insert(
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
                clienteId: clienteId,
                enderecoId: enderecoId,
                identificacao: identificacao,
                tipo: tipo,
                fabricante: fabricante,
                material: material,
                formato: formato,
                comprimento: comprimento,
                largura: largura,
                diametro: diametro,
                profundidadeMinima: profundidadeMinima,
                profundidadeMaxima: profundidadeMaxima,
                profundidadeMedia: profundidadeMedia,
                profundidadeMediaManual: profundidadeMediaManual,
                volumeM3: volumeM3,
                memoriaCalculo: memoriaCalculo,
                sistemaTratamento: sistemaTratamento,
                revestimento: revestimento,
                tipoAgua: tipoAgua,
                filtragem: filtragem,
                cloracao: cloracao,
                aquecimento: aquecimento,
                hidromassagem: hidromassagem,
                cascata: cascata,
                iluminacao: iluminacao,
                gerador: gerador,
                outrosAcessorios: outrosAcessorios,
                observacoes: observacoes,
                motivoArquivamento: motivoArquivamento,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PiscinasTable, PiscinaRow>(table),
                  $$PiscinasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clienteId = false,
                enderecoId = false,
                equipamentosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (equipamentosRefs) db.equipamentos,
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
                        if (clienteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clienteId,
                            referencedTable: $$PiscinasTableReferences
                                ._clienteIdTable(db),
                            referencedColumn: $$PiscinasTableReferences
                                ._clienteIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (enderecoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.enderecoId,
                            referencedTable: $$PiscinasTableReferences
                                ._enderecoIdTable(db),
                            referencedColumn: $$PiscinasTableReferences
                                ._enderecoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (equipamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          PiscinaRow,
                          $PiscinasTable,
                          EquipamentoRow,
                          $EquipamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PiscinasTableReferences
                              ._equipamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PiscinasTableReferences(
                                db,
                                table,
                                p0,
                              ).equipamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'piscina_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PiscinasTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $PiscinasTable,
      PiscinaRow,
      $$PiscinasTableFilterComposer,
      $$PiscinasTableOrderingComposer,
      $$PiscinasTableAnnotationComposer,
      $$PiscinasTableCreateCompanionBuilder,
      $$PiscinasTableUpdateCompanionBuilder,
      (PiscinaRow, $$PiscinasTableReferences),
      PiscinaRow,
      PrefetchHooks Function({
        bool clienteId,
        bool enderecoId,
        bool equipamentosRefs,
      })
    >;
typedef $$CategoriasEquipamentoTableCreateCompanionBuilder =
    CategoriasEquipamentoCompanion Function({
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
      required String grupo,
      required String nome,
      Value<bool> padrao,
      Value<int> rowid,
    });
typedef $$CategoriasEquipamentoTableUpdateCompanionBuilder =
    CategoriasEquipamentoCompanion Function({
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
      Value<String> grupo,
      Value<String> nome,
      Value<bool> padrao,
      Value<int> rowid,
    });

final class $$CategoriasEquipamentoTableReferences
    extends
        BaseReferences<
          _$AquaplinDb,
          $CategoriasEquipamentoTable,
          CategoriaEquipamentoRow
        > {
  $$CategoriasEquipamentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$EquipamentosTable, List<EquipamentoRow>>
  _equipamentosRefsTable(_$AquaplinDb db) => MultiTypedResultKey.fromTable(
    db.equipamentos,
    aliasName: 'categorias_equipamento__id__equipamentos__categoria_id',
  );

  $$EquipamentosTableProcessedTableManager get equipamentosRefs {
    final manager = $$EquipamentosTableTableManager(
      $_db,
      $_db.equipamentos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_equipamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasEquipamentoTableFilterComposer
    extends Composer<_$AquaplinDb, $CategoriasEquipamentoTable> {
  $$CategoriasEquipamentoTableFilterComposer({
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

  ColumnFilters<String> get grupo => $composableBuilder(
    column: $table.grupo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get padrao => $composableBuilder(
    column: $table.padrao,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> equipamentosRefs(
    Expression<bool> Function($$EquipamentosTableFilterComposer f) f,
  ) {
    final $$EquipamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableFilterComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasEquipamentoTableOrderingComposer
    extends Composer<_$AquaplinDb, $CategoriasEquipamentoTable> {
  $$CategoriasEquipamentoTableOrderingComposer({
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

  ColumnOrderings<String> get grupo => $composableBuilder(
    column: $table.grupo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get padrao => $composableBuilder(
    column: $table.padrao,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasEquipamentoTableAnnotationComposer
    extends Composer<_$AquaplinDb, $CategoriasEquipamentoTable> {
  $$CategoriasEquipamentoTableAnnotationComposer({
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

  GeneratedColumn<String> get grupo =>
      $composableBuilder(column: $table.grupo, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<bool> get padrao =>
      $composableBuilder(column: $table.padrao, builder: (column) => column);

  Expression<T> equipamentosRefs<T extends Object>(
    Expression<T> Function($$EquipamentosTableAnnotationComposer a) f,
  ) {
    final $$EquipamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasEquipamentoTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $CategoriasEquipamentoTable,
          CategoriaEquipamentoRow,
          $$CategoriasEquipamentoTableFilterComposer,
          $$CategoriasEquipamentoTableOrderingComposer,
          $$CategoriasEquipamentoTableAnnotationComposer,
          $$CategoriasEquipamentoTableCreateCompanionBuilder,
          $$CategoriasEquipamentoTableUpdateCompanionBuilder,
          (CategoriaEquipamentoRow, $$CategoriasEquipamentoTableReferences),
          CategoriaEquipamentoRow,
          PrefetchHooks Function({bool equipamentosRefs})
        > {
  $$CategoriasEquipamentoTableTableManager(
    _$AquaplinDb db,
    $CategoriasEquipamentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasEquipamentoTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CategoriasEquipamentoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CategoriasEquipamentoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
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
                Value<String> grupo = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<bool> padrao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasEquipamentoCompanion(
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
                grupo: grupo,
                nome: nome,
                padrao: padrao,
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
                required String grupo,
                required String nome,
                Value<bool> padrao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasEquipamentoCompanion.insert(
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
                grupo: grupo,
                nome: nome,
                padrao: padrao,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CategoriasEquipamentoTable,
                    CategoriaEquipamentoRow
                  >(table),
                  $$CategoriasEquipamentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({equipamentosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (equipamentosRefs) db.equipamentos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (equipamentosRefs)
                    await $_getPrefetchedDataByColumns<
                      CategoriaEquipamentoRow,
                      $CategoriasEquipamentoTable,
                      EquipamentoRow,
                      $EquipamentosTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasEquipamentoTableReferences
                          ._equipamentosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasEquipamentoTableReferences(
                            db,
                            table,
                            p0,
                          ).equipamentosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriasEquipamentoTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $CategoriasEquipamentoTable,
      CategoriaEquipamentoRow,
      $$CategoriasEquipamentoTableFilterComposer,
      $$CategoriasEquipamentoTableOrderingComposer,
      $$CategoriasEquipamentoTableAnnotationComposer,
      $$CategoriasEquipamentoTableCreateCompanionBuilder,
      $$CategoriasEquipamentoTableUpdateCompanionBuilder,
      (CategoriaEquipamentoRow, $$CategoriasEquipamentoTableReferences),
      CategoriaEquipamentoRow,
      PrefetchHooks Function({bool equipamentosRefs})
    >;
typedef $$EquipamentosTableCreateCompanionBuilder =
    EquipamentosCompanion Function({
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
      required String clienteId,
      Value<String?> piscinaId,
      required String categoriaId,
      required String identificacao,
      Value<String?> nome,
      Value<String?> marca,
      Value<String?> modelo,
      Value<String?> numeroSerie,
      Value<double?> potenciaValor,
      Value<String?> potenciaUnidade,
      Value<String?> tensao,
      Value<DateTime?> dataInstalacao,
      Value<String?> estadoConservacao,
      Value<String> situacao,
      Value<DateTime?> retiradoEm,
      Value<String?> motivoRetirada,
      Value<String?> substituidoPorId,
      Value<String?> observacoes,
      Value<int> rowid,
    });
typedef $$EquipamentosTableUpdateCompanionBuilder =
    EquipamentosCompanion Function({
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
      Value<String> clienteId,
      Value<String?> piscinaId,
      Value<String> categoriaId,
      Value<String> identificacao,
      Value<String?> nome,
      Value<String?> marca,
      Value<String?> modelo,
      Value<String?> numeroSerie,
      Value<double?> potenciaValor,
      Value<String?> potenciaUnidade,
      Value<String?> tensao,
      Value<DateTime?> dataInstalacao,
      Value<String?> estadoConservacao,
      Value<String> situacao,
      Value<DateTime?> retiradoEm,
      Value<String?> motivoRetirada,
      Value<String?> substituidoPorId,
      Value<String?> observacoes,
      Value<int> rowid,
    });

final class $$EquipamentosTableReferences
    extends BaseReferences<_$AquaplinDb, $EquipamentosTable, EquipamentoRow> {
  $$EquipamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientesTable _clienteIdTable(_$AquaplinDb db) =>
      db.clientes.createAlias('equipamentos__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<String>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PiscinasTable _piscinaIdTable(_$AquaplinDb db) =>
      db.piscinas.createAlias('equipamentos__piscina_id__piscinas__id');

  $$PiscinasTableProcessedTableManager? get piscinaId {
    final $_column = $_itemColumn<String>('piscina_id');
    if ($_column == null) return null;
    final manager = $$PiscinasTableTableManager(
      $_db,
      $_db.piscinas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_piscinaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasEquipamentoTable _categoriaIdTable(_$AquaplinDb db) => db
      .categoriasEquipamento
      .createAlias('equipamentos__categoria_id__categorias_equipamento__id');

  $$CategoriasEquipamentoTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id')!;

    final manager = $$CategoriasEquipamentoTableTableManager(
      $_db,
      $_db.categoriasEquipamento,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $RegimesFuncionamentoTable,
    List<RegimeFuncionamentoRow>
  >
  _regimesFuncionamentoRefsTable(_$AquaplinDb db) =>
      MultiTypedResultKey.fromTable(
        db.regimesFuncionamento,
        aliasName: 'equipamentos__id__regimes_funcionamento__equipamento_id',
      );

  $$RegimesFuncionamentoTableProcessedTableManager
  get regimesFuncionamentoRefs {
    final manager = $$RegimesFuncionamentoTableTableManager(
      $_db,
      $_db.regimesFuncionamento,
    ).filter((f) => f.equipamentoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _regimesFuncionamentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EquipamentosTableFilterComposer
    extends Composer<_$AquaplinDb, $EquipamentosTable> {
  $$EquipamentosTableFilterComposer({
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

  ColumnFilters<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroSerie => $composableBuilder(
    column: $table.numeroSerie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potenciaValor => $composableBuilder(
    column: $table.potenciaValor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get potenciaUnidade => $composableBuilder(
    column: $table.potenciaUnidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tensao => $composableBuilder(
    column: $table.tensao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataInstalacao => $composableBuilder(
    column: $table.dataInstalacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estadoConservacao => $composableBuilder(
    column: $table.estadoConservacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get situacao => $composableBuilder(
    column: $table.situacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get retiradoEm => $composableBuilder(
    column: $table.retiradoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoRetirada => $composableBuilder(
    column: $table.motivoRetirada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get substituidoPorId => $composableBuilder(
    column: $table.substituidoPorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PiscinasTableFilterComposer get piscinaId {
    final $$PiscinasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.piscinaId,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableFilterComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasEquipamentoTableFilterComposer get categoriaId {
    final $$CategoriasEquipamentoTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoriaId,
          referencedTable: $db.categoriasEquipamento,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoriasEquipamentoTableFilterComposer(
                $db: $db,
                $table: $db.categoriasEquipamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> regimesFuncionamentoRefs(
    Expression<bool> Function($$RegimesFuncionamentoTableFilterComposer f) f,
  ) {
    final $$RegimesFuncionamentoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.regimesFuncionamento,
      getReferencedColumn: (t) => t.equipamentoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegimesFuncionamentoTableFilterComposer(
            $db: $db,
            $table: $db.regimesFuncionamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EquipamentosTableOrderingComposer
    extends Composer<_$AquaplinDb, $EquipamentosTable> {
  $$EquipamentosTableOrderingComposer({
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

  ColumnOrderings<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marca => $composableBuilder(
    column: $table.marca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroSerie => $composableBuilder(
    column: $table.numeroSerie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potenciaValor => $composableBuilder(
    column: $table.potenciaValor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get potenciaUnidade => $composableBuilder(
    column: $table.potenciaUnidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tensao => $composableBuilder(
    column: $table.tensao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataInstalacao => $composableBuilder(
    column: $table.dataInstalacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estadoConservacao => $composableBuilder(
    column: $table.estadoConservacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get situacao => $composableBuilder(
    column: $table.situacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get retiradoEm => $composableBuilder(
    column: $table.retiradoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoRetirada => $composableBuilder(
    column: $table.motivoRetirada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get substituidoPorId => $composableBuilder(
    column: $table.substituidoPorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PiscinasTableOrderingComposer get piscinaId {
    final $$PiscinasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.piscinaId,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableOrderingComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasEquipamentoTableOrderingComposer get categoriaId {
    final $$CategoriasEquipamentoTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoriaId,
          referencedTable: $db.categoriasEquipamento,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoriasEquipamentoTableOrderingComposer(
                $db: $db,
                $table: $db.categoriasEquipamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$EquipamentosTableAnnotationComposer
    extends Composer<_$AquaplinDb, $EquipamentosTable> {
  $$EquipamentosTableAnnotationComposer({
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

  GeneratedColumn<String> get identificacao => $composableBuilder(
    column: $table.identificacao,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get marca =>
      $composableBuilder(column: $table.marca, builder: (column) => column);

  GeneratedColumn<String> get modelo =>
      $composableBuilder(column: $table.modelo, builder: (column) => column);

  GeneratedColumn<String> get numeroSerie => $composableBuilder(
    column: $table.numeroSerie,
    builder: (column) => column,
  );

  GeneratedColumn<double> get potenciaValor => $composableBuilder(
    column: $table.potenciaValor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get potenciaUnidade => $composableBuilder(
    column: $table.potenciaUnidade,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tensao =>
      $composableBuilder(column: $table.tensao, builder: (column) => column);

  GeneratedColumn<DateTime> get dataInstalacao => $composableBuilder(
    column: $table.dataInstalacao,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estadoConservacao => $composableBuilder(
    column: $table.estadoConservacao,
    builder: (column) => column,
  );

  GeneratedColumn<String> get situacao =>
      $composableBuilder(column: $table.situacao, builder: (column) => column);

  GeneratedColumn<DateTime> get retiradoEm => $composableBuilder(
    column: $table.retiradoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivoRetirada => $composableBuilder(
    column: $table.motivoRetirada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get substituidoPorId => $composableBuilder(
    column: $table.substituidoPorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PiscinasTableAnnotationComposer get piscinaId {
    final $$PiscinasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.piscinaId,
      referencedTable: $db.piscinas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PiscinasTableAnnotationComposer(
            $db: $db,
            $table: $db.piscinas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasEquipamentoTableAnnotationComposer get categoriaId {
    final $$CategoriasEquipamentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoriaId,
          referencedTable: $db.categoriasEquipamento,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoriasEquipamentoTableAnnotationComposer(
                $db: $db,
                $table: $db.categoriasEquipamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> regimesFuncionamentoRefs<T extends Object>(
    Expression<T> Function($$RegimesFuncionamentoTableAnnotationComposer a) f,
  ) {
    final $$RegimesFuncionamentoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.regimesFuncionamento,
          getReferencedColumn: (t) => t.equipamentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RegimesFuncionamentoTableAnnotationComposer(
                $db: $db,
                $table: $db.regimesFuncionamento,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EquipamentosTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $EquipamentosTable,
          EquipamentoRow,
          $$EquipamentosTableFilterComposer,
          $$EquipamentosTableOrderingComposer,
          $$EquipamentosTableAnnotationComposer,
          $$EquipamentosTableCreateCompanionBuilder,
          $$EquipamentosTableUpdateCompanionBuilder,
          (EquipamentoRow, $$EquipamentosTableReferences),
          EquipamentoRow,
          PrefetchHooks Function({
            bool clienteId,
            bool piscinaId,
            bool categoriaId,
            bool regimesFuncionamentoRefs,
          })
        > {
  $$EquipamentosTableTableManager(_$AquaplinDb db, $EquipamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquipamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquipamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquipamentosTableAnnotationComposer($db: db, $table: table),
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
                Value<String> clienteId = const Value.absent(),
                Value<String?> piscinaId = const Value.absent(),
                Value<String> categoriaId = const Value.absent(),
                Value<String> identificacao = const Value.absent(),
                Value<String?> nome = const Value.absent(),
                Value<String?> marca = const Value.absent(),
                Value<String?> modelo = const Value.absent(),
                Value<String?> numeroSerie = const Value.absent(),
                Value<double?> potenciaValor = const Value.absent(),
                Value<String?> potenciaUnidade = const Value.absent(),
                Value<String?> tensao = const Value.absent(),
                Value<DateTime?> dataInstalacao = const Value.absent(),
                Value<String?> estadoConservacao = const Value.absent(),
                Value<String> situacao = const Value.absent(),
                Value<DateTime?> retiradoEm = const Value.absent(),
                Value<String?> motivoRetirada = const Value.absent(),
                Value<String?> substituidoPorId = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquipamentosCompanion(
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
                clienteId: clienteId,
                piscinaId: piscinaId,
                categoriaId: categoriaId,
                identificacao: identificacao,
                nome: nome,
                marca: marca,
                modelo: modelo,
                numeroSerie: numeroSerie,
                potenciaValor: potenciaValor,
                potenciaUnidade: potenciaUnidade,
                tensao: tensao,
                dataInstalacao: dataInstalacao,
                estadoConservacao: estadoConservacao,
                situacao: situacao,
                retiradoEm: retiradoEm,
                motivoRetirada: motivoRetirada,
                substituidoPorId: substituidoPorId,
                observacoes: observacoes,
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
                required String clienteId,
                Value<String?> piscinaId = const Value.absent(),
                required String categoriaId,
                required String identificacao,
                Value<String?> nome = const Value.absent(),
                Value<String?> marca = const Value.absent(),
                Value<String?> modelo = const Value.absent(),
                Value<String?> numeroSerie = const Value.absent(),
                Value<double?> potenciaValor = const Value.absent(),
                Value<String?> potenciaUnidade = const Value.absent(),
                Value<String?> tensao = const Value.absent(),
                Value<DateTime?> dataInstalacao = const Value.absent(),
                Value<String?> estadoConservacao = const Value.absent(),
                Value<String> situacao = const Value.absent(),
                Value<DateTime?> retiradoEm = const Value.absent(),
                Value<String?> motivoRetirada = const Value.absent(),
                Value<String?> substituidoPorId = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquipamentosCompanion.insert(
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
                clienteId: clienteId,
                piscinaId: piscinaId,
                categoriaId: categoriaId,
                identificacao: identificacao,
                nome: nome,
                marca: marca,
                modelo: modelo,
                numeroSerie: numeroSerie,
                potenciaValor: potenciaValor,
                potenciaUnidade: potenciaUnidade,
                tensao: tensao,
                dataInstalacao: dataInstalacao,
                estadoConservacao: estadoConservacao,
                situacao: situacao,
                retiradoEm: retiradoEm,
                motivoRetirada: motivoRetirada,
                substituidoPorId: substituidoPorId,
                observacoes: observacoes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquipamentosTable, EquipamentoRow>(table),
                  $$EquipamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clienteId = false,
                piscinaId = false,
                categoriaId = false,
                regimesFuncionamentoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (regimesFuncionamentoRefs) db.regimesFuncionamento,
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
                        if (clienteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clienteId,
                            referencedTable: $$EquipamentosTableReferences
                                ._clienteIdTable(db),
                            referencedColumn: $$EquipamentosTableReferences
                                ._clienteIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (piscinaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.piscinaId,
                            referencedTable: $$EquipamentosTableReferences
                                ._piscinaIdTable(db),
                            referencedColumn: $$EquipamentosTableReferences
                                ._piscinaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$EquipamentosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$EquipamentosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (regimesFuncionamentoRefs)
                        await $_getPrefetchedDataByColumns<
                          EquipamentoRow,
                          $EquipamentosTable,
                          RegimeFuncionamentoRow,
                          $RegimesFuncionamentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$EquipamentosTableReferences
                              ._regimesFuncionamentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EquipamentosTableReferences(
                                db,
                                table,
                                p0,
                              ).regimesFuncionamentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'equipamento_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EquipamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $EquipamentosTable,
      EquipamentoRow,
      $$EquipamentosTableFilterComposer,
      $$EquipamentosTableOrderingComposer,
      $$EquipamentosTableAnnotationComposer,
      $$EquipamentosTableCreateCompanionBuilder,
      $$EquipamentosTableUpdateCompanionBuilder,
      (EquipamentoRow, $$EquipamentosTableReferences),
      EquipamentoRow,
      PrefetchHooks Function({
        bool clienteId,
        bool piscinaId,
        bool categoriaId,
        bool regimesFuncionamentoRefs,
      })
    >;
typedef $$RegimesFuncionamentoTableCreateCompanionBuilder =
    RegimesFuncionamentoCompanion Function({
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
      required String equipamentoId,
      Value<int> quantidade,
      required double horasDia,
      required double diasMes,
      required DateTime vigenteDesde,
      Value<DateTime?> vigenteAte,
      Value<int> rowid,
    });
typedef $$RegimesFuncionamentoTableUpdateCompanionBuilder =
    RegimesFuncionamentoCompanion Function({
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
      Value<String> equipamentoId,
      Value<int> quantidade,
      Value<double> horasDia,
      Value<double> diasMes,
      Value<DateTime> vigenteDesde,
      Value<DateTime?> vigenteAte,
      Value<int> rowid,
    });

final class $$RegimesFuncionamentoTableReferences
    extends
        BaseReferences<
          _$AquaplinDb,
          $RegimesFuncionamentoTable,
          RegimeFuncionamentoRow
        > {
  $$RegimesFuncionamentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EquipamentosTable _equipamentoIdTable(_$AquaplinDb db) => db
      .equipamentos
      .createAlias('regimes_funcionamento__equipamento_id__equipamentos__id');

  $$EquipamentosTableProcessedTableManager get equipamentoId {
    final $_column = $_itemColumn<String>('equipamento_id')!;

    final manager = $$EquipamentosTableTableManager(
      $_db,
      $_db.equipamentos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_equipamentoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RegimesFuncionamentoTableFilterComposer
    extends Composer<_$AquaplinDb, $RegimesFuncionamentoTable> {
  $$RegimesFuncionamentoTableFilterComposer({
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

  ColumnFilters<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get horasDia => $composableBuilder(
    column: $table.horasDia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diasMes => $composableBuilder(
    column: $table.diasMes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vigenteAte => $composableBuilder(
    column: $table.vigenteAte,
    builder: (column) => ColumnFilters(column),
  );

  $$EquipamentosTableFilterComposer get equipamentoId {
    final $$EquipamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipamentoId,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableFilterComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegimesFuncionamentoTableOrderingComposer
    extends Composer<_$AquaplinDb, $RegimesFuncionamentoTable> {
  $$RegimesFuncionamentoTableOrderingComposer({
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

  ColumnOrderings<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get horasDia => $composableBuilder(
    column: $table.horasDia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diasMes => $composableBuilder(
    column: $table.diasMes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vigenteAte => $composableBuilder(
    column: $table.vigenteAte,
    builder: (column) => ColumnOrderings(column),
  );

  $$EquipamentosTableOrderingComposer get equipamentoId {
    final $$EquipamentosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipamentoId,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableOrderingComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegimesFuncionamentoTableAnnotationComposer
    extends Composer<_$AquaplinDb, $RegimesFuncionamentoTable> {
  $$RegimesFuncionamentoTableAnnotationComposer({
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

  GeneratedColumn<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<double> get horasDia =>
      $composableBuilder(column: $table.horasDia, builder: (column) => column);

  GeneratedColumn<double> get diasMes =>
      $composableBuilder(column: $table.diasMes, builder: (column) => column);

  GeneratedColumn<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get vigenteAte => $composableBuilder(
    column: $table.vigenteAte,
    builder: (column) => column,
  );

  $$EquipamentosTableAnnotationComposer get equipamentoId {
    final $$EquipamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipamentoId,
      referencedTable: $db.equipamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.equipamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegimesFuncionamentoTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $RegimesFuncionamentoTable,
          RegimeFuncionamentoRow,
          $$RegimesFuncionamentoTableFilterComposer,
          $$RegimesFuncionamentoTableOrderingComposer,
          $$RegimesFuncionamentoTableAnnotationComposer,
          $$RegimesFuncionamentoTableCreateCompanionBuilder,
          $$RegimesFuncionamentoTableUpdateCompanionBuilder,
          (RegimeFuncionamentoRow, $$RegimesFuncionamentoTableReferences),
          RegimeFuncionamentoRow,
          PrefetchHooks Function({bool equipamentoId})
        > {
  $$RegimesFuncionamentoTableTableManager(
    _$AquaplinDb db,
    $RegimesFuncionamentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegimesFuncionamentoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegimesFuncionamentoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RegimesFuncionamentoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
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
                Value<String> equipamentoId = const Value.absent(),
                Value<int> quantidade = const Value.absent(),
                Value<double> horasDia = const Value.absent(),
                Value<double> diasMes = const Value.absent(),
                Value<DateTime> vigenteDesde = const Value.absent(),
                Value<DateTime?> vigenteAte = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegimesFuncionamentoCompanion(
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
                equipamentoId: equipamentoId,
                quantidade: quantidade,
                horasDia: horasDia,
                diasMes: diasMes,
                vigenteDesde: vigenteDesde,
                vigenteAte: vigenteAte,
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
                required String equipamentoId,
                Value<int> quantidade = const Value.absent(),
                required double horasDia,
                required double diasMes,
                required DateTime vigenteDesde,
                Value<DateTime?> vigenteAte = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegimesFuncionamentoCompanion.insert(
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
                equipamentoId: equipamentoId,
                quantidade: quantidade,
                horasDia: horasDia,
                diasMes: diasMes,
                vigenteDesde: vigenteDesde,
                vigenteAte: vigenteAte,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RegimesFuncionamentoTable,
                    RegimeFuncionamentoRow
                  >(table),
                  $$RegimesFuncionamentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({equipamentoId = false}) {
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
                    if (equipamentoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.equipamentoId,
                        referencedTable: $$RegimesFuncionamentoTableReferences
                            ._equipamentoIdTable(db),
                        referencedColumn: $$RegimesFuncionamentoTableReferences
                            ._equipamentoIdTable(db)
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

typedef $$RegimesFuncionamentoTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $RegimesFuncionamentoTable,
      RegimeFuncionamentoRow,
      $$RegimesFuncionamentoTableFilterComposer,
      $$RegimesFuncionamentoTableOrderingComposer,
      $$RegimesFuncionamentoTableAnnotationComposer,
      $$RegimesFuncionamentoTableCreateCompanionBuilder,
      $$RegimesFuncionamentoTableUpdateCompanionBuilder,
      (RegimeFuncionamentoRow, $$RegimesFuncionamentoTableReferences),
      RegimeFuncionamentoRow,
      PrefetchHooks Function({bool equipamentoId})
    >;
typedef $$TarifasEnergiaTableCreateCompanionBuilder =
    TarifasEnergiaCompanion Function({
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
      required String clienteId,
      required double valorKwh,
      required DateTime vigenteDesde,
      Value<int> rowid,
    });
typedef $$TarifasEnergiaTableUpdateCompanionBuilder =
    TarifasEnergiaCompanion Function({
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
      Value<String> clienteId,
      Value<double> valorKwh,
      Value<DateTime> vigenteDesde,
      Value<int> rowid,
    });

final class $$TarifasEnergiaTableReferences
    extends
        BaseReferences<_$AquaplinDb, $TarifasEnergiaTable, TarifaEnergiaRow> {
  $$TarifasEnergiaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClientesTable _clienteIdTable(_$AquaplinDb db) =>
      db.clientes.createAlias('tarifas_energia__cliente_id__clientes__id');

  $$ClientesTableProcessedTableManager get clienteId {
    final $_column = $_itemColumn<String>('cliente_id')!;

    final manager = $$ClientesTableTableManager(
      $_db,
      $_db.clientes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clienteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TarifasEnergiaTableFilterComposer
    extends Composer<_$AquaplinDb, $TarifasEnergiaTable> {
  $$TarifasEnergiaTableFilterComposer({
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

  ColumnFilters<double> get valorKwh => $composableBuilder(
    column: $table.valorKwh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientesTableFilterComposer get clienteId {
    final $$ClientesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableFilterComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TarifasEnergiaTableOrderingComposer
    extends Composer<_$AquaplinDb, $TarifasEnergiaTable> {
  $$TarifasEnergiaTableOrderingComposer({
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

  ColumnOrderings<double> get valorKwh => $composableBuilder(
    column: $table.valorKwh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientesTableOrderingComposer get clienteId {
    final $$ClientesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableOrderingComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TarifasEnergiaTableAnnotationComposer
    extends Composer<_$AquaplinDb, $TarifasEnergiaTable> {
  $$TarifasEnergiaTableAnnotationComposer({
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

  GeneratedColumn<double> get valorKwh =>
      $composableBuilder(column: $table.valorKwh, builder: (column) => column);

  GeneratedColumn<DateTime> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => column,
  );

  $$ClientesTableAnnotationComposer get clienteId {
    final $$ClientesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clienteId,
      referencedTable: $db.clientes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientesTableAnnotationComposer(
            $db: $db,
            $table: $db.clientes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TarifasEnergiaTableTableManager
    extends
        RootTableManager<
          _$AquaplinDb,
          $TarifasEnergiaTable,
          TarifaEnergiaRow,
          $$TarifasEnergiaTableFilterComposer,
          $$TarifasEnergiaTableOrderingComposer,
          $$TarifasEnergiaTableAnnotationComposer,
          $$TarifasEnergiaTableCreateCompanionBuilder,
          $$TarifasEnergiaTableUpdateCompanionBuilder,
          (TarifaEnergiaRow, $$TarifasEnergiaTableReferences),
          TarifaEnergiaRow,
          PrefetchHooks Function({bool clienteId})
        > {
  $$TarifasEnergiaTableTableManager(_$AquaplinDb db, $TarifasEnergiaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TarifasEnergiaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TarifasEnergiaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TarifasEnergiaTableAnnotationComposer($db: db, $table: table),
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
                Value<String> clienteId = const Value.absent(),
                Value<double> valorKwh = const Value.absent(),
                Value<DateTime> vigenteDesde = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TarifasEnergiaCompanion(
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
                clienteId: clienteId,
                valorKwh: valorKwh,
                vigenteDesde: vigenteDesde,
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
                required String clienteId,
                required double valorKwh,
                required DateTime vigenteDesde,
                Value<int> rowid = const Value.absent(),
              }) => TarifasEnergiaCompanion.insert(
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
                clienteId: clienteId,
                valorKwh: valorKwh,
                vigenteDesde: vigenteDesde,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TarifasEnergiaTable, TarifaEnergiaRow>(table),
                  $$TarifasEnergiaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({clienteId = false}) {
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
                    if (clienteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.clienteId,
                        referencedTable: $$TarifasEnergiaTableReferences
                            ._clienteIdTable(db),
                        referencedColumn: $$TarifasEnergiaTableReferences
                            ._clienteIdTable(db)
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

typedef $$TarifasEnergiaTableProcessedTableManager =
    ProcessedTableManager<
      _$AquaplinDb,
      $TarifasEnergiaTable,
      TarifaEnergiaRow,
      $$TarifasEnergiaTableFilterComposer,
      $$TarifasEnergiaTableOrderingComposer,
      $$TarifasEnergiaTableAnnotationComposer,
      $$TarifasEnergiaTableCreateCompanionBuilder,
      $$TarifasEnergiaTableUpdateCompanionBuilder,
      (TarifaEnergiaRow, $$TarifasEnergiaTableReferences),
      TarifaEnergiaRow,
      PrefetchHooks Function({bool clienteId})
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
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$EnderecosTableTableManager get enderecos =>
      $$EnderecosTableTableManager(_db, _db.enderecos);
  $$TemporadasTableTableManager get temporadas =>
      $$TemporadasTableTableManager(_db, _db.temporadas);
  $$ClienteTemporadasTableTableManager get clienteTemporadas =>
      $$ClienteTemporadasTableTableManager(_db, _db.clienteTemporadas);
  $$PiscinasTableTableManager get piscinas =>
      $$PiscinasTableTableManager(_db, _db.piscinas);
  $$CategoriasEquipamentoTableTableManager get categoriasEquipamento =>
      $$CategoriasEquipamentoTableTableManager(_db, _db.categoriasEquipamento);
  $$EquipamentosTableTableManager get equipamentos =>
      $$EquipamentosTableTableManager(_db, _db.equipamentos);
  $$RegimesFuncionamentoTableTableManager get regimesFuncionamento =>
      $$RegimesFuncionamentoTableTableManager(_db, _db.regimesFuncionamento);
  $$TarifasEnergiaTableTableManager get tarifasEnergia =>
      $$TarifasEnergiaTableTableManager(_db, _db.tarifasEnergia);
}
