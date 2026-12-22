import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Renders [url] (a Sketchfab embed) in an iframe via a Flutter web platform
/// view. The iframe loads its own WebGL canvas, so no extra script is needed.
class Model3DView extends StatefulWidget {
  const Model3DView({super.key, required this.url});

  final String url;

  @override
  State<Model3DView> createState() => _Model3DViewState();
}

class _Model3DViewState extends State<Model3DView> {
  static int _nextViewType = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'model-3d-view-${_nextViewType++}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (_) {
      final iframe = web.HTMLIFrameElement()
        ..src = widget.url
        ..title = '3D model viewer'
        ..allowFullscreen = true
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#1E1714';
      iframe.setAttribute('allow', 'autoplay; fullscreen; xr-spatial-tracking');
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
