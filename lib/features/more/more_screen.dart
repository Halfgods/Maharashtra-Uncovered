import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/contribute/contribute_screen.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'More',
              style: AppText.heading(size: 28, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              "Your journey through Maharashtra's heritage",
              style: AppText.body(
                size: 13,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            const _ProfileCard(),
            const SizedBox(height: 22),
            Text(
              'EXPLORE',
              style: AppText.body(
                size: 11,
                weight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            _tile(
              icon: Icons.explore_rounded,
              title: 'Hidden Around You',
              subtitle: 'Discover local gems around you',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HiddenAroundYouScreen(),
                  ),
                );
              },
            ),
            _tile(
              icon: Icons.edit_note_rounded,
              title: 'Contribute',
              subtitle: 'Share a story, photo or place',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ContributeScreen(),
                  ),
                );
              },
            ),
            _tile(
              icon: Icons.bookmark_border_rounded,
              title: 'Saved Stories',
              subtitle: 'Your bookmarked places',
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No saved stories yet — tap the bookmark on any story.',
                      ),
                    ),
                  );
              },
            ),
            _tile(
              icon: Icons.info_outline_rounded,
              title: 'About',
              subtitle: 'About Maharashtra Uncovered',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Maharashtra Uncovered',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(
                    Icons.account_balance_rounded,
                    color: AppColors.maroon,
                    size: 36,
                  ),
                  children: const [
                    Text(
                      'Discover the stories behind the land — forts, temples, monuments and local voices from across Maharashtra.',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 19, color: AppColors.maroon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.body(size: 14, weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.maroon,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guest Explorer',
                  style: AppText.heading(size: 17, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Discover. Learn. Belong.',
                  style: AppText.body(size: 12.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.auto_awesome_rounded, color: AppColors.gold),
        ],
      ),
    );
  }
}
