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

/// Story audio result (port of GET /stories).
abstract class StoryResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StoryResult._({
    required this.siteId,
    required this.siteName,
    required this.lang,
    this.audioUrl,
    this.text,
    this.engine,
  });

  factory StoryResult({
    required int siteId,
    required String siteName,
    required String lang,
    String? audioUrl,
    String? text,
    String? engine,
  }) = _StoryResultImpl;

  factory StoryResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoryResult(
      siteId: jsonSerialization['siteId'] as int,
      siteName: jsonSerialization['siteName'] as String,
      lang: jsonSerialization['lang'] as String,
      audioUrl: jsonSerialization['audioUrl'] as String?,
      text: jsonSerialization['text'] as String?,
      engine: jsonSerialization['engine'] as String?,
    );
  }

  int siteId;

  String siteName;

  String lang;

  String? audioUrl;

  String? text;

  String? engine;

  /// Returns a shallow copy of this [StoryResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StoryResult copyWith({
    int? siteId,
    String? siteName,
    String? lang,
    String? audioUrl,
    String? text,
    String? engine,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoryResult',
      'siteId': siteId,
      'siteName': siteName,
      'lang': lang,
      if (audioUrl != null) 'audioUrl': audioUrl,
      if (text != null) 'text': text,
      if (engine != null) 'engine': engine,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StoryResult',
      'siteId': siteId,
      'siteName': siteName,
      'lang': lang,
      if (audioUrl != null) 'audioUrl': audioUrl,
      if (text != null) 'text': text,
      if (engine != null) 'engine': engine,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoryResultImpl extends StoryResult {
  _StoryResultImpl({
    required int siteId,
    required String siteName,
    required String lang,
    String? audioUrl,
    String? text,
    String? engine,
  }) : super._(
         siteId: siteId,
         siteName: siteName,
         lang: lang,
         audioUrl: audioUrl,
         text: text,
         engine: engine,
       );

  /// Returns a shallow copy of this [StoryResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StoryResult copyWith({
    int? siteId,
    String? siteName,
    String? lang,
    Object? audioUrl = _Undefined,
    Object? text = _Undefined,
    Object? engine = _Undefined,
  }) {
    return StoryResult(
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      lang: lang ?? this.lang,
      audioUrl: audioUrl is String? ? audioUrl : this.audioUrl,
      text: text is String? ? text : this.text,
      engine: engine is String? ? engine : this.engine,
    );
  }
}
