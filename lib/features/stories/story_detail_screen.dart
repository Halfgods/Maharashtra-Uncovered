import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/pill_tabs.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';

const double _heroHeight = 330;
const double _sheetTop = 304;
const double _heroTextBottom = 44;

const List<double> _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
];

Widget _coverImage(String path) => Image.asset(
  path,
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.border),
);

Widget _grayscale(Widget child) => ColorFiltered(
  colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
  child: child,
);

/// Story detail for a heritage place: hero image, story, timeline,
/// then-vs-now comparison and facts.
class StoryDetailScreen extends StatefulWidget {
  const StoryDetailScreen({super.key, this.place = gatewayPlace});

  final HeritagePlace place;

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

  void _showVideoMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Story video coming soon'),
        ),
      );
  }

  void _openNearby() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HiddenAroundYouScreen()),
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
            child: _Hero(place: place),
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
        if (place.description.trim().isNotEmpty)
          Text(
            place.description,
            style: AppText.body(
              size: 14.5,
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        if (videoImage.isNotEmpty) ...[
          const SizedBox(height: 16),
          _VideoCard(image: videoImage, onTap: _showVideoMessage),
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
    if (place.thenNow.trim().isEmpty) {
      return Text(
        'Then vs Now coming soon.',
        style: AppText.body(size: 13.5, color: AppColors.textMuted),
      );
    }
    final thenImage = place.archiveImage.isNotEmpty
        ? place.archiveImage
        : place.image;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          place.thenNow,
          style: AppText.body(
            size: 13.5,
            color: AppColors.textPrimary,
            height: 1.55,
          ),
        ),
        if (thenImage.isNotEmpty || place.image.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CompareImage(
                  image: thenImage.isNotEmpty ? thenImage : place.image,
                  label: 'Then',
                  grayscale: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompareImage(
                  image: place.image.isNotEmpty ? place.image : thenImage,
                  label: 'Now',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFacts(HeritagePlace place) {
    if (place.facts.isEmpty) {
      return Text(
        'Facts coming soon.',
        style: AppText.body(size: 13.5, color: AppColors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < place.facts.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == place.facts.length - 1 ? 0 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    place.facts[i],
                    style: AppText.body(
                      size: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.place});

  final HeritagePlace place;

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
                    const BookmarkButton(),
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

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.image, required this.onTap});

  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: AppColors.cream,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 160,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _grayscale(_coverImage(image)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x142B211D), Color(0x522B211D)],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 48,
                    height: 48,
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
                      size: 28,
                      color: AppColors.maroon,
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xD92B211D),
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Watch Story',
                          style: AppText.body(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.play_arrow_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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

class _CompareImage extends StatelessWidget {
  const _CompareImage({
    required this.image,
    required this.label,
    this.grayscale = false,
  });

  final String image;
  final String label;
  final bool grayscale;

  @override
  Widget build(BuildContext context) {
    final picture = _coverImage(image);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 120,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (grayscale) _grayscale(picture) else picture,
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x802B211D)],
                  stops: [0.45, 1],
                ),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xCC2B211D),
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                child: Text(
                  label,
                  style: AppText.body(
                    size: 11,
                    weight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
