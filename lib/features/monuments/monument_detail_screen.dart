import 'dart:async';

import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/pill_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// Monument story detail: hero image, tabbed story content and a simulated
/// audio player pinned to the bottom.
class MonumentDetailScreen extends StatefulWidget {
  const MonumentDetailScreen({super.key, this.place = raigadPlace});

  final HeritagePlace place;

  @override
  State<MonumentDetailScreen> createState() => _MonumentDetailScreenState();
}

class _MonumentDetailScreenState extends State<MonumentDetailScreen> {
  int _tab = 1;
  Timer? _timer;
  Duration _position = Duration.zero;
  bool _playing = false;

  Duration get _total => widget.place.audioDuration;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlayback() {
    if (_playing) {
      _pause();
    } else {
      _play();
    }
  }

  void _play() {
    if (_total == Duration.zero) return;
    setState(() {
      if (_position >= _total) _position = Duration.zero;
      _playing = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _position += const Duration(seconds: 1);
        if (_position >= _total) {
          _position = _total;
          _playing = false;
          timer.cancel();
          _timer = null;
        }
      });
    });
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
    setState(() => _playing = false);
  }

  static String _fmt(Duration duration) =>
      '${duration.inMinutes}:'
      '${(duration.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 310,
            child: _buildHero(),
          ),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const SizedBox(height: 272),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 24,
                          offset: Offset(0, -6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Shrinks the row to keep all four tabs visible on
                        // narrow phones instead of letting the last one scroll off.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: PillTabs(
                            tabs: const [
                              'Story',
                              'Timeline',
                              'Photos',
                              'Facts',
                            ],
                            selectedIndex: _tab,
                            onChanged: (index) => setState(() => _tab = index),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildPanel(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Sits above the scroll view, which would otherwise swallow the taps.
          Positioned(top: 0, left: 0, right: 0, child: _buildTopActions(context)),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(top: false, child: _buildAudioBar()),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final place = widget.place;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(place.image, fit: BoxFit.cover),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00000000),
                  Color(0x80000000),
                  Color(0xE6000000),
                ],
                stops: [0.3, 0.65, 1],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 46),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    place.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.heading(
                      size: 30,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    place.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 13.5,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopActions(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: [
            CircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const Spacer(),
            const BookmarkButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return switch (_tab) {
      0 => _buildStoryPanel(),
      2 => _buildPhotosPanel(),
      3 => _buildFactsPanel(),
      _ => _buildTimelinePanel(),
    };
  }

  Widget _buildStoryPanel() {
    final place = widget.place;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place.description, style: AppText.body(size: 14.5, height: 1.6)),
        if (place.didYouKnow.isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 20,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 8),
                    Text('Did you know?', style: AppText.heading(size: 16)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  place.didYouKnow,
                  style: AppText.body(
                    size: 13,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimelinePanel() {
    final events = widget.place.timeline;
    if (events.isEmpty) {
      return Text(
        'Timeline coming soon.',
        style: AppText.body(size: 14, color: AppColors.textMuted),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 54,
                  child: Column(
                    children: [
                      const SizedBox(height: 5),
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.maroon,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i < events.length - 1)
                        Expanded(
                          child: Container(
                            width: 1.5,
                            color: AppColors.maroon.withValues(alpha: 0.25),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == events.length - 1 ? 0 : 20,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            events[i].image,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                events[i].year,
                                style: AppText.heading(
                                  size: 15.5,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                events[i].title,
                                style: AppText.body(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                events[i].description,
                                style: AppText.body(
                                  size: 12.5,
                                  color: AppColors.textMuted,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPhotosPanel() {
    final place = widget.place;
    final photos = <String>{
      place.image,
      for (final event in place.timeline) event.image,
      if (place.archiveImage.isNotEmpty) place.archiveImage,
    }.toList();
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.15,
      children: [
        for (final photo in photos)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(photo, fit: BoxFit.cover),
          ),
      ],
    );
  }

  Widget _buildFactsPanel() {
    final facts = widget.place.facts;
    if (facts.isEmpty) {
      return Text(
        'Facts coming soon.',
        style: AppText.body(size: 14, color: AppColors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final fact in facts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(fact, style: AppText.body(size: 13.5, height: 1.45)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAudioBar() {
    final progress = _total == Duration.zero
        ? 0.0
        : (_position.inMilliseconds / _total.inMilliseconds)
              .clamp(0.0, 1.0)
              .toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Tooltip(
            message: _playing ? 'Pause story' : 'Play story',
            child: Material(
              color: AppColors.maroon,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _togglePlayback,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    _playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    const thumbSize = 10.0;
                    final trackWidth = constraints.maxWidth;
                    final thumbLeft = (trackWidth * progress - thumbSize / 2)
                        .clamp(0.0, trackWidth - thumbSize)
                        .toDouble();
                    return SizedBox(
                      height: thumbSize,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.maroon,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Positioned(
                            left: thumbLeft,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: const BoxDecoration(
                                color: AppColors.maroon,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  '${_fmt(_position)} / ${_fmt(_total)}',
                  textAlign: TextAlign.end,
                  style: AppText.body(
                    size: 11.5,
                    weight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(
            Icons.volume_up_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
        ],
      ),
    );
  }
}
