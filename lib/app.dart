import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/app_shell.dart';
import 'package:maharashtra_uncovered/features/splash/splash_screen.dart';

class MaharashtraUncoveredApp extends StatefulWidget {
  const MaharashtraUncoveredApp({super.key});

  @override
  State<MaharashtraUncoveredApp> createState() =>
      _MaharashtraUncoveredAppState();
}

class _MaharashtraUncoveredAppState extends State<MaharashtraUncoveredApp>
    with WidgetsBindingObserver {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Warm the session cache while the splash is visible.
    HeritageRepository.instance.sites().then<void>((_) {}, onError: (_) {});
    UserProfile.instance.load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      HeritageRepository.instance.clear();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maharashtra Uncovered',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : const AppShell(),
    );
  }
}
