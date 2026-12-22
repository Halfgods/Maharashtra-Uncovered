import 'package:geolocator/geolocator.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_sites_loader.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/features/hidden/nearby_places.dart';
import 'package:maharashtra_uncovered/features/map/distance_label.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

enum _LocationIssue {
  none,
  permissionDenied,
  permissionPermanentlyDenied,
  serviceOff,
  unavailable,
}

/// "Hidden Around You" — nearby lesser-known heritage places.
class HiddenAroundYouScreen extends StatefulWidget {
  const HiddenAroundYouScreen({super.key, this.placesLoader, this.locate});

  final Future<List<HeritagePlace>> Function()? placesLoader;
  final Future<Coordinates?> Function()? locate;

  @override
  State<HiddenAroundYouScreen> createState() => _HiddenAroundYouScreenState();
}

class _HiddenAroundYouScreenState extends State<HiddenAroundYouScreen> {
  List<HeritagePlace> _places = const [];
  Coordinates? _coordinates;
  bool _loading = true;
  bool _locating = false;
  _LocationIssue _issue = _LocationIssue.none;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final placesFuture = _loadPlaces();
    final locationFuture = _resolveLocation();
    final places = await placesFuture;
    final coordinates = await locationFuture;
    if (!mounted) return;
    setState(() {
      _places = places;
      _coordinates = coordinates;
      _loading = false;
      _locating = false;
    });
  }

  Future<List<HeritagePlace>> _loadPlaces() async {
    try {
      return await (widget.placesLoader ?? loadHeritageSites)();
    } catch (error) {
      debugPrint('Could not load heritage sites: $error');
      return const [];
    }
  }

  Future<Coordinates?> _resolveLocation() async {
    try {
      return await (widget.locate ?? _locate)();
    } catch (error) {
      debugPrint('Could not get location: $error');
      if (mounted) setState(() => _issue = _LocationIssue.unavailable);
      return null;
    }
  }

  Future<void> _retryLocation() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _issue = _LocationIssue.none;
    });
    final coordinates = await _resolveLocation();
    if (!mounted) return;
    setState(() {
      _coordinates = coordinates;
      _locating = false;
      _issue = coordinates == null && _issue == _LocationIssue.none
          ? _LocationIssue.unavailable
          : _issue;
    });
  }

  Future<Coordinates?> _locate() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      if (mounted) setState(() => _issue = _LocationIssue.permissionDenied);
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() => _issue = _LocationIssue.permissionPermanentlyDenied);
      }
      return null;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (mounted) setState(() => _issue = _LocationIssue.serviceOff);
      return null;
    }
    // A last-known fix appears instantly; fall back to a live fix when none
    // is cached. The live request is capped so the page never hangs.
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return (latitude: last.latitude, longitude: last.longitude);
      }
    } catch (error) {
      debugPrint('Could not read last known location: $error');
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } catch (error) {
      debugPrint('Could not get current location: $error');
      return null;
    }
  }

  Future<void> _openLocationSettings() async {
    try {
      if (_issue == _LocationIssue.permissionDenied ||
          _issue == _LocationIssue.permissionPermanentlyDenied) {
        await openAppSettings();
      } else {
        await Geolocator.openLocationSettings();
      }
    } catch (error) {
      debugPrint('Could not open settings: $error');
    }
  }

  String get _subtitle {
    if (_loading || _locating) return 'Locating…';
    if (_coordinates != null) return 'Near you';
    return switch (_issue) {
      _LocationIssue.serviceOff => 'Turn on location',
      _LocationIssue.permissionDenied ||
      _LocationIssue.permissionPermanentlyDenied => 'Permission needed',
      _ => 'Location unavailable',
    };
  }

  String get _emptyMessage => switch (_issue) {
    _LocationIssue.serviceOff =>
      'Location services are off. Turn them on to see hidden gems near you.',
    _LocationIssue.permissionDenied =>
      'Allow location access so we can find heritage places around you.',
    _LocationIssue.permissionPermanentlyDenied => 'Location access is blocked. Enable it in app settings to see places near you.',
    _ => 'Turn on location to see hidden gems near you.',
  };

  @override
  Widget build(BuildContext context) {
    final coordinates = _coordinates;
    final cards = coordinates != null
        ? [
            for (final nearby in nearestPlaces(
              _places,
              coordinates.latitude,
              coordinates.longitude,
              limit: 10,
            ))
              (place: nearby.place, distance: formatDistance(nearby.meters)),
          ]
        : const <({HeritagePlace place, String distance})>[];
    final locating = _loading || _locating;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            _Header(subtitle: _subtitle),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: _DiscoverBanner(),
            ),
            const SizedBox(height: 16),
            if (cards.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                child: Column(
                  children: [
                    Icon(
                      locating
                          ? Icons.location_searching_rounded
                          : Icons.location_off_outlined,
                      size: 44,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      locating
                          ? 'Finding places near you…'
                          : coordinates == null
                          ? _emptyMessage
                          : 'No hidden places found yet.',
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        size: 13.5,
                        color: AppColors.textMuted,
                        height: 1.5,
                      ),
                    ),
                    if (locating) ...[
                      const SizedBox(height: 16),
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.maroon,
                        ),
                      ),
                    ] else if (coordinates == null) ...[
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _retryLocation,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                        ),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text('Try again'),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: _openLocationSettings,
                        child: const Text('Open settings'),
                      ),
                    ],
                  ],
                ),
              )
            else
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: _PlaceCard(
                    place: card.place,
                    distance: card.distance,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StoryDetailScreen(place: card.place),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              background: AppColors.surface,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hidden Around You',
                  textAlign: TextAlign.center,
                  style: AppText.heading(size: 22, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.maroon,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      subtitle,
                      style: AppText.body(
                        size: 12,
                        color: AppColors.textMuted,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverBanner extends StatelessWidget {
  const _DiscoverBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFF8E9E2), Color(0xFFEFE3F3)],
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.near_me_rounded,
                    size: 20,
                    color: Color(0xFFE0A02C),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Discover local gems just around you!',
                      style: AppText.heading(
                        size: 15,
                        weight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 112,
            height: 92,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                stops: [0.0, 0.35],
              ).createShader(bounds),
              child: Image.asset(Images.raigadNagarkhana, fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.place,
    required this.distance,
    required this.onTap,
  });

  final HeritagePlace place;
  final String distance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PlaceImage(place.image, width: 66, height: 66),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: AppText.heading(
                          size: 16.5,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        distance.isEmpty
                            ? place.category
                            : '$distance • ${place.category}',
                        style: AppText.body(
                          size: 12,
                          color: AppColors.textMuted,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 24,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
