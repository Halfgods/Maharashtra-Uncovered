import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Native WebView on Android/iOS. Desktop platforms have no embedded webview
/// in this app, so they open the model in the system browser instead.
class Model3DView extends StatelessWidget {
  const Model3DView({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid || Platform.isIOS) {
      return _WebView3D(url: url);
    }
    return _ExternalBrowserFallback(url: url);
  }
}

class _WebView3D extends StatefulWidget {
  const _WebView3D({required this.url});

  final String url;

  @override
  State<_WebView3D> createState() => _WebView3DState();
}

class _WebView3DState extends State<_WebView3D> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF1E1714))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  void didUpdateWidget(covariant _WebView3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      setState(() => _loading = true);
      _controller.loadRequest(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: Colors.white70)),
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
