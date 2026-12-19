import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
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
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: StoryDetailScreen(place: place),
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
}

void main() {
  testWidgets('renders hero, tabs and story content for Gateway of India', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester);

    expect(find.text('Gateway of India'), findsOneWidget);
    expect(find.text('Mumbai, Maharashtra'), findsOneWidget);
    expect(find.text('Monument'), findsOneWidget);
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Then vs Now'), findsOneWidget);
    expect(find.text('Facts'), findsOneWidget);
    expect(find.textContaining('majestic monument'), findsOneWidget);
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

    await _tapTab(tester, 'Then vs Now');
    expect(find.textContaining('Then:'), findsOneWidget);

    await _tapTab(tester, 'Timeline');
    expect(find.text('1924'), findsOneWidget);
    expect(find.text('Gateway opens'), findsOneWidget);
  });

  testWidgets('renders another place such as Kanheri Caves', (tester) async {
    _usePhoneViewport(tester);
    await _pumpScreen(tester, place: kanheriPlace);

    expect(find.text('Kanheri Caves'), findsOneWidget);
    expect(find.text('Historical Site'), findsOneWidget);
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
