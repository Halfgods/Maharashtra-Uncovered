import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/contribute/contribute_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ContributeScreen()),
    );
    await tester.pump();
  }

  testWidgets('renders the contribute content and options', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Contribute'), findsOneWidget);
    expect(find.text('Share a Story'), findsOneWidget);
    expect(
      find.text('Help us uncover more hidden stories of Maharashtra!'),
      findsOneWidget,
    );
    expect(find.text('Add a New Location'), findsOneWidget);
    expect(find.text('Share an Old Photo'), findsOneWidget);
    expect(find.text('Tell a Local Story'), findsOneWidget);
    expect(find.text('Submit Contribution'), findsOneWidget);
  });

  testWidgets('submit shows a snack bar for the selected option', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Share an Old Photo'));
    await tester.pump();
    await tester.tap(find.text('Submit Contribution'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('has been received'), findsOneWidget);
    expect(find.textContaining('Share an Old Photo'), findsWidgets);

    // Drain the snack bar's auto-dismiss timer.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('back button is available', (tester) async {
    await pumpScreen(tester);

    expect(find.byTooltip('Back'), findsOneWidget);
  });
}
