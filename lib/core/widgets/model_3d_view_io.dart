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
  const Model3DView({super.key, required this.url, this.isGlb = false});

  final String url;
  final bool isGlb;

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid || Platform.isIOS) {
      return _WebView3D(url: url, isGlb: isGlb);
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
<model-viewer src="$url" camera-controls auto-rotate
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
  const _WebView3D({required this.url, this.isGlb = false});

  final String url;
  final bool isGlb;

  @override
  State<_WebView3D> createState() => _WebView3DState();
}

class _WebView3DState extends State<_WebView3D> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF1E1714))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            // model-viewer reports its own readiness; Sketchfab shows the
            // page frame as soon as it paints.
            if (mounted && !widget.isGlb) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            // Sub-resource failures (CDN assets) are expected; only surface
            // failures of the main document.
            if (mounted && error.isForMainFrame != false) {
              setState(() {
                _loading = false;
                _failed = true;
              });
            }
          },
        ),
      )
      ..addJavaScriptChannel(
        'Flutter3D',
        onMessageReceived: (message) {
          if (!mounted) return;
          setState(() {
            _loading = false;
            _failed = message.message == 'error';
          });
        },
      )
      ..loadRequest(Uri.parse(widget.url));
    if (widget.isGlb) _loadGlb(widget.url);
  }

  Future<void> _loadGlb(String url) async {
    try {
      await _controller.loadHtmlString(
        _glbHtml(url),
        baseUrl: 'https://modelviewer.dev/',
      );
    } catch (error) {
      debugPrint('Could not load GLB model: $error');
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant _WebView3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.isGlb != widget.isGlb) {
      setState(() {
        _loading = true;
        _failed = false;
      });
      if (widget.isGlb) {
        _loadGlb(widget.url);
      } else {
        _controller.loadRequest(Uri.parse(widget.url));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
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
        if (_failed)
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: _ModelErrorCard(
              onOpenExternal: () => launchUrl(
                Uri.parse(widget.url),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
      ],
    );
  }
}

class _ModelErrorCard extends StatelessWidget {
  const _ModelErrorCard({required this.onOpenExternal});

  final VoidCallback onOpenExternal;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xF21E1714),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 20,
              color: Color(0xFFF0C27B),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'The 3D model could not load. Check your connection.',
                style: AppText.body(
                  size: 12,
                  color: const Color(0xD9FFFFFF),
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onOpenExternal,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF0C27B),
                textStyle: AppText.body(size: 12, weight: FontWeight.w600),
              ),
              child: const Text('Open'),
            ),
          ],
        ),
      ),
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
