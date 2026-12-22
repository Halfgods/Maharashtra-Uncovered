import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/hidden/hidden_around_you_screen.dart';
import 'package:maharashtra_uncovered/features/hidden/nearby_places.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildScreen({Coordinates? coordinates}) => MaterialApp(
    theme: AppTheme.light,
    home: HiddenAroundYouScreen(
      placesLoader: () async => mapPlaces,
      locate: () async => coordinates,
    ),
  );

  testWidgets('ranks nearby places by live distance', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      buildScreen(coordinates: (latitude: 19.0436, longitude: 72.8178)),
    );
    await tester.pump();

    expect(find.text('Hidden Around You'), findsOneWidget);
    expect(find.text('Near you'), findsOneWidget);
    expect(find.text('Discover local gems just around you!'), findsOneWidget);

    expect(find.text('Bandra Fort'), findsOneWidget);
    expect(find.text('0 m • Fort'), findsOneWidget);
    expect(find.text('Siddhivinayak Temple'), findsOneWidget);
    expect(find.text('3.2 km • Temple'), findsOneWidget);
    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.text('19 km • Historical Site'), findsOneWidget);

    final bandraY = tester.getTopLeft(find.text('Bandra Fort')).dy;
    final siddhiY = tester.getTopLeft(find.text('Siddhivinayak Temple')).dy;
    final kanheriY = tester.getTopLeft(find.text('Kanheri Caves')).dy;
    expect(bandraY, lessThan(siddhiY));
    expect(siddhiY, lessThan(kanheriY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows no hardcoded places without location', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(buildScreen());
    await tester.pump();

    expect(find.text('Location unavailable'), findsOneWidget);
    expect(
      find.text('Turn on location to see hidden gems near you.'),
      findsOneWidget,
    );
    expect(find.text('Kanheri Caves'), findsNothing);
    expect(find.text('Bandra Fort'), findsNothing);
  });

  testWidgets('tapping a place opens its story detail screen', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(
      buildScreen(coordinates: (latitude: 19.2056, longitude: 72.8653)),
    );
    await tester.pump();

    await tester.tap(find.text('Kanheri Caves'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoryDetailScreen), findsOneWidget);
    expect(find.text('Kanheri Caves'), findsWidgets);
  });
}
