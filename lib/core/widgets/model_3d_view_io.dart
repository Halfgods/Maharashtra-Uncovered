import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Native WebView on Android/iOS. Desktop platforms have no embedded webview
/// in this app, so they open the model in the system browser instead.
///
/// [isGlb] renders a generated `.glb` through Google's model-viewer; otherwise
/// [url] is treated as a Sketchfab embed.
class Model3DView extends StatelessWidget {
  const Model3DView({
    super.key,
    required this.url,
    this.isGlb = false,
    required this.onError,
  });

  final String url;
  final bool isGlb;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid || Platform.isIOS) {
      return _WebView3D(url: url, isGlb: isGlb, onError: onError);
    }
    return _ExternalBrowserFallback(url: url);
  }
}

String _glbHtml(String url) =>
    '''
<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  html,body{margin:0;height:100%;background:#1E1714;overflow:hidden}
  model-viewer{width:100%;height:100%;--poster-color:#1E1714;
    --progress-bar-color:#F0C27B;--progress-mask:#1E1714;
    background:radial-gradient(circle at 50% 35%,#3A2A24,#1E1714)}
</style>
<script type="module"
  src="https://ajax.googleapis.com/ajax/libs/model-viewer/3.5.0/model-viewer.min.js"></script>
</head><body>
<model-viewer src="${htmlEscape.convert(url)}" camera-controls auto-rotate
  rotation-per-second="22deg" shadow-intensity="0.9"
  exposure="1" environment-image="neutral"
  interaction-prompt="none" alt="3D model"></model-viewer>
<script>
  const mv = document.querySelector('model-viewer');
  const done = () => { if (window.Flutter3D) window.Flutter3D.postMessage('ready'); };
  mv.addEventListener('load', done);
  mv.addEventListener('error', () => {
    if (window.Flutter3D) window.Flutter3D.postMessage('error');
  });
</script>
</body></html>
''';

class _WebView3D extends StatefulWidget {
  const _WebView3D({
    required this.url,
    required this.isGlb,
    required this.onError,
  });

  final String url;
  final bool isGlb;
  final VoidCallback onError;

  @override
  State<_WebView3D> createState() => _WebView3DState();
}

class _WebView3DState extends State<_WebView3D> {
  WebViewController? _controller;
  bool _loading = true;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    _timeout = Timer(const Duration(seconds: 45), _failed);
    _load();
  }

  void _ready() {
    if (!mounted || !_loading) return;
    _timeout?.cancel();
    setState(() => _loading = false);
  }

  void _failed() {
    if (!mounted || !_loading) return;
    _timeout?.cancel();
    _loading = false;
    widget.onError();
  }

  Future<void> _load() async {
    try {
      final uri = Uri.parse(widget.url);
      final controller = _controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(const Color(0xFF1E1714));
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!widget.isGlb) _ready();
          },
          onHttpError: (error) {
            if (error.request?.uri == uri) _failed();
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true || error.url == widget.url) {
              _failed();
            }
          },
        ),
      );
      if (!mounted) return;
      if (!widget.isGlb) {
        await controller.loadRequest(uri);
        return;
      }
      // Load the HTML viewer once. Navigating to the binary first races
      // model-viewer and can start an Android download instead.
      await controller.addJavaScriptChannel(
        'Flutter3D',
        onMessageReceived: (message) {
          if (message.message == 'ready') _ready();
          if (message.message == 'error') _failed();
        },
      );
      if (!mounted) return;
      await controller.loadHtmlString(
        _glbHtml(widget.url),
        baseUrl: uri.scheme == 'http'
            ? '${uri.origin}/'
            : 'https://modelviewer.dev/',
      );
    } catch (_) {
      scheduleMicrotask(_failed);
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_controller != null) WebViewWidget(controller: _controller!),
        if (_loading)
          Positioned.fill(
            child: Model3DLoading(
              title: widget.isGlb
                  ? 'Preparing the 3D model'
                  : 'Loading the 3D view',
              subtitle: widget.isGlb
                  ? 'Streaming geometry and textures…'
                  : 'Fetching the interactive scene…',
            ),
          ),
      ],
    );
  }
}

class _ExternalBrowserFallback extends StatelessWidget {
  const _ExternalBrowserFallback({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF1E1714),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.threed_rotation, color: Colors.white70, size: 36),
            const SizedBox(height: 10),
            Text(
              'Interactive 3D model',
              style: AppText.body(
                size: 14,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Opens in your browser',
              style: AppText.body(size: 12.5, color: Colors.white60),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white38),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                textStyle: AppText.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Open in browser'),
            ),
          ],
        ),
      ),
    );
  }
}
