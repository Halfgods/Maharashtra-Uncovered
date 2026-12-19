import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/stories/stories_screen.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('shows header, featured story and story list', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const StoriesScreen()),
    );

    expect(find.text('Stories'), findsOneWidget);
    expect(
      find.text('Legends, monuments and local voices from across Maharashtra'),
      findsOneWidget,
    );
    expect(find.text('Featured'), findsOneWidget);
    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('More Stories'), findsOneWidget);
    expect(find.text('Gateway of India'), findsOneWidget);
    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.text('Siddhivinayak Temple'), findsOneWidget);
    expect(find.text('Bandra Fort'), findsOneWidget);
  });

  testWidgets('tapping a story opens its detail screen', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const StoriesScreen()),
    );

    await tester.tap(find.text('Gateway of India'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoryDetailScreen), findsOneWidget);
  });
}
