import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/map/widgets/map_spot_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows place details and calls onTap', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: MapSpotCard(
                place: gatewayPlace,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Gateway of India'), findsOneWidget);
    expect(find.text('Mumbai • 2.8 km'), findsOneWidget);
    expect(find.textContaining('majestic monument'), findsOneWidget);

    await tester.tap(find.text('Gateway of India'));
    expect(tapped, isTrue);
  });

  testWidgets('shows the live distance when provided', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MapSpotCard(
            place: gatewayPlace,
            distance: '18.4 km',
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Mumbai • 18.4 km'), findsOneWidget);
  });
}
