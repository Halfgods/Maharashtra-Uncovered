import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/app_shell.dart';

class MaharashtraUncoveredApp extends StatelessWidget {
  const MaharashtraUncoveredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maharashtra Uncovered',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    );
  }
}
