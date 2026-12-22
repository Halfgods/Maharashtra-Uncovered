import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/facts/facts_explorer_screen.dart';
import 'package:material_ui/material_ui.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _sampleResponse =
    'Harishchandragad Fort is a historic hill fort in the Western Ghats.\n\n'
    '**Key Points:**\n'
    '- **Location:** Ahilyanagar district, Maharashtra\n'
    '- **Historical Significance:** Over 1,500 years old\n'
    '- **Architecture:** Rock-cut caves and temples\n\n'
    '*Sources: Wikipedia, Giritvaa.*';

FactResult _sampleResult() => const FactResult(
  response: _sampleResponse,
  sourceLinks: [
    'https://en.wikipedia.org/wiki/Harishchandragad',
    'https://www.giritvaa.com/articles/harishchandragad',
  ],
  source: 'ai model',
);

void main() {
  testWidgets(
    'renders distinct summary, fact cards and clickable source pills',
    (tester) async {
      _usePhoneViewport(tester);
      final completer = Completer<FactResult>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: FactsExplorerScreen(
            initialQuery: 'Harishchandragad Fort',
            loader: (_, _, _) => completer.future,
          ),
        ),
      );

      expect(find.text('Consulting the archives…'), findsOneWidget);

      completer.complete(_sampleResult());
      await tester.pump();
      await tester.pump();

      expect(find.text('Consulting the archives…'), findsNothing);
      expect(find.textContaining('historic hill fort'), findsOneWidget);
      expect(find.text('KEY POINTS'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Ahilyanagar district, Maharashtra'), findsOneWidget);
      expect(find.text('Historical Significance'), findsOneWidget);
      expect(find.text('Over 1,500 years old'), findsOneWidget);
      expect(find.text('Architecture'), findsOneWidget);
      expect(find.text('en.wikipedia.org'), findsOneWidget);
      expect(find.text('giritvaa.com'), findsOneWidget);
      expect(
        find.byTooltip('https://en.wikipedia.org/wiki/Harishchandragad'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byTooltip('https://en.wikipedia.org/wiki/Harishchandragad'),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('validates empty input before asking', (tester) async {
    _usePhoneViewport(tester);
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: FactsExplorerScreen(
          loader: (_, _, _) async {
            calls++;
            return _sampleResult();
          },
        ),
      ),
    );

    await tester.tap(find.byTooltip('Ask'));
    await tester.pump();

    expect(find.text('Enter a place or question first.'), findsOneWidget);
    expect(calls, 0);
  });

  testWidgets('shows error state and retries with refresh', (tester) async {
    _usePhoneViewport(tester);
    var calls = 0;
    var refreshed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: FactsExplorerScreen(
          initialQuery: 'Harishchandragad Fort',
          loader: (query, lang, refresh) async {
            calls++;
            refreshed = refresh;
            if (calls == 1) throw Exception('offline');
            return _sampleResult();
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Could not load the facts'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();

    expect(calls, 2);
    expect(refreshed, isTrue);
    expect(find.text('AI Heritage Guide'), findsOneWidget);
    expect(find.textContaining('historic hill fort'), findsOneWidget);
  });
}
