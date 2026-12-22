// Inline YouTube story video: iframe on web, embedded WebView player on mobile.
export 'story_video_view_stub.dart'
    if (dart.library.io) 'story_video_view_io.dart'
    if (dart.library.js_interop) 'story_video_view_web.dart';
