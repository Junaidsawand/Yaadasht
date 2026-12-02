// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('older_adult'),
  );
  static const VerificationMeta _ageBracketMeta = const VerificationMeta(
    'ageBracket',
  );
  @override
  late final GeneratedColumn<String> ageBracket = GeneratedColumn<String>(
    'age_bracket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredLocaleMeta = const VerificationMeta(
    'preferredLocale',
  );
  @override
  late final GeneratedColumn<String> preferredLocale = GeneratedColumn<String>(
    'preferred_locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _largeTextEnabledMeta = const VerificationMeta(
    'largeTextEnabled',
  );
  @override
  late final GeneratedColumn<bool> largeTextEnabled = GeneratedColumn<bool>(
    'large_text_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("large_text_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    role,
    ageBracket,
    preferredLocale,
    largeTextEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('age_bracket')) {
      context.handle(
        _ageBracketMeta,
        ageBracket.isAcceptableOrUnknown(data['age_bracket']!, _ageBracketMeta),
      );
    }
    if (data.containsKey('preferred_locale')) {
      context.handle(
        _preferredLocaleMeta,
        preferredLocale.isAcceptableOrUnknown(
          data['preferred_locale']!,
          _preferredLocaleMeta,
        ),
      );
    }
    if (data.containsKey('large_text_enabled')) {
      context.handle(
        _largeTextEnabledMeta,
        largeTextEnabled.isAcceptableOrUnknown(
          data['large_text_enabled']!,
          _largeTextEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      displayName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}display_name'],
          )!,
      role:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}role'],
          )!,
      ageBracket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_bracket'],
      ),
      preferredLocale:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}preferred_locale'],
          )!,
      largeTextEnabled:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}large_text_enabled'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileRecord extends DataClass
    implements Insertable<UserProfileRecord> {
  final String id;
  final String displayName;
  final String role;
  final String? ageBracket;
  final String preferredLocale;
  final bool largeTextEnabled;
  final int createdAt;
  final int updatedAt;
  const UserProfileRecord({
    required this.id,
    required this.displayName,
    required this.role,
    this.ageBracket,
    required this.preferredLocale,
    required this.largeTextEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || ageBracket != null) {
      map['age_bracket'] = Variable<String>(ageBracket);
    }
    map['preferred_locale'] = Variable<String>(preferredLocale);
    map['large_text_enabled'] = Variable<bool>(largeTextEnabled);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      role: Value(role),
      ageBracket:
          ageBracket == null && nullToAbsent
              ? const Value.absent()
              : Value(ageBracket),
      preferredLocale: Value(preferredLocale),
      largeTextEnabled: Value(largeTextEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfileRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRecord(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      ageBracket: serializer.fromJson<String?>(json['ageBracket']),
      preferredLocale: serializer.fromJson<String>(json['preferredLocale']),
      largeTextEnabled: serializer.fromJson<bool>(json['largeTextEnabled']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'ageBracket': serializer.toJson<String?>(ageBracket),
      'preferredLocale': serializer.toJson<String>(preferredLocale),
      'largeTextEnabled': serializer.toJson<bool>(largeTextEnabled),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserProfileRecord copyWith({
    String? id,
    String? displayName,
    String? role,
    Value<String?> ageBracket = const Value.absent(),
    String? preferredLocale,
    bool? largeTextEnabled,
    int? createdAt,
    int? updatedAt,
  }) => UserProfileRecord(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    ageBracket: ageBracket.present ? ageBracket.value : this.ageBracket,
    preferredLocale: preferredLocale ?? this.preferredLocale,
    largeTextEnabled: largeTextEnabled ?? this.largeTextEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfileRecord copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRecord(
      id: data.id.present ? data.id.value : this.id,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      ageBracket:
          data.ageBracket.present ? data.ageBracket.value : this.ageBracket,
      preferredLocale:
          data.preferredLocale.present
              ? data.preferredLocale.value
              : this.preferredLocale,
      largeTextEnabled:
          data.largeTextEnabled.present
              ? data.largeTextEnabled.value
              : this.largeTextEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRecord(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('ageBracket: $ageBracket, ')
          ..write('preferredLocale: $preferredLocale, ')
          ..write('largeTextEnabled: $largeTextEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    role,
    ageBracket,
    preferredLocale,
    largeTextEnabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRecord &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.ageBracket == this.ageBracket &&
          other.preferredLocale == this.preferredLocale &&
          other.largeTextEnabled == this.largeTextEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRecord> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> role;
  final Value<String?> ageBracket;
  final Value<String> preferredLocale;
  final Value<bool> largeTextEnabled;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.ageBracket = const Value.absent(),
    this.preferredLocale = const Value.absent(),
    this.largeTextEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String id,
    required String displayName,
    this.role = const Value.absent(),
    this.ageBracket = const Value.absent(),
    this.preferredLocale = const Value.absent(),
    this.largeTextEnabled = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfileRecord> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<String>? ageBracket,
    Expression<String>? preferredLocale,
    Expression<bool>? largeTextEnabled,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (ageBracket != null) 'age_bracket': ageBracket,
      if (preferredLocale != null) 'preferred_locale': preferredLocale,
      if (largeTextEnabled != null) 'large_text_enabled': largeTextEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? role,
    Value<String?>? ageBracket,
    Value<String>? preferredLocale,
    Value<bool>? largeTextEnabled,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      ageBracket: ageBracket ?? this.ageBracket,
      preferredLocale: preferredLocale ?? this.preferredLocale,
      largeTextEnabled: largeTextEnabled ?? this.largeTextEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (ageBracket.present) {
      map['age_bracket'] = Variable<String>(ageBracket.value);
    }
    if (preferredLocale.present) {
      map['preferred_locale'] = Variable<String>(preferredLocale.value);
    }
    if (largeTextEnabled.present) {
      map['large_text_enabled'] = Variable<bool>(largeTextEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('ageBracket: $ageBracket, ')
          ..write('preferredLocale: $preferredLocale, ')
          ..write('largeTextEnabled: $largeTextEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssessmentTypesTable extends AssessmentTypes
    with TableInfo<$AssessmentTypesTable, AssessmentTypeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssessmentTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainCodeMeta = const VerificationMeta(
    'domainCode',
  );
  @override
  late final GeneratedColumn<String> domainCode = GeneratedColumn<String>(
    'domain_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _defaultTrialCountMeta = const VerificationMeta(
    'defaultTrialCount',
  );
  @override
  late final GeneratedColumn<int> defaultTrialCount = GeneratedColumn<int>(
    'default_trial_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    domainCode,
    version,
    defaultTrialCount,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assessment_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssessmentTypeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('domain_code')) {
      context.handle(
        _domainCodeMeta,
        domainCode.isAcceptableOrUnknown(data['domain_code']!, _domainCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_domainCodeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('default_trial_count')) {
      context.handle(
        _defaultTrialCountMeta,
        defaultTrialCount.isAcceptableOrUnknown(
          data['default_trial_count']!,
          _defaultTrialCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultTrialCountMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssessmentTypeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssessmentTypeRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      domainCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}domain_code'],
          )!,
      version:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}version'],
          )!,
      defaultTrialCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}default_trial_count'],
          )!,
      isActive:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $AssessmentTypesTable createAlias(String alias) {
    return $AssessmentTypesTable(attachedDatabase, alias);
  }
}

class AssessmentTypeRecord extends DataClass
    implements Insertable<AssessmentTypeRecord> {
  final String id;
  final String domainCode;
  final int version;
  final int defaultTrialCount;
  final bool isActive;
  final int createdAt;
  const AssessmentTypeRecord({
    required this.id,
    required this.domainCode,
    required this.version,
    required this.defaultTrialCount,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['domain_code'] = Variable<String>(domainCode);
    map['version'] = Variable<int>(version);
    map['default_trial_count'] = Variable<int>(defaultTrialCount);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AssessmentTypesCompanion toCompanion(bool nullToAbsent) {
    return AssessmentTypesCompanion(
      id: Value(id),
      domainCode: Value(domainCode),
      version: Value(version),
      defaultTrialCount: Value(defaultTrialCount),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory AssessmentTypeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssessmentTypeRecord(
      id: serializer.fromJson<String>(json['id']),
      domainCode: serializer.fromJson<String>(json['domainCode']),
      version: serializer.fromJson<int>(json['version']),
      defaultTrialCount: serializer.fromJson<int>(json['defaultTrialCount']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'domainCode': serializer.toJson<String>(domainCode),
      'version': serializer.toJson<int>(version),
      'defaultTrialCount': serializer.toJson<int>(defaultTrialCount),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AssessmentTypeRecord copyWith({
    String? id,
    String? domainCode,
    int? version,
    int? defaultTrialCount,
    bool? isActive,
    int? createdAt,
  }) => AssessmentTypeRecord(
    id: id ?? this.id,
    domainCode: domainCode ?? this.domainCode,
    version: version ?? this.version,
    defaultTrialCount: defaultTrialCount ?? this.defaultTrialCount,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  AssessmentTypeRecord copyWithCompanion(AssessmentTypesCompanion data) {
    return AssessmentTypeRecord(
      id: data.id.present ? data.id.value : this.id,
      domainCode:
          data.domainCode.present ? data.domainCode.value : this.domainCode,
      version: data.version.present ? data.version.value : this.version,
      defaultTrialCount:
          data.defaultTrialCount.present
              ? data.defaultTrialCount.value
              : this.defaultTrialCount,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentTypeRecord(')
          ..write('id: $id, ')
          ..write('domainCode: $domainCode, ')
          ..write('version: $version, ')
          ..write('defaultTrialCount: $defaultTrialCount, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    domainCode,
    version,
    defaultTrialCount,
    isActive,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssessmentTypeRecord &&
          other.id == this.id &&
          other.domainCode == this.domainCode &&
          other.version == this.version &&
          other.defaultTrialCount == this.defaultTrialCount &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class AssessmentTypesCompanion extends UpdateCompanion<AssessmentTypeRecord> {
  final Value<String> id;
  final Value<String> domainCode;
  final Value<int> version;
  final Value<int> defaultTrialCount;
  final Value<bool> isActive;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AssessmentTypesCompanion({
    this.id = const Value.absent(),
    this.domainCode = const Value.absent(),
    this.version = const Value.absent(),
    this.defaultTrialCount = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssessmentTypesCompanion.insert({
    required String id,
    required String domainCode,
    this.version = const Value.absent(),
    required int defaultTrialCount,
    this.isActive = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       domainCode = Value(domainCode),
       defaultTrialCount = Value(defaultTrialCount),
       createdAt = Value(createdAt);
  static Insertable<AssessmentTypeRecord> custom({
    Expression<String>? id,
    Expression<String>? domainCode,
    Expression<int>? version,
    Expression<int>? defaultTrialCount,
    Expression<bool>? isActive,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (domainCode != null) 'domain_code': domainCode,
      if (version != null) 'version': version,
      if (defaultTrialCount != null) 'default_trial_count': defaultTrialCount,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssessmentTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? domainCode,
    Value<int>? version,
    Value<int>? defaultTrialCount,
    Value<bool>? isActive,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AssessmentTypesCompanion(
      id: id ?? this.id,
      domainCode: domainCode ?? this.domainCode,
      version: version ?? this.version,
      defaultTrialCount: defaultTrialCount ?? this.defaultTrialCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (domainCode.present) {
      map['domain_code'] = Variable<String>(domainCode.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (defaultTrialCount.present) {
      map['default_trial_count'] = Variable<int>(defaultTrialCount.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentTypesCompanion(')
          ..write('id: $id, ')
          ..write('domainCode: $domainCode, ')
          ..write('version: $version, ')
          ..write('defaultTrialCount: $defaultTrialCount, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssessmentSessionsTable extends AssessmentSessions
    with TableInfo<$AssessmentSessionsTable, AssessmentSessionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssessmentSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _assessmentTypeIdMeta = const VerificationMeta(
    'assessmentTypeId',
  );
  @override
  late final GeneratedColumn<String> assessmentTypeId = GeneratedColumn<String>(
    'assessment_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assessment_types (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _activityCodeMeta = const VerificationMeta(
    'activityCode',
  );
  @override
  late final GeneratedColumn<String> activityCode = GeneratedColumn<String>(
    'activity_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _activityVersionMeta = const VerificationMeta(
    'activityVersion',
  );
  @override
  late final GeneratedColumn<int> activityVersion = GeneratedColumn<int>(
    'activity_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _trialSeedMeta = const VerificationMeta(
    'trialSeed',
  );
  @override
  late final GeneratedColumn<int> trialSeed = GeneratedColumn<int>(
    'trial_seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sessionPlanJsonMeta = const VerificationMeta(
    'sessionPlanJson',
  );
  @override
  late final GeneratedColumn<String> sessionPlanJson = GeneratedColumn<String>(
    'session_plan_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeElapsedMsMeta = const VerificationMeta(
    'activeElapsedMs',
  );
  @override
  late final GeneratedColumn<int> activeElapsedMs = GeneratedColumn<int>(
    'active_elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _localeUsedMeta = const VerificationMeta(
    'localeUsed',
  );
  @override
  late final GeneratedColumn<String> localeUsed = GeneratedColumn<String>(
    'locale_used',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assistedByCaregiverMeta =
      const VerificationMeta('assistedByCaregiver');
  @override
  late final GeneratedColumn<bool> assistedByCaregiver = GeneratedColumn<bool>(
    'assisted_by_caregiver',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("assisted_by_caregiver" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('in_progress'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalDurationMsMeta = const VerificationMeta(
    'totalDurationMs',
  );
  @override
  late final GeneratedColumn<int> totalDurationMs = GeneratedColumn<int>(
    'total_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    assessmentTypeId,
    activityCode,
    activityVersion,
    trialSeed,
    sessionPlanJson,
    activeElapsedMs,
    localeUsed,
    assistedByCaregiver,
    status,
    startedAt,
    completedAt,
    totalDurationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assessment_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssessmentSessionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('assessment_type_id')) {
      context.handle(
        _assessmentTypeIdMeta,
        assessmentTypeId.isAcceptableOrUnknown(
          data['assessment_type_id']!,
          _assessmentTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assessmentTypeIdMeta);
    }
    if (data.containsKey('activity_code')) {
      context.handle(
        _activityCodeMeta,
        activityCode.isAcceptableOrUnknown(
          data['activity_code']!,
          _activityCodeMeta,
        ),
      );
    }
    if (data.containsKey('activity_version')) {
      context.handle(
        _activityVersionMeta,
        activityVersion.isAcceptableOrUnknown(
          data['activity_version']!,
          _activityVersionMeta,
        ),
      );
    }
    if (data.containsKey('trial_seed')) {
      context.handle(
        _trialSeedMeta,
        trialSeed.isAcceptableOrUnknown(data['trial_seed']!, _trialSeedMeta),
      );
    }
    if (data.containsKey('session_plan_json')) {
      context.handle(
        _sessionPlanJsonMeta,
        sessionPlanJson.isAcceptableOrUnknown(
          data['session_plan_json']!,
          _sessionPlanJsonMeta,
        ),
      );
    }
    if (data.containsKey('active_elapsed_ms')) {
      context.handle(
        _activeElapsedMsMeta,
        activeElapsedMs.isAcceptableOrUnknown(
          data['active_elapsed_ms']!,
          _activeElapsedMsMeta,
        ),
      );
    }
    if (data.containsKey('locale_used')) {
      context.handle(
        _localeUsedMeta,
        localeUsed.isAcceptableOrUnknown(data['locale_used']!, _localeUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_localeUsedMeta);
    }
    if (data.containsKey('assisted_by_caregiver')) {
      context.handle(
        _assistedByCaregiverMeta,
        assistedByCaregiver.isAcceptableOrUnknown(
          data['assisted_by_caregiver']!,
          _assistedByCaregiverMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('total_duration_ms')) {
      context.handle(
        _totalDurationMsMeta,
        totalDurationMs.isAcceptableOrUnknown(
          data['total_duration_ms']!,
          _totalDurationMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssessmentSessionRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssessmentSessionRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      profileId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}profile_id'],
          )!,
      assessmentTypeId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}assessment_type_id'],
          )!,
      activityCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}activity_code'],
          )!,
      activityVersion:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}activity_version'],
          )!,
      trialSeed:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}trial_seed'],
          )!,
      sessionPlanJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_plan_json'],
      ),
      activeElapsedMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}active_elapsed_ms'],
          )!,
      localeUsed:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}locale_used'],
          )!,
      assistedByCaregiver:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}assisted_by_caregiver'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      startedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}started_at'],
          )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      totalDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_duration_ms'],
      ),
    );
  }

  @override
  $AssessmentSessionsTable createAlias(String alias) {
    return $AssessmentSessionsTable(attachedDatabase, alias);
  }
}

class AssessmentSessionRecord extends DataClass
    implements Insertable<AssessmentSessionRecord> {
  final String id;
  final String profileId;
  final String assessmentTypeId;
  final String activityCode;
  final int activityVersion;
  final int trialSeed;
  final String? sessionPlanJson;
  final int activeElapsedMs;
  final String localeUsed;
  final bool assistedByCaregiver;
  final String status;
  final int startedAt;
  final int? completedAt;
  final int? totalDurationMs;
  const AssessmentSessionRecord({
    required this.id,
    required this.profileId,
    required this.assessmentTypeId,
    required this.activityCode,
    required this.activityVersion,
    required this.trialSeed,
    this.sessionPlanJson,
    required this.activeElapsedMs,
    required this.localeUsed,
    required this.assistedByCaregiver,
    required this.status,
    required this.startedAt,
    this.completedAt,
    this.totalDurationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['assessment_type_id'] = Variable<String>(assessmentTypeId);
    map['activity_code'] = Variable<String>(activityCode);
    map['activity_version'] = Variable<int>(activityVersion);
    map['trial_seed'] = Variable<int>(trialSeed);
    if (!nullToAbsent || sessionPlanJson != null) {
      map['session_plan_json'] = Variable<String>(sessionPlanJson);
    }
    map['active_elapsed_ms'] = Variable<int>(activeElapsedMs);
    map['locale_used'] = Variable<String>(localeUsed);
    map['assisted_by_caregiver'] = Variable<bool>(assistedByCaregiver);
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || totalDurationMs != null) {
      map['total_duration_ms'] = Variable<int>(totalDurationMs);
    }
    return map;
  }

  AssessmentSessionsCompanion toCompanion(bool nullToAbsent) {
    return AssessmentSessionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      assessmentTypeId: Value(assessmentTypeId),
      activityCode: Value(activityCode),
      activityVersion: Value(activityVersion),
      trialSeed: Value(trialSeed),
      sessionPlanJson:
          sessionPlanJson == null && nullToAbsent
              ? const Value.absent()
              : Value(sessionPlanJson),
      activeElapsedMs: Value(activeElapsedMs),
      localeUsed: Value(localeUsed),
      assistedByCaregiver: Value(assistedByCaregiver),
      status: Value(status),
      startedAt: Value(startedAt),
      completedAt:
          completedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(completedAt),
      totalDurationMs:
          totalDurationMs == null && nullToAbsent
              ? const Value.absent()
              : Value(totalDurationMs),
    );
  }

  factory AssessmentSessionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssessmentSessionRecord(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      assessmentTypeId: serializer.fromJson<String>(json['assessmentTypeId']),
      activityCode: serializer.fromJson<String>(json['activityCode']),
      activityVersion: serializer.fromJson<int>(json['activityVersion']),
      trialSeed: serializer.fromJson<int>(json['trialSeed']),
      sessionPlanJson: serializer.fromJson<String?>(json['sessionPlanJson']),
      activeElapsedMs: serializer.fromJson<int>(json['activeElapsedMs']),
      localeUsed: serializer.fromJson<String>(json['localeUsed']),
      assistedByCaregiver: serializer.fromJson<bool>(
        json['assistedByCaregiver'],
      ),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      totalDurationMs: serializer.fromJson<int?>(json['totalDurationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'assessmentTypeId': serializer.toJson<String>(assessmentTypeId),
      'activityCode': serializer.toJson<String>(activityCode),
      'activityVersion': serializer.toJson<int>(activityVersion),
      'trialSeed': serializer.toJson<int>(trialSeed),
      'sessionPlanJson': serializer.toJson<String?>(sessionPlanJson),
      'activeElapsedMs': serializer.toJson<int>(activeElapsedMs),
      'localeUsed': serializer.toJson<String>(localeUsed),
      'assistedByCaregiver': serializer.toJson<bool>(assistedByCaregiver),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<int>(startedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'totalDurationMs': serializer.toJson<int?>(totalDurationMs),
    };
  }

  AssessmentSessionRecord copyWith({
    String? id,
    String? profileId,
    String? assessmentTypeId,
    String? activityCode,
    int? activityVersion,
    int? trialSeed,
    Value<String?> sessionPlanJson = const Value.absent(),
    int? activeElapsedMs,
    String? localeUsed,
    bool? assistedByCaregiver,
    String? status,
    int? startedAt,
    Value<int?> completedAt = const Value.absent(),
    Value<int?> totalDurationMs = const Value.absent(),
  }) => AssessmentSessionRecord(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    assessmentTypeId: assessmentTypeId ?? this.assessmentTypeId,
    activityCode: activityCode ?? this.activityCode,
    activityVersion: activityVersion ?? this.activityVersion,
    trialSeed: trialSeed ?? this.trialSeed,
    sessionPlanJson:
        sessionPlanJson.present ? sessionPlanJson.value : this.sessionPlanJson,
    activeElapsedMs: activeElapsedMs ?? this.activeElapsedMs,
    localeUsed: localeUsed ?? this.localeUsed,
    assistedByCaregiver: assistedByCaregiver ?? this.assistedByCaregiver,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    totalDurationMs:
        totalDurationMs.present ? totalDurationMs.value : this.totalDurationMs,
  );
  AssessmentSessionRecord copyWithCompanion(AssessmentSessionsCompanion data) {
    return AssessmentSessionRecord(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      assessmentTypeId:
          data.assessmentTypeId.present
              ? data.assessmentTypeId.value
              : this.assessmentTypeId,
      activityCode:
          data.activityCode.present
              ? data.activityCode.value
              : this.activityCode,
      activityVersion:
          data.activityVersion.present
              ? data.activityVersion.value
              : this.activityVersion,
      trialSeed: data.trialSeed.present ? data.trialSeed.value : this.trialSeed,
      sessionPlanJson:
          data.sessionPlanJson.present
              ? data.sessionPlanJson.value
              : this.sessionPlanJson,
      activeElapsedMs:
          data.activeElapsedMs.present
              ? data.activeElapsedMs.value
              : this.activeElapsedMs,
      localeUsed:
          data.localeUsed.present ? data.localeUsed.value : this.localeUsed,
      assistedByCaregiver:
          data.assistedByCaregiver.present
              ? data.assistedByCaregiver.value
              : this.assistedByCaregiver,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      totalDurationMs:
          data.totalDurationMs.present
              ? data.totalDurationMs.value
              : this.totalDurationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentSessionRecord(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('assessmentTypeId: $assessmentTypeId, ')
          ..write('activityCode: $activityCode, ')
          ..write('activityVersion: $activityVersion, ')
          ..write('trialSeed: $trialSeed, ')
          ..write('sessionPlanJson: $sessionPlanJson, ')
          ..write('activeElapsedMs: $activeElapsedMs, ')
          ..write('localeUsed: $localeUsed, ')
          ..write('assistedByCaregiver: $assistedByCaregiver, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('totalDurationMs: $totalDurationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    assessmentTypeId,
    activityCode,
    activityVersion,
    trialSeed,
    sessionPlanJson,
    activeElapsedMs,
    localeUsed,
    assistedByCaregiver,
    status,
    startedAt,
    completedAt,
    totalDurationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssessmentSessionRecord &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.assessmentTypeId == this.assessmentTypeId &&
          other.activityCode == this.activityCode &&
          other.activityVersion == this.activityVersion &&
          other.trialSeed == this.trialSeed &&
          other.sessionPlanJson == this.sessionPlanJson &&
          other.activeElapsedMs == this.activeElapsedMs &&
          other.localeUsed == this.localeUsed &&
          other.assistedByCaregiver == this.assistedByCaregiver &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.totalDurationMs == this.totalDurationMs);
}

class AssessmentSessionsCompanion
    extends UpdateCompanion<AssessmentSessionRecord> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> assessmentTypeId;
  final Value<String> activityCode;
  final Value<int> activityVersion;
  final Value<int> trialSeed;
  final Value<String?> sessionPlanJson;
  final Value<int> activeElapsedMs;
  final Value<String> localeUsed;
  final Value<bool> assistedByCaregiver;
  final Value<String> status;
  final Value<int> startedAt;
  final Value<int?> completedAt;
  final Value<int?> totalDurationMs;
  final Value<int> rowid;
  const AssessmentSessionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.assessmentTypeId = const Value.absent(),
    this.activityCode = const Value.absent(),
    this.activityVersion = const Value.absent(),
    this.trialSeed = const Value.absent(),
    this.sessionPlanJson = const Value.absent(),
    this.activeElapsedMs = const Value.absent(),
    this.localeUsed = const Value.absent(),
    this.assistedByCaregiver = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.totalDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssessmentSessionsCompanion.insert({
    required String id,
    required String profileId,
    required String assessmentTypeId,
    this.activityCode = const Value.absent(),
    this.activityVersion = const Value.absent(),
    this.trialSeed = const Value.absent(),
    this.sessionPlanJson = const Value.absent(),
    this.activeElapsedMs = const Value.absent(),
    required String localeUsed,
    this.assistedByCaregiver = const Value.absent(),
    this.status = const Value.absent(),
    required int startedAt,
    this.completedAt = const Value.absent(),
    this.totalDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       assessmentTypeId = Value(assessmentTypeId),
       localeUsed = Value(localeUsed),
       startedAt = Value(startedAt);
  static Insertable<AssessmentSessionRecord> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? assessmentTypeId,
    Expression<String>? activityCode,
    Expression<int>? activityVersion,
    Expression<int>? trialSeed,
    Expression<String>? sessionPlanJson,
    Expression<int>? activeElapsedMs,
    Expression<String>? localeUsed,
    Expression<bool>? assistedByCaregiver,
    Expression<String>? status,
    Expression<int>? startedAt,
    Expression<int>? completedAt,
    Expression<int>? totalDurationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (assessmentTypeId != null) 'assessment_type_id': assessmentTypeId,
      if (activityCode != null) 'activity_code': activityCode,
      if (activityVersion != null) 'activity_version': activityVersion,
      if (trialSeed != null) 'trial_seed': trialSeed,
      if (sessionPlanJson != null) 'session_plan_json': sessionPlanJson,
      if (activeElapsedMs != null) 'active_elapsed_ms': activeElapsedMs,
      if (localeUsed != null) 'locale_used': localeUsed,
      if (assistedByCaregiver != null)
        'assisted_by_caregiver': assistedByCaregiver,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (totalDurationMs != null) 'total_duration_ms': totalDurationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssessmentSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? assessmentTypeId,
    Value<String>? activityCode,
    Value<int>? activityVersion,
    Value<int>? trialSeed,
    Value<String?>? sessionPlanJson,
    Value<int>? activeElapsedMs,
    Value<String>? localeUsed,
    Value<bool>? assistedByCaregiver,
    Value<String>? status,
    Value<int>? startedAt,
    Value<int?>? completedAt,
    Value<int?>? totalDurationMs,
    Value<int>? rowid,
  }) {
    return AssessmentSessionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      assessmentTypeId: assessmentTypeId ?? this.assessmentTypeId,
      activityCode: activityCode ?? this.activityCode,
      activityVersion: activityVersion ?? this.activityVersion,
      trialSeed: trialSeed ?? this.trialSeed,
      sessionPlanJson: sessionPlanJson ?? this.sessionPlanJson,
      activeElapsedMs: activeElapsedMs ?? this.activeElapsedMs,
      localeUsed: localeUsed ?? this.localeUsed,
      assistedByCaregiver: assistedByCaregiver ?? this.assistedByCaregiver,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      totalDurationMs: totalDurationMs ?? this.totalDurationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (assessmentTypeId.present) {
      map['assessment_type_id'] = Variable<String>(assessmentTypeId.value);
    }
    if (activityCode.present) {
      map['activity_code'] = Variable<String>(activityCode.value);
    }
    if (activityVersion.present) {
      map['activity_version'] = Variable<int>(activityVersion.value);
    }
    if (trialSeed.present) {
      map['trial_seed'] = Variable<int>(trialSeed.value);
    }
    if (sessionPlanJson.present) {
      map['session_plan_json'] = Variable<String>(sessionPlanJson.value);
    }
    if (activeElapsedMs.present) {
      map['active_elapsed_ms'] = Variable<int>(activeElapsedMs.value);
    }
    if (localeUsed.present) {
      map['locale_used'] = Variable<String>(localeUsed.value);
    }
    if (assistedByCaregiver.present) {
      map['assisted_by_caregiver'] = Variable<bool>(assistedByCaregiver.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (totalDurationMs.present) {
      map['total_duration_ms'] = Variable<int>(totalDurationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentSessionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('assessmentTypeId: $assessmentTypeId, ')
          ..write('activityCode: $activityCode, ')
          ..write('activityVersion: $activityVersion, ')
          ..write('trialSeed: $trialSeed, ')
          ..write('sessionPlanJson: $sessionPlanJson, ')
          ..write('activeElapsedMs: $activeElapsedMs, ')
          ..write('localeUsed: $localeUsed, ')
          ..write('assistedByCaregiver: $assistedByCaregiver, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('totalDurationMs: $totalDurationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssessmentResponsesTable extends AssessmentResponses
    with TableInfo<$AssessmentResponsesTable, AssessmentResponseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssessmentResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assessment_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trialKeyMeta = const VerificationMeta(
    'trialKey',
  );
  @override
  late final GeneratedColumn<String> trialKey = GeneratedColumn<String>(
    'trial_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceOrderMeta = const VerificationMeta(
    'sequenceOrder',
  );
  @override
  late final GeneratedColumn<int> sequenceOrder = GeneratedColumn<int>(
    'sequence_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptNumberMeta = const VerificationMeta(
    'attemptNumber',
  );
  @override
  late final GeneratedColumn<int> attemptNumber = GeneratedColumn<int>(
    'attempt_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isMissedMeta = const VerificationMeta(
    'isMissed',
  );
  @override
  late final GeneratedColumn<bool> isMissed = GeneratedColumn<bool>(
    'is_missed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_missed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _responseTimeMsMeta = const VerificationMeta(
    'responseTimeMs',
  );
  @override
  late final GeneratedColumn<int> responseTimeMs = GeneratedColumn<int>(
    'response_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responsePayloadJsonMeta =
      const VerificationMeta('responsePayloadJson');
  @override
  late final GeneratedColumn<String> responsePayloadJson =
      GeneratedColumn<String>(
        'response_payload_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _respondedAtMeta = const VerificationMeta(
    'respondedAt',
  );
  @override
  late final GeneratedColumn<int> respondedAt = GeneratedColumn<int>(
    'responded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    trialKey,
    sequenceOrder,
    attemptNumber,
    isCorrect,
    isMissed,
    responseTimeMs,
    responsePayloadJson,
    respondedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assessment_responses';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssessmentResponseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('trial_key')) {
      context.handle(
        _trialKeyMeta,
        trialKey.isAcceptableOrUnknown(data['trial_key']!, _trialKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_trialKeyMeta);
    }
    if (data.containsKey('sequence_order')) {
      context.handle(
        _sequenceOrderMeta,
        sequenceOrder.isAcceptableOrUnknown(
          data['sequence_order']!,
          _sequenceOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sequenceOrderMeta);
    }
    if (data.containsKey('attempt_number')) {
      context.handle(
        _attemptNumberMeta,
        attemptNumber.isAcceptableOrUnknown(
          data['attempt_number']!,
          _attemptNumberMeta,
        ),
      );
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('is_missed')) {
      context.handle(
        _isMissedMeta,
        isMissed.isAcceptableOrUnknown(data['is_missed']!, _isMissedMeta),
      );
    }
    if (data.containsKey('response_time_ms')) {
      context.handle(
        _responseTimeMsMeta,
        responseTimeMs.isAcceptableOrUnknown(
          data['response_time_ms']!,
          _responseTimeMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseTimeMsMeta);
    }
    if (data.containsKey('response_payload_json')) {
      context.handle(
        _responsePayloadJsonMeta,
        responsePayloadJson.isAcceptableOrUnknown(
          data['response_payload_json']!,
          _responsePayloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('responded_at')) {
      context.handle(
        _respondedAtMeta,
        respondedAt.isAcceptableOrUnknown(
          data['responded_at']!,
          _respondedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_respondedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssessmentResponseRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssessmentResponseRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      sessionId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}session_id'],
          )!,
      trialKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}trial_key'],
          )!,
      sequenceOrder:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sequence_order'],
          )!,
      attemptNumber:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}attempt_number'],
          )!,
      isCorrect:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_correct'],
          )!,
      isMissed:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_missed'],
          )!,
      responseTimeMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}response_time_ms'],
          )!,
      responsePayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_payload_json'],
      ),
      respondedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}responded_at'],
          )!,
    );
  }

  @override
  $AssessmentResponsesTable createAlias(String alias) {
    return $AssessmentResponsesTable(attachedDatabase, alias);
  }
}

class AssessmentResponseRecord extends DataClass
    implements Insertable<AssessmentResponseRecord> {
  final String id;
  final String sessionId;
  final String trialKey;
  final int sequenceOrder;
  final int attemptNumber;
  final bool isCorrect;
  final bool isMissed;
  final int responseTimeMs;
  final String? responsePayloadJson;
  final int respondedAt;
  const AssessmentResponseRecord({
    required this.id,
    required this.sessionId,
    required this.trialKey,
    required this.sequenceOrder,
    required this.attemptNumber,
    required this.isCorrect,
    required this.isMissed,
    required this.responseTimeMs,
    this.responsePayloadJson,
    required this.respondedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['trial_key'] = Variable<String>(trialKey);
    map['sequence_order'] = Variable<int>(sequenceOrder);
    map['attempt_number'] = Variable<int>(attemptNumber);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['is_missed'] = Variable<bool>(isMissed);
    map['response_time_ms'] = Variable<int>(responseTimeMs);
    if (!nullToAbsent || responsePayloadJson != null) {
      map['response_payload_json'] = Variable<String>(responsePayloadJson);
    }
    map['responded_at'] = Variable<int>(respondedAt);
    return map;
  }

  AssessmentResponsesCompanion toCompanion(bool nullToAbsent) {
    return AssessmentResponsesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      trialKey: Value(trialKey),
      sequenceOrder: Value(sequenceOrder),
      attemptNumber: Value(attemptNumber),
      isCorrect: Value(isCorrect),
      isMissed: Value(isMissed),
      responseTimeMs: Value(responseTimeMs),
      responsePayloadJson:
          responsePayloadJson == null && nullToAbsent
              ? const Value.absent()
              : Value(responsePayloadJson),
      respondedAt: Value(respondedAt),
    );
  }

  factory AssessmentResponseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssessmentResponseRecord(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      trialKey: serializer.fromJson<String>(json['trialKey']),
      sequenceOrder: serializer.fromJson<int>(json['sequenceOrder']),
      attemptNumber: serializer.fromJson<int>(json['attemptNumber']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      isMissed: serializer.fromJson<bool>(json['isMissed']),
      responseTimeMs: serializer.fromJson<int>(json['responseTimeMs']),
      responsePayloadJson: serializer.fromJson<String?>(
        json['responsePayloadJson'],
      ),
      respondedAt: serializer.fromJson<int>(json['respondedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'trialKey': serializer.toJson<String>(trialKey),
      'sequenceOrder': serializer.toJson<int>(sequenceOrder),
      'attemptNumber': serializer.toJson<int>(attemptNumber),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'isMissed': serializer.toJson<bool>(isMissed),
      'responseTimeMs': serializer.toJson<int>(responseTimeMs),
      'responsePayloadJson': serializer.toJson<String?>(responsePayloadJson),
      'respondedAt': serializer.toJson<int>(respondedAt),
    };
  }

  AssessmentResponseRecord copyWith({
    String? id,
    String? sessionId,
    String? trialKey,
    int? sequenceOrder,
    int? attemptNumber,
    bool? isCorrect,
    bool? isMissed,
    int? responseTimeMs,
    Value<String?> responsePayloadJson = const Value.absent(),
    int? respondedAt,
  }) => AssessmentResponseRecord(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    trialKey: trialKey ?? this.trialKey,
    sequenceOrder: sequenceOrder ?? this.sequenceOrder,
    attemptNumber: attemptNumber ?? this.attemptNumber,
    isCorrect: isCorrect ?? this.isCorrect,
    isMissed: isMissed ?? this.isMissed,
    responseTimeMs: responseTimeMs ?? this.responseTimeMs,
    responsePayloadJson:
        responsePayloadJson.present
            ? responsePayloadJson.value
            : this.responsePayloadJson,
    respondedAt: respondedAt ?? this.respondedAt,
  );
  AssessmentResponseRecord copyWithCompanion(
    AssessmentResponsesCompanion data,
  ) {
    return AssessmentResponseRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      trialKey: data.trialKey.present ? data.trialKey.value : this.trialKey,
      sequenceOrder:
          data.sequenceOrder.present
              ? data.sequenceOrder.value
              : this.sequenceOrder,
      attemptNumber:
          data.attemptNumber.present
              ? data.attemptNumber.value
              : this.attemptNumber,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      isMissed: data.isMissed.present ? data.isMissed.value : this.isMissed,
      responseTimeMs:
          data.responseTimeMs.present
              ? data.responseTimeMs.value
              : this.responseTimeMs,
      responsePayloadJson:
          data.responsePayloadJson.present
              ? data.responsePayloadJson.value
              : this.responsePayloadJson,
      respondedAt:
          data.respondedAt.present ? data.respondedAt.value : this.respondedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentResponseRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('trialKey: $trialKey, ')
          ..write('sequenceOrder: $sequenceOrder, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('isMissed: $isMissed, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('responsePayloadJson: $responsePayloadJson, ')
          ..write('respondedAt: $respondedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    trialKey,
    sequenceOrder,
    attemptNumber,
    isCorrect,
    isMissed,
    responseTimeMs,
    responsePayloadJson,
    respondedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssessmentResponseRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.trialKey == this.trialKey &&
          other.sequenceOrder == this.sequenceOrder &&
          other.attemptNumber == this.attemptNumber &&
          other.isCorrect == this.isCorrect &&
          other.isMissed == this.isMissed &&
          other.responseTimeMs == this.responseTimeMs &&
          other.responsePayloadJson == this.responsePayloadJson &&
          other.respondedAt == this.respondedAt);
}

class AssessmentResponsesCompanion
    extends UpdateCompanion<AssessmentResponseRecord> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> trialKey;
  final Value<int> sequenceOrder;
  final Value<int> attemptNumber;
  final Value<bool> isCorrect;
  final Value<bool> isMissed;
  final Value<int> responseTimeMs;
  final Value<String?> responsePayloadJson;
  final Value<int> respondedAt;
  final Value<int> rowid;
  const AssessmentResponsesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.trialKey = const Value.absent(),
    this.sequenceOrder = const Value.absent(),
    this.attemptNumber = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.isMissed = const Value.absent(),
    this.responseTimeMs = const Value.absent(),
    this.responsePayloadJson = const Value.absent(),
    this.respondedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssessmentResponsesCompanion.insert({
    required String id,
    required String sessionId,
    required String trialKey,
    required int sequenceOrder,
    this.attemptNumber = const Value.absent(),
    required bool isCorrect,
    this.isMissed = const Value.absent(),
    required int responseTimeMs,
    this.responsePayloadJson = const Value.absent(),
    required int respondedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       trialKey = Value(trialKey),
       sequenceOrder = Value(sequenceOrder),
       isCorrect = Value(isCorrect),
       responseTimeMs = Value(responseTimeMs),
       respondedAt = Value(respondedAt);
  static Insertable<AssessmentResponseRecord> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? trialKey,
    Expression<int>? sequenceOrder,
    Expression<int>? attemptNumber,
    Expression<bool>? isCorrect,
    Expression<bool>? isMissed,
    Expression<int>? responseTimeMs,
    Expression<String>? responsePayloadJson,
    Expression<int>? respondedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (trialKey != null) 'trial_key': trialKey,
      if (sequenceOrder != null) 'sequence_order': sequenceOrder,
      if (attemptNumber != null) 'attempt_number': attemptNumber,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (isMissed != null) 'is_missed': isMissed,
      if (responseTimeMs != null) 'response_time_ms': responseTimeMs,
      if (responsePayloadJson != null)
        'response_payload_json': responsePayloadJson,
      if (respondedAt != null) 'responded_at': respondedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssessmentResponsesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? trialKey,
    Value<int>? sequenceOrder,
    Value<int>? attemptNumber,
    Value<bool>? isCorrect,
    Value<bool>? isMissed,
    Value<int>? responseTimeMs,
    Value<String?>? responsePayloadJson,
    Value<int>? respondedAt,
    Value<int>? rowid,
  }) {
    return AssessmentResponsesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      trialKey: trialKey ?? this.trialKey,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      isCorrect: isCorrect ?? this.isCorrect,
      isMissed: isMissed ?? this.isMissed,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      responsePayloadJson: responsePayloadJson ?? this.responsePayloadJson,
      respondedAt: respondedAt ?? this.respondedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (trialKey.present) {
      map['trial_key'] = Variable<String>(trialKey.value);
    }
    if (sequenceOrder.present) {
      map['sequence_order'] = Variable<int>(sequenceOrder.value);
    }
    if (attemptNumber.present) {
      map['attempt_number'] = Variable<int>(attemptNumber.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (isMissed.present) {
      map['is_missed'] = Variable<bool>(isMissed.value);
    }
    if (responseTimeMs.present) {
      map['response_time_ms'] = Variable<int>(responseTimeMs.value);
    }
    if (responsePayloadJson.present) {
      map['response_payload_json'] = Variable<String>(
        responsePayloadJson.value,
      );
    }
    if (respondedAt.present) {
      map['responded_at'] = Variable<int>(respondedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentResponsesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('trialKey: $trialKey, ')
          ..write('sequenceOrder: $sequenceOrder, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('isMissed: $isMissed, ')
          ..write('responseTimeMs: $responseTimeMs, ')
          ..write('responsePayloadJson: $responsePayloadJson, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerformanceFeaturesTable extends PerformanceFeatures
    with TableInfo<$PerformanceFeaturesTable, PerformanceFeatureRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerformanceFeaturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES assessment_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectCountMeta = const VerificationMeta(
    'incorrectCount',
  );
  @override
  late final GeneratedColumn<int> incorrectCount = GeneratedColumn<int>(
    'incorrect_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _missedCountMeta = const VerificationMeta(
    'missedCount',
  );
  @override
  late final GeneratedColumn<int> missedCount = GeneratedColumn<int>(
    'missed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validTimedResponseCountMeta =
      const VerificationMeta('validTimedResponseCount');
  @override
  late final GeneratedColumn<int> validTimedResponseCount =
      GeneratedColumn<int>(
        'valid_timed_response_count',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _accuracyPctMeta = const VerificationMeta(
    'accuracyPct',
  );
  @override
  late final GeneratedColumn<double> accuracyPct = GeneratedColumn<double>(
    'accuracy_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meanRtMsMeta = const VerificationMeta(
    'meanRtMs',
  );
  @override
  late final GeneratedColumn<double> meanRtMs = GeneratedColumn<double>(
    'mean_rt_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medianRtMsMeta = const VerificationMeta(
    'medianRtMs',
  );
  @override
  late final GeneratedColumn<double> medianRtMs = GeneratedColumn<double>(
    'median_rt_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rtStdMsMeta = const VerificationMeta(
    'rtStdMs',
  );
  @override
  late final GeneratedColumn<double> rtStdMs = GeneratedColumn<double>(
    'rt_std_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completionTimeMsMeta = const VerificationMeta(
    'completionTimeMs',
  );
  @override
  late final GeneratedColumn<int> completionTimeMs = GeneratedColumn<int>(
    'completion_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseConsistencyIndexMeta =
      const VerificationMeta('responseConsistencyIndex');
  @override
  late final GeneratedColumn<double> responseConsistencyIndex =
      GeneratedColumn<double>(
        'response_consistency_index',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _computedAtMeta = const VerificationMeta(
    'computedAt',
  );
  @override
  late final GeneratedColumn<int> computedAt = GeneratedColumn<int>(
    'computed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    correctCount,
    incorrectCount,
    missedCount,
    validTimedResponseCount,
    accuracyPct,
    meanRtMs,
    medianRtMs,
    rtStdMs,
    completionTimeMs,
    responseConsistencyIndex,
    computedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'performance_features';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerformanceFeatureRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctCountMeta);
    }
    if (data.containsKey('incorrect_count')) {
      context.handle(
        _incorrectCountMeta,
        incorrectCount.isAcceptableOrUnknown(
          data['incorrect_count']!,
          _incorrectCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectCountMeta);
    }
    if (data.containsKey('missed_count')) {
      context.handle(
        _missedCountMeta,
        missedCount.isAcceptableOrUnknown(
          data['missed_count']!,
          _missedCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_missedCountMeta);
    }
    if (data.containsKey('valid_timed_response_count')) {
      context.handle(
        _validTimedResponseCountMeta,
        validTimedResponseCount.isAcceptableOrUnknown(
          data['valid_timed_response_count']!,
          _validTimedResponseCountMeta,
        ),
      );
    }
    if (data.containsKey('accuracy_pct')) {
      context.handle(
        _accuracyPctMeta,
        accuracyPct.isAcceptableOrUnknown(
          data['accuracy_pct']!,
          _accuracyPctMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accuracyPctMeta);
    }
    if (data.containsKey('mean_rt_ms')) {
      context.handle(
        _meanRtMsMeta,
        meanRtMs.isAcceptableOrUnknown(data['mean_rt_ms']!, _meanRtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_meanRtMsMeta);
    }
    if (data.containsKey('median_rt_ms')) {
      context.handle(
        _medianRtMsMeta,
        medianRtMs.isAcceptableOrUnknown(
          data['median_rt_ms']!,
          _medianRtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medianRtMsMeta);
    }
    if (data.containsKey('rt_std_ms')) {
      context.handle(
        _rtStdMsMeta,
        rtStdMs.isAcceptableOrUnknown(data['rt_std_ms']!, _rtStdMsMeta),
      );
    } else if (isInserting) {
      context.missing(_rtStdMsMeta);
    }
    if (data.containsKey('completion_time_ms')) {
      context.handle(
        _completionTimeMsMeta,
        completionTimeMs.isAcceptableOrUnknown(
          data['completion_time_ms']!,
          _completionTimeMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionTimeMsMeta);
    }
    if (data.containsKey('response_consistency_index')) {
      context.handle(
        _responseConsistencyIndexMeta,
        responseConsistencyIndex.isAcceptableOrUnknown(
          data['response_consistency_index']!,
          _responseConsistencyIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseConsistencyIndexMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(
        _computedAtMeta,
        computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerformanceFeatureRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerformanceFeatureRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      sessionId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}session_id'],
          )!,
      correctCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}correct_count'],
          )!,
      incorrectCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}incorrect_count'],
          )!,
      missedCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}missed_count'],
          )!,
      validTimedResponseCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}valid_timed_response_count'],
          )!,
      accuracyPct:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}accuracy_pct'],
          )!,
      meanRtMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}mean_rt_ms'],
          )!,
      medianRtMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}median_rt_ms'],
          )!,
      rtStdMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}rt_std_ms'],
          )!,
      completionTimeMs:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}completion_time_ms'],
          )!,
      responseConsistencyIndex:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}response_consistency_index'],
          )!,
      computedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}computed_at'],
          )!,
    );
  }

  @override
  $PerformanceFeaturesTable createAlias(String alias) {
    return $PerformanceFeaturesTable(attachedDatabase, alias);
  }
}

class PerformanceFeatureRecord extends DataClass
    implements Insertable<PerformanceFeatureRecord> {
  final String id;
  final String sessionId;
  final int correctCount;
  final int incorrectCount;
  final int missedCount;
  final int validTimedResponseCount;
  final double accuracyPct;
  final double meanRtMs;
  final double medianRtMs;
  final double rtStdMs;
  final int completionTimeMs;
  final double responseConsistencyIndex;
  final int computedAt;
  const PerformanceFeatureRecord({
    required this.id,
    required this.sessionId,
    required this.correctCount,
    required this.incorrectCount,
    required this.missedCount,
    required this.validTimedResponseCount,
    required this.accuracyPct,
    required this.meanRtMs,
    required this.medianRtMs,
    required this.rtStdMs,
    required this.completionTimeMs,
    required this.responseConsistencyIndex,
    required this.computedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['correct_count'] = Variable<int>(correctCount);
    map['incorrect_count'] = Variable<int>(incorrectCount);
    map['missed_count'] = Variable<int>(missedCount);
    map['valid_timed_response_count'] = Variable<int>(validTimedResponseCount);
    map['accuracy_pct'] = Variable<double>(accuracyPct);
    map['mean_rt_ms'] = Variable<double>(meanRtMs);
    map['median_rt_ms'] = Variable<double>(medianRtMs);
    map['rt_std_ms'] = Variable<double>(rtStdMs);
    map['completion_time_ms'] = Variable<int>(completionTimeMs);
    map['response_consistency_index'] = Variable<double>(
      responseConsistencyIndex,
    );
    map['computed_at'] = Variable<int>(computedAt);
    return map;
  }

  PerformanceFeaturesCompanion toCompanion(bool nullToAbsent) {
    return PerformanceFeaturesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      correctCount: Value(correctCount),
      incorrectCount: Value(incorrectCount),
      missedCount: Value(missedCount),
      validTimedResponseCount: Value(validTimedResponseCount),
      accuracyPct: Value(accuracyPct),
      meanRtMs: Value(meanRtMs),
      medianRtMs: Value(medianRtMs),
      rtStdMs: Value(rtStdMs),
      completionTimeMs: Value(completionTimeMs),
      responseConsistencyIndex: Value(responseConsistencyIndex),
      computedAt: Value(computedAt),
    );
  }

  factory PerformanceFeatureRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerformanceFeatureRecord(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      incorrectCount: serializer.fromJson<int>(json['incorrectCount']),
      missedCount: serializer.fromJson<int>(json['missedCount']),
      validTimedResponseCount: serializer.fromJson<int>(
        json['validTimedResponseCount'],
      ),
      accuracyPct: serializer.fromJson<double>(json['accuracyPct']),
      meanRtMs: serializer.fromJson<double>(json['meanRtMs']),
      medianRtMs: serializer.fromJson<double>(json['medianRtMs']),
      rtStdMs: serializer.fromJson<double>(json['rtStdMs']),
      completionTimeMs: serializer.fromJson<int>(json['completionTimeMs']),
      responseConsistencyIndex: serializer.fromJson<double>(
        json['responseConsistencyIndex'],
      ),
      computedAt: serializer.fromJson<int>(json['computedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'correctCount': serializer.toJson<int>(correctCount),
      'incorrectCount': serializer.toJson<int>(incorrectCount),
      'missedCount': serializer.toJson<int>(missedCount),
      'validTimedResponseCount': serializer.toJson<int>(
        validTimedResponseCount,
      ),
      'accuracyPct': serializer.toJson<double>(accuracyPct),
      'meanRtMs': serializer.toJson<double>(meanRtMs),
      'medianRtMs': serializer.toJson<double>(medianRtMs),
      'rtStdMs': serializer.toJson<double>(rtStdMs),
      'completionTimeMs': serializer.toJson<int>(completionTimeMs),
      'responseConsistencyIndex': serializer.toJson<double>(
        responseConsistencyIndex,
      ),
      'computedAt': serializer.toJson<int>(computedAt),
    };
  }

  PerformanceFeatureRecord copyWith({
    String? id,
    String? sessionId,
    int? correctCount,
    int? incorrectCount,
    int? missedCount,
    int? validTimedResponseCount,
    double? accuracyPct,
    double? meanRtMs,
    double? medianRtMs,
    double? rtStdMs,
    int? completionTimeMs,
    double? responseConsistencyIndex,
    int? computedAt,
  }) => PerformanceFeatureRecord(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    correctCount: correctCount ?? this.correctCount,
    incorrectCount: incorrectCount ?? this.incorrectCount,
    missedCount: missedCount ?? this.missedCount,
    validTimedResponseCount:
        validTimedResponseCount ?? this.validTimedResponseCount,
    accuracyPct: accuracyPct ?? this.accuracyPct,
    meanRtMs: meanRtMs ?? this.meanRtMs,
    medianRtMs: medianRtMs ?? this.medianRtMs,
    rtStdMs: rtStdMs ?? this.rtStdMs,
    completionTimeMs: completionTimeMs ?? this.completionTimeMs,
    responseConsistencyIndex:
        responseConsistencyIndex ?? this.responseConsistencyIndex,
    computedAt: computedAt ?? this.computedAt,
  );
  PerformanceFeatureRecord copyWithCompanion(
    PerformanceFeaturesCompanion data,
  ) {
    return PerformanceFeatureRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      correctCount:
          data.correctCount.present
              ? data.correctCount.value
              : this.correctCount,
      incorrectCount:
          data.incorrectCount.present
              ? data.incorrectCount.value
              : this.incorrectCount,
      missedCount:
          data.missedCount.present ? data.missedCount.value : this.missedCount,
      validTimedResponseCount:
          data.validTimedResponseCount.present
              ? data.validTimedResponseCount.value
              : this.validTimedResponseCount,
      accuracyPct:
          data.accuracyPct.present ? data.accuracyPct.value : this.accuracyPct,
      meanRtMs: data.meanRtMs.present ? data.meanRtMs.value : this.meanRtMs,
      medianRtMs:
          data.medianRtMs.present ? data.medianRtMs.value : this.medianRtMs,
      rtStdMs: data.rtStdMs.present ? data.rtStdMs.value : this.rtStdMs,
      completionTimeMs:
          data.completionTimeMs.present
              ? data.completionTimeMs.value
              : this.completionTimeMs,
      responseConsistencyIndex:
          data.responseConsistencyIndex.present
              ? data.responseConsistencyIndex.value
              : this.responseConsistencyIndex,
      computedAt:
          data.computedAt.present ? data.computedAt.value : this.computedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceFeatureRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('missedCount: $missedCount, ')
          ..write('validTimedResponseCount: $validTimedResponseCount, ')
          ..write('accuracyPct: $accuracyPct, ')
          ..write('meanRtMs: $meanRtMs, ')
          ..write('medianRtMs: $medianRtMs, ')
          ..write('rtStdMs: $rtStdMs, ')
          ..write('completionTimeMs: $completionTimeMs, ')
          ..write('responseConsistencyIndex: $responseConsistencyIndex, ')
          ..write('computedAt: $computedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    correctCount,
    incorrectCount,
    missedCount,
    validTimedResponseCount,
    accuracyPct,
    meanRtMs,
    medianRtMs,
    rtStdMs,
    completionTimeMs,
    responseConsistencyIndex,
    computedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerformanceFeatureRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.correctCount == this.correctCount &&
          other.incorrectCount == this.incorrectCount &&
          other.missedCount == this.missedCount &&
          other.validTimedResponseCount == this.validTimedResponseCount &&
          other.accuracyPct == this.accuracyPct &&
          other.meanRtMs == this.meanRtMs &&
          other.medianRtMs == this.medianRtMs &&
          other.rtStdMs == this.rtStdMs &&
          other.completionTimeMs == this.completionTimeMs &&
          other.responseConsistencyIndex == this.responseConsistencyIndex &&
          other.computedAt == this.computedAt);
}

class PerformanceFeaturesCompanion
    extends UpdateCompanion<PerformanceFeatureRecord> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> correctCount;
  final Value<int> incorrectCount;
  final Value<int> missedCount;
  final Value<int> validTimedResponseCount;
  final Value<double> accuracyPct;
  final Value<double> meanRtMs;
  final Value<double> medianRtMs;
  final Value<double> rtStdMs;
  final Value<int> completionTimeMs;
  final Value<double> responseConsistencyIndex;
  final Value<int> computedAt;
  final Value<int> rowid;
  const PerformanceFeaturesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
    this.missedCount = const Value.absent(),
    this.validTimedResponseCount = const Value.absent(),
    this.accuracyPct = const Value.absent(),
    this.meanRtMs = const Value.absent(),
    this.medianRtMs = const Value.absent(),
    this.rtStdMs = const Value.absent(),
    this.completionTimeMs = const Value.absent(),
    this.responseConsistencyIndex = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerformanceFeaturesCompanion.insert({
    required String id,
    required String sessionId,
    required int correctCount,
    required int incorrectCount,
    required int missedCount,
    this.validTimedResponseCount = const Value.absent(),
    required double accuracyPct,
    required double meanRtMs,
    required double medianRtMs,
    required double rtStdMs,
    required int completionTimeMs,
    required double responseConsistencyIndex,
    required int computedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       correctCount = Value(correctCount),
       incorrectCount = Value(incorrectCount),
       missedCount = Value(missedCount),
       accuracyPct = Value(accuracyPct),
       meanRtMs = Value(meanRtMs),
       medianRtMs = Value(medianRtMs),
       rtStdMs = Value(rtStdMs),
       completionTimeMs = Value(completionTimeMs),
       responseConsistencyIndex = Value(responseConsistencyIndex),
       computedAt = Value(computedAt);
  static Insertable<PerformanceFeatureRecord> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? correctCount,
    Expression<int>? incorrectCount,
    Expression<int>? missedCount,
    Expression<int>? validTimedResponseCount,
    Expression<double>? accuracyPct,
    Expression<double>? meanRtMs,
    Expression<double>? medianRtMs,
    Expression<double>? rtStdMs,
    Expression<int>? completionTimeMs,
    Expression<double>? responseConsistencyIndex,
    Expression<int>? computedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (correctCount != null) 'correct_count': correctCount,
      if (incorrectCount != null) 'incorrect_count': incorrectCount,
      if (missedCount != null) 'missed_count': missedCount,
      if (validTimedResponseCount != null)
        'valid_timed_response_count': validTimedResponseCount,
      if (accuracyPct != null) 'accuracy_pct': accuracyPct,
      if (meanRtMs != null) 'mean_rt_ms': meanRtMs,
      if (medianRtMs != null) 'median_rt_ms': medianRtMs,
      if (rtStdMs != null) 'rt_std_ms': rtStdMs,
      if (completionTimeMs != null) 'completion_time_ms': completionTimeMs,
      if (responseConsistencyIndex != null)
        'response_consistency_index': responseConsistencyIndex,
      if (computedAt != null) 'computed_at': computedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerformanceFeaturesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? correctCount,
    Value<int>? incorrectCount,
    Value<int>? missedCount,
    Value<int>? validTimedResponseCount,
    Value<double>? accuracyPct,
    Value<double>? meanRtMs,
    Value<double>? medianRtMs,
    Value<double>? rtStdMs,
    Value<int>? completionTimeMs,
    Value<double>? responseConsistencyIndex,
    Value<int>? computedAt,
    Value<int>? rowid,
  }) {
    return PerformanceFeaturesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      missedCount: missedCount ?? this.missedCount,
      validTimedResponseCount:
          validTimedResponseCount ?? this.validTimedResponseCount,
      accuracyPct: accuracyPct ?? this.accuracyPct,
      meanRtMs: meanRtMs ?? this.meanRtMs,
      medianRtMs: medianRtMs ?? this.medianRtMs,
      rtStdMs: rtStdMs ?? this.rtStdMs,
      completionTimeMs: completionTimeMs ?? this.completionTimeMs,
      responseConsistencyIndex:
          responseConsistencyIndex ?? this.responseConsistencyIndex,
      computedAt: computedAt ?? this.computedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (incorrectCount.present) {
      map['incorrect_count'] = Variable<int>(incorrectCount.value);
    }
    if (missedCount.present) {
      map['missed_count'] = Variable<int>(missedCount.value);
    }
    if (validTimedResponseCount.present) {
      map['valid_timed_response_count'] = Variable<int>(
        validTimedResponseCount.value,
      );
    }
    if (accuracyPct.present) {
      map['accuracy_pct'] = Variable<double>(accuracyPct.value);
    }
    if (meanRtMs.present) {
      map['mean_rt_ms'] = Variable<double>(meanRtMs.value);
    }
    if (medianRtMs.present) {
      map['median_rt_ms'] = Variable<double>(medianRtMs.value);
    }
    if (rtStdMs.present) {
      map['rt_std_ms'] = Variable<double>(rtStdMs.value);
    }
    if (completionTimeMs.present) {
      map['completion_time_ms'] = Variable<int>(completionTimeMs.value);
    }
    if (responseConsistencyIndex.present) {
      map['response_consistency_index'] = Variable<double>(
        responseConsistencyIndex.value,
      );
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<int>(computedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceFeaturesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount, ')
          ..write('missedCount: $missedCount, ')
          ..write('validTimedResponseCount: $validTimedResponseCount, ')
          ..write('accuracyPct: $accuracyPct, ')
          ..write('meanRtMs: $meanRtMs, ')
          ..write('medianRtMs: $medianRtMs, ')
          ..write('rtStdMs: $rtStdMs, ')
          ..write('completionTimeMs: $completionTimeMs, ')
          ..write('responseConsistencyIndex: $responseConsistencyIndex, ')
          ..write('computedAt: $computedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisResultsTable extends AnalysisResults
    with TableInfo<$AnalysisResultsTable, AnalysisResultRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES assessment_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _featureIdMeta = const VerificationMeta(
    'featureId',
  );
  @override
  late final GeneratedColumn<String> featureId = GeneratedColumn<String>(
    'feature_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES performance_features (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _summaryBandMeta = const VerificationMeta(
    'summaryBand',
  );
  @override
  late final GeneratedColumn<String> summaryBand = GeneratedColumn<String>(
    'summary_band',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineDeltaAccuracyMeta =
      const VerificationMeta('baselineDeltaAccuracy');
  @override
  late final GeneratedColumn<double> baselineDeltaAccuracy =
      GeneratedColumn<double>(
        'baseline_delta_accuracy',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _baselineDeltaRtMsMeta = const VerificationMeta(
    'baselineDeltaRtMs',
  );
  @override
  late final GeneratedColumn<double> baselineDeltaRtMs =
      GeneratedColumn<double>(
        'baseline_delta_rt_ms',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _explanationJsonMeta = const VerificationMeta(
    'explanationJson',
  );
  @override
  late final GeneratedColumn<String> explanationJson = GeneratedColumn<String>(
    'explanation_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    featureId,
    summaryBand,
    baselineDeltaAccuracy,
    baselineDeltaRtMs,
    explanationJson,
    engineVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisResultRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('feature_id')) {
      context.handle(
        _featureIdMeta,
        featureId.isAcceptableOrUnknown(data['feature_id']!, _featureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_featureIdMeta);
    }
    if (data.containsKey('summary_band')) {
      context.handle(
        _summaryBandMeta,
        summaryBand.isAcceptableOrUnknown(
          data['summary_band']!,
          _summaryBandMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_summaryBandMeta);
    }
    if (data.containsKey('baseline_delta_accuracy')) {
      context.handle(
        _baselineDeltaAccuracyMeta,
        baselineDeltaAccuracy.isAcceptableOrUnknown(
          data['baseline_delta_accuracy']!,
          _baselineDeltaAccuracyMeta,
        ),
      );
    }
    if (data.containsKey('baseline_delta_rt_ms')) {
      context.handle(
        _baselineDeltaRtMsMeta,
        baselineDeltaRtMs.isAcceptableOrUnknown(
          data['baseline_delta_rt_ms']!,
          _baselineDeltaRtMsMeta,
        ),
      );
    }
    if (data.containsKey('explanation_json')) {
      context.handle(
        _explanationJsonMeta,
        explanationJson.isAcceptableOrUnknown(
          data['explanation_json']!,
          _explanationJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationJsonMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisResultRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisResultRecord(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      sessionId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}session_id'],
          )!,
      featureId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}feature_id'],
          )!,
      summaryBand:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}summary_band'],
          )!,
      baselineDeltaAccuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_delta_accuracy'],
      ),
      baselineDeltaRtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_delta_rt_ms'],
      ),
      explanationJson:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}explanation_json'],
          )!,
      engineVersion:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}engine_version'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $AnalysisResultsTable createAlias(String alias) {
    return $AnalysisResultsTable(attachedDatabase, alias);
  }
}

class AnalysisResultRecord extends DataClass
    implements Insertable<AnalysisResultRecord> {
  final String id;
  final String sessionId;
  final String featureId;
  final String summaryBand;
  final double? baselineDeltaAccuracy;
  final double? baselineDeltaRtMs;
  final String explanationJson;
  final String engineVersion;
  final int createdAt;
  const AnalysisResultRecord({
    required this.id,
    required this.sessionId,
    required this.featureId,
    required this.summaryBand,
    this.baselineDeltaAccuracy,
    this.baselineDeltaRtMs,
    required this.explanationJson,
    required this.engineVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['feature_id'] = Variable<String>(featureId);
    map['summary_band'] = Variable<String>(summaryBand);
    if (!nullToAbsent || baselineDeltaAccuracy != null) {
      map['baseline_delta_accuracy'] = Variable<double>(baselineDeltaAccuracy);
    }
    if (!nullToAbsent || baselineDeltaRtMs != null) {
      map['baseline_delta_rt_ms'] = Variable<double>(baselineDeltaRtMs);
    }
    map['explanation_json'] = Variable<String>(explanationJson);
    map['engine_version'] = Variable<String>(engineVersion);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AnalysisResultsCompanion toCompanion(bool nullToAbsent) {
    return AnalysisResultsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      featureId: Value(featureId),
      summaryBand: Value(summaryBand),
      baselineDeltaAccuracy:
          baselineDeltaAccuracy == null && nullToAbsent
              ? const Value.absent()
              : Value(baselineDeltaAccuracy),
      baselineDeltaRtMs:
          baselineDeltaRtMs == null && nullToAbsent
              ? const Value.absent()
              : Value(baselineDeltaRtMs),
      explanationJson: Value(explanationJson),
      engineVersion: Value(engineVersion),
      createdAt: Value(createdAt),
    );
  }

  factory AnalysisResultRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisResultRecord(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      featureId: serializer.fromJson<String>(json['featureId']),
      summaryBand: serializer.fromJson<String>(json['summaryBand']),
      baselineDeltaAccuracy: serializer.fromJson<double?>(
        json['baselineDeltaAccuracy'],
      ),
      baselineDeltaRtMs: serializer.fromJson<double?>(
        json['baselineDeltaRtMs'],
      ),
      explanationJson: serializer.fromJson<String>(json['explanationJson']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'featureId': serializer.toJson<String>(featureId),
      'summaryBand': serializer.toJson<String>(summaryBand),
      'baselineDeltaAccuracy': serializer.toJson<double?>(
        baselineDeltaAccuracy,
      ),
      'baselineDeltaRtMs': serializer.toJson<double?>(baselineDeltaRtMs),
      'explanationJson': serializer.toJson<String>(explanationJson),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AnalysisResultRecord copyWith({
    String? id,
    String? sessionId,
    String? featureId,
    String? summaryBand,
    Value<double?> baselineDeltaAccuracy = const Value.absent(),
    Value<double?> baselineDeltaRtMs = const Value.absent(),
    String? explanationJson,
    String? engineVersion,
    int? createdAt,
  }) => AnalysisResultRecord(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    featureId: featureId ?? this.featureId,
    summaryBand: summaryBand ?? this.summaryBand,
    baselineDeltaAccuracy:
        baselineDeltaAccuracy.present
            ? baselineDeltaAccuracy.value
            : this.baselineDeltaAccuracy,
    baselineDeltaRtMs:
        baselineDeltaRtMs.present
            ? baselineDeltaRtMs.value
            : this.baselineDeltaRtMs,
    explanationJson: explanationJson ?? this.explanationJson,
    engineVersion: engineVersion ?? this.engineVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  AnalysisResultRecord copyWithCompanion(AnalysisResultsCompanion data) {
    return AnalysisResultRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      featureId: data.featureId.present ? data.featureId.value : this.featureId,
      summaryBand:
          data.summaryBand.present ? data.summaryBand.value : this.summaryBand,
      baselineDeltaAccuracy:
          data.baselineDeltaAccuracy.present
              ? data.baselineDeltaAccuracy.value
              : this.baselineDeltaAccuracy,
      baselineDeltaRtMs:
          data.baselineDeltaRtMs.present
              ? data.baselineDeltaRtMs.value
              : this.baselineDeltaRtMs,
      explanationJson:
          data.explanationJson.present
              ? data.explanationJson.value
              : this.explanationJson,
      engineVersion:
          data.engineVersion.present
              ? data.engineVersion.value
              : this.engineVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('featureId: $featureId, ')
          ..write('summaryBand: $summaryBand, ')
          ..write('baselineDeltaAccuracy: $baselineDeltaAccuracy, ')
          ..write('baselineDeltaRtMs: $baselineDeltaRtMs, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    featureId,
    summaryBand,
    baselineDeltaAccuracy,
    baselineDeltaRtMs,
    explanationJson,
    engineVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisResultRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.featureId == this.featureId &&
          other.summaryBand == this.summaryBand &&
          other.baselineDeltaAccuracy == this.baselineDeltaAccuracy &&
          other.baselineDeltaRtMs == this.baselineDeltaRtMs &&
          other.explanationJson == this.explanationJson &&
          other.engineVersion == this.engineVersion &&
          other.createdAt == this.createdAt);
}

class AnalysisResultsCompanion extends UpdateCompanion<AnalysisResultRecord> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> featureId;
  final Value<String> summaryBand;
  final Value<double?> baselineDeltaAccuracy;
  final Value<double?> baselineDeltaRtMs;
  final Value<String> explanationJson;
  final Value<String> engineVersion;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AnalysisResultsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.featureId = const Value.absent(),
    this.summaryBand = const Value.absent(),
    this.baselineDeltaAccuracy = const Value.absent(),
    this.baselineDeltaRtMs = const Value.absent(),
    this.explanationJson = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysisResultsCompanion.insert({
    required String id,
    required String sessionId,
    required String featureId,
    required String summaryBand,
    this.baselineDeltaAccuracy = const Value.absent(),
    this.baselineDeltaRtMs = const Value.absent(),
    required String explanationJson,
    required String engineVersion,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       featureId = Value(featureId),
       summaryBand = Value(summaryBand),
       explanationJson = Value(explanationJson),
       engineVersion = Value(engineVersion),
       createdAt = Value(createdAt);
  static Insertable<AnalysisResultRecord> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? featureId,
    Expression<String>? summaryBand,
    Expression<double>? baselineDeltaAccuracy,
    Expression<double>? baselineDeltaRtMs,
    Expression<String>? explanationJson,
    Expression<String>? engineVersion,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (featureId != null) 'feature_id': featureId,
      if (summaryBand != null) 'summary_band': summaryBand,
      if (baselineDeltaAccuracy != null)
        'baseline_delta_accuracy': baselineDeltaAccuracy,
      if (baselineDeltaRtMs != null) 'baseline_delta_rt_ms': baselineDeltaRtMs,
      if (explanationJson != null) 'explanation_json': explanationJson,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysisResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? featureId,
    Value<String>? summaryBand,
    Value<double?>? baselineDeltaAccuracy,
    Value<double?>? baselineDeltaRtMs,
    Value<String>? explanationJson,
    Value<String>? engineVersion,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AnalysisResultsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      featureId: featureId ?? this.featureId,
      summaryBand: summaryBand ?? this.summaryBand,
      baselineDeltaAccuracy:
          baselineDeltaAccuracy ?? this.baselineDeltaAccuracy,
      baselineDeltaRtMs: baselineDeltaRtMs ?? this.baselineDeltaRtMs,
      explanationJson: explanationJson ?? this.explanationJson,
      engineVersion: engineVersion ?? this.engineVersion,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (featureId.present) {
      map['feature_id'] = Variable<String>(featureId.value);
    }
    if (summaryBand.present) {
      map['summary_band'] = Variable<String>(summaryBand.value);
    }
    if (baselineDeltaAccuracy.present) {
      map['baseline_delta_accuracy'] = Variable<double>(
        baselineDeltaAccuracy.value,
      );
    }
    if (baselineDeltaRtMs.present) {
      map['baseline_delta_rt_ms'] = Variable<double>(baselineDeltaRtMs.value);
    }
    if (explanationJson.present) {
      map['explanation_json'] = Variable<String>(explanationJson.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('featureId: $featureId, ')
          ..write('summaryBand: $summaryBand, ')
          ..write('baselineDeltaAccuracy: $baselineDeltaAccuracy, ')
          ..write('baselineDeltaRtMs: $baselineDeltaRtMs, ')
          ..write('explanationJson: $explanationJson, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $AssessmentTypesTable assessmentTypes = $AssessmentTypesTable(
    this,
  );
  late final $AssessmentSessionsTable assessmentSessions =
      $AssessmentSessionsTable(this);
  late final $AssessmentResponsesTable assessmentResponses =
      $AssessmentResponsesTable(this);
  late final $PerformanceFeaturesTable performanceFeatures =
      $PerformanceFeaturesTable(this);
  late final $AnalysisResultsTable analysisResults = $AnalysisResultsTable(
    this,
  );
  late final Index idxUserProfilesUpdated = Index(
    'idx_user_profiles_updated',
    'CREATE INDEX idx_user_profiles_updated ON user_profiles (updated_at)',
  );
  late final Index idxSessionsProfileStarted = Index(
    'idx_sessions_profile_started',
    'CREATE INDEX idx_sessions_profile_started ON assessment_sessions (profile_id, started_at)',
  );
  late final Index idxResponsesSession = Index(
    'idx_responses_session',
    'CREATE INDEX idx_responses_session ON assessment_responses (session_id)',
  );
  late final Index uqResponsesSessionTrial = Index(
    'uq_responses_session_trial',
    'CREATE UNIQUE INDEX uq_responses_session_trial ON assessment_responses (session_id, trial_key)',
  );
  late final Index idxFeaturesSession = Index(
    'idx_features_session',
    'CREATE INDEX idx_features_session ON performance_features (session_id)',
  );
  late final Index idxAnalysisSession = Index(
    'idx_analysis_session',
    'CREATE INDEX idx_analysis_session ON analysis_results (session_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    assessmentTypes,
    assessmentSessions,
    assessmentResponses,
    performanceFeatures,
    analysisResults,
    idxUserProfilesUpdated,
    idxSessionsProfileStarted,
    idxResponsesSession,
    uqResponsesSessionTrial,
    idxFeaturesSession,
    idxAnalysisSession,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'user_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('assessment_sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assessment_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('assessment_responses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assessment_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('performance_features', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assessment_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'performance_features',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_results', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String id,
      required String displayName,
      Value<String> role,
      Value<String?> ageBracket,
      Value<String> preferredLocale,
      Value<bool> largeTextEnabled,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> role,
      Value<String?> ageBracket,
      Value<String> preferredLocale,
      Value<bool> largeTextEnabled,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$UserProfilesTableReferences
    extends
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRecord> {
  $$UserProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $AssessmentSessionsTable,
    List<AssessmentSessionRecord>
  >
  _assessmentSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.assessmentSessions,
        aliasName: $_aliasNameGenerator(
          db.userProfiles.id,
          db.assessmentSessions.profileId,
        ),
      );

  $$AssessmentSessionsTableProcessedTableManager get assessmentSessionsRefs {
    final manager = $$AssessmentSessionsTableTableManager(
      $_db,
      $_db.assessmentSessions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _assessmentSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageBracket => $composableBuilder(
    column: $table.ageBracket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredLocale => $composableBuilder(
    column: $table.preferredLocale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get largeTextEnabled => $composableBuilder(
    column: $table.largeTextEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> assessmentSessionsRefs(
    Expression<bool> Function($$AssessmentSessionsTableFilterComposer f) f,
  ) {
    final $$AssessmentSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableFilterComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageBracket => $composableBuilder(
    column: $table.ageBracket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredLocale => $composableBuilder(
    column: $table.preferredLocale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get largeTextEnabled => $composableBuilder(
    column: $table.largeTextEnabled,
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
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get ageBracket => $composableBuilder(
    column: $table.ageBracket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredLocale => $composableBuilder(
    column: $table.preferredLocale,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get largeTextEnabled => $composableBuilder(
    column: $table.largeTextEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> assessmentSessionsRefs<T extends Object>(
    Expression<T> Function($$AssessmentSessionsTableAnnotationComposer a) f,
  ) {
    final $$AssessmentSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.assessmentSessions,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfileRecord,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (UserProfileRecord, $$UserProfilesTableReferences),
          UserProfileRecord,
          PrefetchHooks Function({bool assessmentSessionsRefs})
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> ageBracket = const Value.absent(),
                Value<String> preferredLocale = const Value.absent(),
                Value<bool> largeTextEnabled = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                displayName: displayName,
                role: role,
                ageBracket: ageBracket,
                preferredLocale: preferredLocale,
                largeTextEnabled: largeTextEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String> role = const Value.absent(),
                Value<String?> ageBracket = const Value.absent(),
                Value<String> preferredLocale = const Value.absent(),
                Value<bool> largeTextEnabled = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                role: role,
                ageBracket: ageBracket,
                preferredLocale: preferredLocale,
                largeTextEnabled: largeTextEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$UserProfilesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({assessmentSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (assessmentSessionsRefs) db.assessmentSessions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (assessmentSessionsRefs)
                    await $_getPrefetchedData<
                      UserProfileRecord,
                      $UserProfilesTable,
                      AssessmentSessionRecord
                    >(
                      currentTable: table,
                      referencedTable: $$UserProfilesTableReferences
                          ._assessmentSessionsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$UserProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).assessmentSessionsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.profileId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfileRecord,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (UserProfileRecord, $$UserProfilesTableReferences),
      UserProfileRecord,
      PrefetchHooks Function({bool assessmentSessionsRefs})
    >;
typedef $$AssessmentTypesTableCreateCompanionBuilder =
    AssessmentTypesCompanion Function({
      required String id,
      required String domainCode,
      Value<int> version,
      required int defaultTrialCount,
      Value<bool> isActive,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AssessmentTypesTableUpdateCompanionBuilder =
    AssessmentTypesCompanion Function({
      Value<String> id,
      Value<String> domainCode,
      Value<int> version,
      Value<int> defaultTrialCount,
      Value<bool> isActive,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$AssessmentTypesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AssessmentTypesTable,
          AssessmentTypeRecord
        > {
  $$AssessmentTypesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $AssessmentSessionsTable,
    List<AssessmentSessionRecord>
  >
  _assessmentSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.assessmentSessions,
        aliasName: $_aliasNameGenerator(
          db.assessmentTypes.id,
          db.assessmentSessions.assessmentTypeId,
        ),
      );

  $$AssessmentSessionsTableProcessedTableManager get assessmentSessionsRefs {
    final manager = $$AssessmentSessionsTableTableManager(
      $_db,
      $_db.assessmentSessions,
    ).filter(
      (f) => f.assessmentTypeId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(
      _assessmentSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssessmentTypesTableFilterComposer
    extends Composer<_$AppDatabase, $AssessmentTypesTable> {
  $$AssessmentTypesTableFilterComposer({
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

  ColumnFilters<String> get domainCode => $composableBuilder(
    column: $table.domainCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultTrialCount => $composableBuilder(
    column: $table.defaultTrialCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> assessmentSessionsRefs(
    Expression<bool> Function($$AssessmentSessionsTableFilterComposer f) f,
  ) {
    final $$AssessmentSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.assessmentTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableFilterComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssessmentTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $AssessmentTypesTable> {
  $$AssessmentTypesTableOrderingComposer({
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

  ColumnOrderings<String> get domainCode => $composableBuilder(
    column: $table.domainCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultTrialCount => $composableBuilder(
    column: $table.defaultTrialCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssessmentTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssessmentTypesTable> {
  $$AssessmentTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get domainCode => $composableBuilder(
    column: $table.domainCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get defaultTrialCount => $composableBuilder(
    column: $table.defaultTrialCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> assessmentSessionsRefs<T extends Object>(
    Expression<T> Function($$AssessmentSessionsTableAnnotationComposer a) f,
  ) {
    final $$AssessmentSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.assessmentSessions,
          getReferencedColumn: (t) => t.assessmentTypeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AssessmentTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssessmentTypesTable,
          AssessmentTypeRecord,
          $$AssessmentTypesTableFilterComposer,
          $$AssessmentTypesTableOrderingComposer,
          $$AssessmentTypesTableAnnotationComposer,
          $$AssessmentTypesTableCreateCompanionBuilder,
          $$AssessmentTypesTableUpdateCompanionBuilder,
          (AssessmentTypeRecord, $$AssessmentTypesTableReferences),
          AssessmentTypeRecord,
          PrefetchHooks Function({bool assessmentSessionsRefs})
        > {
  $$AssessmentTypesTableTableManager(
    _$AppDatabase db,
    $AssessmentTypesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$AssessmentTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AssessmentTypesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AssessmentTypesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> domainCode = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> defaultTrialCount = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssessmentTypesCompanion(
                id: id,
                domainCode: domainCode,
                version: version,
                defaultTrialCount: defaultTrialCount,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String domainCode,
                Value<int> version = const Value.absent(),
                required int defaultTrialCount,
                Value<bool> isActive = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AssessmentTypesCompanion.insert(
                id: id,
                domainCode: domainCode,
                version: version,
                defaultTrialCount: defaultTrialCount,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AssessmentTypesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({assessmentSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (assessmentSessionsRefs) db.assessmentSessions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (assessmentSessionsRefs)
                    await $_getPrefetchedData<
                      AssessmentTypeRecord,
                      $AssessmentTypesTable,
                      AssessmentSessionRecord
                    >(
                      currentTable: table,
                      referencedTable: $$AssessmentTypesTableReferences
                          ._assessmentSessionsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$AssessmentTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).assessmentSessionsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.assessmentTypeId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AssessmentTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssessmentTypesTable,
      AssessmentTypeRecord,
      $$AssessmentTypesTableFilterComposer,
      $$AssessmentTypesTableOrderingComposer,
      $$AssessmentTypesTableAnnotationComposer,
      $$AssessmentTypesTableCreateCompanionBuilder,
      $$AssessmentTypesTableUpdateCompanionBuilder,
      (AssessmentTypeRecord, $$AssessmentTypesTableReferences),
      AssessmentTypeRecord,
      PrefetchHooks Function({bool assessmentSessionsRefs})
    >;
typedef $$AssessmentSessionsTableCreateCompanionBuilder =
    AssessmentSessionsCompanion Function({
      required String id,
      required String profileId,
      required String assessmentTypeId,
      Value<String> activityCode,
      Value<int> activityVersion,
      Value<int> trialSeed,
      Value<String?> sessionPlanJson,
      Value<int> activeElapsedMs,
      required String localeUsed,
      Value<bool> assistedByCaregiver,
      Value<String> status,
      required int startedAt,
      Value<int?> completedAt,
      Value<int?> totalDurationMs,
      Value<int> rowid,
    });
typedef $$AssessmentSessionsTableUpdateCompanionBuilder =
    AssessmentSessionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> assessmentTypeId,
      Value<String> activityCode,
      Value<int> activityVersion,
      Value<int> trialSeed,
      Value<String?> sessionPlanJson,
      Value<int> activeElapsedMs,
      Value<String> localeUsed,
      Value<bool> assistedByCaregiver,
      Value<String> status,
      Value<int> startedAt,
      Value<int?> completedAt,
      Value<int?> totalDurationMs,
      Value<int> rowid,
    });

final class $$AssessmentSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AssessmentSessionsTable,
          AssessmentSessionRecord
        > {
  $$AssessmentSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias(
        $_aliasNameGenerator(
          db.assessmentSessions.profileId,
          db.userProfiles.id,
        ),
      );

  $$UserProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$UserProfilesTableTableManager(
      $_db,
      $_db.userProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AssessmentTypesTable _assessmentTypeIdTable(_$AppDatabase db) =>
      db.assessmentTypes.createAlias(
        $_aliasNameGenerator(
          db.assessmentSessions.assessmentTypeId,
          db.assessmentTypes.id,
        ),
      );

  $$AssessmentTypesTableProcessedTableManager get assessmentTypeId {
    final $_column = $_itemColumn<String>('assessment_type_id')!;

    final manager = $$AssessmentTypesTableTableManager(
      $_db,
      $_db.assessmentTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assessmentTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AssessmentResponsesTable,
    List<AssessmentResponseRecord>
  >
  _assessmentResponsesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.assessmentResponses,
        aliasName: $_aliasNameGenerator(
          db.assessmentSessions.id,
          db.assessmentResponses.sessionId,
        ),
      );

  $$AssessmentResponsesTableProcessedTableManager get assessmentResponsesRefs {
    final manager = $$AssessmentResponsesTableTableManager(
      $_db,
      $_db.assessmentResponses,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _assessmentResponsesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PerformanceFeaturesTable,
    List<PerformanceFeatureRecord>
  >
  _performanceFeaturesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.performanceFeatures,
        aliasName: $_aliasNameGenerator(
          db.assessmentSessions.id,
          db.performanceFeatures.sessionId,
        ),
      );

  $$PerformanceFeaturesTableProcessedTableManager get performanceFeaturesRefs {
    final manager = $$PerformanceFeaturesTableTableManager(
      $_db,
      $_db.performanceFeatures,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _performanceFeaturesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnalysisResultsTable, List<AnalysisResultRecord>>
  _analysisResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisResults,
    aliasName: $_aliasNameGenerator(
      db.assessmentSessions.id,
      db.analysisResults.sessionId,
    ),
  );

  $$AnalysisResultsTableProcessedTableManager get analysisResultsRefs {
    final manager = $$AnalysisResultsTableTableManager(
      $_db,
      $_db.analysisResults,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _analysisResultsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssessmentSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $AssessmentSessionsTable> {
  $$AssessmentSessionsTableFilterComposer({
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

  ColumnFilters<String> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activityVersion => $composableBuilder(
    column: $table.activityVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trialSeed => $composableBuilder(
    column: $table.trialSeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionPlanJson => $composableBuilder(
    column: $table.sessionPlanJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeElapsedMs => $composableBuilder(
    column: $table.activeElapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localeUsed => $composableBuilder(
    column: $table.localeUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get assistedByCaregiver => $composableBuilder(
    column: $table.assistedByCaregiver,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDurationMs => $composableBuilder(
    column: $table.totalDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfilesTableFilterComposer get profileId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableFilterComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssessmentTypesTableFilterComposer get assessmentTypeId {
    final $$AssessmentTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assessmentTypeId,
      referencedTable: $db.assessmentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentTypesTableFilterComposer(
            $db: $db,
            $table: $db.assessmentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> assessmentResponsesRefs(
    Expression<bool> Function($$AssessmentResponsesTableFilterComposer f) f,
  ) {
    final $$AssessmentResponsesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assessmentResponses,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentResponsesTableFilterComposer(
            $db: $db,
            $table: $db.assessmentResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> performanceFeaturesRefs(
    Expression<bool> Function($$PerformanceFeaturesTableFilterComposer f) f,
  ) {
    final $$PerformanceFeaturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.performanceFeatures,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerformanceFeaturesTableFilterComposer(
            $db: $db,
            $table: $db.performanceFeatures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> analysisResultsRefs(
    Expression<bool> Function($$AnalysisResultsTableFilterComposer f) f,
  ) {
    final $$AnalysisResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableFilterComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssessmentSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssessmentSessionsTable> {
  $$AssessmentSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activityVersion => $composableBuilder(
    column: $table.activityVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trialSeed => $composableBuilder(
    column: $table.trialSeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionPlanJson => $composableBuilder(
    column: $table.sessionPlanJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeElapsedMs => $composableBuilder(
    column: $table.activeElapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeUsed => $composableBuilder(
    column: $table.localeUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get assistedByCaregiver => $composableBuilder(
    column: $table.assistedByCaregiver,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDurationMs => $composableBuilder(
    column: $table.totalDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfilesTableOrderingComposer get profileId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssessmentTypesTableOrderingComposer get assessmentTypeId {
    final $$AssessmentTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assessmentTypeId,
      referencedTable: $db.assessmentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentTypesTableOrderingComposer(
            $db: $db,
            $table: $db.assessmentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssessmentSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssessmentSessionsTable> {
  $$AssessmentSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activityVersion => $composableBuilder(
    column: $table.activityVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trialSeed =>
      $composableBuilder(column: $table.trialSeed, builder: (column) => column);

  GeneratedColumn<String> get sessionPlanJson => $composableBuilder(
    column: $table.sessionPlanJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeElapsedMs => $composableBuilder(
    column: $table.activeElapsedMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localeUsed => $composableBuilder(
    column: $table.localeUsed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get assistedByCaregiver => $composableBuilder(
    column: $table.assistedByCaregiver,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDurationMs => $composableBuilder(
    column: $table.totalDurationMs,
    builder: (column) => column,
  );

  $$UserProfilesTableAnnotationComposer get profileId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssessmentTypesTableAnnotationComposer get assessmentTypeId {
    final $$AssessmentTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assessmentTypeId,
      referencedTable: $db.assessmentTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.assessmentTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> assessmentResponsesRefs<T extends Object>(
    Expression<T> Function($$AssessmentResponsesTableAnnotationComposer a) f,
  ) {
    final $$AssessmentResponsesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.assessmentResponses,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentResponsesTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentResponses,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> performanceFeaturesRefs<T extends Object>(
    Expression<T> Function($$PerformanceFeaturesTableAnnotationComposer a) f,
  ) {
    final $$PerformanceFeaturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.performanceFeatures,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PerformanceFeaturesTableAnnotationComposer(
                $db: $db,
                $table: $db.performanceFeatures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> analysisResultsRefs<T extends Object>(
    Expression<T> Function($$AnalysisResultsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssessmentSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssessmentSessionsTable,
          AssessmentSessionRecord,
          $$AssessmentSessionsTableFilterComposer,
          $$AssessmentSessionsTableOrderingComposer,
          $$AssessmentSessionsTableAnnotationComposer,
          $$AssessmentSessionsTableCreateCompanionBuilder,
          $$AssessmentSessionsTableUpdateCompanionBuilder,
          (AssessmentSessionRecord, $$AssessmentSessionsTableReferences),
          AssessmentSessionRecord,
          PrefetchHooks Function({
            bool profileId,
            bool assessmentTypeId,
            bool assessmentResponsesRefs,
            bool performanceFeaturesRefs,
            bool analysisResultsRefs,
          })
        > {
  $$AssessmentSessionsTableTableManager(
    _$AppDatabase db,
    $AssessmentSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AssessmentSessionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$AssessmentSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AssessmentSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> assessmentTypeId = const Value.absent(),
                Value<String> activityCode = const Value.absent(),
                Value<int> activityVersion = const Value.absent(),
                Value<int> trialSeed = const Value.absent(),
                Value<String?> sessionPlanJson = const Value.absent(),
                Value<int> activeElapsedMs = const Value.absent(),
                Value<String> localeUsed = const Value.absent(),
                Value<bool> assistedByCaregiver = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> totalDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssessmentSessionsCompanion(
                id: id,
                profileId: profileId,
                assessmentTypeId: assessmentTypeId,
                activityCode: activityCode,
                activityVersion: activityVersion,
                trialSeed: trialSeed,
                sessionPlanJson: sessionPlanJson,
                activeElapsedMs: activeElapsedMs,
                localeUsed: localeUsed,
                assistedByCaregiver: assistedByCaregiver,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                totalDurationMs: totalDurationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String assessmentTypeId,
                Value<String> activityCode = const Value.absent(),
                Value<int> activityVersion = const Value.absent(),
                Value<int> trialSeed = const Value.absent(),
                Value<String?> sessionPlanJson = const Value.absent(),
                Value<int> activeElapsedMs = const Value.absent(),
                required String localeUsed,
                Value<bool> assistedByCaregiver = const Value.absent(),
                Value<String> status = const Value.absent(),
                required int startedAt,
                Value<int?> completedAt = const Value.absent(),
                Value<int?> totalDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssessmentSessionsCompanion.insert(
                id: id,
                profileId: profileId,
                assessmentTypeId: assessmentTypeId,
                activityCode: activityCode,
                activityVersion: activityVersion,
                trialSeed: trialSeed,
                sessionPlanJson: sessionPlanJson,
                activeElapsedMs: activeElapsedMs,
                localeUsed: localeUsed,
                assistedByCaregiver: assistedByCaregiver,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                totalDurationMs: totalDurationMs,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AssessmentSessionsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            profileId = false,
            assessmentTypeId = false,
            assessmentResponsesRefs = false,
            performanceFeaturesRefs = false,
            analysisResultsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (assessmentResponsesRefs) db.assessmentResponses,
                if (performanceFeaturesRefs) db.performanceFeatures,
                if (analysisResultsRefs) db.analysisResults,
              ],
              addJoins: <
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
                if (profileId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$AssessmentSessionsTableReferences
                                ._profileIdTable(db),
                            referencedColumn:
                                $$AssessmentSessionsTableReferences
                                    ._profileIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (assessmentTypeId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.assessmentTypeId,
                            referencedTable: $$AssessmentSessionsTableReferences
                                ._assessmentTypeIdTable(db),
                            referencedColumn:
                                $$AssessmentSessionsTableReferences
                                    ._assessmentTypeIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (assessmentResponsesRefs)
                    await $_getPrefetchedData<
                      AssessmentSessionRecord,
                      $AssessmentSessionsTable,
                      AssessmentResponseRecord
                    >(
                      currentTable: table,
                      referencedTable: $$AssessmentSessionsTableReferences
                          ._assessmentResponsesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$AssessmentSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).assessmentResponsesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.sessionId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (performanceFeaturesRefs)
                    await $_getPrefetchedData<
                      AssessmentSessionRecord,
                      $AssessmentSessionsTable,
                      PerformanceFeatureRecord
                    >(
                      currentTable: table,
                      referencedTable: $$AssessmentSessionsTableReferences
                          ._performanceFeaturesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$AssessmentSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).performanceFeaturesRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.sessionId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (analysisResultsRefs)
                    await $_getPrefetchedData<
                      AssessmentSessionRecord,
                      $AssessmentSessionsTable,
                      AnalysisResultRecord
                    >(
                      currentTable: table,
                      referencedTable: $$AssessmentSessionsTableReferences
                          ._analysisResultsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$AssessmentSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisResultsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.sessionId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AssessmentSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssessmentSessionsTable,
      AssessmentSessionRecord,
      $$AssessmentSessionsTableFilterComposer,
      $$AssessmentSessionsTableOrderingComposer,
      $$AssessmentSessionsTableAnnotationComposer,
      $$AssessmentSessionsTableCreateCompanionBuilder,
      $$AssessmentSessionsTableUpdateCompanionBuilder,
      (AssessmentSessionRecord, $$AssessmentSessionsTableReferences),
      AssessmentSessionRecord,
      PrefetchHooks Function({
        bool profileId,
        bool assessmentTypeId,
        bool assessmentResponsesRefs,
        bool performanceFeaturesRefs,
        bool analysisResultsRefs,
      })
    >;
typedef $$AssessmentResponsesTableCreateCompanionBuilder =
    AssessmentResponsesCompanion Function({
      required String id,
      required String sessionId,
      required String trialKey,
      required int sequenceOrder,
      Value<int> attemptNumber,
      required bool isCorrect,
      Value<bool> isMissed,
      required int responseTimeMs,
      Value<String?> responsePayloadJson,
      required int respondedAt,
      Value<int> rowid,
    });
typedef $$AssessmentResponsesTableUpdateCompanionBuilder =
    AssessmentResponsesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> trialKey,
      Value<int> sequenceOrder,
      Value<int> attemptNumber,
      Value<bool> isCorrect,
      Value<bool> isMissed,
      Value<int> responseTimeMs,
      Value<String?> responsePayloadJson,
      Value<int> respondedAt,
      Value<int> rowid,
    });

final class $$AssessmentResponsesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AssessmentResponsesTable,
          AssessmentResponseRecord
        > {
  $$AssessmentResponsesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AssessmentSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.assessmentSessions.createAlias(
        $_aliasNameGenerator(
          db.assessmentResponses.sessionId,
          db.assessmentSessions.id,
        ),
      );

  $$AssessmentSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$AssessmentSessionsTableTableManager(
      $_db,
      $_db.assessmentSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AssessmentResponsesTableFilterComposer
    extends Composer<_$AppDatabase, $AssessmentResponsesTable> {
  $$AssessmentResponsesTableFilterComposer({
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

  ColumnFilters<String> get trialKey => $composableBuilder(
    column: $table.trialKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequenceOrder => $composableBuilder(
    column: $table.sequenceOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMissed => $composableBuilder(
    column: $table.isMissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responsePayloadJson => $composableBuilder(
    column: $table.responsePayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AssessmentSessionsTableFilterComposer get sessionId {
    final $$AssessmentSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableFilterComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssessmentResponsesTableOrderingComposer
    extends Composer<_$AppDatabase, $AssessmentResponsesTable> {
  $$AssessmentResponsesTableOrderingComposer({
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

  ColumnOrderings<String> get trialKey => $composableBuilder(
    column: $table.trialKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequenceOrder => $composableBuilder(
    column: $table.sequenceOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMissed => $composableBuilder(
    column: $table.isMissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responsePayloadJson => $composableBuilder(
    column: $table.responsePayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssessmentSessionsTableOrderingComposer get sessionId {
    final $$AssessmentSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssessmentResponsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssessmentResponsesTable> {
  $$AssessmentResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trialKey =>
      $composableBuilder(column: $table.trialKey, builder: (column) => column);

  GeneratedColumn<int> get sequenceOrder => $composableBuilder(
    column: $table.sequenceOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<bool> get isMissed =>
      $composableBuilder(column: $table.isMissed, builder: (column) => column);

  GeneratedColumn<int> get responseTimeMs => $composableBuilder(
    column: $table.responseTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get responsePayloadJson => $composableBuilder(
    column: $table.responsePayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => column,
  );

  $$AssessmentSessionsTableAnnotationComposer get sessionId {
    final $$AssessmentSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.assessmentSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AssessmentResponsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssessmentResponsesTable,
          AssessmentResponseRecord,
          $$AssessmentResponsesTableFilterComposer,
          $$AssessmentResponsesTableOrderingComposer,
          $$AssessmentResponsesTableAnnotationComposer,
          $$AssessmentResponsesTableCreateCompanionBuilder,
          $$AssessmentResponsesTableUpdateCompanionBuilder,
          (AssessmentResponseRecord, $$AssessmentResponsesTableReferences),
          AssessmentResponseRecord,
          PrefetchHooks Function({bool sessionId})
        > {
  $$AssessmentResponsesTableTableManager(
    _$AppDatabase db,
    $AssessmentResponsesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AssessmentResponsesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$AssessmentResponsesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AssessmentResponsesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> trialKey = const Value.absent(),
                Value<int> sequenceOrder = const Value.absent(),
                Value<int> attemptNumber = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<bool> isMissed = const Value.absent(),
                Value<int> responseTimeMs = const Value.absent(),
                Value<String?> responsePayloadJson = const Value.absent(),
                Value<int> respondedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssessmentResponsesCompanion(
                id: id,
                sessionId: sessionId,
                trialKey: trialKey,
                sequenceOrder: sequenceOrder,
                attemptNumber: attemptNumber,
                isCorrect: isCorrect,
                isMissed: isMissed,
                responseTimeMs: responseTimeMs,
                responsePayloadJson: responsePayloadJson,
                respondedAt: respondedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String trialKey,
                required int sequenceOrder,
                Value<int> attemptNumber = const Value.absent(),
                required bool isCorrect,
                Value<bool> isMissed = const Value.absent(),
                required int responseTimeMs,
                Value<String?> responsePayloadJson = const Value.absent(),
                required int respondedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssessmentResponsesCompanion.insert(
                id: id,
                sessionId: sessionId,
                trialKey: trialKey,
                sequenceOrder: sequenceOrder,
                attemptNumber: attemptNumber,
                isCorrect: isCorrect,
                isMissed: isMissed,
                responseTimeMs: responseTimeMs,
                responsePayloadJson: responsePayloadJson,
                respondedAt: respondedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AssessmentResponsesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (sessionId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable:
                                $$AssessmentResponsesTableReferences
                                    ._sessionIdTable(db),
                            referencedColumn:
                                $$AssessmentResponsesTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                          )
                          as T;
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

typedef $$AssessmentResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssessmentResponsesTable,
      AssessmentResponseRecord,
      $$AssessmentResponsesTableFilterComposer,
      $$AssessmentResponsesTableOrderingComposer,
      $$AssessmentResponsesTableAnnotationComposer,
      $$AssessmentResponsesTableCreateCompanionBuilder,
      $$AssessmentResponsesTableUpdateCompanionBuilder,
      (AssessmentResponseRecord, $$AssessmentResponsesTableReferences),
      AssessmentResponseRecord,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$PerformanceFeaturesTableCreateCompanionBuilder =
    PerformanceFeaturesCompanion Function({
      required String id,
      required String sessionId,
      required int correctCount,
      required int incorrectCount,
      required int missedCount,
      Value<int> validTimedResponseCount,
      required double accuracyPct,
      required double meanRtMs,
      required double medianRtMs,
      required double rtStdMs,
      required int completionTimeMs,
      required double responseConsistencyIndex,
      required int computedAt,
      Value<int> rowid,
    });
typedef $$PerformanceFeaturesTableUpdateCompanionBuilder =
    PerformanceFeaturesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> correctCount,
      Value<int> incorrectCount,
      Value<int> missedCount,
      Value<int> validTimedResponseCount,
      Value<double> accuracyPct,
      Value<double> meanRtMs,
      Value<double> medianRtMs,
      Value<double> rtStdMs,
      Value<int> completionTimeMs,
      Value<double> responseConsistencyIndex,
      Value<int> computedAt,
      Value<int> rowid,
    });

final class $$PerformanceFeaturesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PerformanceFeaturesTable,
          PerformanceFeatureRecord
        > {
  $$PerformanceFeaturesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AssessmentSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.assessmentSessions.createAlias(
        $_aliasNameGenerator(
          db.performanceFeatures.sessionId,
          db.assessmentSessions.id,
        ),
      );

  $$AssessmentSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$AssessmentSessionsTableTableManager(
      $_db,
      $_db.assessmentSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AnalysisResultsTable, List<AnalysisResultRecord>>
  _analysisResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisResults,
    aliasName: $_aliasNameGenerator(
      db.performanceFeatures.id,
      db.analysisResults.featureId,
    ),
  );

  $$AnalysisResultsTableProcessedTableManager get analysisResultsRefs {
    final manager = $$AnalysisResultsTableTableManager(
      $_db,
      $_db.analysisResults,
    ).filter((f) => f.featureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _analysisResultsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PerformanceFeaturesTableFilterComposer
    extends Composer<_$AppDatabase, $PerformanceFeaturesTable> {
  $$PerformanceFeaturesTableFilterComposer({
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

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get missedCount => $composableBuilder(
    column: $table.missedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validTimedResponseCount => $composableBuilder(
    column: $table.validTimedResponseCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyPct => $composableBuilder(
    column: $table.accuracyPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get meanRtMs => $composableBuilder(
    column: $table.meanRtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get medianRtMs => $composableBuilder(
    column: $table.medianRtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rtStdMs => $composableBuilder(
    column: $table.rtStdMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get responseConsistencyIndex => $composableBuilder(
    column: $table.responseConsistencyIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AssessmentSessionsTableFilterComposer get sessionId {
    final $$AssessmentSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableFilterComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> analysisResultsRefs(
    Expression<bool> Function($$AnalysisResultsTableFilterComposer f) f,
  ) {
    final $$AnalysisResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.featureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableFilterComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerformanceFeaturesTableOrderingComposer
    extends Composer<_$AppDatabase, $PerformanceFeaturesTable> {
  $$PerformanceFeaturesTableOrderingComposer({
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

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get missedCount => $composableBuilder(
    column: $table.missedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validTimedResponseCount => $composableBuilder(
    column: $table.validTimedResponseCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyPct => $composableBuilder(
    column: $table.accuracyPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get meanRtMs => $composableBuilder(
    column: $table.meanRtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get medianRtMs => $composableBuilder(
    column: $table.medianRtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rtStdMs => $composableBuilder(
    column: $table.rtStdMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get responseConsistencyIndex => $composableBuilder(
    column: $table.responseConsistencyIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssessmentSessionsTableOrderingComposer get sessionId {
    final $$AssessmentSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerformanceFeaturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerformanceFeaturesTable> {
  $$PerformanceFeaturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectCount => $composableBuilder(
    column: $table.incorrectCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get missedCount => $composableBuilder(
    column: $table.missedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get validTimedResponseCount => $composableBuilder(
    column: $table.validTimedResponseCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get accuracyPct => $composableBuilder(
    column: $table.accuracyPct,
    builder: (column) => column,
  );

  GeneratedColumn<double> get meanRtMs =>
      $composableBuilder(column: $table.meanRtMs, builder: (column) => column);

  GeneratedColumn<double> get medianRtMs => $composableBuilder(
    column: $table.medianRtMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rtStdMs =>
      $composableBuilder(column: $table.rtStdMs, builder: (column) => column);

  GeneratedColumn<int> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get responseConsistencyIndex => $composableBuilder(
    column: $table.responseConsistencyIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => column,
  );

  $$AssessmentSessionsTableAnnotationComposer get sessionId {
    final $$AssessmentSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.assessmentSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> analysisResultsRefs<T extends Object>(
    Expression<T> Function($$AnalysisResultsTableAnnotationComposer a) f,
  ) {
    final $$AnalysisResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResults,
      getReferencedColumn: (t) => t.featureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerformanceFeaturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerformanceFeaturesTable,
          PerformanceFeatureRecord,
          $$PerformanceFeaturesTableFilterComposer,
          $$PerformanceFeaturesTableOrderingComposer,
          $$PerformanceFeaturesTableAnnotationComposer,
          $$PerformanceFeaturesTableCreateCompanionBuilder,
          $$PerformanceFeaturesTableUpdateCompanionBuilder,
          (PerformanceFeatureRecord, $$PerformanceFeaturesTableReferences),
          PerformanceFeatureRecord,
          PrefetchHooks Function({bool sessionId, bool analysisResultsRefs})
        > {
  $$PerformanceFeaturesTableTableManager(
    _$AppDatabase db,
    $PerformanceFeaturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PerformanceFeaturesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$PerformanceFeaturesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$PerformanceFeaturesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> incorrectCount = const Value.absent(),
                Value<int> missedCount = const Value.absent(),
                Value<int> validTimedResponseCount = const Value.absent(),
                Value<double> accuracyPct = const Value.absent(),
                Value<double> meanRtMs = const Value.absent(),
                Value<double> medianRtMs = const Value.absent(),
                Value<double> rtStdMs = const Value.absent(),
                Value<int> completionTimeMs = const Value.absent(),
                Value<double> responseConsistencyIndex = const Value.absent(),
                Value<int> computedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerformanceFeaturesCompanion(
                id: id,
                sessionId: sessionId,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                missedCount: missedCount,
                validTimedResponseCount: validTimedResponseCount,
                accuracyPct: accuracyPct,
                meanRtMs: meanRtMs,
                medianRtMs: medianRtMs,
                rtStdMs: rtStdMs,
                completionTimeMs: completionTimeMs,
                responseConsistencyIndex: responseConsistencyIndex,
                computedAt: computedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int correctCount,
                required int incorrectCount,
                required int missedCount,
                Value<int> validTimedResponseCount = const Value.absent(),
                required double accuracyPct,
                required double meanRtMs,
                required double medianRtMs,
                required double rtStdMs,
                required int completionTimeMs,
                required double responseConsistencyIndex,
                required int computedAt,
                Value<int> rowid = const Value.absent(),
              }) => PerformanceFeaturesCompanion.insert(
                id: id,
                sessionId: sessionId,
                correctCount: correctCount,
                incorrectCount: incorrectCount,
                missedCount: missedCount,
                validTimedResponseCount: validTimedResponseCount,
                accuracyPct: accuracyPct,
                meanRtMs: meanRtMs,
                medianRtMs: medianRtMs,
                rtStdMs: rtStdMs,
                completionTimeMs: completionTimeMs,
                responseConsistencyIndex: responseConsistencyIndex,
                computedAt: computedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$PerformanceFeaturesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            sessionId = false,
            analysisResultsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (analysisResultsRefs) db.analysisResults,
              ],
              addJoins: <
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
                if (sessionId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable:
                                $$PerformanceFeaturesTableReferences
                                    ._sessionIdTable(db),
                            referencedColumn:
                                $$PerformanceFeaturesTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (analysisResultsRefs)
                    await $_getPrefetchedData<
                      PerformanceFeatureRecord,
                      $PerformanceFeaturesTable,
                      AnalysisResultRecord
                    >(
                      currentTable: table,
                      referencedTable: $$PerformanceFeaturesTableReferences
                          ._analysisResultsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$PerformanceFeaturesTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisResultsRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.featureId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PerformanceFeaturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerformanceFeaturesTable,
      PerformanceFeatureRecord,
      $$PerformanceFeaturesTableFilterComposer,
      $$PerformanceFeaturesTableOrderingComposer,
      $$PerformanceFeaturesTableAnnotationComposer,
      $$PerformanceFeaturesTableCreateCompanionBuilder,
      $$PerformanceFeaturesTableUpdateCompanionBuilder,
      (PerformanceFeatureRecord, $$PerformanceFeaturesTableReferences),
      PerformanceFeatureRecord,
      PrefetchHooks Function({bool sessionId, bool analysisResultsRefs})
    >;
typedef $$AnalysisResultsTableCreateCompanionBuilder =
    AnalysisResultsCompanion Function({
      required String id,
      required String sessionId,
      required String featureId,
      required String summaryBand,
      Value<double?> baselineDeltaAccuracy,
      Value<double?> baselineDeltaRtMs,
      required String explanationJson,
      required String engineVersion,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AnalysisResultsTableUpdateCompanionBuilder =
    AnalysisResultsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> featureId,
      Value<String> summaryBand,
      Value<double?> baselineDeltaAccuracy,
      Value<double?> baselineDeltaRtMs,
      Value<String> explanationJson,
      Value<String> engineVersion,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$AnalysisResultsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AnalysisResultsTable,
          AnalysisResultRecord
        > {
  $$AnalysisResultsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AssessmentSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.assessmentSessions.createAlias(
        $_aliasNameGenerator(
          db.analysisResults.sessionId,
          db.assessmentSessions.id,
        ),
      );

  $$AssessmentSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$AssessmentSessionsTableTableManager(
      $_db,
      $_db.assessmentSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PerformanceFeaturesTable _featureIdTable(_$AppDatabase db) =>
      db.performanceFeatures.createAlias(
        $_aliasNameGenerator(
          db.analysisResults.featureId,
          db.performanceFeatures.id,
        ),
      );

  $$PerformanceFeaturesTableProcessedTableManager get featureId {
    final $_column = $_itemColumn<String>('feature_id')!;

    final manager = $$PerformanceFeaturesTableTableManager(
      $_db,
      $_db.performanceFeatures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_featureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnalysisResultsTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableFilterComposer({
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

  ColumnFilters<String> get summaryBand => $composableBuilder(
    column: $table.summaryBand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineDeltaAccuracy => $composableBuilder(
    column: $table.baselineDeltaAccuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineDeltaRtMs => $composableBuilder(
    column: $table.baselineDeltaRtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AssessmentSessionsTableFilterComposer get sessionId {
    final $$AssessmentSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableFilterComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerformanceFeaturesTableFilterComposer get featureId {
    final $$PerformanceFeaturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.featureId,
      referencedTable: $db.performanceFeatures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerformanceFeaturesTableFilterComposer(
            $db: $db,
            $table: $db.performanceFeatures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableOrderingComposer({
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

  ColumnOrderings<String> get summaryBand => $composableBuilder(
    column: $table.summaryBand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineDeltaAccuracy => $composableBuilder(
    column: $table.baselineDeltaAccuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineDeltaRtMs => $composableBuilder(
    column: $table.baselineDeltaRtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssessmentSessionsTableOrderingComposer get sessionId {
    final $$AssessmentSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.assessmentSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssessmentSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.assessmentSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerformanceFeaturesTableOrderingComposer get featureId {
    final $$PerformanceFeaturesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.featureId,
          referencedTable: $db.performanceFeatures,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PerformanceFeaturesTableOrderingComposer(
                $db: $db,
                $table: $db.performanceFeatures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AnalysisResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTable> {
  $$AnalysisResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get summaryBand => $composableBuilder(
    column: $table.summaryBand,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineDeltaAccuracy => $composableBuilder(
    column: $table.baselineDeltaAccuracy,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineDeltaRtMs => $composableBuilder(
    column: $table.baselineDeltaRtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationJson => $composableBuilder(
    column: $table.explanationJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AssessmentSessionsTableAnnotationComposer get sessionId {
    final $$AssessmentSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.assessmentSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssessmentSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.assessmentSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$PerformanceFeaturesTableAnnotationComposer get featureId {
    final $$PerformanceFeaturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.featureId,
          referencedTable: $db.performanceFeatures,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PerformanceFeaturesTableAnnotationComposer(
                $db: $db,
                $table: $db.performanceFeatures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AnalysisResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisResultsTable,
          AnalysisResultRecord,
          $$AnalysisResultsTableFilterComposer,
          $$AnalysisResultsTableOrderingComposer,
          $$AnalysisResultsTableAnnotationComposer,
          $$AnalysisResultsTableCreateCompanionBuilder,
          $$AnalysisResultsTableUpdateCompanionBuilder,
          (AnalysisResultRecord, $$AnalysisResultsTableReferences),
          AnalysisResultRecord,
          PrefetchHooks Function({bool sessionId, bool featureId})
        > {
  $$AnalysisResultsTableTableManager(
    _$AppDatabase db,
    $AnalysisResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$AnalysisResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AnalysisResultsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AnalysisResultsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> featureId = const Value.absent(),
                Value<String> summaryBand = const Value.absent(),
                Value<double?> baselineDeltaAccuracy = const Value.absent(),
                Value<double?> baselineDeltaRtMs = const Value.absent(),
                Value<String> explanationJson = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysisResultsCompanion(
                id: id,
                sessionId: sessionId,
                featureId: featureId,
                summaryBand: summaryBand,
                baselineDeltaAccuracy: baselineDeltaAccuracy,
                baselineDeltaRtMs: baselineDeltaRtMs,
                explanationJson: explanationJson,
                engineVersion: engineVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String featureId,
                required String summaryBand,
                Value<double?> baselineDeltaAccuracy = const Value.absent(),
                Value<double?> baselineDeltaRtMs = const Value.absent(),
                required String explanationJson,
                required String engineVersion,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AnalysisResultsCompanion.insert(
                id: id,
                sessionId: sessionId,
                featureId: featureId,
                summaryBand: summaryBand,
                baselineDeltaAccuracy: baselineDeltaAccuracy,
                baselineDeltaRtMs: baselineDeltaRtMs,
                explanationJson: explanationJson,
                engineVersion: engineVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AnalysisResultsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({sessionId = false, featureId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (sessionId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$AnalysisResultsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn:
                                $$AnalysisResultsTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (featureId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.featureId,
                            referencedTable: $$AnalysisResultsTableReferences
                                ._featureIdTable(db),
                            referencedColumn:
                                $$AnalysisResultsTableReferences
                                    ._featureIdTable(db)
                                    .id,
                          )
                          as T;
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

typedef $$AnalysisResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisResultsTable,
      AnalysisResultRecord,
      $$AnalysisResultsTableFilterComposer,
      $$AnalysisResultsTableOrderingComposer,
      $$AnalysisResultsTableAnnotationComposer,
      $$AnalysisResultsTableCreateCompanionBuilder,
      $$AnalysisResultsTableUpdateCompanionBuilder,
      (AnalysisResultRecord, $$AnalysisResultsTableReferences),
      AnalysisResultRecord,
      PrefetchHooks Function({bool sessionId, bool featureId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$AssessmentTypesTableTableManager get assessmentTypes =>
      $$AssessmentTypesTableTableManager(_db, _db.assessmentTypes);
  $$AssessmentSessionsTableTableManager get assessmentSessions =>
      $$AssessmentSessionsTableTableManager(_db, _db.assessmentSessions);
  $$AssessmentResponsesTableTableManager get assessmentResponses =>
      $$AssessmentResponsesTableTableManager(_db, _db.assessmentResponses);
  $$PerformanceFeaturesTableTableManager get performanceFeatures =>
      $$PerformanceFeaturesTableTableManager(_db, _db.performanceFeatures);
  $$AnalysisResultsTableTableManager get analysisResults =>
      $$AnalysisResultsTableTableManager(_db, _db.analysisResults);
}
