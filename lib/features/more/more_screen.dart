import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/username_sheet.dart';
import 'package:maharashtra_uncovered/features/contribute/contribute_screen.dart';
import 'package:maharashtra_uncovered/features/contributions/contributions_screen.dart';
import 'package:maharashtra_uncovered/features/facts/ai_facts_button.dart';
import 'package:maharashtra_uncovered/features/facts/facts_explorer_screen.dart';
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
              icon: Icons.auto_awesome_rounded,
              leading: const Padding(
                padding: EdgeInsets.all(4),
                child: ChatbotIcon(size: 24),
              ),
              title: 'Heritage Facts',
              subtitle: 'Ask the AI guide about any place',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FactsExplorerScreen(),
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
              icon: Icons.forum_outlined,
              title: 'Visitor Voices',
              subtitle: 'Stories shared by travellers',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ContributionsScreen(),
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
            const SizedBox(height: 14),
            Text(
              'APP',
              style: AppText.body(
                size: 11,
                weight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const _ServiceStatusTile(),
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
    Widget? leading,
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
                  alignment: Alignment.center,
                  child:
                      leading ?? Icon(icon, size: 19, color: AppColors.maroon),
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

class _ServiceStatusTile extends StatefulWidget {
  const _ServiceStatusTile();

  @override
  State<_ServiceStatusTile> createState() => _ServiceStatusTileState();
}

class _ServiceStatusTileState extends State<_ServiceStatusTile> {
  late Future<HealthStatus> _future;

  @override
  void initState() {
    super.initState();
    _future = HeritageRepository.instance.health();
  }

  void _refresh() {
    setState(() {
      _future = HeritageRepository.instance.health(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HealthStatus>(
      future: _future,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final status = snapshot.data;
        final healthy = status?.isHealthy == true;
        final Color dotColor;
        final String subtitle;
        if (loading) {
          dotColor = AppColors.gold;
          subtitle = 'Checking connection…';
        } else if (snapshot.hasError || status == null) {
          dotColor = const Color(0xFFB3261E);
          subtitle = 'Offline • Tap to retry';
        } else if (healthy) {
          dotColor = AppColors.green;
          subtitle = 'Connected • Database online';
        } else {
          dotColor = AppColors.gold;
          subtitle = 'Service degraded • ${status.mongo ? 'DB OK' : 'DB down'}';
        }
        return Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : _refresh,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: dotColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      loading
                          ? Icons.sync_rounded
                          : healthy
                          ? Icons.cloud_done_rounded
                          : Icons.cloud_off_rounded,
                      size: 18,
                      color: dotColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Service status',
                              style: AppText.body(
                                size: 14,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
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
                  if (loading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.maroon,
                      ),
                    )
                  else
                    const Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: AppColors.textMuted,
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: UserProfile.instance,
      builder: (context, _) {
        final name = UserProfile.instance.username;
        final display = name.isEmpty ? 'Guest Explorer' : name;
        final initial = name.isEmpty
            ? null
            : String.fromCharCode(name.runes.first).toUpperCase();
        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFDF9), AppColors.cream],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: InkWell(
              onTap: () => showUsernameSheet(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: name.isEmpty
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.cream, Color(0xFFE8D6C3)],
                              )
                            : const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF9A2B3C),
                                  AppColors.maroonDark,
                                ],
                              ),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: initial == null
                          ? const Icon(
                              Icons.person_rounded,
                              color: AppColors.maroon,
                              size: 28,
                            )
                          : Text(
                              initial,
                              style: AppText.heading(
                                size: 23,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            display,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.heading(
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            name.isEmpty
                                ? 'Tap to set your username'
                                : 'Heritage Explorer • Tap to edit',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        size: 17,
                        color: AppColors.maroon,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
