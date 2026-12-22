import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/heritage_site_card.dart';
import 'package:maharashtra_uncovered/features/home/all_sites_screen.dart';
import 'package:maharashtra_uncovered/features/home/home_screen.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(placesLoader: () async => mapPlaces),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('renders the home content and API-backed heritage carousel', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('Maharashtra\nUncovered'), findsOneWidget);
    expect(find.text('Every place has a story.'), findsOneWidget);
    expect(find.text('Explore Around Me'), findsOneWidget);
    expect(find.text('Discover hidden stories nearby'), findsOneWidget);
    expect(find.text('Heritage Sites'), findsOneWidget);
    expect(find.text('View all'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('Gateway of India'), findsOneWidget);
  });

  testWidgets('AI shortcut opens Heritage Facts', (tester) async {
    await pumpHome(tester);
    expect(find.text('Ask AI'), findsOneWidget);
    await tester.tap(find.text('Ask AI'));
    await tester.pumpAndSettle();
    expect(find.text('Heritage Facts'), findsOneWidget);
  });

  testWidgets('carousel grows dynamically for long names without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const harish = HeritagePlace(
      id: 'harishchandragad',
      name: 'Harishchandragad Fort',
      subtitle: 'Maharashtra, India',
      location: 'Maharashtra',
      category: 'Fort',
      image: 'assets/images/raigad_home.jpg',
      description: '',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(placesLoader: () async => const [harish]),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Harishchandragad Fort'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final card = tester.getSize(find.byType(HeritageSiteCard));
    expect(card.height, greaterThan(190));
  });

  testWidgets('category filter narrows the heritage carousel', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Fort').first);
    await tester.pump();

    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('Gateway of India'), findsNothing);
  });

  testWidgets('tapping a heritage card opens its story detail', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Raigad Fort'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(StoryDetailScreen), findsOneWidget);
    expect(find.text('Listen to the story'), findsOneWidget);
  });

  testWidgets('search bar opens the searchable heritage directory', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Search for a place...'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AllSitesScreen), findsOneWidget);
    expect(find.text('Heritage Sites'), findsWidgets);
    expect(find.text('73 places across Maharashtra'), findsNothing);
    expect(find.text('5 places across Maharashtra'), findsOneWidget);
  });

  testWidgets('View all opens the heritage directory', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('View all'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AllSitesScreen), findsOneWidget);
  });

  testWidgets('tapping Explore Around Me opens Hidden Around You', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Explore Around Me'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Hidden Around You'), findsOneWidget);
  });
}
