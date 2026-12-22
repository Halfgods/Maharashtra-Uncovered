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

Widget _app({required Future<Model3DResult> Function(String) resolve}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: Model3DViewerScreen(place: _place, resolve: resolve),
    );

void main() {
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
