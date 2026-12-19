import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';

/// "Hidden Around You" — nearby lesser-known heritage places.
class HiddenAroundYouScreen extends StatelessWidget {
  const HiddenAroundYouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            const _Header(),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: _DiscoverBanner(),
            ),
            const SizedBox(height: 16),
            for (final place in hiddenPlaces)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: _PlaceCard(
                  place: place,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StoryDetailScreen(place: place),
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              background: AppColors.surface,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hidden Around You',
                  textAlign: TextAlign.center,
                  style: AppText.heading(size: 22, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.maroon,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Near Mumbai',
                      style: AppText.body(
                        size: 12,
                        color: AppColors.textMuted,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverBanner extends StatelessWidget {
  const _DiscoverBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFF8E9E2), Color(0xFFEFE3F3)],
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.near_me_rounded,
                    size: 20,
                    color: Color(0xFFE0A02C),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Discover local gems just around you!',
                      style: AppText.heading(
                        size: 15,
                        weight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 112,
            height: 92,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                stops: [0.0, 0.35],
              ).createShader(bounds),
              child: Image.asset(
                Images.raigadNagarkhana,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.onTap});

  final HeritagePlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    place.image,
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: AppText.heading(size: 16.5, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${place.distance} • ${place.category}',
                        style: AppText.body(
                          size: 12,
                          color: AppColors.textMuted,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
