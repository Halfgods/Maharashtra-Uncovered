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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Cached generated story audio per site + language.
abstract class StoryCache
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int siteId;

  String lang;

  String audioUrl;

  String? text;

  String? engine;

  DateTime createdAt;

  /// Returns a shallow copy of this [StoryCache]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
