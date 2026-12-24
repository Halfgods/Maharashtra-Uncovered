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
import 'package:maharashtra_heritage_client/src/protocol/protocol.dart'
    as _i1oewy32;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Chatbot-style fact answer (port of GET /fact response).
abstract class FactResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FactResult._({
    required this.response,
    required this.sourceLinks,
    required this.source,
  });

  factory FactResult({
    required String response,
    required List<String> sourceLinks,
    required String source,
  }) = _FactResultImpl;

  factory FactResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return FactResult(
      response: jsonSerialization['response'] as String,
      sourceLinks: _i1oewy32.Protocol().deserialize<List<String>>(
        jsonSerialization['sourceLinks'],
      ),
      source: jsonSerialization['source'] as String,
    );
  }

  String response;

  List<String> sourceLinks;

  String source;

  /// Returns a shallow copy of this [FactResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FactResult copyWith({
    String? response,
    List<String>? sourceLinks,
    String? source,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FactResult',
      'response': response,
      'sourceLinks': sourceLinks.toJson(),
      'source': source,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FactResult',
      'response': response,
      'sourceLinks': sourceLinks.toJson(),
      'source': source,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FactResultImpl extends FactResult {
  _FactResultImpl({
    required String response,
    required List<String> sourceLinks,
    required String source,
  }) : super._(
         response: response,
         sourceLinks: sourceLinks,
         source: source,
       );

  /// Returns a shallow copy of this [FactResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FactResult copyWith({
    String? response,
    List<String>? sourceLinks,
    String? source,
  }) {
    return FactResult(
      response: response ?? this.response,
      sourceLinks: sourceLinks ?? this.sourceLinks.map((e0) => e0).toList(),
      source: source ?? this.source,
    );
  }
}
