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

abstract class _$MangoDatabase extends GeneratedDatabase {
  _$MangoDatabase(QueryExecutor e) : super(e);
  $MangoDatabaseManager get managers => $MangoDatabaseManager(this);
  late final $HomeSnapshotsTable homeSnapshots = $HomeSnapshotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [homeSnapshots];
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

class $MangoDatabaseManager {
  final _$MangoDatabase _db;
  $MangoDatabaseManager(this._db);
  $$HomeSnapshotsTableTableManager get homeSnapshots =>
      $$HomeSnapshotsTableTableManager(_db, _db.homeSnapshots);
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
