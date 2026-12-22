import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/heritage_site_card.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/features/facts/ai_facts_button.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.placesLoader});

  final Future<List<HeritagePlace>> Function()? placesLoader;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  List<HeritagePlace> _sites = const [];
  bool _loading = true;
  String? _error;
  String _language = HeritageRepository.instance.storyLanguage;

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
          _error = 'Could not load stories. Check your connection.';
        }
      });
    }
  }

  void _selectLanguage(String language) {
    if (language == _language) return;
    HeritageRepository.instance.storyLanguage = language;
    setState(() => _language = language);
  }

  Future<void> _openStory(HeritagePlace place, {bool autoPlay = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            StoryDetailScreen(place: place, autoPlayAudio: autoPlay),
      ),
    );
    if (!mounted) return;
    final language = HeritageRepository.instance.storyLanguage;
    if (language != _language) setState(() => _language = language);
  }

  @override
  Widget build(BuildContext context) {
    final languageLabel =
        HeritageRepository.storyLanguages[_language] ?? _language;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Stories',
                          style: AppText.heading(
                            size: 28,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const AiFactsIconButton(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Legends, monuments and local voices from across Maharashtra',
                    style: AppText.body(
                      size: 13,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 16,
                        color: AppColors.maroon,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Narration language',
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        languageLabel,
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: AppColors.maroon,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final entry
                          in HeritageRepository.storyLanguages.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _LanguagePill(
                            label: entry.value,
                            selected: _language == entry.key,
                            onTap: () => _selectLanguage(entry.key),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(languageLabel)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(String languageLabel) {
    if (_loading && _sites.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const HeritageTileSkeleton(),
      );
    }
    if (_error != null && _sites.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          HeritageErrorCard(
            message: _error!,
            onRetry: () => _load(refresh: true),
          ),
        ],
      );
    }
    if (_sites.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
        children: [
          const Icon(
            Icons.auto_stories_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            'No stories available yet.',
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 14,
              color: AppColors.textMuted,
              weight: FontWeight.w500,
            ),
          ),
        ],
      );
    }
    return RefreshIndicator(
      color: AppColors.maroon,
      onRefresh: () => _load(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        itemCount: _sites.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return _StoryCard(
            place: _sites[index],
            languageLabel: languageLabel,
            onTap: () => _openStory(_sites[index]),
            onPlay: () => _openStory(_sites[index], autoPlay: true),
          );
        },
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.place,
    required this.languageLabel,
    required this.onTap,
    required this.onPlay,
  });

  final HeritagePlace place;
  final String languageLabel;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Stack(
                children: [
                  PlaceImage(
                    place.image,
                    width: 78,
                    height: 78,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  if (place.model3dUrl.isNotEmpty)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC2B211D),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '3D',
                          style: AppText.body(
                            size: 8.5,
                            weight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading(
                        size: 15.5,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          iconForCategory(place.category),
                          size: 12,
                          color: colorForCategory(place.category),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${place.category} • $languageLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 11.5,
                              color: AppColors.textMuted,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.headphones_rounded,
                          size: 12,
                          color: AppColors.maroon,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tap to listen',
                          style: AppText.body(
                            size: 11,
                            weight: FontWeight.w600,
                            color: AppColors.maroon,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Play story for ${place.name}',
                child: Material(
                  color: AppColors.maroon,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPlay,
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: AppText.body(
              size: 13,
              weight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
