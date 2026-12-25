import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:maharashtra_uncovered/core/widgets/model_3d_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Renders [url] in an iframe via a Flutter web platform view. Sketchfab
/// embeds load directly; generated `.glb` models load through model-viewer.
class Model3DView extends StatefulWidget {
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
  State<Model3DView> createState() => _Model3DViewState();
}

class _Model3DViewState extends State<Model3DView> {
  static int _nextViewType = 0;
  late final String _viewType = 'model-3d-view-${_nextViewType++}';
  bool _loading = true;
  Timer? _timeout;
  web.HTMLIFrameElement? _frame;
  late final _messageListener = _onMessage.toJS;

  static String _glbHtml(String url) =>
      '''
<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<script type="module"
  src="https://ajax.googleapis.com/ajax/libs/model-viewer/3.5.0/model-viewer.min.js"></script>
<style>
  html,body{margin:0;height:100%;background:#1E1714}
  model-viewer{width:100%;height:100%;--poster-color:#1E1714;
    --progress-bar-color:#F0C27B;--progress-mask:#1E1714;
    background:radial-gradient(circle at 50% 35%,#3A2A24,#1E1714)}
</style></head><body>
<model-viewer src="${htmlEscape.convert(url)}" camera-controls auto-rotate
  rotation-per-second="22deg" shadow-intensity="0.9" exposure="1"
  environment-image="neutral" alt="3D model"></model-viewer>
<script>
  document.querySelector('model-viewer').addEventListener('load',
    () => window.parent.postMessage('model-3d-ready', '*'));
  document.querySelector('model-viewer').addEventListener('error',
    () => window.parent.postMessage('model-3d-error', '*'));
</script>
</body></html>
''';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (_) {
      final iframe = _frame = web.HTMLIFrameElement()
        ..title = '3D model viewer'
        ..allowFullscreen = true
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#1E1714';
      iframe.setAttribute('allow', 'autoplay; fullscreen; xr-spatial-tracking');
      if (widget.isGlb) {
        iframe.srcdoc = _glbHtml(widget.url).toJS;
      } else {
        iframe.src = widget.url;
      }
      return iframe;
    });
    if (widget.isGlb) {
      web.window.addEventListener('message', _messageListener);
      _timeout = Timer(const Duration(seconds: 45), widget.onError);
    }
  }

  void _onMessage(web.MessageEvent event) {
    if (!mounted ||
        !_loading ||
        _frame == null ||
        event.source != _frame!.contentWindow) {
      return;
    }
    final data = event.data;
    if (!data.isA<JSString>()) return;
    final status = (data as JSString).toDart;
    if (status == 'model-3d-ready') {
      _timeout?.cancel();
      setState(() => _loading = false);
    } else if (status == 'model-3d-error') {
      _timeout?.cancel();
      _loading = false;
      widget.onError();
    }
  }

  @override
  void dispose() {
    if (widget.isGlb) {
      _timeout?.cancel();
      web.window.removeEventListener('message', _messageListener);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        HtmlElementView(viewType: _viewType),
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
