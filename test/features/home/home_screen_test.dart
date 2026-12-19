import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester, {VoidCallback? onSeeAll}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(onSeeAll: onSeeAll),
      ),
    );
  }

  testWidgets('renders the home content', (tester) async {
    await pumpHome(tester);

    expect(find.text('Maharashtra\nUncovered'), findsOneWidget);
    expect(find.text('Explore Around Me'), findsOneWidget);
    expect(find.text('Discover hidden stories nearby'), findsOneWidget);
    expect(find.text('Explore by Category'), findsOneWidget);
    expect(find.text('See all →'), findsOneWidget);
    expect(find.text('Forts'), findsOneWidget);
    expect(find.text('Temples'), findsOneWidget);
    expect(find.text('Heritage'), findsOneWidget);
    expect(find.text('Culture'), findsOneWidget);
    expect(find.text('Featured Stories'), findsOneWidget);
    expect(find.text('Raigad Fort'), findsOneWidget);
    expect(find.text('The Capital of Swarajya'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('tapping See all invokes the callback', (tester) async {
    var tapped = false;
    await pumpHome(tester, onSeeAll: () => tapped = true);

    await tester.tap(find.text('See all →'));
    await tester.pump();

    expect(tapped, isTrue);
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
