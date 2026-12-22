import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/username_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserProfile.instance.setUsername('');
  });

  testWidgets('validates, saves and persists a username', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showUsernameSheet(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save profile'));
    await tester.pump();
    expect(find.text('Please enter a username.'), findsOneWidget);
    expect(UserProfile.instance.username, isEmpty);

    await tester.enterText(find.byType(TextField), 'Aarav');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(UserProfile.instance.username, 'Aarav');
    expect(
      (await SharedPreferences.getInstance()).getString('profile_username'),
      'Aarav',
    );
    await UserProfile.instance.setUsername('');
  });
}
