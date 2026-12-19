import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/monuments/monument_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const MonumentDetailScreen()),
    );
  }

  testWidgets('renders the hero, tabs, timeline and audio duration', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('The Capital of Swarajya'), findsOneWidget);
    for (final tab in ['Story', 'Timeline', 'Photos', 'Facts']) {
      expect(find.text(tab), findsOneWidget);
    }
    expect(find.text('1656'), findsOneWidget);
    expect(find.text('Construction begins'), findsOneWidget);
    expect(find.text('1674'), findsOneWidget);
    expect(
      find.text('Coronation of Chhatrapati Shivaji Maharaj'),
      findsOneWidget,
    );
    expect(find.text('1818'), findsOneWidget);
    expect(find.textContaining('Falls to the British'), findsOneWidget);
    expect(find.text('0:00 / 2:30'), findsOneWidget);
  });

  testWidgets('switches between story, facts and timeline tabs', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Story'));
    await tester.pump();
    expect(find.textContaining('Sahyadri'), findsOneWidget);

    await tester.tap(find.text('Facts'));
    await tester.pump();
    expect(
      find.text('Capital of Swarajya under Chhatrapati Shivaji Maharaj.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Timeline'));
    await tester.pump();
    expect(find.text('1656'), findsOneWidget);
  });

  testWidgets('plays and pauses the simulated audio story', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0:02 / 2:30'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Dispose the screen so its periodic timer is cancelled before test end.
    await tester.pumpWidget(const SizedBox());
  });
}
