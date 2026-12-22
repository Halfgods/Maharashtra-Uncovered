final _youTubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{6,}$');

/// Extracts a YouTube video id from watch, youtu.be, shorts, live or embed URLs.
String? youTubeVideoId(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return null;
  final host = uri.host.toLowerCase();
  String? id;
  if (host.endsWith('youtu.be')) {
    if (uri.pathSegments.isNotEmpty) id = uri.pathSegments.first;
  } else if (host.contains('youtube.com') ||
      host.contains('youtube-nocookie.com')) {
    if (uri.pathSegments.length >= 2 &&
        const [
          'embed',
          'shorts',
          'live',
          'v',
        ].contains(uri.pathSegments.first)) {
      id = uri.pathSegments[1];
    } else {
      id = uri.queryParameters['v'];
    }
  }
  final value = id?.trim() ?? '';
  return _youTubeIdPattern.hasMatch(value) ? value : null;
}

Uri? youTubeEmbedUri(String url) {
  final id = youTubeVideoId(url);
  if (id == null) return null;
  return Uri.https('www.youtube.com', '/embed/$id', {
    'autoplay': '1',
    'playsinline': '1',
    'rel': '0',
    'modestbranding': '1',
  });
}

Uri? youTubeWatchUri(String url) {
  final id = youTubeVideoId(url);
  if (id == null) return Uri.tryParse(url.trim());
  return Uri.https('www.youtube.com', '/watch', {'v': id});
}
