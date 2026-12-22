// Renders an embedded 3D model viewer: an iframe on web, a WebView on
// Android/iOS, and a browser fallback on desktop platforms without a WebView.
export 'model_3d_view_stub.dart'
    if (dart.library.io) 'model_3d_view_io.dart'
    if (dart.library.js_interop) 'model_3d_view_web.dart';
