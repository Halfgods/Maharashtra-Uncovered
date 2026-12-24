import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_loading.dart';
import 'package:maharashtra_uncovered/core/widgets/model_3d_view.dart';
import 'package:maharashtra_uncovered/features/stories/model_3d_viewer_screen.dart';
import 'package:material_ui/material_ui.dart';

const _place = HeritagePlace(
  id: 'abc',
  name: 'Harishchandragad Fort',
  subtitle: 'Maharashtra, India',
  location: 'Maharashtra',
  category: 'Fort',
  image: '',
  description: '',
);

Widget _app({
  required Future<Model3DResult> Function(String) resolve,
  Stream<Model3DResult> Function(String)? watch,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Model3DViewerScreen(place: _place, resolve: resolve, watch: watch),
);

void main() {
  const pending = Model3DResult(siteId: 'abc', type: 'generating');
  const ready = Model3DResult(
    siteId: 'abc',
    type: 'glb',
    url: 'https://example.com/fort.glb',
    fallbackUrl: 'https://fastapi.example/view-3d?cached=true&id=abc',
  );

  testWidgets('socket delivers the model without starting a parallel GET', (
    tester,
  ) async {
    final updates = StreamController<Model3DResult>(sync: true);
    await tester.pumpWidget(
      _app(
        watch: (_) => updates.stream,
        resolve: (_) async => fail('unexpected HTTP request'),
      ),
    );
    updates.add(pending);
    await tester.pump();
    expect(find.text('Generating a 3D model'), findsOneWidget);
    updates.add(ready);
    await tester.pump();
    await tester.pump();
    expect(updates.hasListener, isFalse);
    expect(tester.widget<Model3DView>(find.byType(Model3DView)).url, ready.url);
    unawaited(updates.close());
  });

  testWidgets(
    'an existing Sketchfab embed still opens if FastAPI is unreachable',
    (tester) async {
      const place = HeritagePlace(
        id: '6b2979065bf5ce1bb4bb27db',
        name: 'Ajanta Caves',
        subtitle: '',
        category: 'Heritage',
        location: 'Maharashtra',
        image: '',
        description: '',
        model3dUrl: 'https://sketchfab.com/models/abc/embed',
        modelGlbUrl: 'https://storage.example/unrelated.glb',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Model3DViewerScreen(
            place: place,
            watch: (_) => const Stream.empty(),
            resolve: (_) async => throw TimeoutException('offline'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        tester.widget<Model3DView>(find.byType(Model3DView)).url,
        place.model3dUrl,
      );
    },
  );

  testWidgets(
    'a broken socket switches to HTTP and retries only while generating',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _app(
          watch: (_) => Stream.error(TimeoutException('idle socket')),
          resolve: (_) async => ++calls == 1 ? pending : ready,
        ),
      );
      await tester.pump();
      expect(calls, 1);
      await tester.pump(const Duration(seconds: 15));
      await tester.pump();
      expect(find.byType(Model3DView), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      expect(calls, 2);
    },
  );

  testWidgets(
    'a terminal failure waits for manual retry, a premature close uses GET',
    (tester) async {
      var attempts = 0;
      var gets = 0;
      await tester.pumpWidget(
        _app(
          watch: (_) => ++attempts == 1
              ? Stream.value(const Model3DResult(siteId: 'abc', type: 'failed'))
              : const Stream.empty(),
          resolve: (_) async {
            gets++;
            return ready;
          },
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(gets, 0);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump();
      expect(gets, 1);
      expect(find.byType(Model3DView), findsOneWidget);
    },
  );

  testWidgets(
    'a broken CDN model tries its saved copy once then offers retry',
    (tester) async {
      await tester.pumpWidget(_app(resolve: (_) async => ready));
      await tester.pump();
      Model3DView view() =>
          tester.widget<Model3DView>(find.byType(Model3DView));
      view().onError();
      await tester.pump();
      expect(view().url, ready.fallbackUrl);
      view().onError();
      await tester.pump();
      expect(find.text('Try again'), findsOneWidget);
    },
  );

  testWidgets('a stalled job times out and the subscription is cancelled', (
    tester,
  ) async {
    final updates = StreamController<Model3DResult>(sync: true);
    await tester.pumpWidget(
      _app(
        watch: (_) => updates.stream,
        resolve: (_) async => fail('unexpected GET'),
      ),
    );
    updates.add(pending);
    await tester.pump();
    await tester.pump(const Duration(minutes: 15));
    expect(updates.hasListener, isFalse);
    expect(find.text('Try again'), findsOneWidget);
    unawaited(updates.close());
  });

  testWidgets('leaving the screen cancels pending HTTP retries', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(
        resolve: (_) async {
          calls++;
          return pending;
        },
      ),
    );
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
    expect(calls, 1);
  });

  testWidgets('animates while generating, then renders the GLB model', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(
        resolve: (id) async {
          calls++;
          if (calls == 1) {
            return const Model3DResult(
              siteId: 'abc',
              type: 'generating',
              retryAfter: 1,
            );
          }
          return const Model3DResult(
            siteId: 'abc',
            type: 'glb',
            url: 'https://example.com/model.glb',
          );
        },
      ),
    );
    await tester.pump();
    expect(find.byType(Model3DLoading), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Model3DLoading), findsNothing);
    final view = tester.widget<Model3DView>(find.byType(Model3DView));
    expect(view.isGlb, isTrue);
    expect(view.url, 'https://example.com/model.glb');
  });

  testWidgets('shows a retry card when no model is available', (tester) async {
    await tester.pumpWidget(
      _app(resolve: (_) async => const Model3DResult(siteId: 'abc')),
    );
    await tester.pump();
    expect(find.text('3D view not ready'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
