// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryKeyMeta = const VerificationMeta(
    'entryKey',
  );
  @override
  late final GeneratedColumn<String> entryKey = GeneratedColumn<String>(
    'entry_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryValueMeta = const VerificationMeta(
    'entryValue',
  );
  @override
  late final GeneratedColumn<String> entryValue = GeneratedColumn<String>(
    'entry_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entryKey, entryValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_key')) {
      context.handle(
        _entryKeyMeta,
        entryKey.isAcceptableOrUnknown(data['entry_key']!, _entryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_entryKeyMeta);
    }
    if (data.containsKey('entry_value')) {
      context.handle(
        _entryValueMeta,
        entryValue.isAcceptableOrUnknown(data['entry_value']!, _entryValueMeta),
      );
    } else if (isInserting) {
      context.missing(_entryValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryKey};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      entryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_key'],
      )!,
      entryValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String entryKey;
  final String entryValue;
  const AppMetaData({required this.entryKey, required this.entryValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_key'] = Variable<String>(entryKey);
    map['entry_value'] = Variable<String>(entryValue);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(
      entryKey: Value(entryKey),
      entryValue: Value(entryValue),
    );
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      entryKey: serializer.fromJson<String>(json['entryKey']),
      entryValue: serializer.fromJson<String>(json['entryValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryKey': serializer.toJson<String>(entryKey),
      'entryValue': serializer.toJson<String>(entryValue),
    };
  }

  AppMetaData copyWith({String? entryKey, String? entryValue}) => AppMetaData(
    entryKey: entryKey ?? this.entryKey,
    entryValue: entryValue ?? this.entryValue,
  );
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      entryKey: data.entryKey.present ? data.entryKey.value : this.entryKey,
      entryValue: data.entryValue.present
          ? data.entryValue.value
          : this.entryValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('entryKey: $entryKey, ')
          ..write('entryValue: $entryValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryKey, entryValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.entryKey == this.entryKey &&
          other.entryValue == this.entryValue);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> entryKey;
  final Value<String> entryValue;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.entryKey = const Value.absent(),
    this.entryValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String entryKey,
    required String entryValue,
    this.rowid = const Value.absent(),
  }) : entryKey = Value(entryKey),
       entryValue = Value(entryValue);
  static Insertable<AppMetaData> custom({
    Expression<String>? entryKey,
    Expression<String>? entryValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryKey != null) 'entry_key': entryKey,
      if (entryValue != null) 'entry_value': entryValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? entryKey,
    Value<String>? entryValue,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      entryKey: entryKey ?? this.entryKey,
      entryValue: entryValue ?? this.entryValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryKey.present) {
      map['entry_key'] = Variable<String>(entryKey.value);
    }
    if (entryValue.present) {
      map['entry_value'] = Variable<String>(entryValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('entryKey: $entryKey, ')
          ..write('entryValue: $entryValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FieldFormsTable extends FieldForms
    with TableInfo<$FieldFormsTable, FieldForm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FieldFormsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionJsonMeta = const VerificationMeta(
    'definitionJson',
  );
  @override
  late final GeneratedColumn<String> definitionJson = GeneratedColumn<String>(
    'definition_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionVersionMeta = const VerificationMeta(
    'definitionVersion',
  );
  @override
  late final GeneratedColumn<int> definitionVersion = GeneratedColumn<int>(
    'definition_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FieldFormsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FieldFormsTable.$converterupdatedAt);
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> serverUpdatedAt =
      GeneratedColumn<int>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($FieldFormsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($FieldFormsTable.$converterdeletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    definitionJson,
    definitionVersion,
    createdAt,
    updatedAt,
    serverVersion,
    serverUpdatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'field_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<FieldForm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('definition_json')) {
      context.handle(
        _definitionJsonMeta,
        definitionJson.isAcceptableOrUnknown(
          data['definition_json']!,
          _definitionJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionJsonMeta);
    }
    if (data.containsKey('definition_version')) {
      context.handle(
        _definitionVersionMeta,
        definitionVersion.isAcceptableOrUnknown(
          data['definition_version']!,
          _definitionVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FieldForm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FieldForm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      definitionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_json'],
      )!,
      definitionVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_version'],
      )!,
      createdAt: $FieldFormsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $FieldFormsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: $FieldFormsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $FieldFormsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
    );
  }

  @override
  $FieldFormsTable createAlias(String alias) {
    return $FieldFormsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterserverUpdatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class FieldForm extends DataClass implements Insertable<FieldForm> {
  final String id;
  final String name;
  final String definitionJson;
  final int definitionVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? serverVersion;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  const FieldForm({
    required this.id,
    required this.name,
    required this.definitionJson,
    required this.definitionVersion,
    required this.createdAt,
    required this.updatedAt,
    this.serverVersion,
    this.serverUpdatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['definition_json'] = Variable<String>(definitionJson);
    map['definition_version'] = Variable<int>(definitionVersion);
    {
      map['created_at'] = Variable<int>(
        $FieldFormsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $FieldFormsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<int>(
        $FieldFormsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(
        $FieldFormsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    return map;
  }

  FieldFormsCompanion toCompanion(bool nullToAbsent) {
    return FieldFormsCompanion(
      id: Value(id),
      name: Value(name),
      definitionJson: Value(definitionJson),
      definitionVersion: Value(definitionVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FieldForm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FieldForm(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      definitionJson: serializer.fromJson<String>(json['definitionJson']),
      definitionVersion: serializer.fromJson<int>(json['definitionVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'definitionJson': serializer.toJson<String>(definitionJson),
      'definitionVersion': serializer.toJson<int>(definitionVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FieldForm copyWith({
    String? id,
    String? name,
    String? definitionJson,
    int? definitionVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => FieldForm(
    id: id ?? this.id,
    name: name ?? this.name,
    definitionJson: definitionJson ?? this.definitionJson,
    definitionVersion: definitionVersion ?? this.definitionVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  FieldForm copyWithCompanion(FieldFormsCompanion data) {
    return FieldForm(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      definitionJson: data.definitionJson.present
          ? data.definitionJson.value
          : this.definitionJson,
      definitionVersion: data.definitionVersion.present
          ? data.definitionVersion.value
          : this.definitionVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FieldForm(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('definitionVersion: $definitionVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    definitionJson,
    definitionVersion,
    createdAt,
    updatedAt,
    serverVersion,
    serverUpdatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FieldForm &&
          other.id == this.id &&
          other.name == this.name &&
          other.definitionJson == this.definitionJson &&
          other.definitionVersion == this.definitionVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt);
}

class FieldFormsCompanion extends UpdateCompanion<FieldForm> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> definitionJson;
  final Value<int> definitionVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FieldFormsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.definitionJson = const Value.absent(),
    this.definitionVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FieldFormsCompanion.insert({
    required String id,
    required String name,
    required String definitionJson,
    this.definitionVersion = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       definitionJson = Value(definitionJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FieldForm> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? definitionJson,
    Expression<int>? definitionVersion,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? serverVersion,
    Expression<int>? serverUpdatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (definitionJson != null) 'definition_json': definitionJson,
      if (definitionVersion != null) 'definition_version': definitionVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FieldFormsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? definitionJson,
    Value<int>? definitionVersion,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return FieldFormsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      definitionJson: definitionJson ?? this.definitionJson,
      definitionVersion: definitionVersion ?? this.definitionVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (definitionJson.present) {
      map['definition_json'] = Variable<String>(definitionJson.value);
    }
    if (definitionVersion.present) {
      map['definition_version'] = Variable<int>(definitionVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $FieldFormsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $FieldFormsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<int>(
        $FieldFormsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $FieldFormsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FieldFormsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('definitionVersion: $definitionVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FieldRecordsTable extends FieldRecords
    with TableInfo<$FieldRecordsTable, FieldRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FieldRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formIdMeta = const VerificationMeta('formId');
  @override
  late final GeneratedColumn<String> formId = GeneratedColumn<String>(
    'form_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES field_forms (id)',
    ),
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('{}'),
  );
  static const VerificationMeta _fieldServerTimestampsJsonMeta =
      const VerificationMeta('fieldServerTimestampsJson');
  @override
  late final GeneratedColumn<String> fieldServerTimestampsJson =
      GeneratedColumn<String>(
        'field_server_timestamps_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('{}'),
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FieldRecordsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FieldRecordsTable.$converterupdatedAt);
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> serverUpdatedAt =
      GeneratedColumn<int>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($FieldRecordsTable.$converterserverUpdatedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($FieldRecordsTable.$converterdeletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    formId,
    dataJson,
    fieldServerTimestampsJson,
    createdAt,
    updatedAt,
    serverVersion,
    serverUpdatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'field_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FieldRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('form_id')) {
      context.handle(
        _formIdMeta,
        formId.isAcceptableOrUnknown(data['form_id']!, _formIdMeta),
      );
    } else if (isInserting) {
      context.missing(_formIdMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    }
    if (data.containsKey('field_server_timestamps_json')) {
      context.handle(
        _fieldServerTimestampsJsonMeta,
        fieldServerTimestampsJson.isAcceptableOrUnknown(
          data['field_server_timestamps_json']!,
          _fieldServerTimestampsJsonMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FieldRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FieldRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      formId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_id'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      fieldServerTimestampsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_server_timestamps_json'],
      )!,
      createdAt: $FieldRecordsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $FieldRecordsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: $FieldRecordsTable.$converterserverUpdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}server_updated_at'],
        ),
      ),
      deletedAt: $FieldRecordsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
    );
  }

  @override
  $FieldRecordsTable createAlias(String alias) {
    return $FieldRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterserverUpdatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterserverUpdatedAtn =
      NullAwareTypeConverter.wrap($converterserverUpdatedAt);
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class FieldRecord extends DataClass implements Insertable<FieldRecord> {
  final String id;
  final String formId;
  final String dataJson;
  final String fieldServerTimestampsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? serverVersion;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  const FieldRecord({
    required this.id,
    required this.formId,
    required this.dataJson,
    required this.fieldServerTimestampsJson,
    required this.createdAt,
    required this.updatedAt,
    this.serverVersion,
    this.serverUpdatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['form_id'] = Variable<String>(formId);
    map['data_json'] = Variable<String>(dataJson);
    map['field_server_timestamps_json'] = Variable<String>(
      fieldServerTimestampsJson,
    );
    {
      map['created_at'] = Variable<int>(
        $FieldRecordsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $FieldRecordsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<int>(
        $FieldRecordsTable.$converterserverUpdatedAtn.toSql(serverUpdatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(
        $FieldRecordsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    return map;
  }

  FieldRecordsCompanion toCompanion(bool nullToAbsent) {
    return FieldRecordsCompanion(
      id: Value(id),
      formId: Value(formId),
      dataJson: Value(dataJson),
      fieldServerTimestampsJson: Value(fieldServerTimestampsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FieldRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FieldRecord(
      id: serializer.fromJson<String>(json['id']),
      formId: serializer.fromJson<String>(json['formId']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      fieldServerTimestampsJson: serializer.fromJson<String>(
        json['fieldServerTimestampsJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'formId': serializer.toJson<String>(formId),
      'dataJson': serializer.toJson<String>(dataJson),
      'fieldServerTimestampsJson': serializer.toJson<String>(
        fieldServerTimestampsJson,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FieldRecord copyWith({
    String? id,
    String? formId,
    String? dataJson,
    String? fieldServerTimestampsJson,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => FieldRecord(
    id: id ?? this.id,
    formId: formId ?? this.formId,
    dataJson: dataJson ?? this.dataJson,
    fieldServerTimestampsJson:
        fieldServerTimestampsJson ?? this.fieldServerTimestampsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  FieldRecord copyWithCompanion(FieldRecordsCompanion data) {
    return FieldRecord(
      id: data.id.present ? data.id.value : this.id,
      formId: data.formId.present ? data.formId.value : this.formId,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      fieldServerTimestampsJson: data.fieldServerTimestampsJson.present
          ? data.fieldServerTimestampsJson.value
          : this.fieldServerTimestampsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FieldRecord(')
          ..write('id: $id, ')
          ..write('formId: $formId, ')
          ..write('dataJson: $dataJson, ')
          ..write('fieldServerTimestampsJson: $fieldServerTimestampsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    formId,
    dataJson,
    fieldServerTimestampsJson,
    createdAt,
    updatedAt,
    serverVersion,
    serverUpdatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FieldRecord &&
          other.id == this.id &&
          other.formId == this.formId &&
          other.dataJson == this.dataJson &&
          other.fieldServerTimestampsJson == this.fieldServerTimestampsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt);
}

class FieldRecordsCompanion extends UpdateCompanion<FieldRecord> {
  final Value<String> id;
  final Value<String> formId;
  final Value<String> dataJson;
  final Value<String> fieldServerTimestampsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FieldRecordsCompanion({
    this.id = const Value.absent(),
    this.formId = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.fieldServerTimestampsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FieldRecordsCompanion.insert({
    required String id,
    required String formId,
    this.dataJson = const Value.absent(),
    this.fieldServerTimestampsJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       formId = Value(formId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FieldRecord> custom({
    Expression<String>? id,
    Expression<String>? formId,
    Expression<String>? dataJson,
    Expression<String>? fieldServerTimestampsJson,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? serverVersion,
    Expression<int>? serverUpdatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (formId != null) 'form_id': formId,
      if (dataJson != null) 'data_json': dataJson,
      if (fieldServerTimestampsJson != null)
        'field_server_timestamps_json': fieldServerTimestampsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FieldRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? formId,
    Value<String>? dataJson,
    Value<String>? fieldServerTimestampsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return FieldRecordsCompanion(
      id: id ?? this.id,
      formId: formId ?? this.formId,
      dataJson: dataJson ?? this.dataJson,
      fieldServerTimestampsJson:
          fieldServerTimestampsJson ?? this.fieldServerTimestampsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (formId.present) {
      map['form_id'] = Variable<String>(formId.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (fieldServerTimestampsJson.present) {
      map['field_server_timestamps_json'] = Variable<String>(
        fieldServerTimestampsJson.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $FieldRecordsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $FieldRecordsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<int>(
        $FieldRecordsTable.$converterserverUpdatedAtn.toSql(
          serverUpdatedAt.value,
        ),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $FieldRecordsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FieldRecordsCompanion(')
          ..write('id: $id, ')
          ..write('formId: $formId, ')
          ..write('dataJson: $dataJson, ')
          ..write('fieldServerTimestampsJson: $fieldServerTimestampsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxOpsTable extends OutboxOps
    with TableInfo<$OutboxOpsTable, OutboxOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxOpsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntityType, String> entityType =
      GeneratedColumn<String>(
        'entity_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntityType>($OutboxOpsTable.$converterentityType);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxOpType, String> opType =
      GeneratedColumn<String>(
        'op_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxOpType>($OutboxOpsTable.$converteropType);
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> clientTs =
      GeneratedColumn<int>(
        'client_ts',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutboxOpsTable.$converterclientTs);
  static const VerificationMeta _baseServerVersionMeta = const VerificationMeta(
    'baseServerVersion',
  );
  @override
  late final GeneratedColumn<int> baseServerVersion = GeneratedColumn<int>(
    'base_server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> nextAttemptAt =
      GeneratedColumn<int>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($OutboxOpsTable.$converternextAttemptAtn);
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('pending'),
      ).withConverter<OutboxStatus>($OutboxOpsTable.$converterstatus);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    opId,
    entityType,
    entityId,
    opType,
    payload,
    clientTs,
    baseServerVersion,
    attemptCount,
    nextAttemptAt,
    lastError,
    status,
    deviceId,
    userId,
    appVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxOp> instance, {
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
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_server_version')) {
      context.handle(
        _baseServerVersionMeta,
        baseServerVersion.isAcceptableOrUnknown(
          data['base_server_version']!,
          _baseServerVersionMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxOp(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      entityType: $OutboxOpsTable.$converterentityType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}entity_type'],
        )!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      opType: $OutboxOpsTable.$converteropType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}op_type'],
        )!,
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      clientTs: $OutboxOpsTable.$converterclientTs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}client_ts'],
        )!,
      ),
      baseServerVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_server_version'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: $OutboxOpsTable.$converternextAttemptAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}next_attempt_at'],
        ),
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      status: $OutboxOpsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
    );
  }

  @override
  $OutboxOpsTable createAlias(String alias) {
    return $OutboxOpsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntityType, String, String> $converterentityType =
      const EnumNameConverter<EntityType>(EntityType.values);
  static JsonTypeConverter2<OutboxOpType, String, String> $converteropType =
      const EnumNameConverter<OutboxOpType>(OutboxOpType.values);
  static TypeConverter<DateTime, int> $converterclientTs =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converternextAttemptAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converternextAttemptAtn =
      NullAwareTypeConverter.wrap($converternextAttemptAt);
  static JsonTypeConverter2<OutboxStatus, String, String> $converterstatus =
      const EnumNameConverter<OutboxStatus>(OutboxStatus.values);
}

class OutboxOp extends DataClass implements Insertable<OutboxOp> {
  final int seq;
  final String opId;
  final EntityType entityType;
  final String entityId;
  final OutboxOpType opType;
  final String payload;
  final DateTime clientTs;
  final int? baseServerVersion;
  final int attemptCount;
  final DateTime? nextAttemptAt;
  final String? lastError;
  final OutboxStatus status;
  final String deviceId;
  final String userId;
  final String appVersion;
  const OutboxOp({
    required this.seq,
    required this.opId,
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.payload,
    required this.clientTs,
    this.baseServerVersion,
    required this.attemptCount,
    this.nextAttemptAt,
    this.lastError,
    required this.status,
    required this.deviceId,
    required this.userId,
    required this.appVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    {
      map['entity_type'] = Variable<String>(
        $OutboxOpsTable.$converterentityType.toSql(entityType),
      );
    }
    map['entity_id'] = Variable<String>(entityId);
    {
      map['op_type'] = Variable<String>(
        $OutboxOpsTable.$converteropType.toSql(opType),
      );
    }
    map['payload'] = Variable<String>(payload);
    {
      map['client_ts'] = Variable<int>(
        $OutboxOpsTable.$converterclientTs.toSql(clientTs),
      );
    }
    if (!nullToAbsent || baseServerVersion != null) {
      map['base_server_version'] = Variable<int>(baseServerVersion);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(
        $OutboxOpsTable.$converternextAttemptAtn.toSql(nextAttemptAt),
      );
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    {
      map['status'] = Variable<String>(
        $OutboxOpsTable.$converterstatus.toSql(status),
      );
    }
    map['device_id'] = Variable<String>(deviceId);
    map['user_id'] = Variable<String>(userId);
    map['app_version'] = Variable<String>(appVersion);
    return map;
  }

  OutboxOpsCompanion toCompanion(bool nullToAbsent) {
    return OutboxOpsCompanion(
      seq: Value(seq),
      opId: Value(opId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      opType: Value(opType),
      payload: Value(payload),
      clientTs: Value(clientTs),
      baseServerVersion: baseServerVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseServerVersion),
      attemptCount: Value(attemptCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      status: Value(status),
      deviceId: Value(deviceId),
      userId: Value(userId),
      appVersion: Value(appVersion),
    );
  }

  factory OutboxOp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxOp(
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      entityType: $OutboxOpsTable.$converterentityType.fromJson(
        serializer.fromJson<String>(json['entityType']),
      ),
      entityId: serializer.fromJson<String>(json['entityId']),
      opType: $OutboxOpsTable.$converteropType.fromJson(
        serializer.fromJson<String>(json['opType']),
      ),
      payload: serializer.fromJson<String>(json['payload']),
      clientTs: serializer.fromJson<DateTime>(json['clientTs']),
      baseServerVersion: serializer.fromJson<int?>(json['baseServerVersion']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      status: $OutboxOpsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      userId: serializer.fromJson<String>(json['userId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'entityType': serializer.toJson<String>(
        $OutboxOpsTable.$converterentityType.toJson(entityType),
      ),
      'entityId': serializer.toJson<String>(entityId),
      'opType': serializer.toJson<String>(
        $OutboxOpsTable.$converteropType.toJson(opType),
      ),
      'payload': serializer.toJson<String>(payload),
      'clientTs': serializer.toJson<DateTime>(clientTs),
      'baseServerVersion': serializer.toJson<int?>(baseServerVersion),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'status': serializer.toJson<String>(
        $OutboxOpsTable.$converterstatus.toJson(status),
      ),
      'deviceId': serializer.toJson<String>(deviceId),
      'userId': serializer.toJson<String>(userId),
      'appVersion': serializer.toJson<String>(appVersion),
    };
  }

  OutboxOp copyWith({
    int? seq,
    String? opId,
    EntityType? entityType,
    String? entityId,
    OutboxOpType? opType,
    String? payload,
    DateTime? clientTs,
    Value<int?> baseServerVersion = const Value.absent(),
    int? attemptCount,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    OutboxStatus? status,
    String? deviceId,
    String? userId,
    String? appVersion,
  }) => OutboxOp(
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    opType: opType ?? this.opType,
    payload: payload ?? this.payload,
    clientTs: clientTs ?? this.clientTs,
    baseServerVersion: baseServerVersion.present
        ? baseServerVersion.value
        : this.baseServerVersion,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    status: status ?? this.status,
    deviceId: deviceId ?? this.deviceId,
    userId: userId ?? this.userId,
    appVersion: appVersion ?? this.appVersion,
  );
  OutboxOp copyWithCompanion(OutboxOpsCompanion data) {
    return OutboxOp(
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      opType: data.opType.present ? data.opType.value : this.opType,
      payload: data.payload.present ? data.payload.value : this.payload,
      clientTs: data.clientTs.present ? data.clientTs.value : this.clientTs,
      baseServerVersion: data.baseServerVersion.present
          ? data.baseServerVersion.value
          : this.baseServerVersion,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      status: data.status.present ? data.status.value : this.status,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      userId: data.userId.present ? data.userId.value : this.userId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOp(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('baseServerVersion: $baseServerVersion, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('appVersion: $appVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    opId,
    entityType,
    entityId,
    opType,
    payload,
    clientTs,
    baseServerVersion,
    attemptCount,
    nextAttemptAt,
    lastError,
    status,
    deviceId,
    userId,
    appVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxOp &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.opType == this.opType &&
          other.payload == this.payload &&
          other.clientTs == this.clientTs &&
          other.baseServerVersion == this.baseServerVersion &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.status == this.status &&
          other.deviceId == this.deviceId &&
          other.userId == this.userId &&
          other.appVersion == this.appVersion);
}

class OutboxOpsCompanion extends UpdateCompanion<OutboxOp> {
  final Value<int> seq;
  final Value<String> opId;
  final Value<EntityType> entityType;
  final Value<String> entityId;
  final Value<OutboxOpType> opType;
  final Value<String> payload;
  final Value<DateTime> clientTs;
  final Value<int?> baseServerVersion;
  final Value<int> attemptCount;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<OutboxStatus> status;
  final Value<String> deviceId;
  final Value<String> userId;
  final Value<String> appVersion;
  const OutboxOpsCompanion({
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.opType = const Value.absent(),
    this.payload = const Value.absent(),
    this.clientTs = const Value.absent(),
    this.baseServerVersion = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.userId = const Value.absent(),
    this.appVersion = const Value.absent(),
  });
  OutboxOpsCompanion.insert({
    this.seq = const Value.absent(),
    required String opId,
    required EntityType entityType,
    required String entityId,
    required OutboxOpType opType,
    required String payload,
    required DateTime clientTs,
    this.baseServerVersion = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    required String deviceId,
    required String userId,
    required String appVersion,
  }) : opId = Value(opId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       opType = Value(opType),
       payload = Value(payload),
       clientTs = Value(clientTs),
       deviceId = Value(deviceId),
       userId = Value(userId),
       appVersion = Value(appVersion);
  static Insertable<OutboxOp> custom({
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? opType,
    Expression<String>? payload,
    Expression<int>? clientTs,
    Expression<int>? baseServerVersion,
    Expression<int>? attemptCount,
    Expression<int>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<String>? status,
    Expression<String>? deviceId,
    Expression<String>? userId,
    Expression<String>? appVersion,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (opType != null) 'op_type': opType,
      if (payload != null) 'payload': payload,
      if (clientTs != null) 'client_ts': clientTs,
      if (baseServerVersion != null) 'base_server_version': baseServerVersion,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (status != null) 'status': status,
      if (deviceId != null) 'device_id': deviceId,
      if (userId != null) 'user_id': userId,
      if (appVersion != null) 'app_version': appVersion,
    });
  }

  OutboxOpsCompanion copyWith({
    Value<int>? seq,
    Value<String>? opId,
    Value<EntityType>? entityType,
    Value<String>? entityId,
    Value<OutboxOpType>? opType,
    Value<String>? payload,
    Value<DateTime>? clientTs,
    Value<int?>? baseServerVersion,
    Value<int>? attemptCount,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastError,
    Value<OutboxStatus>? status,
    Value<String>? deviceId,
    Value<String>? userId,
    Value<String>? appVersion,
  }) {
    return OutboxOpsCompanion(
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      opType: opType ?? this.opType,
      payload: payload ?? this.payload,
      clientTs: clientTs ?? this.clientTs,
      baseServerVersion: baseServerVersion ?? this.baseServerVersion,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      status: status ?? this.status,
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(
        $OutboxOpsTable.$converterentityType.toSql(entityType.value),
      );
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (opType.present) {
      map['op_type'] = Variable<String>(
        $OutboxOpsTable.$converteropType.toSql(opType.value),
      );
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (clientTs.present) {
      map['client_ts'] = Variable<int>(
        $OutboxOpsTable.$converterclientTs.toSql(clientTs.value),
      );
    }
    if (baseServerVersion.present) {
      map['base_server_version'] = Variable<int>(baseServerVersion.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(
        $OutboxOpsTable.$converternextAttemptAtn.toSql(nextAttemptAt.value),
      );
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OutboxOpsTable.$converterstatus.toSql(status.value),
      );
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOpsCompanion(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('opType: $opType, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('baseServerVersion: $baseServerVersion, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('appVersion: $appVersion')
          ..write(')'))
        .toString();
  }
}

class $ConflictHistoriesTable extends ConflictHistories
    with TableInfo<$ConflictHistoriesTable, ConflictHistory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConflictHistoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntityType, String> entityType =
      GeneratedColumn<String>(
        'entity_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntityType>($ConflictHistoriesTable.$converterentityType);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _losingValueMeta = const VerificationMeta(
    'losingValue',
  );
  @override
  late final GeneratedColumn<String> losingValue = GeneratedColumn<String>(
    'losing_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winningValueMeta = const VerificationMeta(
    'winningValue',
  );
  @override
  late final GeneratedColumn<String> winningValue = GeneratedColumn<String>(
    'winning_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> losingServerTs =
      GeneratedColumn<int>(
        'losing_server_ts',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $ConflictHistoriesTable.$converterlosingServerTs,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> winningServerTs =
      GeneratedColumn<int>(
        'winning_server_ts',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $ConflictHistoriesTable.$converterwinningServerTs,
      );
  static const VerificationMeta _losingDeviceIdMeta = const VerificationMeta(
    'losingDeviceId',
  );
  @override
  late final GeneratedColumn<String> losingDeviceId = GeneratedColumn<String>(
    'losing_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _losingUserIdMeta = const VerificationMeta(
    'losingUserId',
  );
  @override
  late final GeneratedColumn<String> losingUserId = GeneratedColumn<String>(
    'losing_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winningDeviceIdMeta = const VerificationMeta(
    'winningDeviceId',
  );
  @override
  late final GeneratedColumn<String> winningDeviceId = GeneratedColumn<String>(
    'winning_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winningUserIdMeta = const VerificationMeta(
    'winningUserId',
  );
  @override
  late final GeneratedColumn<String> winningUserId = GeneratedColumn<String>(
    'winning_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ConflictOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ConflictOutcome>(
        $ConflictHistoriesTable.$converteroutcome,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> recordedAt =
      GeneratedColumn<int>(
        'recorded_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ConflictHistoriesTable.$converterrecordedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    fieldName,
    losingValue,
    winningValue,
    losingServerTs,
    winningServerTs,
    losingDeviceId,
    losingUserId,
    winningDeviceId,
    winningUserId,
    outcome,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conflict_histories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConflictHistory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('losing_value')) {
      context.handle(
        _losingValueMeta,
        losingValue.isAcceptableOrUnknown(
          data['losing_value']!,
          _losingValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_losingValueMeta);
    }
    if (data.containsKey('winning_value')) {
      context.handle(
        _winningValueMeta,
        winningValue.isAcceptableOrUnknown(
          data['winning_value']!,
          _winningValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_winningValueMeta);
    }
    if (data.containsKey('losing_device_id')) {
      context.handle(
        _losingDeviceIdMeta,
        losingDeviceId.isAcceptableOrUnknown(
          data['losing_device_id']!,
          _losingDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_losingDeviceIdMeta);
    }
    if (data.containsKey('losing_user_id')) {
      context.handle(
        _losingUserIdMeta,
        losingUserId.isAcceptableOrUnknown(
          data['losing_user_id']!,
          _losingUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_losingUserIdMeta);
    }
    if (data.containsKey('winning_device_id')) {
      context.handle(
        _winningDeviceIdMeta,
        winningDeviceId.isAcceptableOrUnknown(
          data['winning_device_id']!,
          _winningDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_winningDeviceIdMeta);
    }
    if (data.containsKey('winning_user_id')) {
      context.handle(
        _winningUserIdMeta,
        winningUserId.isAcceptableOrUnknown(
          data['winning_user_id']!,
          _winningUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_winningUserIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConflictHistory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConflictHistory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: $ConflictHistoriesTable.$converterentityType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}entity_type'],
        )!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      losingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}losing_value'],
      )!,
      winningValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winning_value'],
      )!,
      losingServerTs: $ConflictHistoriesTable.$converterlosingServerTs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}losing_server_ts'],
        )!,
      ),
      winningServerTs: $ConflictHistoriesTable.$converterwinningServerTs
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}winning_server_ts'],
            )!,
          ),
      losingDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}losing_device_id'],
      )!,
      losingUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}losing_user_id'],
      )!,
      winningDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winning_device_id'],
      )!,
      winningUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winning_user_id'],
      )!,
      outcome: $ConflictHistoriesTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      recordedAt: $ConflictHistoriesTable.$converterrecordedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}recorded_at'],
        )!,
      ),
    );
  }

  @override
  $ConflictHistoriesTable createAlias(String alias) {
    return $ConflictHistoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntityType, String, String> $converterentityType =
      const EnumNameConverter<EntityType>(EntityType.values);
  static TypeConverter<DateTime, int> $converterlosingServerTs =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterwinningServerTs =
      const UtcMillisConverter();
  static JsonTypeConverter2<ConflictOutcome, String, String> $converteroutcome =
      const EnumNameConverter<ConflictOutcome>(ConflictOutcome.values);
  static TypeConverter<DateTime, int> $converterrecordedAt =
      const UtcMillisConverter();
}

class ConflictHistory extends DataClass implements Insertable<ConflictHistory> {
  final String id;
  final EntityType entityType;
  final String entityId;
  final String fieldName;
  final String losingValue;
  final String winningValue;
  final DateTime losingServerTs;
  final DateTime winningServerTs;
  final String losingDeviceId;
  final String losingUserId;
  final String winningDeviceId;
  final String winningUserId;
  final ConflictOutcome outcome;
  final DateTime recordedAt;
  const ConflictHistory({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.fieldName,
    required this.losingValue,
    required this.winningValue,
    required this.losingServerTs,
    required this.winningServerTs,
    required this.losingDeviceId,
    required this.losingUserId,
    required this.winningDeviceId,
    required this.winningUserId,
    required this.outcome,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['entity_type'] = Variable<String>(
        $ConflictHistoriesTable.$converterentityType.toSql(entityType),
      );
    }
    map['entity_id'] = Variable<String>(entityId);
    map['field_name'] = Variable<String>(fieldName);
    map['losing_value'] = Variable<String>(losingValue);
    map['winning_value'] = Variable<String>(winningValue);
    {
      map['losing_server_ts'] = Variable<int>(
        $ConflictHistoriesTable.$converterlosingServerTs.toSql(losingServerTs),
      );
    }
    {
      map['winning_server_ts'] = Variable<int>(
        $ConflictHistoriesTable.$converterwinningServerTs.toSql(
          winningServerTs,
        ),
      );
    }
    map['losing_device_id'] = Variable<String>(losingDeviceId);
    map['losing_user_id'] = Variable<String>(losingUserId);
    map['winning_device_id'] = Variable<String>(winningDeviceId);
    map['winning_user_id'] = Variable<String>(winningUserId);
    {
      map['outcome'] = Variable<String>(
        $ConflictHistoriesTable.$converteroutcome.toSql(outcome),
      );
    }
    {
      map['recorded_at'] = Variable<int>(
        $ConflictHistoriesTable.$converterrecordedAt.toSql(recordedAt),
      );
    }
    return map;
  }

  ConflictHistoriesCompanion toCompanion(bool nullToAbsent) {
    return ConflictHistoriesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      fieldName: Value(fieldName),
      losingValue: Value(losingValue),
      winningValue: Value(winningValue),
      losingServerTs: Value(losingServerTs),
      winningServerTs: Value(winningServerTs),
      losingDeviceId: Value(losingDeviceId),
      losingUserId: Value(losingUserId),
      winningDeviceId: Value(winningDeviceId),
      winningUserId: Value(winningUserId),
      outcome: Value(outcome),
      recordedAt: Value(recordedAt),
    );
  }

  factory ConflictHistory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConflictHistory(
      id: serializer.fromJson<String>(json['id']),
      entityType: $ConflictHistoriesTable.$converterentityType.fromJson(
        serializer.fromJson<String>(json['entityType']),
      ),
      entityId: serializer.fromJson<String>(json['entityId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      losingValue: serializer.fromJson<String>(json['losingValue']),
      winningValue: serializer.fromJson<String>(json['winningValue']),
      losingServerTs: serializer.fromJson<DateTime>(json['losingServerTs']),
      winningServerTs: serializer.fromJson<DateTime>(json['winningServerTs']),
      losingDeviceId: serializer.fromJson<String>(json['losingDeviceId']),
      losingUserId: serializer.fromJson<String>(json['losingUserId']),
      winningDeviceId: serializer.fromJson<String>(json['winningDeviceId']),
      winningUserId: serializer.fromJson<String>(json['winningUserId']),
      outcome: $ConflictHistoriesTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(
        $ConflictHistoriesTable.$converterentityType.toJson(entityType),
      ),
      'entityId': serializer.toJson<String>(entityId),
      'fieldName': serializer.toJson<String>(fieldName),
      'losingValue': serializer.toJson<String>(losingValue),
      'winningValue': serializer.toJson<String>(winningValue),
      'losingServerTs': serializer.toJson<DateTime>(losingServerTs),
      'winningServerTs': serializer.toJson<DateTime>(winningServerTs),
      'losingDeviceId': serializer.toJson<String>(losingDeviceId),
      'losingUserId': serializer.toJson<String>(losingUserId),
      'winningDeviceId': serializer.toJson<String>(winningDeviceId),
      'winningUserId': serializer.toJson<String>(winningUserId),
      'outcome': serializer.toJson<String>(
        $ConflictHistoriesTable.$converteroutcome.toJson(outcome),
      ),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  ConflictHistory copyWith({
    String? id,
    EntityType? entityType,
    String? entityId,
    String? fieldName,
    String? losingValue,
    String? winningValue,
    DateTime? losingServerTs,
    DateTime? winningServerTs,
    String? losingDeviceId,
    String? losingUserId,
    String? winningDeviceId,
    String? winningUserId,
    ConflictOutcome? outcome,
    DateTime? recordedAt,
  }) => ConflictHistory(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    fieldName: fieldName ?? this.fieldName,
    losingValue: losingValue ?? this.losingValue,
    winningValue: winningValue ?? this.winningValue,
    losingServerTs: losingServerTs ?? this.losingServerTs,
    winningServerTs: winningServerTs ?? this.winningServerTs,
    losingDeviceId: losingDeviceId ?? this.losingDeviceId,
    losingUserId: losingUserId ?? this.losingUserId,
    winningDeviceId: winningDeviceId ?? this.winningDeviceId,
    winningUserId: winningUserId ?? this.winningUserId,
    outcome: outcome ?? this.outcome,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  ConflictHistory copyWithCompanion(ConflictHistoriesCompanion data) {
    return ConflictHistory(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      losingValue: data.losingValue.present
          ? data.losingValue.value
          : this.losingValue,
      winningValue: data.winningValue.present
          ? data.winningValue.value
          : this.winningValue,
      losingServerTs: data.losingServerTs.present
          ? data.losingServerTs.value
          : this.losingServerTs,
      winningServerTs: data.winningServerTs.present
          ? data.winningServerTs.value
          : this.winningServerTs,
      losingDeviceId: data.losingDeviceId.present
          ? data.losingDeviceId.value
          : this.losingDeviceId,
      losingUserId: data.losingUserId.present
          ? data.losingUserId.value
          : this.losingUserId,
      winningDeviceId: data.winningDeviceId.present
          ? data.winningDeviceId.value
          : this.winningDeviceId,
      winningUserId: data.winningUserId.present
          ? data.winningUserId.value
          : this.winningUserId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConflictHistory(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('fieldName: $fieldName, ')
          ..write('losingValue: $losingValue, ')
          ..write('winningValue: $winningValue, ')
          ..write('losingServerTs: $losingServerTs, ')
          ..write('winningServerTs: $winningServerTs, ')
          ..write('losingDeviceId: $losingDeviceId, ')
          ..write('losingUserId: $losingUserId, ')
          ..write('winningDeviceId: $winningDeviceId, ')
          ..write('winningUserId: $winningUserId, ')
          ..write('outcome: $outcome, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    fieldName,
    losingValue,
    winningValue,
    losingServerTs,
    winningServerTs,
    losingDeviceId,
    losingUserId,
    winningDeviceId,
    winningUserId,
    outcome,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConflictHistory &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.fieldName == this.fieldName &&
          other.losingValue == this.losingValue &&
          other.winningValue == this.winningValue &&
          other.losingServerTs == this.losingServerTs &&
          other.winningServerTs == this.winningServerTs &&
          other.losingDeviceId == this.losingDeviceId &&
          other.losingUserId == this.losingUserId &&
          other.winningDeviceId == this.winningDeviceId &&
          other.winningUserId == this.winningUserId &&
          other.outcome == this.outcome &&
          other.recordedAt == this.recordedAt);
}

class ConflictHistoriesCompanion extends UpdateCompanion<ConflictHistory> {
  final Value<String> id;
  final Value<EntityType> entityType;
  final Value<String> entityId;
  final Value<String> fieldName;
  final Value<String> losingValue;
  final Value<String> winningValue;
  final Value<DateTime> losingServerTs;
  final Value<DateTime> winningServerTs;
  final Value<String> losingDeviceId;
  final Value<String> losingUserId;
  final Value<String> winningDeviceId;
  final Value<String> winningUserId;
  final Value<ConflictOutcome> outcome;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const ConflictHistoriesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.losingValue = const Value.absent(),
    this.winningValue = const Value.absent(),
    this.losingServerTs = const Value.absent(),
    this.winningServerTs = const Value.absent(),
    this.losingDeviceId = const Value.absent(),
    this.losingUserId = const Value.absent(),
    this.winningDeviceId = const Value.absent(),
    this.winningUserId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConflictHistoriesCompanion.insert({
    required String id,
    required EntityType entityType,
    required String entityId,
    required String fieldName,
    required String losingValue,
    required String winningValue,
    required DateTime losingServerTs,
    required DateTime winningServerTs,
    required String losingDeviceId,
    required String losingUserId,
    required String winningDeviceId,
    required String winningUserId,
    required ConflictOutcome outcome,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       fieldName = Value(fieldName),
       losingValue = Value(losingValue),
       winningValue = Value(winningValue),
       losingServerTs = Value(losingServerTs),
       winningServerTs = Value(winningServerTs),
       losingDeviceId = Value(losingDeviceId),
       losingUserId = Value(losingUserId),
       winningDeviceId = Value(winningDeviceId),
       winningUserId = Value(winningUserId),
       outcome = Value(outcome),
       recordedAt = Value(recordedAt);
  static Insertable<ConflictHistory> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? fieldName,
    Expression<String>? losingValue,
    Expression<String>? winningValue,
    Expression<int>? losingServerTs,
    Expression<int>? winningServerTs,
    Expression<String>? losingDeviceId,
    Expression<String>? losingUserId,
    Expression<String>? winningDeviceId,
    Expression<String>? winningUserId,
    Expression<String>? outcome,
    Expression<int>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (fieldName != null) 'field_name': fieldName,
      if (losingValue != null) 'losing_value': losingValue,
      if (winningValue != null) 'winning_value': winningValue,
      if (losingServerTs != null) 'losing_server_ts': losingServerTs,
      if (winningServerTs != null) 'winning_server_ts': winningServerTs,
      if (losingDeviceId != null) 'losing_device_id': losingDeviceId,
      if (losingUserId != null) 'losing_user_id': losingUserId,
      if (winningDeviceId != null) 'winning_device_id': winningDeviceId,
      if (winningUserId != null) 'winning_user_id': winningUserId,
      if (outcome != null) 'outcome': outcome,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConflictHistoriesCompanion copyWith({
    Value<String>? id,
    Value<EntityType>? entityType,
    Value<String>? entityId,
    Value<String>? fieldName,
    Value<String>? losingValue,
    Value<String>? winningValue,
    Value<DateTime>? losingServerTs,
    Value<DateTime>? winningServerTs,
    Value<String>? losingDeviceId,
    Value<String>? losingUserId,
    Value<String>? winningDeviceId,
    Value<String>? winningUserId,
    Value<ConflictOutcome>? outcome,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return ConflictHistoriesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      fieldName: fieldName ?? this.fieldName,
      losingValue: losingValue ?? this.losingValue,
      winningValue: winningValue ?? this.winningValue,
      losingServerTs: losingServerTs ?? this.losingServerTs,
      winningServerTs: winningServerTs ?? this.winningServerTs,
      losingDeviceId: losingDeviceId ?? this.losingDeviceId,
      losingUserId: losingUserId ?? this.losingUserId,
      winningDeviceId: winningDeviceId ?? this.winningDeviceId,
      winningUserId: winningUserId ?? this.winningUserId,
      outcome: outcome ?? this.outcome,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(
        $ConflictHistoriesTable.$converterentityType.toSql(entityType.value),
      );
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (losingValue.present) {
      map['losing_value'] = Variable<String>(losingValue.value);
    }
    if (winningValue.present) {
      map['winning_value'] = Variable<String>(winningValue.value);
    }
    if (losingServerTs.present) {
      map['losing_server_ts'] = Variable<int>(
        $ConflictHistoriesTable.$converterlosingServerTs.toSql(
          losingServerTs.value,
        ),
      );
    }
    if (winningServerTs.present) {
      map['winning_server_ts'] = Variable<int>(
        $ConflictHistoriesTable.$converterwinningServerTs.toSql(
          winningServerTs.value,
        ),
      );
    }
    if (losingDeviceId.present) {
      map['losing_device_id'] = Variable<String>(losingDeviceId.value);
    }
    if (losingUserId.present) {
      map['losing_user_id'] = Variable<String>(losingUserId.value);
    }
    if (winningDeviceId.present) {
      map['winning_device_id'] = Variable<String>(winningDeviceId.value);
    }
    if (winningUserId.present) {
      map['winning_user_id'] = Variable<String>(winningUserId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $ConflictHistoriesTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(
        $ConflictHistoriesTable.$converterrecordedAt.toSql(recordedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConflictHistoriesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('fieldName: $fieldName, ')
          ..write('losingValue: $losingValue, ')
          ..write('winningValue: $winningValue, ')
          ..write('losingServerTs: $losingServerTs, ')
          ..write('winningServerTs: $winningServerTs, ')
          ..write('losingDeviceId: $losingDeviceId, ')
          ..write('losingUserId: $losingUserId, ')
          ..write('winningDeviceId: $winningDeviceId, ')
          ..write('winningUserId: $winningUserId, ')
          ..write('outcome: $outcome, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ManualReviewItemsTable extends ManualReviewItems
    with TableInfo<$ManualReviewItemsTable, ManualReviewItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManualReviewItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntityType, String> entityType =
      GeneratedColumn<String>(
        'entity_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntityType>($ManualReviewItemsTable.$converterentityType);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localValueMeta = const VerificationMeta(
    'localValue',
  );
  @override
  late final GeneratedColumn<String> localValue = GeneratedColumn<String>(
    'local_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteValueMeta = const VerificationMeta(
    'remoteValue',
  );
  @override
  late final GeneratedColumn<String> remoteValue = GeneratedColumn<String>(
    'remote_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> localServerTs =
      GeneratedColumn<int>(
        'local_server_ts',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $ManualReviewItemsTable.$converterlocalServerTsn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> remoteServerTs =
      GeneratedColumn<int>(
        'remote_server_ts',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $ManualReviewItemsTable.$converterremoteServerTs,
      );
  static const VerificationMeta _localDeviceIdMeta = const VerificationMeta(
    'localDeviceId',
  );
  @override
  late final GeneratedColumn<String> localDeviceId = GeneratedColumn<String>(
    'local_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localUserIdMeta = const VerificationMeta(
    'localUserId',
  );
  @override
  late final GeneratedColumn<String> localUserId = GeneratedColumn<String>(
    'local_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteDeviceIdMeta = const VerificationMeta(
    'remoteDeviceId',
  );
  @override
  late final GeneratedColumn<String> remoteDeviceId = GeneratedColumn<String>(
    'remote_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteUserIdMeta = const VerificationMeta(
    'remoteUserId',
  );
  @override
  late final GeneratedColumn<String> remoteUserId = GeneratedColumn<String>(
    'remote_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ManualReviewItemsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<ReviewStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('open'),
      ).withConverter<ReviewStatus>($ManualReviewItemsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<ReviewResolution?, String>
  resolution =
      GeneratedColumn<String>(
        'resolution',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ReviewResolution?>(
        $ManualReviewItemsTable.$converterresolutionn,
      );
  static const VerificationMeta _resolvedValueMeta = const VerificationMeta(
    'resolvedValue',
  );
  @override
  late final GeneratedColumn<String> resolvedValue = GeneratedColumn<String>(
    'resolved_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> resolvedAt =
      GeneratedColumn<int>(
        'resolved_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ManualReviewItemsTable.$converterresolvedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    fieldName,
    localValue,
    remoteValue,
    localServerTs,
    remoteServerTs,
    localDeviceId,
    localUserId,
    remoteDeviceId,
    remoteUserId,
    createdAt,
    status,
    resolution,
    resolvedValue,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manual_review_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManualReviewItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('local_value')) {
      context.handle(
        _localValueMeta,
        localValue.isAcceptableOrUnknown(data['local_value']!, _localValueMeta),
      );
    } else if (isInserting) {
      context.missing(_localValueMeta);
    }
    if (data.containsKey('remote_value')) {
      context.handle(
        _remoteValueMeta,
        remoteValue.isAcceptableOrUnknown(
          data['remote_value']!,
          _remoteValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remoteValueMeta);
    }
    if (data.containsKey('local_device_id')) {
      context.handle(
        _localDeviceIdMeta,
        localDeviceId.isAcceptableOrUnknown(
          data['local_device_id']!,
          _localDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localDeviceIdMeta);
    }
    if (data.containsKey('local_user_id')) {
      context.handle(
        _localUserIdMeta,
        localUserId.isAcceptableOrUnknown(
          data['local_user_id']!,
          _localUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localUserIdMeta);
    }
    if (data.containsKey('remote_device_id')) {
      context.handle(
        _remoteDeviceIdMeta,
        remoteDeviceId.isAcceptableOrUnknown(
          data['remote_device_id']!,
          _remoteDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remoteDeviceIdMeta);
    }
    if (data.containsKey('remote_user_id')) {
      context.handle(
        _remoteUserIdMeta,
        remoteUserId.isAcceptableOrUnknown(
          data['remote_user_id']!,
          _remoteUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remoteUserIdMeta);
    }
    if (data.containsKey('resolved_value')) {
      context.handle(
        _resolvedValueMeta,
        resolvedValue.isAcceptableOrUnknown(
          data['resolved_value']!,
          _resolvedValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ManualReviewItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManualReviewItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: $ManualReviewItemsTable.$converterentityType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}entity_type'],
        )!,
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      localValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_value'],
      )!,
      remoteValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_value'],
      )!,
      localServerTs: $ManualReviewItemsTable.$converterlocalServerTsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}local_server_ts'],
        ),
      ),
      remoteServerTs: $ManualReviewItemsTable.$converterremoteServerTs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}remote_server_ts'],
        )!,
      ),
      localDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_device_id'],
      )!,
      localUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_user_id'],
      )!,
      remoteDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_device_id'],
      )!,
      remoteUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_user_id'],
      )!,
      createdAt: $ManualReviewItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      status: $ManualReviewItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      resolution: $ManualReviewItemsTable.$converterresolutionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}resolution'],
        ),
      ),
      resolvedValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_value'],
      ),
      resolvedAt: $ManualReviewItemsTable.$converterresolvedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}resolved_at'],
        ),
      ),
    );
  }

  @override
  $ManualReviewItemsTable createAlias(String alias) {
    return $ManualReviewItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntityType, String, String> $converterentityType =
      const EnumNameConverter<EntityType>(EntityType.values);
  static TypeConverter<DateTime, int> $converterlocalServerTs =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterlocalServerTsn =
      NullAwareTypeConverter.wrap($converterlocalServerTs);
  static TypeConverter<DateTime, int> $converterremoteServerTs =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMillisConverter();
  static JsonTypeConverter2<ReviewStatus, String, String> $converterstatus =
      const EnumNameConverter<ReviewStatus>(ReviewStatus.values);
  static JsonTypeConverter2<ReviewResolution, String, String>
  $converterresolution = const EnumNameConverter<ReviewResolution>(
    ReviewResolution.values,
  );
  static JsonTypeConverter2<ReviewResolution?, String?, String?>
  $converterresolutionn = JsonTypeConverter2.asNullable($converterresolution);
  static TypeConverter<DateTime, int> $converterresolvedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterresolvedAtn =
      NullAwareTypeConverter.wrap($converterresolvedAt);
}

class ManualReviewItem extends DataClass
    implements Insertable<ManualReviewItem> {
  final String id;
  final EntityType entityType;
  final String entityId;
  final String fieldName;
  final String localValue;
  final String remoteValue;
  final DateTime? localServerTs;
  final DateTime remoteServerTs;
  final String localDeviceId;
  final String localUserId;
  final String remoteDeviceId;
  final String remoteUserId;
  final DateTime createdAt;
  final ReviewStatus status;
  final ReviewResolution? resolution;
  final String? resolvedValue;
  final DateTime? resolvedAt;
  const ManualReviewItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.fieldName,
    required this.localValue,
    required this.remoteValue,
    this.localServerTs,
    required this.remoteServerTs,
    required this.localDeviceId,
    required this.localUserId,
    required this.remoteDeviceId,
    required this.remoteUserId,
    required this.createdAt,
    required this.status,
    this.resolution,
    this.resolvedValue,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['entity_type'] = Variable<String>(
        $ManualReviewItemsTable.$converterentityType.toSql(entityType),
      );
    }
    map['entity_id'] = Variable<String>(entityId);
    map['field_name'] = Variable<String>(fieldName);
    map['local_value'] = Variable<String>(localValue);
    map['remote_value'] = Variable<String>(remoteValue);
    if (!nullToAbsent || localServerTs != null) {
      map['local_server_ts'] = Variable<int>(
        $ManualReviewItemsTable.$converterlocalServerTsn.toSql(localServerTs),
      );
    }
    {
      map['remote_server_ts'] = Variable<int>(
        $ManualReviewItemsTable.$converterremoteServerTs.toSql(remoteServerTs),
      );
    }
    map['local_device_id'] = Variable<String>(localDeviceId);
    map['local_user_id'] = Variable<String>(localUserId);
    map['remote_device_id'] = Variable<String>(remoteDeviceId);
    map['remote_user_id'] = Variable<String>(remoteUserId);
    {
      map['created_at'] = Variable<int>(
        $ManualReviewItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['status'] = Variable<String>(
        $ManualReviewItemsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<String>(
        $ManualReviewItemsTable.$converterresolutionn.toSql(resolution),
      );
    }
    if (!nullToAbsent || resolvedValue != null) {
      map['resolved_value'] = Variable<String>(resolvedValue);
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<int>(
        $ManualReviewItemsTable.$converterresolvedAtn.toSql(resolvedAt),
      );
    }
    return map;
  }

  ManualReviewItemsCompanion toCompanion(bool nullToAbsent) {
    return ManualReviewItemsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      fieldName: Value(fieldName),
      localValue: Value(localValue),
      remoteValue: Value(remoteValue),
      localServerTs: localServerTs == null && nullToAbsent
          ? const Value.absent()
          : Value(localServerTs),
      remoteServerTs: Value(remoteServerTs),
      localDeviceId: Value(localDeviceId),
      localUserId: Value(localUserId),
      remoteDeviceId: Value(remoteDeviceId),
      remoteUserId: Value(remoteUserId),
      createdAt: Value(createdAt),
      status: Value(status),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
      resolvedValue: resolvedValue == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedValue),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory ManualReviewItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManualReviewItem(
      id: serializer.fromJson<String>(json['id']),
      entityType: $ManualReviewItemsTable.$converterentityType.fromJson(
        serializer.fromJson<String>(json['entityType']),
      ),
      entityId: serializer.fromJson<String>(json['entityId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      localValue: serializer.fromJson<String>(json['localValue']),
      remoteValue: serializer.fromJson<String>(json['remoteValue']),
      localServerTs: serializer.fromJson<DateTime?>(json['localServerTs']),
      remoteServerTs: serializer.fromJson<DateTime>(json['remoteServerTs']),
      localDeviceId: serializer.fromJson<String>(json['localDeviceId']),
      localUserId: serializer.fromJson<String>(json['localUserId']),
      remoteDeviceId: serializer.fromJson<String>(json['remoteDeviceId']),
      remoteUserId: serializer.fromJson<String>(json['remoteUserId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: $ManualReviewItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      resolution: $ManualReviewItemsTable.$converterresolutionn.fromJson(
        serializer.fromJson<String?>(json['resolution']),
      ),
      resolvedValue: serializer.fromJson<String?>(json['resolvedValue']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(
        $ManualReviewItemsTable.$converterentityType.toJson(entityType),
      ),
      'entityId': serializer.toJson<String>(entityId),
      'fieldName': serializer.toJson<String>(fieldName),
      'localValue': serializer.toJson<String>(localValue),
      'remoteValue': serializer.toJson<String>(remoteValue),
      'localServerTs': serializer.toJson<DateTime?>(localServerTs),
      'remoteServerTs': serializer.toJson<DateTime>(remoteServerTs),
      'localDeviceId': serializer.toJson<String>(localDeviceId),
      'localUserId': serializer.toJson<String>(localUserId),
      'remoteDeviceId': serializer.toJson<String>(remoteDeviceId),
      'remoteUserId': serializer.toJson<String>(remoteUserId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(
        $ManualReviewItemsTable.$converterstatus.toJson(status),
      ),
      'resolution': serializer.toJson<String?>(
        $ManualReviewItemsTable.$converterresolutionn.toJson(resolution),
      ),
      'resolvedValue': serializer.toJson<String?>(resolvedValue),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  ManualReviewItem copyWith({
    String? id,
    EntityType? entityType,
    String? entityId,
    String? fieldName,
    String? localValue,
    String? remoteValue,
    Value<DateTime?> localServerTs = const Value.absent(),
    DateTime? remoteServerTs,
    String? localDeviceId,
    String? localUserId,
    String? remoteDeviceId,
    String? remoteUserId,
    DateTime? createdAt,
    ReviewStatus? status,
    Value<ReviewResolution?> resolution = const Value.absent(),
    Value<String?> resolvedValue = const Value.absent(),
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => ManualReviewItem(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    fieldName: fieldName ?? this.fieldName,
    localValue: localValue ?? this.localValue,
    remoteValue: remoteValue ?? this.remoteValue,
    localServerTs: localServerTs.present
        ? localServerTs.value
        : this.localServerTs,
    remoteServerTs: remoteServerTs ?? this.remoteServerTs,
    localDeviceId: localDeviceId ?? this.localDeviceId,
    localUserId: localUserId ?? this.localUserId,
    remoteDeviceId: remoteDeviceId ?? this.remoteDeviceId,
    remoteUserId: remoteUserId ?? this.remoteUserId,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    resolution: resolution.present ? resolution.value : this.resolution,
    resolvedValue: resolvedValue.present
        ? resolvedValue.value
        : this.resolvedValue,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  ManualReviewItem copyWithCompanion(ManualReviewItemsCompanion data) {
    return ManualReviewItem(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      localValue: data.localValue.present
          ? data.localValue.value
          : this.localValue,
      remoteValue: data.remoteValue.present
          ? data.remoteValue.value
          : this.remoteValue,
      localServerTs: data.localServerTs.present
          ? data.localServerTs.value
          : this.localServerTs,
      remoteServerTs: data.remoteServerTs.present
          ? data.remoteServerTs.value
          : this.remoteServerTs,
      localDeviceId: data.localDeviceId.present
          ? data.localDeviceId.value
          : this.localDeviceId,
      localUserId: data.localUserId.present
          ? data.localUserId.value
          : this.localUserId,
      remoteDeviceId: data.remoteDeviceId.present
          ? data.remoteDeviceId.value
          : this.remoteDeviceId,
      remoteUserId: data.remoteUserId.present
          ? data.remoteUserId.value
          : this.remoteUserId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      resolution: data.resolution.present
          ? data.resolution.value
          : this.resolution,
      resolvedValue: data.resolvedValue.present
          ? data.resolvedValue.value
          : this.resolvedValue,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManualReviewItem(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('fieldName: $fieldName, ')
          ..write('localValue: $localValue, ')
          ..write('remoteValue: $remoteValue, ')
          ..write('localServerTs: $localServerTs, ')
          ..write('remoteServerTs: $remoteServerTs, ')
          ..write('localDeviceId: $localDeviceId, ')
          ..write('localUserId: $localUserId, ')
          ..write('remoteDeviceId: $remoteDeviceId, ')
          ..write('remoteUserId: $remoteUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('resolution: $resolution, ')
          ..write('resolvedValue: $resolvedValue, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    fieldName,
    localValue,
    remoteValue,
    localServerTs,
    remoteServerTs,
    localDeviceId,
    localUserId,
    remoteDeviceId,
    remoteUserId,
    createdAt,
    status,
    resolution,
    resolvedValue,
    resolvedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManualReviewItem &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.fieldName == this.fieldName &&
          other.localValue == this.localValue &&
          other.remoteValue == this.remoteValue &&
          other.localServerTs == this.localServerTs &&
          other.remoteServerTs == this.remoteServerTs &&
          other.localDeviceId == this.localDeviceId &&
          other.localUserId == this.localUserId &&
          other.remoteDeviceId == this.remoteDeviceId &&
          other.remoteUserId == this.remoteUserId &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.resolution == this.resolution &&
          other.resolvedValue == this.resolvedValue &&
          other.resolvedAt == this.resolvedAt);
}

class ManualReviewItemsCompanion extends UpdateCompanion<ManualReviewItem> {
  final Value<String> id;
  final Value<EntityType> entityType;
  final Value<String> entityId;
  final Value<String> fieldName;
  final Value<String> localValue;
  final Value<String> remoteValue;
  final Value<DateTime?> localServerTs;
  final Value<DateTime> remoteServerTs;
  final Value<String> localDeviceId;
  final Value<String> localUserId;
  final Value<String> remoteDeviceId;
  final Value<String> remoteUserId;
  final Value<DateTime> createdAt;
  final Value<ReviewStatus> status;
  final Value<ReviewResolution?> resolution;
  final Value<String?> resolvedValue;
  final Value<DateTime?> resolvedAt;
  final Value<int> rowid;
  const ManualReviewItemsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.localValue = const Value.absent(),
    this.remoteValue = const Value.absent(),
    this.localServerTs = const Value.absent(),
    this.remoteServerTs = const Value.absent(),
    this.localDeviceId = const Value.absent(),
    this.localUserId = const Value.absent(),
    this.remoteDeviceId = const Value.absent(),
    this.remoteUserId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.resolution = const Value.absent(),
    this.resolvedValue = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ManualReviewItemsCompanion.insert({
    required String id,
    required EntityType entityType,
    required String entityId,
    required String fieldName,
    required String localValue,
    required String remoteValue,
    this.localServerTs = const Value.absent(),
    required DateTime remoteServerTs,
    required String localDeviceId,
    required String localUserId,
    required String remoteDeviceId,
    required String remoteUserId,
    required DateTime createdAt,
    this.status = const Value.absent(),
    this.resolution = const Value.absent(),
    this.resolvedValue = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       fieldName = Value(fieldName),
       localValue = Value(localValue),
       remoteValue = Value(remoteValue),
       remoteServerTs = Value(remoteServerTs),
       localDeviceId = Value(localDeviceId),
       localUserId = Value(localUserId),
       remoteDeviceId = Value(remoteDeviceId),
       remoteUserId = Value(remoteUserId),
       createdAt = Value(createdAt);
  static Insertable<ManualReviewItem> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? fieldName,
    Expression<String>? localValue,
    Expression<String>? remoteValue,
    Expression<int>? localServerTs,
    Expression<int>? remoteServerTs,
    Expression<String>? localDeviceId,
    Expression<String>? localUserId,
    Expression<String>? remoteDeviceId,
    Expression<String>? remoteUserId,
    Expression<int>? createdAt,
    Expression<String>? status,
    Expression<String>? resolution,
    Expression<String>? resolvedValue,
    Expression<int>? resolvedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (fieldName != null) 'field_name': fieldName,
      if (localValue != null) 'local_value': localValue,
      if (remoteValue != null) 'remote_value': remoteValue,
      if (localServerTs != null) 'local_server_ts': localServerTs,
      if (remoteServerTs != null) 'remote_server_ts': remoteServerTs,
      if (localDeviceId != null) 'local_device_id': localDeviceId,
      if (localUserId != null) 'local_user_id': localUserId,
      if (remoteDeviceId != null) 'remote_device_id': remoteDeviceId,
      if (remoteUserId != null) 'remote_user_id': remoteUserId,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (resolution != null) 'resolution': resolution,
      if (resolvedValue != null) 'resolved_value': resolvedValue,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ManualReviewItemsCompanion copyWith({
    Value<String>? id,
    Value<EntityType>? entityType,
    Value<String>? entityId,
    Value<String>? fieldName,
    Value<String>? localValue,
    Value<String>? remoteValue,
    Value<DateTime?>? localServerTs,
    Value<DateTime>? remoteServerTs,
    Value<String>? localDeviceId,
    Value<String>? localUserId,
    Value<String>? remoteDeviceId,
    Value<String>? remoteUserId,
    Value<DateTime>? createdAt,
    Value<ReviewStatus>? status,
    Value<ReviewResolution?>? resolution,
    Value<String?>? resolvedValue,
    Value<DateTime?>? resolvedAt,
    Value<int>? rowid,
  }) {
    return ManualReviewItemsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      fieldName: fieldName ?? this.fieldName,
      localValue: localValue ?? this.localValue,
      remoteValue: remoteValue ?? this.remoteValue,
      localServerTs: localServerTs ?? this.localServerTs,
      remoteServerTs: remoteServerTs ?? this.remoteServerTs,
      localDeviceId: localDeviceId ?? this.localDeviceId,
      localUserId: localUserId ?? this.localUserId,
      remoteDeviceId: remoteDeviceId ?? this.remoteDeviceId,
      remoteUserId: remoteUserId ?? this.remoteUserId,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      resolution: resolution ?? this.resolution,
      resolvedValue: resolvedValue ?? this.resolvedValue,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(
        $ManualReviewItemsTable.$converterentityType.toSql(entityType.value),
      );
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (localValue.present) {
      map['local_value'] = Variable<String>(localValue.value);
    }
    if (remoteValue.present) {
      map['remote_value'] = Variable<String>(remoteValue.value);
    }
    if (localServerTs.present) {
      map['local_server_ts'] = Variable<int>(
        $ManualReviewItemsTable.$converterlocalServerTsn.toSql(
          localServerTs.value,
        ),
      );
    }
    if (remoteServerTs.present) {
      map['remote_server_ts'] = Variable<int>(
        $ManualReviewItemsTable.$converterremoteServerTs.toSql(
          remoteServerTs.value,
        ),
      );
    }
    if (localDeviceId.present) {
      map['local_device_id'] = Variable<String>(localDeviceId.value);
    }
    if (localUserId.present) {
      map['local_user_id'] = Variable<String>(localUserId.value);
    }
    if (remoteDeviceId.present) {
      map['remote_device_id'] = Variable<String>(remoteDeviceId.value);
    }
    if (remoteUserId.present) {
      map['remote_user_id'] = Variable<String>(remoteUserId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ManualReviewItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ManualReviewItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(
        $ManualReviewItemsTable.$converterresolutionn.toSql(resolution.value),
      );
    }
    if (resolvedValue.present) {
      map['resolved_value'] = Variable<String>(resolvedValue.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<int>(
        $ManualReviewItemsTable.$converterresolvedAtn.toSql(resolvedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManualReviewItemsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('fieldName: $fieldName, ')
          ..write('localValue: $localValue, ')
          ..write('remoteValue: $remoteValue, ')
          ..write('localServerTs: $localServerTs, ')
          ..write('remoteServerTs: $remoteServerTs, ')
          ..write('localDeviceId: $localDeviceId, ')
          ..write('localUserId: $localUserId, ')
          ..write('remoteDeviceId: $remoteDeviceId, ')
          ..write('remoteUserId: $remoteUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('resolution: $resolution, ')
          ..write('resolvedValue: $resolvedValue, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaAssetsTable extends MediaAssets
    with TableInfo<$MediaAssetsTable, MediaAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES field_records (id)',
    ),
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('image/webp'),
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MediaStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('pending'),
      ).withConverter<MediaStatus>($MediaAssetsTable.$converterstatus);
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> nextAttemptAt =
      GeneratedColumn<int>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MediaAssetsTable.$converternextAttemptAtn);
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverMediaIdMeta = const VerificationMeta(
    'serverMediaId',
  );
  @override
  late final GeneratedColumn<String> serverMediaId = GeneratedColumn<String>(
    'server_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MediaAssetsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MediaAssetsTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MediaAssetsTable.$converterdeletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordId,
    fieldName,
    localPath,
    mimeType,
    byteSize,
    status,
    attemptCount,
    nextAttemptAt,
    lastError,
    serverMediaId,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('server_media_id')) {
      context.handle(
        _serverMediaIdMeta,
        serverMediaId.isAcceptableOrUnknown(
          data['server_media_id']!,
          _serverMediaIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      status: $MediaAssetsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: $MediaAssetsTable.$converternextAttemptAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}next_attempt_at'],
        ),
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      serverMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_media_id'],
      ),
      createdAt: $MediaAssetsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MediaAssetsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      deletedAt: $MediaAssetsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
    );
  }

  @override
  $MediaAssetsTable createAlias(String alias) {
    return $MediaAssetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MediaStatus, String, String> $converterstatus =
      const EnumNameConverter<MediaStatus>(MediaStatus.values);
  static TypeConverter<DateTime, int> $converternextAttemptAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converternextAttemptAtn =
      NullAwareTypeConverter.wrap($converternextAttemptAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcMillisConverter();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class MediaAsset extends DataClass implements Insertable<MediaAsset> {
  final String id;
  final String recordId;
  final String fieldName;
  final String localPath;
  final String mimeType;
  final int byteSize;
  final MediaStatus status;
  final int attemptCount;
  final DateTime? nextAttemptAt;
  final String? lastError;
  final String? serverMediaId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const MediaAsset({
    required this.id,
    required this.recordId,
    required this.fieldName,
    required this.localPath,
    required this.mimeType,
    required this.byteSize,
    required this.status,
    required this.attemptCount,
    this.nextAttemptAt,
    this.lastError,
    this.serverMediaId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['record_id'] = Variable<String>(recordId);
    map['field_name'] = Variable<String>(fieldName);
    map['local_path'] = Variable<String>(localPath);
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_size'] = Variable<int>(byteSize);
    {
      map['status'] = Variable<String>(
        $MediaAssetsTable.$converterstatus.toSql(status),
      );
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(
        $MediaAssetsTable.$converternextAttemptAtn.toSql(nextAttemptAt),
      );
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || serverMediaId != null) {
      map['server_media_id'] = Variable<String>(serverMediaId);
    }
    {
      map['created_at'] = Variable<int>(
        $MediaAssetsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MediaAssetsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(
        $MediaAssetsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    return map;
  }

  MediaAssetsCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetsCompanion(
      id: Value(id),
      recordId: Value(recordId),
      fieldName: Value(fieldName),
      localPath: Value(localPath),
      mimeType: Value(mimeType),
      byteSize: Value(byteSize),
      status: Value(status),
      attemptCount: Value(attemptCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      serverMediaId: serverMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverMediaId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory MediaAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAsset(
      id: serializer.fromJson<String>(json['id']),
      recordId: serializer.fromJson<String>(json['recordId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      status: $MediaAssetsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      serverMediaId: serializer.fromJson<String?>(json['serverMediaId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordId': serializer.toJson<String>(recordId),
      'fieldName': serializer.toJson<String>(fieldName),
      'localPath': serializer.toJson<String>(localPath),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteSize': serializer.toJson<int>(byteSize),
      'status': serializer.toJson<String>(
        $MediaAssetsTable.$converterstatus.toJson(status),
      ),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'serverMediaId': serializer.toJson<String?>(serverMediaId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  MediaAsset copyWith({
    String? id,
    String? recordId,
    String? fieldName,
    String? localPath,
    String? mimeType,
    int? byteSize,
    MediaStatus? status,
    int? attemptCount,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<String?> serverMediaId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => MediaAsset(
    id: id ?? this.id,
    recordId: recordId ?? this.recordId,
    fieldName: fieldName ?? this.fieldName,
    localPath: localPath ?? this.localPath,
    mimeType: mimeType ?? this.mimeType,
    byteSize: byteSize ?? this.byteSize,
    status: status ?? this.status,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    serverMediaId: serverMediaId.present
        ? serverMediaId.value
        : this.serverMediaId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  MediaAsset copyWithCompanion(MediaAssetsCompanion data) {
    return MediaAsset(
      id: data.id.present ? data.id.value : this.id,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      serverMediaId: data.serverMediaId.present
          ? data.serverMediaId.value
          : this.serverMediaId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAsset(')
          ..write('id: $id, ')
          ..write('recordId: $recordId, ')
          ..write('fieldName: $fieldName, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('serverMediaId: $serverMediaId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordId,
    fieldName,
    localPath,
    mimeType,
    byteSize,
    status,
    attemptCount,
    nextAttemptAt,
    lastError,
    serverMediaId,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAsset &&
          other.id == this.id &&
          other.recordId == this.recordId &&
          other.fieldName == this.fieldName &&
          other.localPath == this.localPath &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError &&
          other.serverMediaId == this.serverMediaId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MediaAssetsCompanion extends UpdateCompanion<MediaAsset> {
  final Value<String> id;
  final Value<String> recordId;
  final Value<String> fieldName;
  final Value<String> localPath;
  final Value<String> mimeType;
  final Value<int> byteSize;
  final Value<MediaStatus> status;
  final Value<int> attemptCount;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<String?> serverMediaId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MediaAssetsCompanion({
    this.id = const Value.absent(),
    this.recordId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.serverMediaId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetsCompanion.insert({
    required String id,
    required String recordId,
    required String fieldName,
    required String localPath,
    this.mimeType = const Value.absent(),
    required int byteSize,
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.serverMediaId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordId = Value(recordId),
       fieldName = Value(fieldName),
       localPath = Value(localPath),
       byteSize = Value(byteSize),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MediaAsset> custom({
    Expression<String>? id,
    Expression<String>? recordId,
    Expression<String>? fieldName,
    Expression<String>? localPath,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<int>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<String>? serverMediaId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordId != null) 'record_id': recordId,
      if (fieldName != null) 'field_name': fieldName,
      if (localPath != null) 'local_path': localPath,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteSize != null) 'byte_size': byteSize,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (serverMediaId != null) 'server_media_id': serverMediaId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? recordId,
    Value<String>? fieldName,
    Value<String>? localPath,
    Value<String>? mimeType,
    Value<int>? byteSize,
    Value<MediaStatus>? status,
    Value<int>? attemptCount,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastError,
    Value<String?>? serverMediaId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MediaAssetsCompanion(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      fieldName: fieldName ?? this.fieldName,
      localPath: localPath ?? this.localPath,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      serverMediaId: serverMediaId ?? this.serverMediaId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $MediaAssetsTable.$converterstatus.toSql(status.value),
      );
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(
        $MediaAssetsTable.$converternextAttemptAtn.toSql(nextAttemptAt.value),
      );
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (serverMediaId.present) {
      map['server_media_id'] = Variable<String>(serverMediaId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MediaAssetsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MediaAssetsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $MediaAssetsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetsCompanion(')
          ..write('id: $id, ')
          ..write('recordId: $recordId, ')
          ..write('fieldName: $fieldName, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('serverMediaId: $serverMediaId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $FieldFormsTable fieldForms = $FieldFormsTable(this);
  late final $FieldRecordsTable fieldRecords = $FieldRecordsTable(this);
  late final $OutboxOpsTable outboxOps = $OutboxOpsTable(this);
  late final $ConflictHistoriesTable conflictHistories =
      $ConflictHistoriesTable(this);
  late final $ManualReviewItemsTable manualReviewItems =
      $ManualReviewItemsTable(this);
  late final $MediaAssetsTable mediaAssets = $MediaAssetsTable(this);
  late final Index idxRecordsForm = Index(
    'idx_records_form',
    'CREATE INDEX idx_records_form ON field_records (form_id, deleted_at)',
  );
  late final Index idxOutboxDrain = Index(
    'idx_outbox_drain',
    'CREATE INDEX idx_outbox_drain ON outbox_ops (status, next_attempt_at)',
  );
  late final Index idxOutboxEntity = Index(
    'idx_outbox_entity',
    'CREATE INDEX idx_outbox_entity ON outbox_ops (entity_type, entity_id)',
  );
  late final Index idxConflictEntity = Index(
    'idx_conflict_entity',
    'CREATE INDEX idx_conflict_entity ON conflict_histories (entity_type, entity_id, field_name)',
  );
  late final Index idxReviewStatus = Index(
    'idx_review_status',
    'CREATE INDEX idx_review_status ON manual_review_items (status)',
  );
  late final Index idxReviewEntity = Index(
    'idx_review_entity',
    'CREATE INDEX idx_review_entity ON manual_review_items (entity_type, entity_id)',
  );
  late final Index idxMediaUpload = Index(
    'idx_media_upload',
    'CREATE INDEX idx_media_upload ON media_assets (status, next_attempt_at)',
  );
  late final Index idxMediaRecord = Index(
    'idx_media_record',
    'CREATE INDEX idx_media_record ON media_assets (record_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMeta,
    fieldForms,
    fieldRecords,
    outboxOps,
    conflictHistories,
    manualReviewItems,
    mediaAssets,
    idxRecordsForm,
    idxOutboxDrain,
    idxOutboxEntity,
    idxConflictEntity,
    idxReviewStatus,
    idxReviewEntity,
    idxMediaUpload,
    idxMediaRecord,
  ];
}

typedef $$AppMetaTableCreateCompanionBuilder = AppMetaCompanion Function({
  required String entryKey,
  required String entryValue,
  Value<int> rowid,
});
typedef $$AppMetaTableUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> entryKey,
  Value<String> entryValue,
  Value<int> rowid,
});

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryValue => $composableBuilder(
    column: $table.entryValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entryKey => $composableBuilder(
    column: $table.entryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryValue => $composableBuilder(
    column: $table.entryValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entryKey =>
      $composableBuilder(column: $table.entryKey, builder: (column) => column);

  GeneratedColumn<String> get entryValue => $composableBuilder(
    column: $table.entryValue,
    builder: (column) => column,
  );
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryKey = const Value.absent(),
                Value<String> entryValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(
                entryKey: entryKey,
                entryValue: entryValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryKey,
                required String entryValue,
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion.insert(
                entryKey: entryKey,
                entryValue: entryValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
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

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$FieldFormsTableCreateCompanionBuilder = FieldFormsCompanion Function({
  required String id,
  required String name,
  required String definitionJson,
  Value<int> definitionVersion,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int?> serverVersion,
  Value<DateTime?> serverUpdatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$FieldFormsTableUpdateCompanionBuilder = FieldFormsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> definitionJson,
  Value<int> definitionVersion,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int?> serverVersion,
  Value<DateTime?> serverUpdatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$FieldFormsTableReferences
    extends BaseReferences<_$AppDatabase, $FieldFormsTable, FieldForm> {
  $$FieldFormsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FieldRecordsTable, List<FieldRecord>>
  _fieldRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fieldRecords,
    aliasName: 'field_forms__id__field_records__form_id',
  );

  $$FieldRecordsTableProcessedTableManager get fieldRecordsRefs {
    final manager = $$FieldRecordsTableTableManager(
      $_db,
      $_db.fieldRecords,
    ).filter((f) => f.formId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fieldRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FieldFormsTableFilterComposer
    extends Composer<_$AppDatabase, $FieldFormsTable> {
  $$FieldFormsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int>
  get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> fieldRecordsRefs(
    Expression<bool> Function($$FieldRecordsTableFilterComposer f) f,
  ) {
    final $$FieldRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fieldRecords,
      getReferencedColumn: (t) => t.formId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldRecordsTableFilterComposer(
            $db: $db,
            $table: $db.fieldRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FieldFormsTableOrderingComposer
    extends Composer<_$AppDatabase, $FieldFormsTable> {
  $$FieldFormsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FieldFormsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FieldFormsTable> {
  $$FieldFormsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get serverUpdatedAt =>
      $composableBuilder(
        column: $table.serverUpdatedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> fieldRecordsRefs<T extends Object>(
    Expression<T> Function($$FieldRecordsTableAnnotationComposer a) f,
  ) {
    final $$FieldRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fieldRecords,
      getReferencedColumn: (t) => t.formId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.fieldRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FieldFormsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FieldFormsTable,
          FieldForm,
          $$FieldFormsTableFilterComposer,
          $$FieldFormsTableOrderingComposer,
          $$FieldFormsTableAnnotationComposer,
          $$FieldFormsTableCreateCompanionBuilder,
          $$FieldFormsTableUpdateCompanionBuilder,
          (FieldForm, $$FieldFormsTableReferences),
          FieldForm,
          PrefetchHooks Function({bool fieldRecordsRefs})
        > {
  $$FieldFormsTableTableManager(_$AppDatabase db, $FieldFormsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FieldFormsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FieldFormsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FieldFormsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> definitionJson = const Value.absent(),
                Value<int> definitionVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldFormsCompanion(
                id: id,
                name: name,
                definitionJson: definitionJson,
                definitionVersion: definitionVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String definitionJson,
                Value<int> definitionVersion = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldFormsCompanion.insert(
                id: id,
                name: name,
                definitionJson: definitionJson,
                definitionVersion: definitionVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FieldFormsTable, FieldForm>(table),
                  $$FieldFormsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fieldRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (fieldRecordsRefs) db.fieldRecords],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (fieldRecordsRefs)
                    await $_getPrefetchedDataByColumns<
                      FieldForm,
                      $FieldFormsTable,
                      FieldRecord,
                      $FieldRecordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FieldFormsTableReferences
                          ._fieldRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FieldFormsTableReferences(
                            db,
                            table,
                            p0,
                          ).fieldRecordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'form_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FieldFormsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FieldFormsTable,
      FieldForm,
      $$FieldFormsTableFilterComposer,
      $$FieldFormsTableOrderingComposer,
      $$FieldFormsTableAnnotationComposer,
      $$FieldFormsTableCreateCompanionBuilder,
      $$FieldFormsTableUpdateCompanionBuilder,
      (FieldForm, $$FieldFormsTableReferences),
      FieldForm,
      PrefetchHooks Function({bool fieldRecordsRefs})
    >;
typedef $$FieldRecordsTableCreateCompanionBuilder =
    FieldRecordsCompanion Function({
      required String id,
      required String formId,
      Value<String> dataJson,
      Value<String> fieldServerTimestampsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$FieldRecordsTableUpdateCompanionBuilder =
    FieldRecordsCompanion Function({
      Value<String> id,
      Value<String> formId,
      Value<String> dataJson,
      Value<String> fieldServerTimestampsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$FieldRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $FieldRecordsTable, FieldRecord> {
  $$FieldRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FieldFormsTable _formIdTable(_$AppDatabase db) =>
      db.fieldForms.createAlias('field_records__form_id__field_forms__id');

  $$FieldFormsTableProcessedTableManager get formId {
    final $_column = $_itemColumn<String>('form_id')!;

    final manager = $$FieldFormsTableTableManager(
      $_db,
      $_db.fieldForms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_formIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MediaAssetsTable, List<MediaAsset>>
  _mediaAssetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaAssets,
    aliasName: 'field_records__id__media_assets__record_id',
  );

  $$MediaAssetsTableProcessedTableManager get mediaAssetsRefs {
    final manager = $$MediaAssetsTableTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.recordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaAssetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FieldRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FieldRecordsTable> {
  $$FieldRecordsTableFilterComposer({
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

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldServerTimestampsJson => $composableBuilder(
    column: $table.fieldServerTimestampsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int>
  get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FieldFormsTableFilterComposer get formId {
    final $$FieldFormsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.fieldForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldFormsTableFilterComposer(
            $db: $db,
            $table: $db.fieldForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mediaAssetsRefs(
    Expression<bool> Function($$MediaAssetsTableFilterComposer f) f,
  ) {
    final $$MediaAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FieldRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FieldRecordsTable> {
  $$FieldRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldServerTimestampsJson => $composableBuilder(
    column: $table.fieldServerTimestampsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FieldFormsTableOrderingComposer get formId {
    final $$FieldFormsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.fieldForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldFormsTableOrderingComposer(
            $db: $db,
            $table: $db.fieldForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FieldRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FieldRecordsTable> {
  $$FieldRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<String> get fieldServerTimestampsJson => $composableBuilder(
    column: $table.fieldServerTimestampsJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get serverUpdatedAt =>
      $composableBuilder(
        column: $table.serverUpdatedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$FieldFormsTableAnnotationComposer get formId {
    final $$FieldFormsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.fieldForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldFormsTableAnnotationComposer(
            $db: $db,
            $table: $db.fieldForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mediaAssetsRefs<T extends Object>(
    Expression<T> Function($$MediaAssetsTableAnnotationComposer a) f,
  ) {
    final $$MediaAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FieldRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FieldRecordsTable,
          FieldRecord,
          $$FieldRecordsTableFilterComposer,
          $$FieldRecordsTableOrderingComposer,
          $$FieldRecordsTableAnnotationComposer,
          $$FieldRecordsTableCreateCompanionBuilder,
          $$FieldRecordsTableUpdateCompanionBuilder,
          (FieldRecord, $$FieldRecordsTableReferences),
          FieldRecord,
          PrefetchHooks Function({bool formId, bool mediaAssetsRefs})
        > {
  $$FieldRecordsTableTableManager(_$AppDatabase db, $FieldRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FieldRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FieldRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FieldRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> formId = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<String> fieldServerTimestampsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldRecordsCompanion(
                id: id,
                formId: formId,
                dataJson: dataJson,
                fieldServerTimestampsJson: fieldServerTimestampsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String formId,
                Value<String> dataJson = const Value.absent(),
                Value<String> fieldServerTimestampsJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldRecordsCompanion.insert(
                id: id,
                formId: formId,
                dataJson: dataJson,
                fieldServerTimestampsJson: fieldServerTimestampsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FieldRecordsTable, FieldRecord>(table),
                  $$FieldRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({formId = false, mediaAssetsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mediaAssetsRefs) db.mediaAssets],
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
                    if (formId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.formId,
                        referencedTable: $$FieldRecordsTableReferences
                            ._formIdTable(db),
                        referencedColumn: $$FieldRecordsTableReferences
                            ._formIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mediaAssetsRefs)
                    await $_getPrefetchedDataByColumns<
                      FieldRecord,
                      $FieldRecordsTable,
                      MediaAsset,
                      $MediaAssetsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FieldRecordsTableReferences
                          ._mediaAssetsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FieldRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).mediaAssetsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'record_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FieldRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FieldRecordsTable,
      FieldRecord,
      $$FieldRecordsTableFilterComposer,
      $$FieldRecordsTableOrderingComposer,
      $$FieldRecordsTableAnnotationComposer,
      $$FieldRecordsTableCreateCompanionBuilder,
      $$FieldRecordsTableUpdateCompanionBuilder,
      (FieldRecord, $$FieldRecordsTableReferences),
      FieldRecord,
      PrefetchHooks Function({bool formId, bool mediaAssetsRefs})
    >;
typedef $$OutboxOpsTableCreateCompanionBuilder = OutboxOpsCompanion Function({
  Value<int> seq,
  required String opId,
  required EntityType entityType,
  required String entityId,
  required OutboxOpType opType,
  required String payload,
  required DateTime clientTs,
  Value<int?> baseServerVersion,
  Value<int> attemptCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  Value<OutboxStatus> status,
  required String deviceId,
  required String userId,
  required String appVersion,
});
typedef $$OutboxOpsTableUpdateCompanionBuilder = OutboxOpsCompanion Function({
  Value<int> seq,
  Value<String> opId,
  Value<EntityType> entityType,
  Value<String> entityId,
  Value<OutboxOpType> opType,
  Value<String> payload,
  Value<DateTime> clientTs,
  Value<int?> baseServerVersion,
  Value<int> attemptCount,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastError,
  Value<OutboxStatus> status,
  Value<String> deviceId,
  Value<String> userId,
  Value<String> appVersion,
});

class $$OutboxOpsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableFilterComposer({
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

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntityType, EntityType, String>
  get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxOpType, OutboxOpType, String>
  get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get clientTs =>
      $composableBuilder(
        column: $table.clientTs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get baseServerVersion => $composableBuilder(
    column: $table.baseServerVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxStatus, OutboxStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxOpsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableOrderingComposer({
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

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opType => $composableBuilder(
    column: $table.opType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseServerVersion => $composableBuilder(
    column: $table.baseServerVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxOpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxOpsTable> {
  $$OutboxOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntityType, String> get entityType =>
      $composableBuilder(
        column: $table.entityType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxOpType, String> get opType =>
      $composableBuilder(column: $table.opType, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get clientTs =>
      $composableBuilder(column: $table.clientTs, builder: (column) => column);

  GeneratedColumn<int> get baseServerVersion => $composableBuilder(
    column: $table.baseServerVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );
}

class $$OutboxOpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxOpsTable,
          OutboxOp,
          $$OutboxOpsTableFilterComposer,
          $$OutboxOpsTableOrderingComposer,
          $$OutboxOpsTableAnnotationComposer,
          $$OutboxOpsTableCreateCompanionBuilder,
          $$OutboxOpsTableUpdateCompanionBuilder,
          (OutboxOp, BaseReferences<_$AppDatabase, $OutboxOpsTable, OutboxOp>),
          OutboxOp,
          PrefetchHooks Function()
        > {
  $$OutboxOpsTableTableManager(_$AppDatabase db, $OutboxOpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<EntityType> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<OutboxOpType> opType = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> clientTs = const Value.absent(),
                Value<int?> baseServerVersion = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
              }) => OutboxOpsCompanion(
                seq: seq,
                opId: opId,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                payload: payload,
                clientTs: clientTs,
                baseServerVersion: baseServerVersion,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                status: status,
                deviceId: deviceId,
                userId: userId,
                appVersion: appVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String opId,
                required EntityType entityType,
                required String entityId,
                required OutboxOpType opType,
                required String payload,
                required DateTime clientTs,
                Value<int?> baseServerVersion = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                required String deviceId,
                required String userId,
                required String appVersion,
              }) => OutboxOpsCompanion.insert(
                seq: seq,
                opId: opId,
                entityType: entityType,
                entityId: entityId,
                opType: opType,
                payload: payload,
                clientTs: clientTs,
                baseServerVersion: baseServerVersion,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                status: status,
                deviceId: deviceId,
                userId: userId,
                appVersion: appVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxOpsTable, OutboxOp>(table),
                  BaseReferences<_$AppDatabase, $OutboxOpsTable, OutboxOp>(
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

typedef $$OutboxOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxOpsTable,
      OutboxOp,
      $$OutboxOpsTableFilterComposer,
      $$OutboxOpsTableOrderingComposer,
      $$OutboxOpsTableAnnotationComposer,
      $$OutboxOpsTableCreateCompanionBuilder,
      $$OutboxOpsTableUpdateCompanionBuilder,
      (OutboxOp, BaseReferences<_$AppDatabase, $OutboxOpsTable, OutboxOp>),
      OutboxOp,
      PrefetchHooks Function()
    >;
typedef $$ConflictHistoriesTableCreateCompanionBuilder =
    ConflictHistoriesCompanion Function({
      required String id,
      required EntityType entityType,
      required String entityId,
      required String fieldName,
      required String losingValue,
      required String winningValue,
      required DateTime losingServerTs,
      required DateTime winningServerTs,
      required String losingDeviceId,
      required String losingUserId,
      required String winningDeviceId,
      required String winningUserId,
      required ConflictOutcome outcome,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$ConflictHistoriesTableUpdateCompanionBuilder =
    ConflictHistoriesCompanion Function({
      Value<String> id,
      Value<EntityType> entityType,
      Value<String> entityId,
      Value<String> fieldName,
      Value<String> losingValue,
      Value<String> winningValue,
      Value<DateTime> losingServerTs,
      Value<DateTime> winningServerTs,
      Value<String> losingDeviceId,
      Value<String> losingUserId,
      Value<String> winningDeviceId,
      Value<String> winningUserId,
      Value<ConflictOutcome> outcome,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

class $$ConflictHistoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ConflictHistoriesTable> {
  $$ConflictHistoriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<EntityType, EntityType, String>
  get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get losingValue => $composableBuilder(
    column: $table.losingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get winningValue => $composableBuilder(
    column: $table.winningValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get losingServerTs =>
      $composableBuilder(
        column: $table.losingServerTs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get winningServerTs =>
      $composableBuilder(
        column: $table.winningServerTs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get losingDeviceId => $composableBuilder(
    column: $table.losingDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get losingUserId => $composableBuilder(
    column: $table.losingUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get winningDeviceId => $composableBuilder(
    column: $table.winningDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get winningUserId => $composableBuilder(
    column: $table.winningUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ConflictOutcome, ConflictOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get recordedAt =>
      $composableBuilder(
        column: $table.recordedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ConflictHistoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConflictHistoriesTable> {
  $$ConflictHistoriesTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get losingValue => $composableBuilder(
    column: $table.losingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get winningValue => $composableBuilder(
    column: $table.winningValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get losingServerTs => $composableBuilder(
    column: $table.losingServerTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get winningServerTs => $composableBuilder(
    column: $table.winningServerTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get losingDeviceId => $composableBuilder(
    column: $table.losingDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get losingUserId => $composableBuilder(
    column: $table.losingUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get winningDeviceId => $composableBuilder(
    column: $table.winningDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get winningUserId => $composableBuilder(
    column: $table.winningUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConflictHistoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConflictHistoriesTable> {
  $$ConflictHistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntityType, String> get entityType =>
      $composableBuilder(
        column: $table.entityType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get losingValue => $composableBuilder(
    column: $table.losingValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get winningValue => $composableBuilder(
    column: $table.winningValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get losingServerTs =>
      $composableBuilder(
        column: $table.losingServerTs,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get winningServerTs =>
      $composableBuilder(
        column: $table.winningServerTs,
        builder: (column) => column,
      );

  GeneratedColumn<String> get losingDeviceId => $composableBuilder(
    column: $table.losingDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get losingUserId => $composableBuilder(
    column: $table.losingUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get winningDeviceId => $composableBuilder(
    column: $table.winningDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get winningUserId => $composableBuilder(
    column: $table.winningUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ConflictOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get recordedAt =>
      $composableBuilder(
        column: $table.recordedAt,
        builder: (column) => column,
      );
}

class $$ConflictHistoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConflictHistoriesTable,
          ConflictHistory,
          $$ConflictHistoriesTableFilterComposer,
          $$ConflictHistoriesTableOrderingComposer,
          $$ConflictHistoriesTableAnnotationComposer,
          $$ConflictHistoriesTableCreateCompanionBuilder,
          $$ConflictHistoriesTableUpdateCompanionBuilder,
          (
            ConflictHistory,
            BaseReferences<
              _$AppDatabase,
              $ConflictHistoriesTable,
              ConflictHistory
            >,
          ),
          ConflictHistory,
          PrefetchHooks Function()
        > {
  $$ConflictHistoriesTableTableManager(
    _$AppDatabase db,
    $ConflictHistoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConflictHistoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConflictHistoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConflictHistoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<EntityType> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String> losingValue = const Value.absent(),
                Value<String> winningValue = const Value.absent(),
                Value<DateTime> losingServerTs = const Value.absent(),
                Value<DateTime> winningServerTs = const Value.absent(),
                Value<String> losingDeviceId = const Value.absent(),
                Value<String> losingUserId = const Value.absent(),
                Value<String> winningDeviceId = const Value.absent(),
                Value<String> winningUserId = const Value.absent(),
                Value<ConflictOutcome> outcome = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConflictHistoriesCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                fieldName: fieldName,
                losingValue: losingValue,
                winningValue: winningValue,
                losingServerTs: losingServerTs,
                winningServerTs: winningServerTs,
                losingDeviceId: losingDeviceId,
                losingUserId: losingUserId,
                winningDeviceId: winningDeviceId,
                winningUserId: winningUserId,
                outcome: outcome,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required EntityType entityType,
                required String entityId,
                required String fieldName,
                required String losingValue,
                required String winningValue,
                required DateTime losingServerTs,
                required DateTime winningServerTs,
                required String losingDeviceId,
                required String losingUserId,
                required String winningDeviceId,
                required String winningUserId,
                required ConflictOutcome outcome,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConflictHistoriesCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                fieldName: fieldName,
                losingValue: losingValue,
                winningValue: winningValue,
                losingServerTs: losingServerTs,
                winningServerTs: winningServerTs,
                losingDeviceId: losingDeviceId,
                losingUserId: losingUserId,
                winningDeviceId: winningDeviceId,
                winningUserId: winningUserId,
                outcome: outcome,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConflictHistoriesTable, ConflictHistory>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ConflictHistoriesTable,
                    ConflictHistory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConflictHistoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConflictHistoriesTable,
      ConflictHistory,
      $$ConflictHistoriesTableFilterComposer,
      $$ConflictHistoriesTableOrderingComposer,
      $$ConflictHistoriesTableAnnotationComposer,
      $$ConflictHistoriesTableCreateCompanionBuilder,
      $$ConflictHistoriesTableUpdateCompanionBuilder,
      (
        ConflictHistory,
        BaseReferences<_$AppDatabase, $ConflictHistoriesTable, ConflictHistory>,
      ),
      ConflictHistory,
      PrefetchHooks Function()
    >;
typedef $$ManualReviewItemsTableCreateCompanionBuilder =
    ManualReviewItemsCompanion Function({
      required String id,
      required EntityType entityType,
      required String entityId,
      required String fieldName,
      required String localValue,
      required String remoteValue,
      Value<DateTime?> localServerTs,
      required DateTime remoteServerTs,
      required String localDeviceId,
      required String localUserId,
      required String remoteDeviceId,
      required String remoteUserId,
      required DateTime createdAt,
      Value<ReviewStatus> status,
      Value<ReviewResolution?> resolution,
      Value<String?> resolvedValue,
      Value<DateTime?> resolvedAt,
      Value<int> rowid,
    });
typedef $$ManualReviewItemsTableUpdateCompanionBuilder =
    ManualReviewItemsCompanion Function({
      Value<String> id,
      Value<EntityType> entityType,
      Value<String> entityId,
      Value<String> fieldName,
      Value<String> localValue,
      Value<String> remoteValue,
      Value<DateTime?> localServerTs,
      Value<DateTime> remoteServerTs,
      Value<String> localDeviceId,
      Value<String> localUserId,
      Value<String> remoteDeviceId,
      Value<String> remoteUserId,
      Value<DateTime> createdAt,
      Value<ReviewStatus> status,
      Value<ReviewResolution?> resolution,
      Value<String?> resolvedValue,
      Value<DateTime?> resolvedAt,
      Value<int> rowid,
    });

class $$ManualReviewItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ManualReviewItemsTable> {
  $$ManualReviewItemsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<EntityType, EntityType, String>
  get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localValue => $composableBuilder(
    column: $table.localValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteValue => $composableBuilder(
    column: $table.remoteValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get localServerTs =>
      $composableBuilder(
        column: $table.localServerTs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get remoteServerTs =>
      $composableBuilder(
        column: $table.remoteServerTs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDeviceId => $composableBuilder(
    column: $table.localDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localUserId => $composableBuilder(
    column: $table.localUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteDeviceId => $composableBuilder(
    column: $table.remoteDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteUserId => $composableBuilder(
    column: $table.remoteUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ReviewStatus, ReviewStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewResolution?, ReviewResolution, String>
  get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get resolvedValue => $composableBuilder(
    column: $table.resolvedValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get resolvedAt =>
      $composableBuilder(
        column: $table.resolvedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ManualReviewItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManualReviewItemsTable> {
  $$ManualReviewItemsTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localValue => $composableBuilder(
    column: $table.localValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteValue => $composableBuilder(
    column: $table.remoteValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localServerTs => $composableBuilder(
    column: $table.localServerTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteServerTs => $composableBuilder(
    column: $table.remoteServerTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDeviceId => $composableBuilder(
    column: $table.localDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localUserId => $composableBuilder(
    column: $table.localUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteDeviceId => $composableBuilder(
    column: $table.remoteDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteUserId => $composableBuilder(
    column: $table.remoteUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedValue => $composableBuilder(
    column: $table.resolvedValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManualReviewItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManualReviewItemsTable> {
  $$ManualReviewItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntityType, String> get entityType =>
      $composableBuilder(
        column: $table.entityType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get localValue => $composableBuilder(
    column: $table.localValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteValue => $composableBuilder(
    column: $table.remoteValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get localServerTs =>
      $composableBuilder(
        column: $table.localServerTs,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get remoteServerTs =>
      $composableBuilder(
        column: $table.remoteServerTs,
        builder: (column) => column,
      );

  GeneratedColumn<String> get localDeviceId => $composableBuilder(
    column: $table.localDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localUserId => $composableBuilder(
    column: $table.localUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteDeviceId => $composableBuilder(
    column: $table.remoteDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteUserId => $composableBuilder(
    column: $table.remoteUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReviewStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReviewResolution?, String> get resolution =>
      $composableBuilder(
        column: $table.resolution,
        builder: (column) => column,
      );

  GeneratedColumn<String> get resolvedValue => $composableBuilder(
    column: $table.resolvedValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get resolvedAt =>
      $composableBuilder(
        column: $table.resolvedAt,
        builder: (column) => column,
      );
}

class $$ManualReviewItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManualReviewItemsTable,
          ManualReviewItem,
          $$ManualReviewItemsTableFilterComposer,
          $$ManualReviewItemsTableOrderingComposer,
          $$ManualReviewItemsTableAnnotationComposer,
          $$ManualReviewItemsTableCreateCompanionBuilder,
          $$ManualReviewItemsTableUpdateCompanionBuilder,
          (
            ManualReviewItem,
            BaseReferences<
              _$AppDatabase,
              $ManualReviewItemsTable,
              ManualReviewItem
            >,
          ),
          ManualReviewItem,
          PrefetchHooks Function()
        > {
  $$ManualReviewItemsTableTableManager(
    _$AppDatabase db,
    $ManualReviewItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManualReviewItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManualReviewItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ManualReviewItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<EntityType> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String> localValue = const Value.absent(),
                Value<String> remoteValue = const Value.absent(),
                Value<DateTime?> localServerTs = const Value.absent(),
                Value<DateTime> remoteServerTs = const Value.absent(),
                Value<String> localDeviceId = const Value.absent(),
                Value<String> localUserId = const Value.absent(),
                Value<String> remoteDeviceId = const Value.absent(),
                Value<String> remoteUserId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<ReviewStatus> status = const Value.absent(),
                Value<ReviewResolution?> resolution = const Value.absent(),
                Value<String?> resolvedValue = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManualReviewItemsCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                fieldName: fieldName,
                localValue: localValue,
                remoteValue: remoteValue,
                localServerTs: localServerTs,
                remoteServerTs: remoteServerTs,
                localDeviceId: localDeviceId,
                localUserId: localUserId,
                remoteDeviceId: remoteDeviceId,
                remoteUserId: remoteUserId,
                createdAt: createdAt,
                status: status,
                resolution: resolution,
                resolvedValue: resolvedValue,
                resolvedAt: resolvedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required EntityType entityType,
                required String entityId,
                required String fieldName,
                required String localValue,
                required String remoteValue,
                Value<DateTime?> localServerTs = const Value.absent(),
                required DateTime remoteServerTs,
                required String localDeviceId,
                required String localUserId,
                required String remoteDeviceId,
                required String remoteUserId,
                required DateTime createdAt,
                Value<ReviewStatus> status = const Value.absent(),
                Value<ReviewResolution?> resolution = const Value.absent(),
                Value<String?> resolvedValue = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManualReviewItemsCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                fieldName: fieldName,
                localValue: localValue,
                remoteValue: remoteValue,
                localServerTs: localServerTs,
                remoteServerTs: remoteServerTs,
                localDeviceId: localDeviceId,
                localUserId: localUserId,
                remoteDeviceId: remoteDeviceId,
                remoteUserId: remoteUserId,
                createdAt: createdAt,
                status: status,
                resolution: resolution,
                resolvedValue: resolvedValue,
                resolvedAt: resolvedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ManualReviewItemsTable, ManualReviewItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ManualReviewItemsTable,
                    ManualReviewItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ManualReviewItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManualReviewItemsTable,
      ManualReviewItem,
      $$ManualReviewItemsTableFilterComposer,
      $$ManualReviewItemsTableOrderingComposer,
      $$ManualReviewItemsTableAnnotationComposer,
      $$ManualReviewItemsTableCreateCompanionBuilder,
      $$ManualReviewItemsTableUpdateCompanionBuilder,
      (
        ManualReviewItem,
        BaseReferences<
          _$AppDatabase,
          $ManualReviewItemsTable,
          ManualReviewItem
        >,
      ),
      ManualReviewItem,
      PrefetchHooks Function()
    >;
typedef $$MediaAssetsTableCreateCompanionBuilder =
    MediaAssetsCompanion Function({
      required String id,
      required String recordId,
      required String fieldName,
      required String localPath,
      Value<String> mimeType,
      required int byteSize,
      Value<MediaStatus> status,
      Value<int> attemptCount,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<String?> serverMediaId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$MediaAssetsTableUpdateCompanionBuilder =
    MediaAssetsCompanion Function({
      Value<String> id,
      Value<String> recordId,
      Value<String> fieldName,
      Value<String> localPath,
      Value<String> mimeType,
      Value<int> byteSize,
      Value<MediaStatus> status,
      Value<int> attemptCount,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<String?> serverMediaId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$MediaAssetsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaAssetsTable, MediaAsset> {
  $$MediaAssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FieldRecordsTable _recordIdTable(_$AppDatabase db) =>
      db.fieldRecords.createAlias('media_assets__record_id__field_records__id');

  $$FieldRecordsTableProcessedTableManager get recordId {
    final $_column = $_itemColumn<String>('record_id')!;

    final manager = $$FieldRecordsTableTableManager(
      $_db,
      $_db.fieldRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableFilterComposer({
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

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaStatus, MediaStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FieldRecordsTableFilterComposer get recordId {
    final $$FieldRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.fieldRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldRecordsTableFilterComposer(
            $db: $db,
            $table: $db.fieldRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FieldRecordsTableOrderingComposer get recordId {
    final $$FieldRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.fieldRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.fieldRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$FieldRecordsTableAnnotationComposer get recordId {
    final $$FieldRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.fieldRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FieldRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.fieldRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaAssetsTable,
          MediaAsset,
          $$MediaAssetsTableFilterComposer,
          $$MediaAssetsTableOrderingComposer,
          $$MediaAssetsTableAnnotationComposer,
          $$MediaAssetsTableCreateCompanionBuilder,
          $$MediaAssetsTableUpdateCompanionBuilder,
          (MediaAsset, $$MediaAssetsTableReferences),
          MediaAsset,
          PrefetchHooks Function({bool recordId})
        > {
  $$MediaAssetsTableTableManager(_$AppDatabase db, $MediaAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<MediaStatus> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> serverMediaId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion(
                id: id,
                recordId: recordId,
                fieldName: fieldName,
                localPath: localPath,
                mimeType: mimeType,
                byteSize: byteSize,
                status: status,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                serverMediaId: serverMediaId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recordId,
                required String fieldName,
                required String localPath,
                Value<String> mimeType = const Value.absent(),
                required int byteSize,
                Value<MediaStatus> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> serverMediaId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion.insert(
                id: id,
                recordId: recordId,
                fieldName: fieldName,
                localPath: localPath,
                mimeType: mimeType,
                byteSize: byteSize,
                status: status,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                serverMediaId: serverMediaId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaAssetsTable, MediaAsset>(table),
                  $$MediaAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordId = false}) {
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
                    if (recordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recordId,
                        referencedTable: $$MediaAssetsTableReferences
                            ._recordIdTable(db),
                        referencedColumn: $$MediaAssetsTableReferences
                            ._recordIdTable(db)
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

typedef $$MediaAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaAssetsTable,
      MediaAsset,
      $$MediaAssetsTableFilterComposer,
      $$MediaAssetsTableOrderingComposer,
      $$MediaAssetsTableAnnotationComposer,
      $$MediaAssetsTableCreateCompanionBuilder,
      $$MediaAssetsTableUpdateCompanionBuilder,
      (MediaAsset, $$MediaAssetsTableReferences),
      MediaAsset,
      PrefetchHooks Function({bool recordId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$FieldFormsTableTableManager get fieldForms =>
      $$FieldFormsTableTableManager(_db, _db.fieldForms);
  $$FieldRecordsTableTableManager get fieldRecords =>
      $$FieldRecordsTableTableManager(_db, _db.fieldRecords);
  $$OutboxOpsTableTableManager get outboxOps =>
      $$OutboxOpsTableTableManager(_db, _db.outboxOps);
  $$ConflictHistoriesTableTableManager get conflictHistories =>
      $$ConflictHistoriesTableTableManager(_db, _db.conflictHistories);
  $$ManualReviewItemsTableTableManager get manualReviewItems =>
      $$ManualReviewItemsTableTableManager(_db, _db.manualReviewItems);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db, _db.mediaAssets);
}
