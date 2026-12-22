import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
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
      MaterialApp(
        theme: AppTheme.light,
        home: ContributeScreen(placesLoader: () async => mapPlaces),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('renders the real contribution form sections', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Contribute'), findsOneWidget);
    expect(find.text('Share a Story'), findsOneWidget);
    expect(
      find.text('Help us uncover more hidden stories of Maharashtra!'),
      findsOneWidget,
    );
    expect(find.text('About you'), findsOneWidget);
    expect(find.text('Heritage site'), findsOneWidget);
    expect(find.text('Your experience'), findsOneWidget);
    expect(find.text('Photo or video'), findsOneWidget);
    expect(find.text('Submit Contribution'), findsOneWidget);
    expect(find.textContaining('automatically checked'), findsOneWidget);
  });

  testWidgets('validates required fields and email before submitting', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Submit Contribution'));
    await tester.pump();

    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please share your experience.'), findsOneWidget);
    expect(find.text('Add a photo or video of the site.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.tap(find.text('Submit Contribution'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('site picker searches and selects a heritage site', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Select a heritage site'));
    await tester.pumpAndSettle();

    expect(find.text('Select a heritage site'), findsWidgets);
    expect(find.text('Raigad Fort'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Kanheri');
    await tester.pump();
    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.text('Raigad Fort'), findsNothing);

    await tester.tap(find.text('Kanheri Caves'));
    await tester.pumpAndSettle();

    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.textContaining('Historical Site'), findsOneWidget);
  });

  testWidgets('back button is available', (tester) async {
    await pumpScreen(tester);

    expect(find.byTooltip('Back'), findsOneWidget);
  });
}
