import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:maharashtra_uncovered/core/data/heritage_data.dart';
import 'package:maharashtra_uncovered/core/data/heritage_sites_loader.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/place_image.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/features/map/distance_label.dart';
import 'package:maharashtra_uncovered/features/map/map_styles.dart';
import 'package:maharashtra_uncovered/features/map/services/reverse_geocoder.dart';
import 'package:maharashtra_uncovered/features/map/widgets/map_spot_card.dart';
import 'package:maharashtra_uncovered/features/map/widgets/map_status_card.dart';
import 'package:maharashtra_uncovered/features/map/widgets/map_style_switcher.dart';
import 'package:maharashtra_uncovered/features/stories/story_detail_screen.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  static const _maharashtraCenter = LatLng(19.7515, 75.7139);
  static const _areaZoom = 16.0;
  static const _tilt = 55.0;
  static const _placeZoom = 10.0;

  final _geocoder = ReverseGeocoder();
  MapLibreMapController? _controller;
  UserLocation? _location;
  bool _permissionGranted = false;
  bool _permanentlyDenied = false;
  bool _requestingPermission = false;
  bool _locationServiceEnabled = true;
  bool _locationOffPrompted = false;
  bool _following = false;
  bool _centered = false;
  bool _is3D = true;
  bool _applyModeCameraOnStyleLoad = false;
  bool _addingMarkers = false;
  bool _showList = false;
  HeritagePlace _selectedPlace = gatewayPlace;
  List<HeritagePlace> _places = mapPlaces;
  late Future<void> _sitesLoaded;
  bool _styleLoaded = false;
  String? _address;
  bool _addressLoading = false;
  int _addressRequestId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sitesLoaded = _loadSites();
    _requestLocationPermission();
  }

  Future<void> _loadSites() async {
    try {
      final sites = await loadHeritageSites();
      if (!mounted || sites.isEmpty) return;
      setState(() => _places = sites);
      if (_styleLoaded) await _addPlaceMarkers();
    } catch (error) {
      debugPrint('Could not load heritage sites: $error');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.onSymbolTapped.remove(_onSymbolTapped);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (!_permissionGranted) {
      _requestLocationPermission();
    } else {
      _refreshLocationService(prompt: true);
    }
  }

  Future<void> _requestLocationPermission() async {
    if (_requestingPermission) return;
    _requestingPermission = true;
    PermissionStatus status;
    try {
      status = await Permission.location.request();
    } catch (error) {
      debugPrint('Location permission request failed: $error');
      _requestingPermission = false;
      return;
    }
    _requestingPermission = false;
    if (!mounted) return;
    setState(() {
      _permissionGranted = status.isGranted || status.isLimited;
      _permanentlyDenied = status.isPermanentlyDenied;
    });
    if (_permissionGranted) {
      await _refreshLocationService(prompt: true);
    }
  }

  Future<void> _refreshLocationService({required bool prompt}) async {
    bool enabled;
    try {
      enabled = await Geolocator.isLocationServiceEnabled();
    } catch (error) {
      debugPrint('Could not check location service: $error');
      return;
    }
    if (!mounted) return;
    setState(() {
      _locationServiceEnabled = enabled;
      if (enabled) _locationOffPrompted = false;
    });
    if (!enabled && prompt && !_locationOffPrompted) {
      _locationOffPrompted = true;
      await _showLocationOffDialog();
    }
  }

  Future<void> _showLocationOffDialog() async {
    if (!mounted) return;
    final turnOn = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location is off'),
        content: const Text('Turn on location to see your area on the map.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Turn on'),
          ),
        ],
      ),
    );
    if (turnOn == true) await _openLocationSettings();
  }

  Future<void> _openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (error) {
      debugPrint('Could not open location settings: $error');
      await openAppSettings();
    }
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller = controller;
    controller.onSymbolTapped.add(_onSymbolTapped);
  }

  Future<void> _onStyleLoaded() async {
    final controller = _controller;
    if (controller == null) return;
    _styleLoaded = true;
    if (kIsWeb) {
      try {
        if (_is3D) {
          await controller.setProjection('globe');
          await controller.addSource(
            'terrain-dem',
            const RasterDemSourceProperties(
              tiles: [
                'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png',
              ],
              tileSize: 256,
              encoding: 'terrarium',
              attribution: '© AWS Terrain Tiles',
            ),
          );
          await controller.setTerrain(
            const TerrainProperties(source: 'terrain-dem', exaggeration: 1.5),
          );
          await controller.setSky(
            const SkyProperties(
              skyColor: '#199EF3',
              horizonColor: '#ffffff',
              fogColor: '#ffffff',
              fogGroundBlend: 0.5,
              horizonFogBlend: 0.5,
              skyHorizonBlend: 0.6,
            ),
          );
        } else {
          await controller.setProjection('mercator');
          await controller.setTerrain(null);
        }
      } catch (error) {
        debugPrint('Web map style setup failed: $error');
      }
    }
    await _sitesLoaded;
    await _addPlaceMarkers();
    if (_applyModeCameraOnStyleLoad) {
      _applyModeCameraOnStyleLoad = false;
      await _applyModeToCamera();
    }
  }

  Future<void> _addPlaceMarkers() async {
    final controller = _controller;
    if (controller == null || _addingMarkers) return;
    _addingMarkers = true;
    try {
      final iconPaths = {
        for (final place in _places) iconAssetForCategory(place.category),
      };
      for (final path in iconPaths) {
        final bytes = await rootBundle.load(path);
        await controller.addImage(path, bytes.buffer.asUint8List(), false, 3);
      }
      await controller.addSymbols(
        [
          for (final place in _places)
            SymbolOptions(
              geometry: LatLng(place.latitude, place.longitude),
              iconImage: iconAssetForCategory(place.category),
              iconSize: 0.8,
              iconAnchor: 'bottom',
            ),
        ],
        [
          for (final place in _places) {'placeId': place.id},
        ],
      );
      await controller.setSymbolIconAllowOverlap(true);
      await controller.setSymbolIconIgnorePlacement(true);
    } catch (error) {
      debugPrint('Could not add place markers: $error');
    } finally {
      _addingMarkers = false;
    }
  }

  void _onSymbolTapped(Symbol symbol) {
    final place = _placeById(symbol.data?['placeId']);
    if (place != null) _selectPlace(place);
  }

  String? _distanceTo(HeritagePlace place) {
    final position = _location?.position;
    if (position == null) return null;
    return formatDistance(
      Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        place.latitude,
        place.longitude,
      ),
    );
  }

  HeritagePlace? _placeById(Object? id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  void _selectPlace(HeritagePlace place) {
    setState(() {
      _selectedPlace = place;
      _showList = false;
    });
    _flyToPlace(place);
  }

  Future<void> _flyToPlace(HeritagePlace place) async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(place.latitude, place.longitude),
          _placeZoom,
        ),
        duration: const Duration(milliseconds: 900),
      );
    } catch (error) {
      debugPrint('Could not fly to place: $error');
    }
  }

  void _openStory(HeritagePlace place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(place: place)),
    );
  }

  Future<void> _setMode(bool is3D) async {
    if (is3D == _is3D) return;
    _applyModeCameraOnStyleLoad = true;
    setState(() {
      _is3D = is3D;
      if (!is3D) _following = false;
    });
  }

  Future<void> _applyModeToCamera() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      if (_is3D && _permissionGranted && _location != null) {
        await _flyTo(_location!.position);
        return;
      }
      final position = await controller.queryCameraPosition();
      if (position == null) return;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: position.target,
            zoom: position.zoom,
            tilt: _is3D ? _tilt : 0,
            bearing: _is3D ? -20 : 0,
          ),
        ),
        duration: const Duration(milliseconds: 800),
      );
      if (!mounted) return;
      if (!_is3D) setState(() => _following = false);
    } catch (error) {
      debugPrint('Could not apply map mode camera: $error');
    }
  }

  void _onUserLocationUpdated(UserLocation location) {
    if (!mounted) return;
    setState(() => _location = location);
    _updateAddress(location.position);
    if (_centered) return;
    _centered = true;
    _flyTo(location.position);
  }

  Future<void> _updateAddress(LatLng position) async {
    if (!_geocoder.shouldLookup(position)) return;
    final requestId = ++_addressRequestId;
    if (mounted && !_addressLoading) setState(() => _addressLoading = true);
    final address = await _geocoder.lookup(position);
    if (!mounted || requestId != _addressRequestId) return;
    setState(() {
      _address = address ?? _address;
      _addressLoading = false;
    });
  }

  Future<void> _flyTo(LatLng target) async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: _areaZoom,
            tilt: _is3D ? _tilt : 0,
            bearing: _is3D ? -20 : 0,
          ),
        ),
        duration: const Duration(milliseconds: 1200),
      );
      if (!mounted) return;
      await controller.updateMyLocationTrackingMode(
        MyLocationTrackingMode.tracking,
      );
      if (!kIsWeb && _is3D) {
        await _applyTrackingTilt(controller);
      }
      if (mounted) setState(() => _following = true);
    } catch (error) {
      debugPrint('Could not follow user location: $error');
    }
  }

  /// Applies the tracking tilt after the tracking-mode transition settles.
  /// MapLibre ignores tilt changes while the camera mode is transitioning,
  /// so retry briefly instead of dropping the tilt.
  Future<void> _applyTrackingTilt(MapLibreMapController controller) async {
    for (var attempt = 0; attempt < 4; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(const Duration(milliseconds: 220));
      }
      if (!mounted) return;
      try {
        final applied = await controller.setTrackingCameraOptions(
          tilt: _tilt,
          duration: const Duration(milliseconds: 300),
        );
        if (applied) return;
      } catch (error) {
        debugPrint('Could not apply tracking tilt: $error');
        return;
      }
    }
  }

  Future<void> _recenter() async {
    if (!_permissionGranted) {
      _permanentlyDenied
          ? await openAppSettings()
          : await _requestLocationPermission();
      return;
    }
    if (!_locationServiceEnabled) {
      _locationOffPrompted = true;
      await _openLocationSettings();
      return;
    }
    final target =
        _location?.position ?? await _controller?.requestMyLocationLatLng();
    if (!mounted) return;
    if (target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waiting for a location fix…')),
      );
      return;
    }
    await _flyTo(target);
  }

  Future<void> _showSearch() async {
    final selected = await showModalBottomSheet<HeritagePlace>(
      context: context,
      backgroundColor: AppColors.creamSoft,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _MapSearchSheet(places: _places),
    );
    if (selected != null && mounted) _selectPlace(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          MapLibreMap(
            styleString: _is3D ? MapStyles.liberty3d : MapStyles.colorful2d,
            compassEnabled: false,
            initialCameraPosition: const CameraPosition(
              target: _maharashtraCenter,
              zoom: 6.5,
              tilt: _tilt,
              bearing: -20,
            ),
            myLocationEnabled: _permissionGranted,
            myLocationTrackingMode: MyLocationTrackingMode.none,
            myLocationStyle: const MyLocationStyle(
              fillColor: Color(0xFF1E88E5),
              bearingColor: Color(0xFF1E88E5),
              accuracyColor: Color(0xFF1E88E5),
              accuracyCircleEnabled: true,
              pulseEnabled: true,
              pulseColor: Color(0xFF1E88E5),
            ),
            onMapCreated: _onMapCreated,
            onStyleLoadedCallback: _onStyleLoaded,
            onUserLocationUpdated: _onUserLocationUpdated,
            onCameraTrackingDismissed: () {
              if (mounted) setState(() => _following = false);
            },
          ),
          if (_showList) _buildListOverlay(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(),
                    if (!_showList) ...[
                      const SizedBox(height: 10),
                      _buildStatusRow(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!_showList) _buildBottomOverlay(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildModeToggle(),
          Positioned(
            right: 0,
            child: CircleIconButton(
              icon: Icons.search_rounded,
              tooltip: 'Search places',
              background: AppColors.surface,
              foreground: AppColors.maroon,
              onPressed: _showSearch,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleTab(
            label: 'Map',
            icon: Icons.map_outlined,
            selected: !_showList,
            onTap: () => setState(() => _showList = false),
          ),
          _toggleTab(
            label: 'List',
            icon: Icons.format_list_bulleted_rounded,
            selected: _showList,
            onTap: () => setState(() => _showList = true),
          ),
        ],
      ),
    );
  }

  Widget _toggleTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = selected ? Colors.white : AppColors.textPrimary;
    return Material(
      color: selected ? AppColors.maroon : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppText.body(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: SizedBox(
                width: double.infinity,
                child: MapStatusCard(
                  permissionGranted: _permissionGranted,
                  permanentlyDenied: _permanentlyDenied,
                  locationServiceEnabled: _locationServiceEnabled,
                  location: _location,
                  address: _address,
                  addressLoading: _addressLoading,
                  onRequestPermission: _requestLocationPermission,
                  onOpenSettings: openAppSettings,
                  onOpenLocationSettings: _openLocationSettings,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        MapStyleSwitcher(is3D: _is3D, onChanged: _setMode),
      ],
    );
  }

  Widget _buildListOverlay() {
    return Positioned.fill(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          MediaQuery.paddingOf(context).top + 76,
          12,
          12,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.creamSoft,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: _places.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final place = _places[index];
              return _buildListTile(place);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(HeritagePlace place) {
    final selected = place.id == _selectedPlace.id;
    return Material(
      color: selected ? AppColors.cream : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _selectPlace(place),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PlaceImage(place.image, width: 56, height: 56),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 14.5, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${place.location} • ${place.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 12,
                        color: AppColors.textMuted,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: AppColors.maroon),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomOverlay() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CircleIconButton(
              icon: _following
                  ? Icons.gps_fixed_rounded
                  : Icons.my_location_rounded,
              tooltip: 'Show my area',
              background: AppColors.surface,
              foreground: AppColors.maroon,
              size: 46,
              iconSize: 22,
              onPressed: _recenter,
            ),
            const SizedBox(height: 10),
            MapSpotCard(
              key: ValueKey(_selectedPlace.id),
              place: _selectedPlace,
              distance: _distanceTo(_selectedPlace),
              onTap: () => _openStory(_selectedPlace),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapSearchSheet extends StatefulWidget {
  const _MapSearchSheet({required this.places});

  final List<HeritagePlace> places;

  @override
  State<_MapSearchSheet> createState() => _MapSearchSheetState();
}

class _MapSearchSheetState extends State<_MapSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final place in widget.places)
        if (query.isEmpty ||
            place.name.toLowerCase().contains(query) ||
            place.category.toLowerCase().contains(query))
          place,
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Search places',
                    style: AppText.heading(size: 20),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search by place or category...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'No places match your search.',
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(bottom: 4),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const Divider(indent: 4, endIndent: 4),
                      itemBuilder: (context, index) {
                        final place = filtered[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          onTap: () => Navigator.of(context).pop(place),
                          leading: PlaceImage(
                            place.image,
                            width: 46,
                            height: 46,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 14,
                              weight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${place.category} • ${place.location}',
                            style: AppText.body(
                              size: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.maroon,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
