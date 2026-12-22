import 'dart:ui_web' as ui_web;

import 'package:maharashtra_uncovered/features/stories/youtube_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Inline YouTube story player rendered in a real HTML iframe on web.
class StoryVideoView extends StatefulWidget {
  const StoryVideoView({
    super.key,
    required this.videoUrl,
    required this.image,
    required this.title,
  });

  final String videoUrl;
  final String image;
  final String title;

  @override
  State<StoryVideoView> createState() => _StoryVideoViewState();
}

class _StoryVideoViewState extends State<StoryVideoView> {
  static int _nextViewType = 0;
  String? _viewType;

  @override
  void initState() {
    super.initState();
    final embed = youTubeEmbedUri(widget.videoUrl);
    if (embed == null) return;
    final viewType = 'story-video-${_nextViewType++}';
    ui_web.platformViewRegistry.registerViewFactory(viewType, (_) {
      final iframe = web.HTMLIFrameElement()
        ..src = embed.toString()
        ..title = 'Story video: ${widget.title}'
        ..allowFullscreen = true
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#000000';
      iframe.setAttribute(
        'allow',
        'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; fullscreen',
      );
      iframe.setAttribute('referrerpolicy', 'strict-origin-when-cross-origin');
      return iframe;
    });
    _viewType = viewType;
  }

  @override
  Widget build(BuildContext context) {
    final viewType = _viewType;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: viewType == null
            ? const ColoredBox(color: Color(0xFF1B1210))
            : HtmlElementView(viewType: viewType),
      ),
    );
  }
}
