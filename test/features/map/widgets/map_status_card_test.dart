import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/map/widgets/map_status_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

void main() {
  testWidgets('prompts to turn on location when the service is off', (
    tester,
  ) async {
    var openedSettings = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MapStatusCard(
            permissionGranted: true,
            permanentlyDenied: false,
            locationServiceEnabled: false,
            location: null,
            address: null,
            addressLoading: false,
            onRequestPermission: () {},
            onOpenSettings: () {},
            onOpenLocationSettings: () => openedSettings = true,
          ),
        ),
      ),
    );

    expect(find.text('Location is off'), findsOneWidget);
    await tester.tap(find.text('Turn on location'));
    expect(openedSettings, isTrue);
  });

  testWidgets('permission states offer allow or open settings', (
    tester,
  ) async {
    var requested = false;
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MapStatusCard(
            permissionGranted: false,
            permanentlyDenied: false,
            locationServiceEnabled: true,
            location: null,
            address: null,
            addressLoading: false,
            onRequestPermission: () => requested = true,
            onOpenSettings: () => opened = true,
            onOpenLocationSettings: () {},
          ),
        ),
      ),
    );

    expect(find.text('Location permission needed'), findsOneWidget);
    await tester.tap(find.text('Allow location'));
    expect(requested, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MapStatusCard(
            permissionGranted: false,
            permanentlyDenied: true,
            locationServiceEnabled: true,
            location: null,
            address: null,
            addressLoading: false,
            onRequestPermission: () {},
            onOpenSettings: () => opened = true,
            onOpenLocationSettings: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open settings'));
    expect(opened, isTrue);
  });

  testWidgets('shows accuracy area and address once located', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MapStatusCard(
            permissionGranted: true,
            permanentlyDenied: false,
            locationServiceEnabled: true,
            location: UserLocation(
              position: const LatLng(19.076, 72.8777),
              altitude: 10,
              bearing: 0,
              speed: 0,
              horizontalAccuracy: 12,
              verticalAccuracy: 0,
              timestamp: DateTime(2026),
              heading: null,
            ),
            address: 'Gateway of India, Mumbai',
            addressLoading: false,
            onRequestPermission: () {},
            onOpenSettings: () {},
            onOpenLocationSettings: () {},
          ),
        ),
      ),
    );

    expect(find.text('You are here'), findsOneWidget);
    expect(find.text('Your area: ±12 m around you'), findsOneWidget);
    expect(find.text('Gateway of India, Mumbai'), findsOneWidget);
  });
}
