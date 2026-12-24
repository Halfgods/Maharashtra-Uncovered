import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// For a USB-connected Android device use `adb reverse tcp:8000 tcp:8000`.
/// A public HTTPS base URL automatically selects WSS.
const defaultView3DBaseUrl = String.fromEnvironment(
  'VIEW_3D_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000/',
);

class View3DClient {
  View3DClient({required String baseUrl, http.Client? httpClient})
    : _base = Uri.tryParse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
      _http = httpClient;

  final Uri? _base;
  final http.Client? _http;
  static final _objectId = RegExp(r'^[0-9a-fA-F]{24}$');
  static bool isSiteId(String id) => _objectId.hasMatch(id);

  static bool isSketchfab(Uri? uri) =>
      uri != null &&
      uri.scheme == 'https' &&
      uri.userInfo.isEmpty &&
      (uri.host == 'sketchfab.com' || uri.host.endsWith('.sketchfab.com'));

  Uri _endpoint(String id, {bool socket = false}) {
    final base = _base;
    if (base == null ||
        !{'http', 'https'}.contains(base.scheme) ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty) {
      throw ApiException('The 3D service address is invalid.');
    }
    if (!isSiteId(id)) {
      throw ApiException(
        'Reconnect and refresh the places list to view this site in 3D.',
      );
    }
    return base
        .resolve(socket ? 'view-3d/ws' : 'view-3d')
        .replace(
          scheme: socket
              ? (base.scheme == 'https' ? 'wss' : 'ws')
              : base.scheme,
          queryParameters: {'id': id},
        );
  }

  Stream<Model3DResult> watch(String id) async* {
    final channel = WebSocketChannel.connect(_endpoint(id, socket: true));
    try {
      await channel.ready.timeout(const Duration(seconds: 8));
      // FastAPI sends a heartbeat every ~21 seconds. Include pings in the
      // idle timeout, but avoid redrawing the loading video on every ping.
      yield* channel.stream
          .timeout(const Duration(seconds: 50))
          .map((frame) => _decode(frame, id))
          .distinct((a, b) => a.isGenerating && b.isGenerating);
    } finally {
      channel.sink.close(1000).ignore();
    }
  }

  Future<Model3DResult> get(String id) async {
    final uri = _endpoint(id);
    final response = await (_http?.get(uri) ?? http.get(uri)).timeout(
      const Duration(seconds: 15),
    );
    // FastAPI uses 202 for pending jobs and 503 for unavailable/failed jobs.
    switch (response.statusCode) {
      case 200:
      case 202:
        return _decode(utf8.decode(response.bodyBytes), id);
      case 503:
        try {
          return _decode(utf8.decode(response.bodyBytes), id);
        } on FormatException {
          // A database outage or gateway 503 may have no model payload.
          throw ApiException('The 3D service is temporarily unavailable.');
        }
      case 404:
      case 422:
        throw ApiException(
          'This site could not be found. Refresh the places list.',
        );
      case 429:
        throw ApiException('The 3D service is busy. Please try again later.');
      default:
        throw ApiException('The 3D service is temporarily unavailable.');
    }
  }

  Model3DResult _decode(Object? frame, String id) {
    if (frame is! String) throw const FormatException('Expected a text frame');
    final json = jsonDecode(frame);
    if (json is! Map<String, dynamic> ||
        (json['site_id'] != null && json['site_id'] != id)) {
      throw const FormatException('Invalid 3D response');
    }
    // Only show local messages. Worker errors may contain internal paths,
    // exception text or credentials that should never reach the screen.
    final type = json['model_type'];
    switch (type) {
      case 'sketchfab':
        final embed = _url(json['embed_url'] ?? json['url']);
        if (!isSketchfab(embed)) {
          throw const FormatException('Invalid Sketchfab link');
        }
        json['embed_url'] = embed
            .replace(
              queryParameters: {
                'autostart': '1',
                'preload': '1',
                'ui_theme': 'dark',
                ...embed.queryParameters,
              },
            )
            .toString();
      case 'glb':
        json['url'] = _url(json['url']).toString();
        if (json['fallback_url'] != null) {
          final fallback = _url(json['fallback_url']);
          json['fallback_url'] = fallback.origin == _base!.origin
              ? fallback.toString()
              : null;
        }
      case 'generating':
        if (json['retry_after'] is! num) json.remove('retry_after');
      case 'failed':
        json['detail'] = json['detail'].toString().contains('timed out')
            ? 'The model is taking longer than expected. Check back in a few minutes.'
            : 'The model could not be generated. Please try again in a few minutes.';
      case 'unavailable':
        json['detail'] =
            'No model is available yet. The 3D generator is offline.';
      case 'error':
        json['detail'] =
            json['detail'].toString().startsWith('site id not found')
            ? 'This site could not be found. Refresh the places list.'
            : 'The 3D service is temporarily unavailable.';
      default:
        throw const FormatException('Unknown 3D response');
    }
    json['site_id'] = id;
    return Model3DResult.fromJson(json);
  }

  Uri _url(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('Missing model URL');
    }
    final raw = value.trim();
    final uri = Uri.parse(raw);
    if (!uri.hasScheme &&
        !uri.hasAuthority &&
        (raw.startsWith('/') || raw.startsWith('view-3d?'))) {
      return _base!.resolveUri(uri);
    }
    if (uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' && uri.origin == _base!.origin))) {
      throw const FormatException('Invalid model URL');
    }
    return uri;
  }
}
