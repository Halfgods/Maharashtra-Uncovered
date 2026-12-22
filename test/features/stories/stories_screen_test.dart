import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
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
  tearDown(() => HeritageRepository.instance.clear());

  Future<void> pumpStories(WidgetTester tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StoriesScreen(placesLoader: () async => mapPlaces),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows header, language selector and API story cards', (
    tester,
  ) async {
    await pumpStories(tester);

    expect(find.text('Stories'), findsOneWidget);
    expect(
      find.text('Legends, monuments and local voices from across Maharashtra'),
      findsOneWidget,
    );
    expect(find.text('English'), findsWidgets);
    expect(find.text('हिंदी'), findsOneWidget);
    expect(find.text('मराठी'), findsOneWidget);
    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('Gateway of India'), findsOneWidget);
    expect(find.text('Tap to listen'), findsWidgets);
    expect(find.text('Stories will appear here soon.'), findsNothing);
  });

  testWidgets('changing narration language stores it in the session cache', (
    tester,
  ) async {
    await pumpStories(tester);

    await tester.tap(find.text('हिंदी').first);
    await tester.pump();

    expect(HeritageRepository.instance.storyLanguage, 'hi');
    expect(find.text('हिंदी'), findsWidgets);
  });

  testWidgets('tapping a story card opens its detail screen', (tester) async {
    await pumpStories(tester);

    await tester.tap(find.text('Raigad Fort'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoryDetailScreen), findsOneWidget);
    expect(find.text('Listen to the story'), findsOneWidget);
  });
}
