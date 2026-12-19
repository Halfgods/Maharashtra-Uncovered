import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildScreen() => MaterialApp(
    theme: AppTheme.light,
    home: const HiddenAroundYouScreen(),
  );

  testWidgets('shows header, banner and nearby hidden places', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(buildScreen());

    expect(find.text('Hidden Around You'), findsOneWidget);
    expect(find.text('Near Mumbai'), findsOneWidget);
    expect(find.text('Discover local gems just around you!'), findsOneWidget);

    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.text('1.2 km • Historical Site'), findsOneWidget);
    expect(find.text('Siddhivinayak Temple'), findsOneWidget);
    expect(find.text('1.8 km • Temple'), findsOneWidget);
    expect(find.text('Bandra Fort'), findsOneWidget);
    expect(find.text('2.1 km • Fort'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a place opens its story detail screen', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(buildScreen());

    await tester.tap(find.text('Kanheri Caves'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoryDetailScreen), findsOneWidget);
    expect(find.text('Kanheri Caves'), findsWidgets);
  });
}
