import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

class MapStatusCard extends StatelessWidget {
  const MapStatusCard({
    super.key,
    required this.permissionGranted,
    required this.permanentlyDenied,
    required this.locationServiceEnabled,
    required this.location,
    required this.address,
    required this.addressLoading,
    required this.onRequestPermission,
    required this.onOpenSettings,
    required this.onOpenLocationSettings,
  });

  final bool permissionGranted;
  final bool permanentlyDenied;
  final bool locationServiceEnabled;
  final UserLocation? location;
  final String? address;
  final bool addressLoading;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenLocationSettings;

  static final _titleStyle = AppText.body(size: 13, weight: FontWeight.w700);
  static final _bodyStyle = AppText.body(
    size: 11.5,
    color: AppColors.textMuted,
    height: 1.35,
  );

  static ButtonStyle _buttonStyle() => FilledButton.styleFrom(
    minimumSize: const Size(0, 34),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: AppText.body(size: 12.5, weight: FontWeight.w600),
  );

  Widget _card({required Widget child}) {
    return Card(
      elevation: 3,
      shadowColor: AppColors.shadow,
      color: AppColors.surface,
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }

  Widget _prompt({
    required String title,
    required String message,
    required String action,
    required VoidCallback onPressed,
  }) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: _titleStyle),
          const SizedBox(height: 3),
          Text(message, style: _bodyStyle),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: onPressed,
            style: _buttonStyle(),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!permissionGranted) {
      return _prompt(
        title: 'Location permission needed',
        message: 'Allow location to see your area on the 3D map.',
        action: permanentlyDenied ? 'Open settings' : 'Allow location',
        onPressed: permanentlyDenied ? onOpenSettings : onRequestPermission,
      );
    }

    if (!locationServiceEnabled) {
      return _prompt(
        title: 'Location is off',
        message: 'Turn on location to see your area on the map.',
        action: 'Turn on location',
        onPressed: onOpenLocationSettings,
      );
    }

    final location = this.location;
    if (location == null) {
      return _card(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Flexible(child: Text('Finding your area…', style: _titleStyle)),
          ],
        ),
      );
    }

    final accuracy = location.horizontalAccuracy;
    final area = accuracy == null
        ? 'Your location'
        : 'Your area: ±${accuracy.round()} m around you';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.my_location, size: 15, color: Color(0xFF1E88E5)),
              const SizedBox(width: 6),
              Flexible(child: Text('You are here', style: _titleStyle)),
            ],
          ),
          const SizedBox(height: 3),
          Text(area, style: _titleStyle.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(
            address ??
                (addressLoading ? 'Finding address…' : 'Address unavailable'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: _bodyStyle,
          ),
        ],
      ),
    );
  }
}
