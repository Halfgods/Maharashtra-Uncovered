/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:maharashtra_heritage_server/src/generated/heritage/contribution.dart'
    as _i6slr03o;
import 'package:maharashtra_heritage_server/src/generated/heritage/heritage_site.dart'
    as _im97kuqk;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'heritage/contribution.dart' as _in63tbq6;
import 'heritage/contribution_result.dart' as _i0yhhh5s;
import 'heritage/fact_result.dart' as _iinn6h29;
import 'heritage/generation_job.dart' as _inoa4qk8;
import 'heritage/heritage_site.dart' as _ihkpucj7;
import 'heritage/story_cache.dart' as _iimym5um;
import 'heritage/story_result.dart' as _imgv16uh;
import 'heritage/view3d_result.dart' as _ihevbgod;
export 'greetings/greeting.dart';
export 'heritage/contribution.dart';
export 'heritage/contribution_result.dart';
export 'heritage/fact_result.dart';
export 'heritage/generation_job.dart';
export 'heritage/heritage_site.dart';
export 'heritage/story_cache.dart';
export 'heritage/story_result.dart';
export 'heritage/view3d_result.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_in63tbq6.Contribution>,
          _is.getType<_i0yhhh5s.ContributionResult>,
          _is.getType<_iinn6h29.FactResult>,
          _is.getType<_inoa4qk8.GenerationJob>,
          _is.getType<_ihkpucj7.HeritageSite>,
          _is.getType<_iimym5um.StoryCache>,
          _is.getType<_imgv16uh.StoryResult>,
          _is.getType<_ihevbgod.View3dResult>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_in63tbq6.Contribution?>,
          _is.getType<_i0yhhh5s.ContributionResult?>,
          _is.getType<_iinn6h29.FactResult?>,
          _is.getType<_inoa4qk8.GenerationJob?>,
          _is.getType<_ihkpucj7.HeritageSite?>,
          _is.getType<_iimym5um.StoryCache?>,
          _is.getType<_imgv16uh.StoryResult?>,
          _is.getType<_ihevbgod.View3dResult?>,
          _is.getType<List<String>>,
          _is.getType<List<_i6slr03o.Contribution>>,
          _is.getType<List<_im97kuqk.HeritageSite>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'Contribution',
          'ContributionResult',
          'FactResult',
          'GenerationJob',
          'HeritageSite',
          'StoryCache',
          'StoryResult',
          'View3dResult',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'contribution',
      dartName: 'Contribution',
      schema: 'public',
      module: 'maharashtra_heritage',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'siteId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'siteName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mediaUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mediaPublicId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'contributorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'contributorEmail',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'checksJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'generation_job',
      dartName: 'GenerationJob',
      schema: 'public',
      module: 'maharashtra_heritage',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'siteId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'error',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'resultUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'heritage_site',
      dartName: 'HeritageSite',
      schema: 'public',
      module: 'maharashtra_heritage',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'mongoId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'lat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lon',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'imageUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'ytVideo',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'pastImg',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sketchfabModel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'generated3dModel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'heritage_site_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'heritage_site_mongo_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'mongoId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'story_cache',
      dartName: 'StoryCache',
      schema: 'public',
      module: 'maharashtra_heritage',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'siteId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lang',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'audioUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'engine',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _in63tbq6.Contribution) {
      return _in63tbq6.Contribution.fromJson(data) as T;
    }
    if (t == _i0yhhh5s.ContributionResult) {
      return _i0yhhh5s.ContributionResult.fromJson(data) as T;
    }
    if (t == _iinn6h29.FactResult) {
      return _iinn6h29.FactResult.fromJson(data) as T;
    }
    if (t == _inoa4qk8.GenerationJob) {
      return _inoa4qk8.GenerationJob.fromJson(data) as T;
    }
    if (t == _ihkpucj7.HeritageSite) {
      return _ihkpucj7.HeritageSite.fromJson(data) as T;
    }
    if (t == _iimym5um.StoryCache) {
      return _iimym5um.StoryCache.fromJson(data) as T;
    }
    if (t == _imgv16uh.StoryResult) {
      return _imgv16uh.StoryResult.fromJson(data) as T;
    }
    if (t == _ihevbgod.View3dResult) {
      return _ihevbgod.View3dResult.fromJson(data) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_in63tbq6.Contribution?>()) {
      return (data != null ? _in63tbq6.Contribution.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0yhhh5s.ContributionResult?>()) {
      return (data != null ? _i0yhhh5s.ContributionResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iinn6h29.FactResult?>()) {
      return (data != null ? _iinn6h29.FactResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inoa4qk8.GenerationJob?>()) {
      return (data != null ? _inoa4qk8.GenerationJob.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ihkpucj7.HeritageSite?>()) {
      return (data != null ? _ihkpucj7.HeritageSite.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iimym5um.StoryCache?>()) {
      return (data != null ? _iimym5um.StoryCache.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imgv16uh.StoryResult?>()) {
      return (data != null ? _imgv16uh.StoryResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihevbgod.View3dResult?>()) {
      return (data != null ? _ihevbgod.View3dResult.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i6slr03o.Contribution>) {
      return (data as List)
              .map((e) => deserialize<_i6slr03o.Contribution>(e))
              .toList()
          as T;
    }
    if (t == List<_im97kuqk.HeritageSite>) {
      return (data as List)
              .map((e) => deserialize<_im97kuqk.HeritageSite>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _in63tbq6.Contribution => 'Contribution',
      _i0yhhh5s.ContributionResult => 'ContributionResult',
      _iinn6h29.FactResult => 'FactResult',
      _inoa4qk8.GenerationJob => 'GenerationJob',
      _ihkpucj7.HeritageSite => 'HeritageSite',
      _iimym5um.StoryCache => 'StoryCache',
      _imgv16uh.StoryResult => 'StoryResult',
      _ihevbgod.View3dResult => 'View3dResult',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'maharashtra_heritage.',
        '',
      );
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _in63tbq6.Contribution():
        return 'Contribution';
      case _i0yhhh5s.ContributionResult():
        return 'ContributionResult';
      case _iinn6h29.FactResult():
        return 'FactResult';
      case _inoa4qk8.GenerationJob():
        return 'GenerationJob';
      case _ihkpucj7.HeritageSite():
        return 'HeritageSite';
      case _iimym5um.StoryCache():
        return 'StoryCache';
      case _imgv16uh.StoryResult():
        return 'StoryResult';
      case _ihevbgod.View3dResult():
        return 'View3dResult';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Contribution') {
      return deserialize<_in63tbq6.Contribution>(data['data']);
    }
    if (dataClassName == 'ContributionResult') {
      return deserialize<_i0yhhh5s.ContributionResult>(data['data']);
    }
    if (dataClassName == 'FactResult') {
      return deserialize<_iinn6h29.FactResult>(data['data']);
    }
    if (dataClassName == 'GenerationJob') {
      return deserialize<_inoa4qk8.GenerationJob>(data['data']);
    }
    if (dataClassName == 'HeritageSite') {
      return deserialize<_ihkpucj7.HeritageSite>(data['data']);
    }
    if (dataClassName == 'StoryCache') {
      return deserialize<_iimym5um.StoryCache>(data['data']);
    }
    if (dataClassName == 'StoryResult') {
      return deserialize<_imgv16uh.StoryResult>(data['data']);
    }
    if (dataClassName == 'View3dResult') {
      return deserialize<_ihevbgod.View3dResult>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('maharashtra_heritage', this);
    _iacs.Protocol().registerHostProtocol('maharashtra_heritage', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _in63tbq6.Contribution:
        return _in63tbq6.Contribution.t;
      case _inoa4qk8.GenerationJob:
        return _inoa4qk8.GenerationJob.t;
      case _ihkpucj7.HeritageSite:
        return _ihkpucj7.HeritageSite.t;
      case _iimym5um.StoryCache:
        return _iimym5um.StoryCache.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'maharashtra_heritage';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
