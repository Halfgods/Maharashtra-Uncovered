import 'package:maharashtra_uncovered/features/stories/story_video_fallback.dart';
import 'package:material_ui/material_ui.dart';

class StoryVideoView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return StoryVideoFallback(videoUrl: videoUrl, image: image, title: title);
  }
}
