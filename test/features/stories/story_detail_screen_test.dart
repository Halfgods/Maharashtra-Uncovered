import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_view.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  HeritagePlace place = gatewayPlace,
  Future<FactResult> Function(String, String, bool)? factLoader,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: StoryDetailScreen(
        place: place,
        factLoader:
            factLoader ??
            (query, _, _) async => FactResult(
              response:
                  'Detailed AI history for $query.\n\n**Key Points:**\n- **Location:** Maharashtra\n- **History:** Centuries old',
              sourceLinks: const [
                'https://en.wikipedia.org/wiki/Harishchandragad',
              ],
              source: 'ai model',
            ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  final tab = find.text(label);
  await tester.ensureVisible(tab);
  await tester.pump();
  await tester.tap(tab);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('renders hero, tabs and story content for Gateway of India', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester);

    expect(find.text('Gateway of India'), findsWidgets);
    expect(find.text('Mumbai, Maharashtra'), findsOneWidget);
    expect(find.text('Monument'), findsOneWidget);
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Then vs Now'), findsOneWidget);
    expect(find.text('Facts'), findsOneWidget);
    expect(find.textContaining('majestic monument'), findsOneWidget);
    expect(find.text('Listen to the story'), findsOneWidget);
    expect(find.text('Did you know?'), findsOneWidget);
    expect(find.textContaining('Explore Nearby'), findsOneWidget);
  });

  testWidgets('switches between Facts, Then vs Now and Timeline tabs', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester);

    await _tapTab(tester, 'Facts');
    expect(
      find.text('Foundation stone laid on 31 March 1911 by George V.'),
      findsOneWidget,
    );
    expect(find.text('Quick facts'), findsOneWidget);
    expect(find.text('Ask the AI guide'), findsOneWidget);
    expect(find.text('AI Heritage Guide'), findsOneWidget);
    expect(
      find.text('Detailed AI history for Gateway of India.'),
      findsOneWidget,
    );
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);
    expect(
      find.byTooltip('https://en.wikipedia.org/wiki/Harishchandragad'),
      findsOneWidget,
    );

    await _tapTab(tester, 'Then vs Now');
    expect(find.textContaining('Then:'), findsOneWidget);
    expect(find.text('THEN'), findsOneWidget);
    expect(find.text('NOW'), findsOneWidget);
    expect(find.text('Drag to compare'), findsOneWidget);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);
    await tester.drag(
      find.byIcon(Icons.swap_horiz_rounded),
      const Offset(-60, 0),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Open full screen'));
    await tester.pump();
    await tester.tap(find.text('Open full screen'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsWidgets);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await _tapTab(tester, 'Timeline');
    expect(find.text('1924'), findsOneWidget);
    expect(find.text('Gateway opens'), findsOneWidget);
  });

  testWidgets('renders another place such as Kanheri Caves', (tester) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester, place: kanheriPlace);

    expect(find.text('Kanheri Caves'), findsWidgets);
    expect(find.text('Historical Site'), findsOneWidget);
    // Every place can attempt an AI-generated 3D view.
    expect(find.text('3D'), findsOneWidget);
  });

  testWidgets('Gateway of India hero opens the 3D model viewer', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester);

    expect(find.text('3D'), findsOneWidget);
    await tester.tap(find.text('3D'));
    await tester.pumpAndSettle();

    expect(find.text('Interactive 3D view'), findsOneWidget);
    final viewer = tester.widget<Model3DView>(find.byType(Model3DView));
    expect(viewer.url, gatewayPlace.model3dUrl);
    expect(viewer.url, contains('sketchfab.com'));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Interactive 3D view'), findsNothing);
    expect(find.text('3D'), findsOneWidget);
  });

  testWidgets('Explore Nearby opens Hidden Around You', (tester) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester);

    final button = find.textContaining('Explore Nearby');
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Hidden Around You'), findsOneWidget);
  });
}
