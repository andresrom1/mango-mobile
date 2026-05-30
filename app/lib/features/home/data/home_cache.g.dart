// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_cache.dart';

// ignore_for_file: type=lint
class $HomeSnapshotsTable extends HomeSnapshots
    with TableInfo<$HomeSnapshotsTable, HomeSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HomeSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [email, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'home_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<HomeSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {email};
  @override
  HomeSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HomeSnapshotRow(
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $HomeSnapshotsTable createAlias(String alias) {
    return $HomeSnapshotsTable(attachedDatabase, alias);
  }
}

class HomeSnapshotRow extends DataClass implements Insertable<HomeSnapshotRow> {
  final String email;
  final String payload;
  final DateTime fetchedAt;
  const HomeSnapshotRow({
    required this.email,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['email'] = Variable<String>(email);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  HomeSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return HomeSnapshotsCompanion(
      email: Value(email),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory HomeSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HomeSnapshotRow(
      email: serializer.fromJson<String>(json['email']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'email': serializer.toJson<String>(email),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  HomeSnapshotRow copyWith({
    String? email,
    String? payload,
    DateTime? fetchedAt,
  }) => HomeSnapshotRow(
    email: email ?? this.email,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  HomeSnapshotRow copyWithCompanion(HomeSnapshotsCompanion data) {
    return HomeSnapshotRow(
      email: data.email.present ? data.email.value : this.email,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HomeSnapshotRow(')
          ..write('email: $email, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(email, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HomeSnapshotRow &&
          other.email == this.email &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class HomeSnapshotsCompanion extends UpdateCompanion<HomeSnapshotRow> {
  final Value<String> email;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const HomeSnapshotsCompanion({
    this.email = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HomeSnapshotsCompanion.insert({
    required String email,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : email = Value(email),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<HomeSnapshotRow> custom({
    Expression<String>? email,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (email != null) 'email': email,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HomeSnapshotsCompanion copyWith({
    Value<String>? email,
    Value<String>? payload,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return HomeSnapshotsCompanion(
      email: email ?? this.email,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HomeSnapshotsCompanion(')
          ..write('email: $email, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentVehiclesTable extends DocumentVehicles
    with TableInfo<$DocumentVehiclesTable, DocumentVehicleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentVehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patenteMeta = const VerificationMeta(
    'patente',
  );
  @override
  late final GeneratedColumn<String> patente = GeneratedColumn<String>(
    'patente',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, email, patente, alias, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentVehicleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('patente')) {
      context.handle(
        _patenteMeta,
        patente.isAcceptableOrUnknown(data['patente']!, _patenteMeta),
      );
    } else if (isInserting) {
      context.missing(_patenteMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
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
  DocumentVehicleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentVehicleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      patente: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patente'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DocumentVehiclesTable createAlias(String alias) {
    return $DocumentVehiclesTable(attachedDatabase, alias);
  }
}

class DocumentVehicleRow extends DataClass
    implements Insertable<DocumentVehicleRow> {
  final String id;
  final String email;
  final String patente;
  final String? alias;
  final DateTime createdAt;
  const DocumentVehicleRow({
    required this.id,
    required this.email,
    required this.patente,
    this.alias,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['patente'] = Variable<String>(patente);
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DocumentVehiclesCompanion toCompanion(bool nullToAbsent) {
    return DocumentVehiclesCompanion(
      id: Value(id),
      email: Value(email),
      patente: Value(patente),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      createdAt: Value(createdAt),
    );
  }

  factory DocumentVehicleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentVehicleRow(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      patente: serializer.fromJson<String>(json['patente']),
      alias: serializer.fromJson<String?>(json['alias']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'patente': serializer.toJson<String>(patente),
      'alias': serializer.toJson<String?>(alias),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DocumentVehicleRow copyWith({
    String? id,
    String? email,
    String? patente,
    Value<String?> alias = const Value.absent(),
    DateTime? createdAt,
  }) => DocumentVehicleRow(
    id: id ?? this.id,
    email: email ?? this.email,
    patente: patente ?? this.patente,
    alias: alias.present ? alias.value : this.alias,
    createdAt: createdAt ?? this.createdAt,
  );
  DocumentVehicleRow copyWithCompanion(DocumentVehiclesCompanion data) {
    return DocumentVehicleRow(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      patente: data.patente.present ? data.patente.value : this.patente,
      alias: data.alias.present ? data.alias.value : this.alias,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVehicleRow(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('patente: $patente, ')
          ..write('alias: $alias, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, email, patente, alias, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentVehicleRow &&
          other.id == this.id &&
          other.email == this.email &&
          other.patente == this.patente &&
          other.alias == this.alias &&
          other.createdAt == this.createdAt);
}

class DocumentVehiclesCompanion extends UpdateCompanion<DocumentVehicleRow> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> patente;
  final Value<String?> alias;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DocumentVehiclesCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.patente = const Value.absent(),
    this.alias = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentVehiclesCompanion.insert({
    required String id,
    required String email,
    required String patente,
    this.alias = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       patente = Value(patente),
       createdAt = Value(createdAt);
  static Insertable<DocumentVehicleRow> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? patente,
    Expression<String>? alias,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (patente != null) 'patente': patente,
      if (alias != null) 'alias': alias,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentVehiclesCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String>? patente,
    Value<String?>? alias,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DocumentVehiclesCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      patente: patente ?? this.patente,
      alias: alias ?? this.alias,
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
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (patente.present) {
      map['patente'] = Variable<String>(patente.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVehiclesCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('patente: $patente, ')
          ..write('alias: $alias, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentSlotsTable extends DocumentSlots
    with TableInfo<$DocumentSlotsTable, DocumentSlotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    slotId,
    email,
    vehicleId,
    kind,
    filename,
    mimeType,
    capturedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentSlotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIdMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slotId};
  @override
  DocumentSlotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentSlotRow(
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
    );
  }

  @override
  $DocumentSlotsTable createAlias(String alias) {
    return $DocumentSlotsTable(attachedDatabase, alias);
  }
}

class DocumentSlotRow extends DataClass implements Insertable<DocumentSlotRow> {
  final String slotId;
  final String email;
  final String? vehicleId;
  final String kind;
  final String filename;
  final String mimeType;
  final DateTime capturedAt;
  const DocumentSlotRow({
    required this.slotId,
    required this.email,
    this.vehicleId,
    required this.kind,
    required this.filename,
    required this.mimeType,
    required this.capturedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot_id'] = Variable<String>(slotId);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || vehicleId != null) {
      map['vehicle_id'] = Variable<String>(vehicleId);
    }
    map['kind'] = Variable<String>(kind);
    map['filename'] = Variable<String>(filename);
    map['mime_type'] = Variable<String>(mimeType);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    return map;
  }

  DocumentSlotsCompanion toCompanion(bool nullToAbsent) {
    return DocumentSlotsCompanion(
      slotId: Value(slotId),
      email: Value(email),
      vehicleId: vehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(vehicleId),
      kind: Value(kind),
      filename: Value(filename),
      mimeType: Value(mimeType),
      capturedAt: Value(capturedAt),
    );
  }

  factory DocumentSlotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentSlotRow(
      slotId: serializer.fromJson<String>(json['slotId']),
      email: serializer.fromJson<String>(json['email']),
      vehicleId: serializer.fromJson<String?>(json['vehicleId']),
      kind: serializer.fromJson<String>(json['kind']),
      filename: serializer.fromJson<String>(json['filename']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slotId': serializer.toJson<String>(slotId),
      'email': serializer.toJson<String>(email),
      'vehicleId': serializer.toJson<String?>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'filename': serializer.toJson<String>(filename),
      'mimeType': serializer.toJson<String>(mimeType),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
    };
  }

  DocumentSlotRow copyWith({
    String? slotId,
    String? email,
    Value<String?> vehicleId = const Value.absent(),
    String? kind,
    String? filename,
    String? mimeType,
    DateTime? capturedAt,
  }) => DocumentSlotRow(
    slotId: slotId ?? this.slotId,
    email: email ?? this.email,
    vehicleId: vehicleId.present ? vehicleId.value : this.vehicleId,
    kind: kind ?? this.kind,
    filename: filename ?? this.filename,
    mimeType: mimeType ?? this.mimeType,
    capturedAt: capturedAt ?? this.capturedAt,
  );
  DocumentSlotRow copyWithCompanion(DocumentSlotsCompanion data) {
    return DocumentSlotRow(
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      email: data.email.present ? data.email.value : this.email,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      filename: data.filename.present ? data.filename.value : this.filename,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentSlotRow(')
          ..write('slotId: $slotId, ')
          ..write('email: $email, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('filename: $filename, ')
          ..write('mimeType: $mimeType, ')
          ..write('capturedAt: $capturedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slotId,
    email,
    vehicleId,
    kind,
    filename,
    mimeType,
    capturedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentSlotRow &&
          other.slotId == this.slotId &&
          other.email == this.email &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.filename == this.filename &&
          other.mimeType == this.mimeType &&
          other.capturedAt == this.capturedAt);
}

class DocumentSlotsCompanion extends UpdateCompanion<DocumentSlotRow> {
  final Value<String> slotId;
  final Value<String> email;
  final Value<String?> vehicleId;
  final Value<String> kind;
  final Value<String> filename;
  final Value<String> mimeType;
  final Value<DateTime> capturedAt;
  final Value<int> rowid;
  const DocumentSlotsCompanion({
    this.slotId = const Value.absent(),
    this.email = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.filename = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentSlotsCompanion.insert({
    required String slotId,
    required String email,
    this.vehicleId = const Value.absent(),
    required String kind,
    required String filename,
    required String mimeType,
    required DateTime capturedAt,
    this.rowid = const Value.absent(),
  }) : slotId = Value(slotId),
       email = Value(email),
       kind = Value(kind),
       filename = Value(filename),
       mimeType = Value(mimeType),
       capturedAt = Value(capturedAt);
  static Insertable<DocumentSlotRow> custom({
    Expression<String>? slotId,
    Expression<String>? email,
    Expression<String>? vehicleId,
    Expression<String>? kind,
    Expression<String>? filename,
    Expression<String>? mimeType,
    Expression<DateTime>? capturedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slotId != null) 'slot_id': slotId,
      if (email != null) 'email': email,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (kind != null) 'kind': kind,
      if (filename != null) 'filename': filename,
      if (mimeType != null) 'mime_type': mimeType,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentSlotsCompanion copyWith({
    Value<String>? slotId,
    Value<String>? email,
    Value<String?>? vehicleId,
    Value<String>? kind,
    Value<String>? filename,
    Value<String>? mimeType,
    Value<DateTime>? capturedAt,
    Value<int>? rowid,
  }) {
    return DocumentSlotsCompanion(
      slotId: slotId ?? this.slotId,
      email: email ?? this.email,
      vehicleId: vehicleId ?? this.vehicleId,
      kind: kind ?? this.kind,
      filename: filename ?? this.filename,
      mimeType: mimeType ?? this.mimeType,
      capturedAt: capturedAt ?? this.capturedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentSlotsCompanion(')
          ..write('slotId: $slotId, ')
          ..write('email: $email, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('filename: $filename, ')
          ..write('mimeType: $mimeType, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MangoDatabase extends GeneratedDatabase {
  _$MangoDatabase(QueryExecutor e) : super(e);
  $MangoDatabaseManager get managers => $MangoDatabaseManager(this);
  late final $HomeSnapshotsTable homeSnapshots = $HomeSnapshotsTable(this);
  late final $DocumentVehiclesTable documentVehicles = $DocumentVehiclesTable(
    this,
  );
  late final $DocumentSlotsTable documentSlots = $DocumentSlotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    homeSnapshots,
    documentVehicles,
    documentSlots,
  ];
}

typedef $$HomeSnapshotsTableCreateCompanionBuilder =
    HomeSnapshotsCompanion Function({
      required String email,
      required String payload,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$HomeSnapshotsTableUpdateCompanionBuilder =
    HomeSnapshotsCompanion Function({
      Value<String> email,
      Value<String> payload,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$HomeSnapshotsTableFilterComposer
    extends Composer<_$MangoDatabase, $HomeSnapshotsTable> {
  $$HomeSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HomeSnapshotsTableOrderingComposer
    extends Composer<_$MangoDatabase, $HomeSnapshotsTable> {
  $$HomeSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HomeSnapshotsTableAnnotationComposer
    extends Composer<_$MangoDatabase, $HomeSnapshotsTable> {
  $$HomeSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$HomeSnapshotsTableTableManager
    extends
        RootTableManager<
          _$MangoDatabase,
          $HomeSnapshotsTable,
          HomeSnapshotRow,
          $$HomeSnapshotsTableFilterComposer,
          $$HomeSnapshotsTableOrderingComposer,
          $$HomeSnapshotsTableAnnotationComposer,
          $$HomeSnapshotsTableCreateCompanionBuilder,
          $$HomeSnapshotsTableUpdateCompanionBuilder,
          (
            HomeSnapshotRow,
            BaseReferences<
              _$MangoDatabase,
              $HomeSnapshotsTable,
              HomeSnapshotRow
            >,
          ),
          HomeSnapshotRow,
          PrefetchHooks Function()
        > {
  $$HomeSnapshotsTableTableManager(
    _$MangoDatabase db,
    $HomeSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HomeSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HomeSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HomeSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> email = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HomeSnapshotsCompanion(
                email: email,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String email,
                required String payload,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => HomeSnapshotsCompanion.insert(
                email: email,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HomeSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$MangoDatabase,
      $HomeSnapshotsTable,
      HomeSnapshotRow,
      $$HomeSnapshotsTableFilterComposer,
      $$HomeSnapshotsTableOrderingComposer,
      $$HomeSnapshotsTableAnnotationComposer,
      $$HomeSnapshotsTableCreateCompanionBuilder,
      $$HomeSnapshotsTableUpdateCompanionBuilder,
      (
        HomeSnapshotRow,
        BaseReferences<_$MangoDatabase, $HomeSnapshotsTable, HomeSnapshotRow>,
      ),
      HomeSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$DocumentVehiclesTableCreateCompanionBuilder =
    DocumentVehiclesCompanion Function({
      required String id,
      required String email,
      required String patente,
      Value<String?> alias,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DocumentVehiclesTableUpdateCompanionBuilder =
    DocumentVehiclesCompanion Function({
      Value<String> id,
      Value<String> email,
      Value<String> patente,
      Value<String?> alias,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DocumentVehiclesTableFilterComposer
    extends Composer<_$MangoDatabase, $DocumentVehiclesTable> {
  $$DocumentVehiclesTableFilterComposer({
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

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patente => $composableBuilder(
    column: $table.patente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DocumentVehiclesTableOrderingComposer
    extends Composer<_$MangoDatabase, $DocumentVehiclesTable> {
  $$DocumentVehiclesTableOrderingComposer({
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

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patente => $composableBuilder(
    column: $table.patente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentVehiclesTableAnnotationComposer
    extends Composer<_$MangoDatabase, $DocumentVehiclesTable> {
  $$DocumentVehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get patente =>
      $composableBuilder(column: $table.patente, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DocumentVehiclesTableTableManager
    extends
        RootTableManager<
          _$MangoDatabase,
          $DocumentVehiclesTable,
          DocumentVehicleRow,
          $$DocumentVehiclesTableFilterComposer,
          $$DocumentVehiclesTableOrderingComposer,
          $$DocumentVehiclesTableAnnotationComposer,
          $$DocumentVehiclesTableCreateCompanionBuilder,
          $$DocumentVehiclesTableUpdateCompanionBuilder,
          (
            DocumentVehicleRow,
            BaseReferences<
              _$MangoDatabase,
              $DocumentVehiclesTable,
              DocumentVehicleRow
            >,
          ),
          DocumentVehicleRow,
          PrefetchHooks Function()
        > {
  $$DocumentVehiclesTableTableManager(
    _$MangoDatabase db,
    $DocumentVehiclesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentVehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentVehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentVehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> patente = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentVehiclesCompanion(
                id: id,
                email: email,
                patente: patente,
                alias: alias,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                required String patente,
                Value<String?> alias = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentVehiclesCompanion.insert(
                id: id,
                email: email,
                patente: patente,
                alias: alias,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DocumentVehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$MangoDatabase,
      $DocumentVehiclesTable,
      DocumentVehicleRow,
      $$DocumentVehiclesTableFilterComposer,
      $$DocumentVehiclesTableOrderingComposer,
      $$DocumentVehiclesTableAnnotationComposer,
      $$DocumentVehiclesTableCreateCompanionBuilder,
      $$DocumentVehiclesTableUpdateCompanionBuilder,
      (
        DocumentVehicleRow,
        BaseReferences<
          _$MangoDatabase,
          $DocumentVehiclesTable,
          DocumentVehicleRow
        >,
      ),
      DocumentVehicleRow,
      PrefetchHooks Function()
    >;
typedef $$DocumentSlotsTableCreateCompanionBuilder =
    DocumentSlotsCompanion Function({
      required String slotId,
      required String email,
      Value<String?> vehicleId,
      required String kind,
      required String filename,
      required String mimeType,
      required DateTime capturedAt,
      Value<int> rowid,
    });
typedef $$DocumentSlotsTableUpdateCompanionBuilder =
    DocumentSlotsCompanion Function({
      Value<String> slotId,
      Value<String> email,
      Value<String?> vehicleId,
      Value<String> kind,
      Value<String> filename,
      Value<String> mimeType,
      Value<DateTime> capturedAt,
      Value<int> rowid,
    });

class $$DocumentSlotsTableFilterComposer
    extends Composer<_$MangoDatabase, $DocumentSlotsTable> {
  $$DocumentSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DocumentSlotsTableOrderingComposer
    extends Composer<_$MangoDatabase, $DocumentSlotsTable> {
  $$DocumentSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentSlotsTableAnnotationComposer
    extends Composer<_$MangoDatabase, $DocumentSlotsTable> {
  $$DocumentSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );
}

class $$DocumentSlotsTableTableManager
    extends
        RootTableManager<
          _$MangoDatabase,
          $DocumentSlotsTable,
          DocumentSlotRow,
          $$DocumentSlotsTableFilterComposer,
          $$DocumentSlotsTableOrderingComposer,
          $$DocumentSlotsTableAnnotationComposer,
          $$DocumentSlotsTableCreateCompanionBuilder,
          $$DocumentSlotsTableUpdateCompanionBuilder,
          (
            DocumentSlotRow,
            BaseReferences<
              _$MangoDatabase,
              $DocumentSlotsTable,
              DocumentSlotRow
            >,
          ),
          DocumentSlotRow,
          PrefetchHooks Function()
        > {
  $$DocumentSlotsTableTableManager(
    _$MangoDatabase db,
    $DocumentSlotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> slotId = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> vehicleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentSlotsCompanion(
                slotId: slotId,
                email: email,
                vehicleId: vehicleId,
                kind: kind,
                filename: filename,
                mimeType: mimeType,
                capturedAt: capturedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String slotId,
                required String email,
                Value<String?> vehicleId = const Value.absent(),
                required String kind,
                required String filename,
                required String mimeType,
                required DateTime capturedAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentSlotsCompanion.insert(
                slotId: slotId,
                email: email,
                vehicleId: vehicleId,
                kind: kind,
                filename: filename,
                mimeType: mimeType,
                capturedAt: capturedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DocumentSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$MangoDatabase,
      $DocumentSlotsTable,
      DocumentSlotRow,
      $$DocumentSlotsTableFilterComposer,
      $$DocumentSlotsTableOrderingComposer,
      $$DocumentSlotsTableAnnotationComposer,
      $$DocumentSlotsTableCreateCompanionBuilder,
      $$DocumentSlotsTableUpdateCompanionBuilder,
      (
        DocumentSlotRow,
        BaseReferences<_$MangoDatabase, $DocumentSlotsTable, DocumentSlotRow>,
      ),
      DocumentSlotRow,
      PrefetchHooks Function()
    >;

class $MangoDatabaseManager {
  final _$MangoDatabase _db;
  $MangoDatabaseManager(this._db);
  $$HomeSnapshotsTableTableManager get homeSnapshots =>
      $$HomeSnapshotsTableTableManager(_db, _db.homeSnapshots);
  $$DocumentVehiclesTableTableManager get documentVehicles =>
      $$DocumentVehiclesTableTableManager(_db, _db.documentVehicles);
  $$DocumentSlotsTableTableManager get documentSlots =>
      $$DocumentSlotsTableTableManager(_db, _db.documentSlots);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$mangoDatabaseHash() => r'e3632e54c18b765925df5a86c053c12511955a56';

/// See also [mangoDatabase].
@ProviderFor(mangoDatabase)
final mangoDatabaseProvider = Provider<MangoDatabase>.internal(
  mangoDatabase,
  name: r'mangoDatabaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mangoDatabaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MangoDatabaseRef = ProviderRef<MangoDatabase>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
