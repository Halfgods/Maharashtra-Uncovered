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
import '../heritage/contribution.dart' as _ifq7ksbt;

/// Contribution submit outcome (approved stored doc, or rejection detail).
abstract class ContributionResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ContributionResult._({
    required this.passed,
    this.contribution,
    required this.failedChecks,
    this.detail,
    this.rejectionEmail,
  });

  factory ContributionResult({
    required bool passed,
    _ifq7ksbt.Contribution? contribution,
    required List<String> failedChecks,
    String? detail,
    String? rejectionEmail,
  }) = _ContributionResultImpl;

  factory ContributionResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return ContributionResult(
      passed: _isc.BoolJsonExtension.fromJson(jsonSerialization['passed']),
      contribution: jsonSerialization['contribution'] == null
          ? null
          : _i1oewy32.Protocol().deserialize<_ifq7ksbt.Contribution>(
              jsonSerialization['contribution'],
            ),
      failedChecks: _i1oewy32.Protocol().deserialize<List<String>>(
        jsonSerialization['failedChecks'],
      ),
      detail: jsonSerialization['detail'] as String?,
      rejectionEmail: jsonSerialization['rejectionEmail'] as String?,
    );
  }

  bool passed;

  _ifq7ksbt.Contribution? contribution;

  List<String> failedChecks;

  String? detail;

  String? rejectionEmail;

  /// Returns a shallow copy of this [ContributionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ContributionResult copyWith({
    bool? passed,
    _ifq7ksbt.Contribution? contribution =
        const _UndefinedContributionResult$contribution(),
    List<String>? failedChecks,
    String? detail,
    String? rejectionEmail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ContributionResult',
      'passed': passed,
      if (contribution != null) 'contribution': contribution?.toJson(),
      'failedChecks': failedChecks.toJson(),
      if (detail != null) 'detail': detail,
      if (rejectionEmail != null) 'rejectionEmail': rejectionEmail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ContributionResult',
      'passed': passed,
      if (contribution != null)
        'contribution': contribution?.toJsonForProtocol(),
      'failedChecks': failedChecks.toJson(),
      if (detail != null) 'detail': detail,
      if (rejectionEmail != null) 'rejectionEmail': rejectionEmail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedContributionResult$contribution extends _isc.UndefinedSentinel
    implements _ifq7ksbt.Contribution {
  const _UndefinedContributionResult$contribution();
}

class _ContributionResultImpl extends ContributionResult {
  _ContributionResultImpl({
    required bool passed,
    _ifq7ksbt.Contribution? contribution,
    required List<String> failedChecks,
    String? detail,
    String? rejectionEmail,
  }) : super._(
         passed: passed,
         contribution: contribution,
         failedChecks: failedChecks,
         detail: detail,
         rejectionEmail: rejectionEmail,
       );

  /// Returns a shallow copy of this [ContributionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ContributionResult copyWith({
    bool? passed,
    _ifq7ksbt.Contribution? contribution =
        const _UndefinedContributionResult$contribution(),
    List<String>? failedChecks,
    Object? detail = _Undefined,
    Object? rejectionEmail = _Undefined,
  }) {
    return ContributionResult(
      passed: passed ?? this.passed,
      contribution: contribution is _isc.UndefinedSentinel
          ? this.contribution?.copyWith()
          : contribution,
      failedChecks: failedChecks ?? this.failedChecks.map((e0) => e0).toList(),
      detail: detail is String? ? detail : this.detail,
      rejectionEmail: rejectionEmail is String?
          ? rejectionEmail
          : this.rejectionEmail,
    );
  }
}
