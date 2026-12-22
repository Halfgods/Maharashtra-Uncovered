import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/heritage_site_card.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

class AllSitesScreen extends StatefulWidget {
  const AllSitesScreen({
    super.key,
    this.placesLoader,
    this.focusSearch = false,
    this.initialCategory = 'All',
  });

  final Future<List<HeritagePlace>> Function()? placesLoader;
  final bool focusSearch;
  final String initialCategory;

  @override
  State<AllSitesScreen> createState() => _AllSitesScreenState();
}

class _AllSitesScreenState extends State<AllSitesScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  List<HeritagePlace> _sites = const [];
  bool _loading = true;
  String? _error;
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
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
      if (widget.focusSearch && !_searchFocus.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _searchFocus.requestFocus();
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_sites.isEmpty) {
          _error = 'Could not load heritage sites. Check your connection.';
        }
      });
    }
  }

  List<String> get _categories {
    final present = {for (final site in _sites) site.category};
    const order = [
      'All',
      'Fort',
      'Temple',
      'Culture',
      'Heritage',
      'Monument',
      'Historical Site',
    ];
    return [
      ...order.where((c) => c == 'All' || present.contains(c)),
      ...(present.where((c) => !order.contains(c)).toList()..sort()),
    ];
  }

  List<HeritagePlace> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return [
      for (final site in _sites)
        if ((_category == 'All' || site.category == _category) &&
            (query.isEmpty ||
                site.name.toLowerCase().contains(query) ||
                site.category.toLowerCase().contains(query) ||
                site.location.toLowerCase().contains(query)))
          site,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    background: AppColors.surface,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heritage Sites',
                          style: AppText.heading(
                            size: 22,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _sites.isEmpty
                              ? 'Explore Maharashtra'
                              : '${_sites.length} places across Maharashtra',
                          style: AppText.body(
                            size: 12,
                            color: AppColors.textMuted,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search forts, temples, places...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            if (_sites.isNotEmpty)
              SizedBox(
                height: 46,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = category == _category;
                    return _CategoryChip(
                      label: category,
                      selected: selected,
                      onTap: () => setState(() => _category = category),
                    );
                  },
                ),
              ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _sites.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const HeritageTileSkeleton(),
      );
    }
    if (_error != null && _sites.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          HeritageErrorCard(
            message: _error!,
            onRetry: () => _load(refresh: true),
          ),
        ],
      );
    }
    final items = _filtered;
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
        children: [
          const Icon(
            Icons.travel_explore_rounded,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          Text(
            'No heritage sites match your search.',
            textAlign: TextAlign.center,
            style: AppText.body(size: 13.5, color: AppColors.textMuted),
          ),
          if (_category != 'All' || _searchController.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _category = 'All');
                },
                child: const Text('Clear filters'),
              ),
            ),
          ],
        ],
      );
    }
    return RefreshIndicator(
      color: AppColors.maroon,
      onRefresh: () => _load(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final place = items[index];
          return HeritageSiteTile(
            place: place,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StoryDetailScreen(place: place),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
