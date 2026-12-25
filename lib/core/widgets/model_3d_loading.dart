import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Silent, slowed video shown while a 3D model is loading or being generated.
class Model3DLoading extends StatefulWidget {
  const Model3DLoading({super.key, this.title, this.subtitle});

  // Also shown if the device cannot play the bundled loading video.
  final String? title;
  final String? subtitle;

  @override
  State<Model3DLoading> createState() => _Model3DLoadingState();
}

class _Model3DLoadingState extends State<Model3DLoading> {
  late final VideoPlayerController _controller = VideoPlayerController.asset(
    'assets/videos/3d_gen_loading_screen.mp4',
  );
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _play();
  }

  Future<void> _play() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      await _controller.setVolume(0);
      await _controller.setPlaybackSpeed(0.5);
      await _controller.setLooping(true);
      if (!mounted) return;
      await _controller.play();
      if (mounted) setState(() => _playing = true);
    } catch (_) {
      // A missing video codec must never interrupt model loading.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_playing) {
      return ColoredBox(
        color: const Color(0xFF1E1714),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFFF0C27B)),
                const SizedBox(height: 16),
                Text(
                  widget.title ?? 'Loading…',
                  style: const TextStyle(color: Colors.white),
                ),
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return ColoredBox(
      color: const Color(0xFF1E1714),
      child: Center(
        child: AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
