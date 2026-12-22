import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/map/map_page.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> pumpMapPage(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light, home: const MapPage()),
  );
  await tester.pump();
}

void main() {
  testWidgets('asks for location permission and offers the style switch', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage()));
    await tester.pump();

    expect(find.text('Location permission needed'), findsOneWidget);
    expect(find.text('Allow location'), findsOneWidget);
    expect(find.text('3D'), findsOneWidget);
    expect(find.text('2D'), findsOneWidget);
  });

  testWidgets(
    'phone layout shows spot card and recenter button without overflow',
    (tester) async {
      usePhoneViewport(tester);
      await pumpMapPage(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Gateway of India'), findsOneWidget);
      expect(find.text('Mumbai • 2.8 km'), findsOneWidget);
      expect(find.byTooltip('Show my area'), findsOneWidget);
      expect(find.text('Location permission needed'), findsOneWidget);
      expect(find.text('3D'), findsOneWidget);
      expect(find.text('2D'), findsOneWidget);
    },
  );

  testWidgets('list toggle shows map places and Map closes it', (tester) async {
    usePhoneViewport(tester);
    await pumpMapPage(tester);

    await tester.tap(find.text('List'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Gateway of India'), findsOneWidget);
    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.byTooltip('Show my area'), findsNothing);

    await tester.tap(find.text('Map'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Kanheri Caves'), findsNothing);
    expect(find.byTooltip('Show my area'), findsOneWidget);
  });

  testWidgets('tapping the spot card opens the story detail screen', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await pumpMapPage(tester);

    await tester.tap(find.text('Gateway of India'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(StoryDetailScreen), findsOneWidget);
  });
}
