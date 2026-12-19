import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/widgets/app_bottom_nav.dart';
import 'package:maharashtra_uncovered/features/home/home_screen.dart';
import 'package:maharashtra_uncovered/features/map/map_page.dart';
import 'package:maharashtra_uncovered/features/more/more_screen.dart';
import 'package:maharashtra_uncovered/features/stories/stories_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(onSeeAll: () => _selectTab(2)),
          const MapPage(),
          const StoriesScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(currentIndex: _tab, onTap: _selectTab),
    );
  }
}
