import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/core/widgets/pill_tabs.dart';
import 'package:maharashtra_uncovered/features/facts/facts_explorer_screen.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';
import 'package:maharashtra_uncovered/features/stories/model_3d_viewer_screen.dart';
import 'package:maharashtra_uncovered/features/stories/story_audio_player.dart';
import 'package:maharashtra_uncovered/features/stories/story_video_view.dart';
import 'package:maharashtra_uncovered/features/stories/then_now_compare.dart';

const double _heroHeight = 330;
const double _sheetTop = 304;
const double _heroTextBottom = 44;

Widget _coverImage(String path) => PlaceImage(path);

/// Story detail for a heritage place: hero image, story, timeline,
/// then-vs-now comparison and facts.
class StoryDetailScreen extends StatefulWidget {
  const StoryDetailScreen({
    super.key,
    required this.place,
    this.autoPlayAudio = false,
    this.factLoader,
  });

  final HeritagePlace place;
  final bool autoPlayAudio;
  final FactLoader? factLoader;

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  static const List<String> _tabs = <String>[
    'Story',
    'Timeline',
    'Then vs Now',
    'Facts',
  ];

  int _tab = 0;
  bool _didYouKnowExpanded = false;

  @override
  void didUpdateWidget(covariant StoryDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place.id != widget.place.id) {
      _tab = 0;
      _didYouKnowExpanded = false;
    }
  }

  void _openNearby() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HiddenAroundYouScreen()),
    );
  }

  void _open3D(HeritagePlace place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Model3DViewerScreen(place: place),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _heroHeight,
            child: _Hero(
              place: place,
              onOpen3D: place.model3dUrl.isEmpty ? null : () => _open3D(place),
            ),
          ),
          Positioned(
            top: _sheetTop,
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16, 18, 16, 32 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PillTabs(
                        tabs: _tabs,
                        selectedIndex: _tab,
                        onChanged: (index) => setState(() => _tab = index),
                      ),
                      const SizedBox(height: 18),
                      switch (_tab) {
                        0 => _buildStory(place),
                        1 => _buildTimeline(place),
                        2 => _buildThenNow(place),
                        _ => _buildFacts(place),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStory(HeritagePlace place) {
    final videoImage = place.archiveImage.isNotEmpty
        ? place.archiveImage
        : place.image;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StoryAudioPlayerCard(
          key: ValueKey('audio-${place.id}'),
          place: place,
          autoPlay: widget.autoPlayAudio,
        ),
        if (place.description.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            place.description,
            style: AppText.body(
              size: 14.5,
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        ],
        if (place.videoUrl.isNotEmpty && videoImage.isNotEmpty) ...[
          const SizedBox(height: 16),
          StoryVideoView(
            videoUrl: place.videoUrl,
            image: videoImage,
            title: place.name,
          ),
        ],
        if (place.didYouKnow.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          _DidYouKnowCard(
            text: place.didYouKnow,
            expanded: _didYouKnowExpanded,
            onTap: () =>
                setState(() => _didYouKnowExpanded = !_didYouKnowExpanded),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _openNearby,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Explore Nearby'),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(HeritagePlace place) {
    if (place.timeline.isEmpty) {
      return Text(
        'Timeline coming soon.',
        style: AppText.body(size: 13.5, color: AppColors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < place.timeline.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == place.timeline.length - 1 ? 0 : 14,
            ),
            child: _TimelineTile(event: place.timeline[i]),
          ),
      ],
    );
  }

  Widget _buildThenNow(HeritagePlace place) {
    final hasArchive = place.archiveImage.isNotEmpty;
    final description = place.thenNow.trim();
    if (description.isEmpty && !hasArchive) {
      return Text(
        'Then vs Now coming soon.',
        style: AppText.body(size: 13.5, color: AppColors.textMuted),
      );
    }
    final thenImage = hasArchive ? place.archiveImage : place.image;
    final nowImage = place.image.isNotEmpty ? place.image : thenImage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasArchive && nowImage.isNotEmpty) ...[
          ThenNowCompare(thenImage: thenImage, nowImage: nowImage),
          const SizedBox(height: 18),
          Text(
            'THEN  →  NOW',
            style: AppText.body(
              size: 11,
              weight: FontWeight.w700,
              color: AppColors.maroon,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          place.name,
          style: AppText.heading(
            size: 24,
            weight: FontWeight.w700,
            height: 1.18,
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            description,
            style: AppText.body(
              size: 13.5,
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        ],
        if (hasArchive && nowImage.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.creamSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.gold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Archival and present-day photographs can differ in angle, season and quality.',
                    style: AppText.body(
                      size: 11.5,
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ThenNowFullscreenScreen(
                  title: place.name,
                  thenImage: thenImage,
                  nowImage: nowImage,
                  description: description,
                ),
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.maroon,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.fullscreen_rounded, size: 18),
            label: const Text('Open full screen'),
          ),
        ],
      ],
    );
  }

  Widget _buildFacts(HeritagePlace place) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (place.facts.isNotEmpty) ...[
          Text(
            'Quick facts',
            style: AppText.heading(size: 17, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final fact in place.facts) _LocalFactCard(text: fact),
          const SizedBox(height: 14),
        ],
        Text(
          'Ask the AI guide',
          style: AppText.heading(size: 17, weight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          'Explore deeper history, legends and clickable sources.',
          style: AppText.body(size: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        FactExplorerPanel(initialQuery: place.name, loader: widget.factLoader),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.place, this.onOpen3D});

  final HeritagePlace place;
  final VoidCallback? onOpen3D;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _coverImage(place.image),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0x662B211D),
                Color(0xD92B211D),
                Color(0xF52B211D),
              ],
              stops: [0.3, 0.55, 0.82, 1],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onOpen3D != null) ...[
                          _Model3DButton(
                            placeName: place.name,
                            onTap: onOpen3D!,
                          ),
                          const SizedBox(width: 8),
                        ],
                        const BookmarkButton(),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: _heroTextBottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    iconForCategory(place.category),
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      place.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 12,
                        weight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                place.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.heading(
                  size: 30,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              if (place.subtitle.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  place.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    size: 13.5,
                    color: const Color(0xD9FFFFFF),
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Frosted "3D" pill shown on hero images that have a Sketchfab model.
class _Model3DButton extends StatelessWidget {
  const _Model3DButton({required this.placeName, required this.onTap});

  final String placeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'View $placeName in 3D',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xF2FFFFFF),
          borderRadius: BorderRadius.circular(21),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 42,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.threed_rotation,
                      size: 18,
                      color: AppColors.maroon,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '3D',
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AppColors.maroon,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocalFactCard extends StatelessWidget {
  const _LocalFactCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBF1E4), Color(0xFFF6E8E8)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF8ED),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 16,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.body(
                size: 13.5,
                weight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DidYouKnowCard extends StatelessWidget {
  const _DidYouKnowCard({
    required this.text,
    required this.expanded,
    required this.onTap,
  });

  final String text;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cream,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFF9E6CC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 19,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Did you know?',
                      style: AppText.heading(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      maxLines: expanded ? null : 2,
                      overflow: expanded ? null : TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(
                  expanded
                      ? Icons.expand_more_rounded
                      : Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.event});

  final TimelineEvent event;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: event.image.isEmpty
                ? const ColoredBox(color: AppColors.border)
                : _coverImage(event.image),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.year,
                style: AppText.heading(
                  size: 15,
                  weight: FontWeight.w700,
                  color: AppColors.maroon,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                event.title,
                style: AppText.body(
                  size: 13.5,
                  weight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  event.description,
                  style: AppText.body(
                    size: 12.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
