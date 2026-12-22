import 'dart:io';

import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/features/stories/story_video_fallback.dart';
import 'package:maharashtra_uncovered/features/stories/youtube_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
    if ((Platform.isAndroid || Platform.isIOS) &&
        youTubeVideoId(videoUrl) != null) {
      return _InlineYouTubeVideo(
        videoUrl: videoUrl,
        image: image,
        title: title,
      );
    }
    return StoryVideoFallback(videoUrl: videoUrl, image: image, title: title);
  }
}

class _InlineYouTubeVideo extends StatefulWidget {
  const _InlineYouTubeVideo({
    required this.videoUrl,
    required this.image,
    required this.title,
  });

  final String videoUrl;
  final String image;
  final String title;

  @override
  State<_InlineYouTubeVideo> createState() => _InlineYouTubeVideoState();
}

class _InlineYouTubeVideoState extends State<_InlineYouTubeVideo> {
  WebViewController? _controller;
  bool _started = false;
  bool _loading = false;
  bool _failed = false;

  Future<void> _openExternal() async {
    final target = youTubeWatchUri(widget.videoUrl);
    if (target == null) return;
    final opened = await launchUrl(
      target,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open YouTube.')),
        );
    }
  }

  Future<void> _start() async {
    final embed = youTubeEmbedUri(widget.videoUrl);
    if (embed == null) return;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            final isEmbed =
                uri.host.toLowerCase().contains('youtube') &&
                uri.path.startsWith('/embed/');
            final isYoutubePage =
                uri.host.toLowerCase().contains('youtube') ||
                uri.host.toLowerCase().contains('youtu.be');
            // Keep the player on the embed; send any YouTube links (video
            // title, share, watch) to the YouTube app/browser instead.
            final isConsentOrAuth =
                uri.host.toLowerCase().contains('consent.youtube') ||
                uri.host.toLowerCase().contains('accounts.google');
            if (isEmbed || isConsentOrAuth) return NavigationDecision.navigate;
            if (isYoutubePage && request.isMainFrame) {
              _openExternal();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.prevent;
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (!mounted || !(error.isForMainFrame ?? true)) return;
            setState(() {
              _loading = false;
              _failed = true;
            });
          },
        ),
      );
    setState(() {
      _controller = controller;
      _started = true;
      _loading = true;
      _failed = false;
    });
    try {
      // Loading the embed URL directly (with a referer) avoids YouTube's
      // "Error 153" that appears when an iframe runs from loadHtmlString.
      await controller.loadRequest(
        embed,
        headers: const {
          'Referer': 'https://maharashtra-uncovered.app/',
          'Origin': 'https://maharashtra-uncovered.app',
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_started && controller != null && !_failed)
                  WebViewWidget(controller: controller)
                else
                  _poster(),
                if (_loading)
                  const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.smart_display_rounded,
              size: 14,
              color: AppColors.maroon,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                'Story video • ${widget.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _openExternal,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: const Text('Open in YouTube'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _poster() {
    return Material(
      color: const Color(0xFF1B1210),
      child: InkWell(
        onTap: _start,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(widget.image, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x331B1210), Color(0xB31B1210)],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 32,
                  color: AppColors.maroon,
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Text(
                _failed
                    ? 'Could not load video • Tap to retry'
                    : 'Tap to play the story video',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
