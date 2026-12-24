/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// Cached generated story audio per site + language.
abstract class StoryCache
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  StoryCache._({
    this.id,
    required this.siteId,
    required this.lang,
    required this.audioUrl,
    this.text,
    this.engine,
    required this.createdAt,
  });

  factory StoryCache({
    int? id,
    required int siteId,
    required String lang,
    required String audioUrl,
    String? text,
    String? engine,
    required DateTime createdAt,
  }) = _StoryCacheImpl;

  factory StoryCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoryCache(
      id: jsonSerialization['id'] as int?,
      siteId: jsonSerialization['siteId'] as int,
      lang: jsonSerialization['lang'] as String,
      audioUrl: jsonSerialization['audioUrl'] as String,
      text: jsonSerialization['text'] as String?,
      engine: jsonSerialization['engine'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = StoryCacheTable();

  static const db = StoryCacheRepository._();

  @override
  int? id;

  int siteId;

  String lang;

  String audioUrl;

  String? text;

  String? engine;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [StoryCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StoryCache copyWith({
    int? id,
    int? siteId,
    String? lang,
    String? audioUrl,
    String? text,
    String? engine,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoryCache',
      if (id != null) 'id': id,
      'siteId': siteId,
      'lang': lang,
      'audioUrl': audioUrl,
      if (text != null) 'text': text,
      if (engine != null) 'engine': engine,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StoryCache',
      if (id != null) 'id': id,
      'siteId': siteId,
      'lang': lang,
      'audioUrl': audioUrl,
      if (text != null) 'text': text,
      if (engine != null) 'engine': engine,
      'createdAt': createdAt.toJson(),
    };
  }

  static StoryCacheInclude include() {
    return StoryCacheInclude._();
  }

  static StoryCacheIncludeList includeList({
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    StoryCacheInclude? include,
  }) {
    return StoryCacheIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoryCacheImpl extends StoryCache {
  _StoryCacheImpl({
    int? id,
    required int siteId,
    required String lang,
    required String audioUrl,
    String? text,
    String? engine,
    required DateTime createdAt,
  }) : super._(
         id: id,
         siteId: siteId,
         lang: lang,
         audioUrl: audioUrl,
         text: text,
         engine: engine,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [StoryCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StoryCache copyWith({
    Object? id = _Undefined,
    int? siteId,
    String? lang,
    String? audioUrl,
    Object? text = _Undefined,
    Object? engine = _Undefined,
    DateTime? createdAt,
  }) {
    return StoryCache(
      id: id is int? ? id : this.id,
      siteId: siteId ?? this.siteId,
      lang: lang ?? this.lang,
      audioUrl: audioUrl ?? this.audioUrl,
      text: text is String? ? text : this.text,
      engine: engine is String? ? engine : this.engine,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StoryCacheUpdateTable extends _is.UpdateTable<StoryCacheTable> {
  StoryCacheUpdateTable(super.table);

  _is.ColumnValue<int, int> siteId(int value) => _is.ColumnValue(
    table.siteId,
    value,
  );

  _is.ColumnValue<String, String> lang(String value) => _is.ColumnValue(
    table.lang,
    value,
  );

  _is.ColumnValue<String, String> audioUrl(String value) => _is.ColumnValue(
    table.audioUrl,
    value,
  );

  _is.ColumnValue<String, String> text(String? value) => _is.ColumnValue(
    table.text,
    value,
  );

  _is.ColumnValue<String, String> engine(String? value) => _is.ColumnValue(
    table.engine,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class StoryCacheTable extends _is.Table<int?> {
  StoryCacheTable({super.tableRelation}) : super(tableName: 'story_cache') {
    updateTable = StoryCacheUpdateTable(this);
    siteId = _is.ColumnInt(
      'siteId',
      this,
    );
    lang = _is.ColumnString(
      'lang',
      this,
    );
    audioUrl = _is.ColumnString(
      'audioUrl',
      this,
    );
    text = _is.ColumnString(
      'text',
      this,
    );
    engine = _is.ColumnString(
      'engine',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final StoryCacheUpdateTable updateTable;

  late final _is.ColumnInt siteId;

  late final _is.ColumnString lang;

  late final _is.ColumnString audioUrl;

  late final _is.ColumnString text;

  late final _is.ColumnString engine;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    siteId,
    lang,
    audioUrl,
    text,
    engine,
    createdAt,
  ];
}

class StoryCacheInclude extends _is.IncludeObject {
  StoryCacheInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => StoryCache.t;
}

class StoryCacheIncludeList extends _is.IncludeList {
  StoryCacheIncludeList._({
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StoryCache.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => StoryCache.t;
}

class StoryCacheRepository {
  const StoryCacheRepository._();

  /// Returns a list of [StoryCache]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<StoryCache>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StoryCache>(
      where: where?.call(StoryCache.t),
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StoryCache]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `StoryCache.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<StoryCache>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StoryCache>(
      where: where?.call(StoryCache.t),
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StoryCache] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<StoryCache?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    int? offset,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StoryCache>(
      where: where?.call(StoryCache.t),
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StoryCache] by its [id] or null if no such row exists.
  Future<StoryCache?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StoryCache>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StoryCache]s in the list and returns the inserted rows.
  ///
  /// The returned [StoryCache]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> insert(
    _is.DatabaseSession session,
    List<StoryCache> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StoryCache>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StoryCache] and returns the inserted row.
  ///
  /// The returned [StoryCache] will have its `id` field set.
  Future<StoryCache> insertRow(
    _is.DatabaseSession session,
    StoryCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StoryCache>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StoryCache]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [StoryCache]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> upsert(
    _is.DatabaseSession session,
    List<StoryCache> rows, {
    required _is.ColumnSelections<StoryCacheTable> conflictColumns,
    _is.ColumnSelections<StoryCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryCacheTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StoryCache>(
      rows,
      conflictColumns: conflictColumns(StoryCache.t),
      updateColumns: updateColumns?.call(StoryCache.t),
      updateWhere: updateWhere?.call(StoryCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StoryCache] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [StoryCache] will have its `id` field set.
  Future<StoryCache?> upsertRow(
    _is.DatabaseSession session,
    StoryCache row, {
    required _is.ColumnSelections<StoryCacheTable> conflictColumns,
    _is.ColumnSelections<StoryCacheTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryCacheTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StoryCache>(
      row,
      conflictColumns: conflictColumns(StoryCache.t),
      updateColumns: updateColumns?.call(StoryCache.t),
      updateWhere: updateWhere?.call(StoryCache.t),
      transaction: transaction,
    );
  }

  /// Updates all [StoryCache]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> update(
    _is.DatabaseSession session,
    List<StoryCache> rows, {
    _is.ColumnSelections<StoryCacheTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StoryCache>(
      rows,
      columns: columns?.call(StoryCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StoryCache]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StoryCache> updateRow(
    _is.DatabaseSession session,
    StoryCache row, {
    _is.ColumnSelections<StoryCacheTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StoryCache>(
      row,
      columns: columns?.call(StoryCache.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StoryCache] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StoryCache?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StoryCacheUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StoryCache>(
      id,
      columnValues: columnValues(StoryCache.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StoryCache]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoryCacheUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StoryCacheTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StoryCache>(
      columnValues: columnValues(StoryCache.t.updateTable),
      where: where(StoryCache.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StoryCache]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> delete(
    _is.DatabaseSession session,
    List<StoryCache> rows, {
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StoryCache>(
      rows,
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StoryCache].
  Future<StoryCache> deleteRow(
    _is.DatabaseSession session,
    StoryCache row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StoryCache>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryCache>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryCacheTable> where,
    _is.OrderByBuilder<StoryCacheTable>? orderBy,
    _is.OrderByListBuilder<StoryCacheTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StoryCache>(
      where: where(StoryCache.t),
      orderBy: orderBy?.call(StoryCache.t),
      orderByList: orderByList?.call(StoryCache.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryCacheTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StoryCache>(
      where: where?.call(StoryCache.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StoryCache] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryCacheTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StoryCache>(
      where: where(StoryCache.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
