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

/// A user contribution (photo/video + experience text), auto-verified.
abstract class Contribution
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Contribution._({
    this.id,
    required this.siteId,
    required this.siteName,
    required this.type,
    required this.mediaUrl,
    this.mediaPublicId,
    required this.text,
    required this.contributorName,
    required this.contributorEmail,
    required this.status,
    this.checksJson,
    required this.createdAt,
  });

  factory Contribution({
    int? id,
    required int siteId,
    required String siteName,
    required String type,
    required String mediaUrl,
    String? mediaPublicId,
    required String text,
    required String contributorName,
    required String contributorEmail,
    required String status,
    String? checksJson,
    required DateTime createdAt,
  }) = _ContributionImpl;

  factory Contribution.fromJson(Map<String, dynamic> jsonSerialization) {
    return Contribution(
      id: jsonSerialization['id'] as int?,
      siteId: jsonSerialization['siteId'] as int,
      siteName: jsonSerialization['siteName'] as String,
      type: jsonSerialization['type'] as String,
      mediaUrl: jsonSerialization['mediaUrl'] as String,
      mediaPublicId: jsonSerialization['mediaPublicId'] as String?,
      text: jsonSerialization['text'] as String,
      contributorName: jsonSerialization['contributorName'] as String,
      contributorEmail: jsonSerialization['contributorEmail'] as String,
      status: jsonSerialization['status'] as String,
      checksJson: jsonSerialization['checksJson'] as String?,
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

  String siteName;

  /// image | video
  String type;

  String mediaUrl;

  String? mediaPublicId;

  String text;

  String contributorName;

  String contributorEmail;

  /// approved (all AI checks passed, no human review)
  String status;

  /// JSON-encoded verification check results.
  String? checksJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [Contribution]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Contribution copyWith({
    int? id,
    int? siteId,
    String? siteName,
    String? type,
    String? mediaUrl,
    String? mediaPublicId,
    String? text,
    String? contributorName,
    String? contributorEmail,
    String? status,
    String? checksJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Contribution',
      if (id != null) 'id': id,
      'siteId': siteId,
      'siteName': siteName,
      'type': type,
      'mediaUrl': mediaUrl,
      if (mediaPublicId != null) 'mediaPublicId': mediaPublicId,
      'text': text,
      'contributorName': contributorName,
      'contributorEmail': contributorEmail,
      'status': status,
      if (checksJson != null) 'checksJson': checksJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Contribution',
      if (id != null) 'id': id,
      'siteId': siteId,
      'siteName': siteName,
      'type': type,
      'mediaUrl': mediaUrl,
      if (mediaPublicId != null) 'mediaPublicId': mediaPublicId,
      'text': text,
      'contributorName': contributorName,
      'contributorEmail': contributorEmail,
      'status': status,
      if (checksJson != null) 'checksJson': checksJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ContributionImpl extends Contribution {
  _ContributionImpl({
    int? id,
    required int siteId,
    required String siteName,
    required String type,
    required String mediaUrl,
    String? mediaPublicId,
    required String text,
    required String contributorName,
    required String contributorEmail,
    required String status,
    String? checksJson,
    required DateTime createdAt,
  }) : super._(
         id: id,
         siteId: siteId,
         siteName: siteName,
         type: type,
         mediaUrl: mediaUrl,
         mediaPublicId: mediaPublicId,
         text: text,
         contributorName: contributorName,
         contributorEmail: contributorEmail,
         status: status,
         checksJson: checksJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Contribution]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Contribution copyWith({
    Object? id = _Undefined,
    int? siteId,
    String? siteName,
    String? type,
    String? mediaUrl,
    Object? mediaPublicId = _Undefined,
    String? text,
    String? contributorName,
    String? contributorEmail,
    String? status,
    Object? checksJson = _Undefined,
    DateTime? createdAt,
  }) {
    return Contribution(
      id: id is int? ? id : this.id,
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      type: type ?? this.type,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaPublicId: mediaPublicId is String?
          ? mediaPublicId
          : this.mediaPublicId,
      text: text ?? this.text,
      contributorName: contributorName ?? this.contributorName,
      contributorEmail: contributorEmail ?? this.contributorEmail,
      status: status ?? this.status,
      checksJson: checksJson is String? ? checksJson : this.checksJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
