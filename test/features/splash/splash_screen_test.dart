import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/features/splash/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the splash artwork then finishes', (tester) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(home: SplashScreen(onFinished: () => finished = true)),
    );

    expect(find.image(const AssetImage('docs/splash_screen.png')), findsOne);
    expect(finished, isFalse);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(finished, isTrue);
  });
}
