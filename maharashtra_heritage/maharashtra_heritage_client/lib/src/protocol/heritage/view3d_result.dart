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

/// 3D model flag payload (port of GET /view-3d + WS events).
abstract class View3dResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  View3dResult._({
    required this.siteId,
    required this.siteName,
    required this.modelType,
    this.url,
    this.embedUrl,
    this.format,
    this.jobId,
    this.retryAfter,
    this.detail,
    this.event,
  });

  factory View3dResult({
    required int siteId,
    required String siteName,
    required String modelType,
    String? url,
    String? embedUrl,
    String? format,
    int? jobId,
    int? retryAfter,
    String? detail,
    String? event,
  }) = _View3dResultImpl;

  factory View3dResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return View3dResult(
      siteId: jsonSerialization['siteId'] as int,
      siteName: jsonSerialization['siteName'] as String,
      modelType: jsonSerialization['modelType'] as String,
      url: jsonSerialization['url'] as String?,
      embedUrl: jsonSerialization['embedUrl'] as String?,
      format: jsonSerialization['format'] as String?,
      jobId: jsonSerialization['jobId'] as int?,
      retryAfter: jsonSerialization['retryAfter'] as int?,
      detail: jsonSerialization['detail'] as String?,
      event: jsonSerialization['event'] as String?,
    );
  }

  int siteId;

  String siteName;

  /// sketchfab | glb | generating | failed | unavailable | error
  String modelType;

  String? url;

  String? embedUrl;

  String? format;

  int? jobId;

  int? retryAfter;

  String? detail;

  String? event;

  /// Returns a shallow copy of this [View3dResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  View3dResult copyWith({
    int? siteId,
    String? siteName,
    String? modelType,
    String? url,
    String? embedUrl,
    String? format,
    int? jobId,
    int? retryAfter,
    String? detail,
    String? event,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'View3dResult',
      'siteId': siteId,
      'siteName': siteName,
      'modelType': modelType,
      if (url != null) 'url': url,
      if (embedUrl != null) 'embedUrl': embedUrl,
      if (format != null) 'format': format,
      if (jobId != null) 'jobId': jobId,
      if (retryAfter != null) 'retryAfter': retryAfter,
      if (detail != null) 'detail': detail,
      if (event != null) 'event': event,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'View3dResult',
      'siteId': siteId,
      'siteName': siteName,
      'modelType': modelType,
      if (url != null) 'url': url,
      if (embedUrl != null) 'embedUrl': embedUrl,
      if (format != null) 'format': format,
      if (jobId != null) 'jobId': jobId,
      if (retryAfter != null) 'retryAfter': retryAfter,
      if (detail != null) 'detail': detail,
      if (event != null) 'event': event,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _View3dResultImpl extends View3dResult {
  _View3dResultImpl({
    required int siteId,
    required String siteName,
    required String modelType,
    String? url,
    String? embedUrl,
    String? format,
    int? jobId,
    int? retryAfter,
    String? detail,
    String? event,
  }) : super._(
         siteId: siteId,
         siteName: siteName,
         modelType: modelType,
         url: url,
         embedUrl: embedUrl,
         format: format,
         jobId: jobId,
         retryAfter: retryAfter,
         detail: detail,
         event: event,
       );

  /// Returns a shallow copy of this [View3dResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  View3dResult copyWith({
    int? siteId,
    String? siteName,
    String? modelType,
    Object? url = _Undefined,
    Object? embedUrl = _Undefined,
    Object? format = _Undefined,
    Object? jobId = _Undefined,
    Object? retryAfter = _Undefined,
    Object? detail = _Undefined,
    Object? event = _Undefined,
  }) {
    return View3dResult(
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      modelType: modelType ?? this.modelType,
      url: url is String? ? url : this.url,
      embedUrl: embedUrl is String? ? embedUrl : this.embedUrl,
      format: format is String? ? format : this.format,
      jobId: jobId is int? ? jobId : this.jobId,
      retryAfter: retryAfter is int? ? retryAfter : this.retryAfter,
      detail: detail is String? ? detail : this.detail,
      event: event is String? ? event : this.event,
    );
  }
}
