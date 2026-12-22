import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Silent, slowed video shown while a 3D model is loading or being generated.
class Model3DLoading extends StatefulWidget {
  const Model3DLoading({super.key, this.title, this.subtitle});

  // Kept for call-site compatibility; the video is the complete loading view.
  final String? title;
  final String? subtitle;

  @override
  State<Model3DLoading> createState() => _Model3DLoadingState();
}

class _Model3DLoadingState extends State<Model3DLoading> {
  late final VideoPlayerController _controller = VideoPlayerController.asset(
    'assets/videos/3d_gen_loading_screen.mp4',
  );

  @override
  void initState() {
    super.initState();
    _controller.initialize().then((_) {
      if (!mounted) return;
      _controller
        ..setVolume(0)
        ..setPlaybackSpeed(0.5)
        ..setLooping(true)
        ..play();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const ColoredBox(color: Color(0xFF1E1714));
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
