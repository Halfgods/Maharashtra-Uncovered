import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';

const defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://f68c14d3673da9bd.nq3ispfa4h5d.opentunnel.xyz',
);

class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      baseUrl = baseUrl ?? defaultApiBaseUrl;

  static final ApiClient instance = ApiClient();

  final http.Client _http;
  final String baseUrl;

  static const _shortTimeout = Duration(seconds: 15);
  static const _factTimeout = Duration(seconds: 45);
  static const _uploadTimeout = Duration(seconds: 120);

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<HealthStatus> health() async {
    final response = await _http.get(uri('/health')).timeout(_shortTimeout);
    final data = _decodeJson(response);
    if (response.statusCode != 200 || data is! Map<String, dynamic>) {
      throw ApiException(
        'Health check failed',
        statusCode: response.statusCode,
        payload: data,
      );
    }
    return HealthStatus.fromJson(data);
  }

  Future<List<HeritageSiteDto>> fetchSites() async {
    final response = await _http.get(uri('/')).timeout(_shortTimeout);
    final data = _decodeJson(response);
    if (response.statusCode != 200 || data is! List) {
      throw ApiException(
        'Could not load heritage sites',
        statusCode: response.statusCode,
        payload: data,
      );
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic>) HeritageSiteDto.fromJson(item),
    ];
  }

  /// Resolves the best 3D model for a site, triggering generation when none
  /// exists. A `generating` result is retried by the caller.
  Future<Model3DResult> resolve3D(String siteId) async {
    final response = await _http
        .get(uri('/view-3d', {'id': siteId}))
        .timeout(const Duration(seconds: 30));
    final data = _decodeJson(response);
    if (data is Map<String, dynamic>) return Model3DResult.fromJson(data);
    throw ApiException(
      'Could not load the 3D model',
      statusCode: response.statusCode,
      payload: data,
    );
  }

  Future<List<Contribution>> fetchContributions() async {
    final response = await _http
        .get(uri('/contributions'))
        .timeout(_shortTimeout);
    final data = _decodeJson(response);
    if (response.statusCode != 200 || data is! List) {
      throw ApiException(
        'Could not load contributions',
        statusCode: response.statusCode,
        payload: data,
      );
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic>) Contribution.fromJson(item),
    ];
  }

  Future<FactResult> fetchFact({
    required String query,
    String lang = 'en',
  }) async {
    final response = await _http
        .get(uri('/fact', {'query': query, 'lang': lang}))
        .timeout(_factTimeout);
    final data = _decodeJson(response);
    if (response.statusCode != 200 || data is! Map<String, dynamic>) {
      throw ApiException(
        _extractError(data) ?? 'Could not load facts',
        statusCode: response.statusCode,
        payload: data,
      );
    }
    return FactResult.fromJson(data);
  }

  Uri storyUri({
    String? name,
    String? id,
    String lang = 'en',
    String? voice,
    bool refresh = false,
  }) {
    return uri('/stories', {
      if (name != null && name.isNotEmpty) 'name': name,
      if (id != null && id.isNotEmpty) 'id': id,
      'lang': lang,
      if (voice != null && voice.isNotEmpty) 'voice': voice,
      if (refresh) 'refresh': 'true',
    });
  }

  Future<Contribution> submitContribution({
    required String contributorName,
    required String contributorEmail,
    required String text,
    required String fileName,
    required Uint8List fileBytes,
    String? siteId,
    String? siteName,
    void Function(int sent, int total)? onProgress,
  }) async {
    final request =
        _ProgressMultipartRequest('POST', uri('/contributions'), onProgress)
          ..fields['contributor_name'] = contributorName
          ..fields['contributor_email'] = contributorEmail
          ..fields['text'] = text;
    if (siteId != null && siteId.isNotEmpty) request.fields['site_id'] = siteId;
    if (siteName != null && siteName.isNotEmpty) {
      request.fields['site_name'] = siteName;
    }
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
        contentType: _mediaTypeFor(fileName),
      ),
    );
    final streamed = await _http.send(request).timeout(_uploadTimeout);
    final response = await http.Response.fromStream(streamed);
    final data = _decodeJson(response);
    if (response.statusCode == 201 && data is Map<String, dynamic>) {
      return Contribution.fromJson(data);
    }
    throw ApiException(
      _extractError(data) ?? 'Contribution could not be submitted',
      statusCode: response.statusCode,
      payload: data,
    );
  }

  Object? _decodeJson(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return response.body;
    }
  }

  String? _extractError(Object? data) {
    if (data is Map) {
      final detail = data['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] is String) {
          return first['msg'] as String;
        }
      }
      if (data['message'] is String) return data['message'] as String;
    }
    return null;
  }

  MediaType _mediaTypeFor(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    if (lower.endsWith('.gif')) return MediaType('image', 'gif');
    if (lower.endsWith('.mp4')) return MediaType('video', 'mp4');
    if (lower.endsWith('.mov')) return MediaType('video', 'quicktime');
    if (lower.endsWith('.webm')) return MediaType('video', 'webm');
    if (lower.endsWith('.mkv')) return MediaType('video', 'x-matroska');
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return MediaType('image', 'jpeg');
    }
    return MediaType('application', 'octet-stream');
  }
}

class _ProgressMultipartRequest extends http.MultipartRequest {
  _ProgressMultipartRequest(super.method, super.url, this.onProgress);

  final void Function(int sent, int total)? onProgress;

  @override
  http.ByteStream finalize() {
    final total = contentLength;
    final stream = super.finalize();
    if (onProgress == null) return stream;
    return http.ByteStream(_withProgress(stream, total));
  }

  Stream<List<int>> _withProgress(Stream<List<int>> source, int total) async* {
    var sent = 0;
    await for (final chunk in source) {
      sent += chunk.length;
      onProgress?.call(sent, total);
      yield chunk;
    }
  }
}
