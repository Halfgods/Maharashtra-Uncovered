import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/heritage_site_card.dart';
import 'package:maharashtra_uncovered/core/widgets/username_sheet.dart';
import 'package:maharashtra_uncovered/features/facts/ai_facts_button.dart';
import 'package:maharashtra_uncovered/features/home/all_sites_screen.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.placesLoader});

  final Future<List<HeritagePlace>> Function()? placesLoader;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<HeritagePlace> _sites = const [];
  bool _loading = true;
  String? _error;
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (mounted) {
      setState(() {
        _loading = _sites.isEmpty;
        _error = null;
      });
    }
    try {
      final loader = widget.placesLoader;
      final sites = loader != null
          ? await loader()
          : await HeritageRepository.instance.sites(refresh: refresh);
      if (!mounted) return;
      setState(() {
        _sites = sites;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_sites.isEmpty) {
          _error = 'Could not load heritage sites.';
        }
      });
    }
  }

  List<String> get _categories {
    final present = {for (final site in _sites) site.category};
    const order = ['All', 'Fort', 'Temple', 'Culture', 'Heritage'];
    return [
      ...order.where((c) => c == 'All' || present.contains(c)),
      ...(present.where((c) => !order.contains(c)).toList()..sort()),
    ];
  }

  List<HeritagePlace> get _visibleSites => _category == 'All'
      ? _sites
      : [
          for (final site in _sites)
            if (site.category == _category) site,
        ];

  void _openAllSites({bool focusSearch = false, String category = 'All'}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AllSitesScreen(
          placesLoader: widget.placesLoader,
          focusSearch: focusSearch,
          initialCategory: category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const AiFactsFab(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.maroon,
          onRefresh: () => _load(refresh: true),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const _Header(),
              _hero(context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _exploreAroundMe(context),
                    const SizedBox(height: 24),
                    _heritageSection(context),
                  ],
                ),
              ),
              const SizedBox(height: 88),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return SizedBox(
      height: 231,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 205,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(26),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const _HeroVideo(),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x4D000000),
                                Colors.transparent,
                                Color(0x8C000000),
                              ],
                              stops: [0, 0.35, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(left: 20, top: 14, child: const _HeroGreetingPill()),
                Positioned(
                  left: 24,
                  bottom: 46,
                  child: Text(
                    'Explore.\nLearn.\nBelong.',
                    style:
                        AppText.heading(
                          size: 30,
                          weight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.05,
                        ).copyWith(
                          fontStyle: FontStyle.italic,
                          shadows: const [
                            Shadow(
                              color: Color(0x80000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: _searchBar(context),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openAllSites(focusSearch: true),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  size: 21,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search for a place...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(size: 14, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _exploreAroundMe(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF8B2435), AppColors.maroon, AppColors.maroonDark],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x337A1F2D),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const HiddenAroundYouScreen()),
          ),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0x24FFFFFF),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  child: const Icon(
                    Icons.near_me_outlined,
                    size: 21,
                    color: Color(0xFFFFF6E6),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore Around Me',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Discover hidden stories nearby',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 11.5,
                          color: const Color(0xB3FFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Color(0x24FFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heritageSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Heritage Sites',
                    style: AppText.heading(size: 21, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Forts, temples and living history',
                    style: AppText.body(size: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            if (_sites.isNotEmpty)
              TextButton(
                onPressed: () => _openAllSites(category: _category),
                child: const Text('View all'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_loading && _sites.isEmpty)
          const _HomeCarouselSkeleton()
        else if (_error != null && _sites.isEmpty)
          HeritageErrorCard(
            message: _error!,
            onRetry: () => _load(refresh: true),
            compact: true,
          )
        else ...[
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _category;
                return _CategoryPill(
                  label: category,
                  selected: selected,
                  onTap: () => setState(() => _category = category),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_visibleSites.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No sites in this category yet.',
                  style: AppText.body(size: 13, color: AppColors.textMuted),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _visibleSites.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      HeritageSiteCard(
                        place: _visibleSites[i],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                StoryDetailScreen(place: _visibleSites[i]),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _HeroVideo extends StatefulWidget {
  const _HeroVideo();

  @override
  State<_HeroVideo> createState() => _HeroVideoState();
}

class _HeroVideoState extends State<_HeroVideo> {
  late final VideoPlayerController _controller = VideoPlayerController.asset(
    'assets/images/home_hero.mp4',
  );
  bool _ready = false;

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
      await _controller.setLooping(false);
      if (!mounted) return;
      await _controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // Keep the existing cover image when video playback is unavailable.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Image.asset(Images.raigadHome, fit: BoxFit.cover);
    }
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller.value.size.width,
        height: _controller.value.size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.maroon : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.maroon : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: AppText.body(
              size: 12.5,
              weight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeCarouselSkeleton extends StatelessWidget {
  const _HomeCarouselSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => Container(
          width: 186,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 116,
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 13,
                      width: 130,
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: 80,
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserProfile.instance,
      builder: (context, _) {
        final name = UserProfile.instance.username;
        final initial = name.isEmpty
            ? null
            : String.fromCharCode(name.runes.first).toUpperCase();
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFAF6F0), Color(0xFFF4EBDF)],
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const _Emblem(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Maharashtra\nUncovered',
                      style: AppText.heading(
                        size: 24,
                        weight: FontWeight.w700,
                        color: AppColors.maroon,
                        height: 1.08,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Every place has a story.',
                        maxLines: 1,
                        style: AppText.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'Profile',
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showUsernameSheet(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: initial == null ? Colors.white : null,
                        gradient: initial == null
                            ? null
                            : const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF9A2B3C),
                                  AppColors.maroonDark,
                                ],
                              ),
                        border: Border.all(
                          color: initial == null
                              ? AppColors.border
                              : const Color(0x33FFFFFF),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: initial == null
                          ? const Icon(
                              Icons.person_outline_rounded,
                              size: 19,
                              color: AppColors.maroon,
                            )
                          : Text(
                              initial,
                              style: AppText.heading(
                                size: 17,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroGreetingPill extends StatelessWidget {
  const _HeroGreetingPill();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserProfile.instance,
      builder: (context, _) {
        final name = UserProfile.instance.username;
        return Material(
          color: const Color(0xA61B1210),
          shape: const StadiumBorder(
            side: BorderSide(color: Color(0x33FFFFFF)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showUsernameSheet(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.waving_hand_outlined,
                    size: 14,
                    color: Color(0xFFF0C27B),
                  ),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 210),
                    child: Text(
                      name.isEmpty ? 'Set your name' : 'Namaskar, $name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.edit_outlined,
                    size: 12,
                    color: Color(0xCCFFFFFF),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Line-art gateway emblem.
class _Emblem extends StatelessWidget {
  const _Emblem();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/topleft_header.png',
      width: 44,
      height: 44,
    );
  }
}
