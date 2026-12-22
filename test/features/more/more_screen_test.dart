import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/contribute/contribute_screen.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';
import 'package:maharashtra_uncovered/features/more/more_screen.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpMore(WidgetTester tester) async {
  _usePhoneViewport(tester);
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light, home: const MoreScreen()),
  );
}

void main() {
  testWidgets('shows header, profile card and explore tiles', (tester) async {
    await _pumpMore(tester);

    expect(find.text('More'), findsOneWidget);
    expect(
      find.text("Your journey through Maharashtra's heritage"),
      findsOneWidget,
    );
    expect(find.text('Guest Explorer'), findsOneWidget);
    expect(find.text('EXPLORE'), findsOneWidget);
    expect(find.text('Hidden Around You'), findsOneWidget);
    expect(find.text('Heritage Facts'), findsOneWidget);
    expect(find.text('Contribute'), findsOneWidget);
    expect(find.text('Visitor Voices'), findsOneWidget);
    expect(find.text('Service status'), findsOneWidget);
    expect(find.text('Saved Stories'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });

  testWidgets('tapping Hidden Around You opens HiddenAroundYouScreen', (
    tester,
  ) async {
    await _pumpMore(tester);

    await tester.tap(find.text('Hidden Around You'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(HiddenAroundYouScreen), findsOneWidget);
  });

  testWidgets('tapping Contribute opens ContributeScreen', (tester) async {
    await _pumpMore(tester);

    await tester.tap(find.text('Contribute'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ContributeScreen), findsOneWidget);
  });

  testWidgets('tapping Saved Stories shows the empty-bookmarks SnackBar', (
    tester,
  ) async {
    await _pumpMore(tester);

    await tester.tap(find.text('Saved Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('No saved stories yet — tap the bookmark on any story.'),
      findsOneWidget,
    );

    // Let the SnackBar's auto-dismiss timer run out before the test ends.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('tapping About opens the about dialog', (tester) async {
    await _pumpMore(tester);

    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('1.0.0'), findsOneWidget);
    expect(
      find.textContaining('Discover the stories behind the land'),
      findsOneWidget,
    );
  });
}
