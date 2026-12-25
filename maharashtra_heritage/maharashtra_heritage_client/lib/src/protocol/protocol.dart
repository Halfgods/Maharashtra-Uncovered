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
import 'package:maharashtra_heritage_client/src/protocol/heritage/contribution.dart'
    as _iyx8lrnw;
import 'package:maharashtra_heritage_client/src/protocol/heritage/heritage_site.dart'
    as _ivck3tm6;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_in63tbq6.Contribution>,
          _isc.getType<_i0yhhh5s.ContributionResult>,
          _isc.getType<_iinn6h29.FactResult>,
          _isc.getType<_inoa4qk8.GenerationJob>,
          _isc.getType<_ihkpucj7.HeritageSite>,
          _isc.getType<_iimym5um.StoryCache>,
          _isc.getType<_imgv16uh.StoryResult>,
          _isc.getType<_ihevbgod.View3dResult>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_in63tbq6.Contribution?>,
          _isc.getType<_i0yhhh5s.ContributionResult?>,
          _isc.getType<_iinn6h29.FactResult?>,
          _isc.getType<_inoa4qk8.GenerationJob?>,
          _isc.getType<_ihkpucj7.HeritageSite?>,
          _isc.getType<_iimym5um.StoryCache?>,
          _isc.getType<_imgv16uh.StoryResult?>,
          _isc.getType<_ihevbgod.View3dResult?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iyx8lrnw.Contribution>>,
          _isc.getType<List<_ivck3tm6.HeritageSite>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in63tbq6.Contribution?>()) {
      return (data != null ? _in63tbq6.Contribution.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0yhhh5s.ContributionResult?>()) {
      return (data != null ? _i0yhhh5s.ContributionResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iinn6h29.FactResult?>()) {
      return (data != null ? _iinn6h29.FactResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_inoa4qk8.GenerationJob?>()) {
      return (data != null ? _inoa4qk8.GenerationJob.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihkpucj7.HeritageSite?>()) {
      return (data != null ? _ihkpucj7.HeritageSite.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iimym5um.StoryCache?>()) {
      return (data != null ? _iimym5um.StoryCache.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imgv16uh.StoryResult?>()) {
      return (data != null ? _imgv16uh.StoryResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihevbgod.View3dResult?>()) {
      return (data != null ? _ihevbgod.View3dResult.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iyx8lrnw.Contribution>) {
      return (data as List)
              .map((e) => deserialize<_iyx8lrnw.Contribution>(e))
              .toList()
          as T;
    }
    if (t == List<_ivck3tm6.HeritageSite>) {
      return (data as List)
              .map((e) => deserialize<_ivck3tm6.HeritageSite>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('maharashtra_heritage', this);
    _iacc.Protocol().registerHostProtocol('maharashtra_heritage', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
