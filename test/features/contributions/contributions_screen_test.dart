import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/contributions/contributions_screen.dart';
import 'package:material_ui/material_ui.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Contribution _item({
  required String id,
  required String type,
  required String mediaUrl,
}) => Contribution(
  id: id,
  siteId: 'site-1',
  siteName: 'Ajanta Caves',
  type: type,
  mediaUrl: mediaUrl,
  text: 'The Ajanta Caves are an unforgettable sight, with ancient paintings and rock-cut halls that still glow with colour after centuries.',
  contributorName: 'Bhavesh',
  status: 'approved',
  createdAt: DateTime.now().subtract(const Duration(days: 1)),
);

void main() {
  testWidgets('shows approved visitor stories without private fields', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ContributionsScreen(
          loader: (_) async => [
            _item(
              id: '1',
              type: 'image',
              mediaUrl: 'assets/images/gateway_hero.jpg',
            ),
            _item(
              id: '2',
              type: 'video',
              mediaUrl: 'https://example.com/story.mp4',
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Visitor Voices'), findsOneWidget);
    expect(find.text('Bhavesh'), findsNWidgets(2));
    expect(find.text('Ajanta Caves'), findsNWidgets(2));
    expect(find.text('Verified'), findsNWidgets(2));
    expect(find.text('Watch video story'), findsOneWidget);
    expect(find.textContaining('unforgettable sight'), findsWidgets);
    expect(find.textContaining('@'), findsNothing);
  });

  testWidgets('shows empty state when there are no contributions', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ContributionsScreen(loader: (_) async => const []),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('No visitor stories yet.'), findsOneWidget);
  });

  testWidgets('shows error state with retry', (tester) async {
    _usePhoneViewport(tester);
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ContributionsScreen(
          loader: (_) async {
            calls++;
            throw Exception('offline');
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.textContaining('Could not load visitor stories'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(calls, 2);
  });
}
