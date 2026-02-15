import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/sync_status_badge_widget.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/best_zone_fab_widget.dart';
import './widgets/map_controls_widget.dart';
import './widgets/zone_detail_sheet_widget.dart';

/// Interactive Zone Map Screen
/// Displays grid-based fish availability zones with color-coded visualization
/// Implements Maritime Functional Minimalism with touch-optimized controls
class InteractiveZoneMap extends StatefulWidget {
  const InteractiveZoneMap({super.key});

  @override
  State<InteractiveZoneMap> createState() => _InteractiveZoneMapState();
}

class _InteractiveZoneMapState extends State<InteractiveZoneMap> {
  GoogleMapController? _mapController;
  bool _isFullScreen = false;
  bool _showBathymetricLayer = false;
  String _selectedZoneFilter = 'all';
  Position? _currentPosition;
  final Set<Polygon> _zonePolygons = {};
  final Set<Marker> _userMarkers = {};
  Map<String, dynamic>? _selectedZone;
  SyncStatus _syncStatus = SyncStatus.synced;
  DateTime _lastSyncTime = DateTime.now().subtract(const Duration(minutes: 3));

  // Vizhinjam-Varkala coastal belt coordinates
  static const LatLng _initialPosition = LatLng(8.3803, 76.9894);
  static const double _initialZoom = 11.0;

  // Mock fishing zones data with grid-based coordinates
  final List<Map<String, dynamic>> _fishingZones = [
    {
      "id": "zone_001",
      "name": "Vizhinjam North",
      "availability": "High",
      "probability": 85,
      "color": Colors.green,
      "coordinates": [
        const LatLng(8.4200, 76.9700),
        const LatLng(8.4200, 77.0000),
        const LatLng(8.3900, 77.0000),
        const LatLng(8.3900, 76.9700),
      ],
      "seaTemp": "28.5°C",
      "weather": "Clear skies, light breeze",
      "tideLevel": "High tide at 14:30",
      "moonPhase": "Waxing Gibbous (78%)",
      "bestTime": "05:30 - 08:00, 17:00 - 19:30",
      "depth": "12-18m",
    },
    {
      "id": "zone_002",
      "name": "Kovalam East",
      "availability": "Medium",
      "probability": 62,
      "color": Colors.orange,
      "coordinates": [
        const LatLng(8.3900, 76.9700),
        const LatLng(8.3900, 77.0000),
        const LatLng(8.3600, 77.0000),
        const LatLng(8.3600, 76.9700),
      ],
      "seaTemp": "27.8°C",
      "weather": "Partly cloudy, moderate wind",
      "tideLevel": "Low tide at 08:15",
      "moonPhase": "Waxing Gibbous (78%)",
      "bestTime": "06:00 - 09:00, 16:30 - 18:30",
      "depth": "8-15m",
    },
    {
      "id": "zone_003",
      "name": "Poovar South",
      "availability": "Low",
      "probability": 38,
      "color": Colors.red,
      "coordinates": [
        const LatLng(8.3600, 76.9700),
        const LatLng(8.3600, 77.0000),
        const LatLng(8.3300, 77.0000),
        const LatLng(8.3300, 76.9700),
      ],
      "seaTemp": "29.2°C",
      "weather": "Overcast, strong wind",
      "tideLevel": "High tide at 15:00",
      "moonPhase": "Waxing Gibbous (78%)",
      "bestTime": "05:00 - 07:00",
      "depth": "5-10m",
    },
    {
      "id": "zone_004",
      "name": "Varkala West",
      "availability": "High",
      "probability": 78,
      "color": Colors.green,
      "coordinates": [
        const LatLng(8.4200, 77.0000),
        const LatLng(8.4200, 77.0300),
        const LatLng(8.3900, 77.0300),
        const LatLng(8.3900, 77.0000),
      ],
      "seaTemp": "28.1°C",
      "weather": "Clear, calm sea",
      "tideLevel": "Low tide at 09:00",
      "moonPhase": "Waxing Gibbous (78%)",
      "bestTime": "05:00 - 08:30, 17:30 - 19:00",
      "depth": "15-22m",
    },
    {
      "id": "zone_005",
      "name": "Chowara Central",
      "availability": "Medium",
      "probability": 55,
      "color": Colors.orange,
      "coordinates": [
        const LatLng(8.3900, 77.0000),
        const LatLng(8.3900, 77.0300),
        const LatLng(8.3600, 77.0300),
        const LatLng(8.3600, 77.0000),
      ],
      "seaTemp": "28.9°C",
      "weather": "Scattered clouds, light wind",
      "tideLevel": "High tide at 14:45",
      "moonPhase": "Waxing Gibbous (78%)",
      "bestTime": "06:30 - 09:00, 16:00 - 18:00",
      "depth": "10-16m",
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  /// Initialize map with zone polygons
  void _initializeMap() {
    for (var zone in _fishingZones) {
      _zonePolygons.add(
        Polygon(
          polygonId: PolygonId(zone["id"] as String),
          points: zone["coordinates"] as List<LatLng>,
          strokeWidth: 3,
          strokeColor: (zone["color"] as Color).withValues(alpha: 0.9),
          fillColor: (zone["color"] as Color).withValues(alpha: 0.3),
          consumeTapEvents: true,
          onTap: () => _onZoneTap(zone),
        ),
      );
    }
  }

  /// Get current device location
  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() {
          _currentPosition = position;
        });
      }
    } catch (e) {
      // Silent fail - location is optional
    }
  }

  /// Handle zone tap to show details
  void _onZoneTap(Map<String, dynamic> zone) {
    setState(() {
      _selectedZone = zone;
    });
    _showZoneDetails(zone);
  }

  /// Show zone details in bottom sheet
  void _showZoneDetails(Map<String, dynamic> zone) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ZoneDetailSheetWidget(zone: zone),
    );
  }

  /// Navigate to best zone
  void _navigateToBestZone() {
    final bestZone = _fishingZones.reduce(
      (a, b) => (a["probability"] as int) > (b["probability"] as int) ? a : b,
    );

    final coordinates = bestZone["coordinates"] as List<LatLng>;
    final centerLat =
        coordinates.map((e) => e.latitude).reduce((a, b) => a + b) /
        coordinates.length;
    final centerLng =
        coordinates.map((e) => e.longitude).reduce((a, b) => a + b) /
        coordinates.length;

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(centerLat, centerLng), 13.0),
    );

    _onZoneTap(bestZone);
  }

  /// Center map on current location
  void _centerOnCurrentLocation() {
    if (_currentPosition != null) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          13.0,
        ),
      );
    }
  }

  /// Toggle bathymetric layer
  void _toggleBathymetricLayer() {
    setState(() {
      _showBathymetricLayer = !_showBathymetricLayer;
    });
  }

  /// Filter zones by availability
  void _filterZones(String filter) {
    setState(() {
      _selectedZoneFilter = filter;
      _zonePolygons.clear();

      for (var zone in _fishingZones) {
        if (filter == 'all' || zone["availability"] == filter) {
          _zonePolygons.add(
            Polygon(
              polygonId: PolygonId(zone["id"] as String),
              points: zone["coordinates"] as List<LatLng>,
              strokeWidth: 3,
              strokeColor: (zone["color"] as Color).withValues(alpha: 0.9),
              fillColor: (zone["color"] as Color).withValues(alpha: 0.3),
              consumeTapEvents: true,
              onTap: () => _onZoneTap(zone),
            ),
          );
        }
      }
    });
  }

  /// Add personal marker on long press
  void _addPersonalMarker(LatLng position) {
    showDialog(
      context: context,
      builder: (context) {
        String note = '';
        return AlertDialog(
          title: Text(
            'Add Personal Marker',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          content: TextField(
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'Enter your note',
            ),
            onChanged: (value) => note = value,
            maxLength: 50,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (note.isNotEmpty) {
                  setState(() {
                    _userMarkers.add(
                      Marker(
                        markerId: MarkerId('marker_${_userMarkers.length}'),
                        position: position,
                        infoWindow: InfoWindow(title: note),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueBlue,
                        ),
                      ),
                    );
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: _isFullScreen
          ? null
          : CustomAppBar(
              title: 'Fishing Zones',
              leading: IconButton(
                icon: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: theme.colorScheme.onPrimary,
                  size: 24,
                ),
                onPressed: () => Navigator.pop(context),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 2.w),
                  child: Center(
                    child: SyncStatusBadgeWidget(
                      status: _syncStatus,
                      lastSyncTime: _lastSyncTime,
                      onTap: () async {
                        setState(() => _syncStatus = SyncStatus.syncing);
                        await Future.delayed(const Duration(seconds: 2));
                        setState(() {
                          _syncStatus = SyncStatus.synced;
                          _lastSyncTime = DateTime.now();
                        });
                      },
                    ),
                  ),
                ),
                IconButton(
                  icon: CustomIconWidget(
                    iconName: _isFullScreen ? 'fullscreen_exit' : 'fullscreen',
                    color: theme.colorScheme.onPrimary,
                    size: 24,
                  ),
                  tooltip: _isFullScreen
                      ? 'Exit full screen'
                      : 'Enter full screen',
                  onPressed: () {
                    setState(() {
                      _isFullScreen = !_isFullScreen;
                    });
                  },
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
              ],
            ),
      body: SafeArea(
        child: Stack(
          children: [
            // Google Maps
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _initialPosition,
                zoom: _initialZoom,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
              },
              polygons: _zonePolygons,
              markers: _userMarkers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onLongPress: _addPersonalMarker,
              mapType: _showBathymetricLayer
                  ? MapType.satellite
                  : MapType.normal,
            ),

            // Map Controls Overlay
            Positioned(
              top: 2.h,
              right: 4.w,
              child: MapControlsWidget(
                showBathymetricLayer: _showBathymetricLayer,
                selectedZoneFilter: _selectedZoneFilter,
                onToggleBathymetric: _toggleBathymetricLayer,
                onFilterChange: _filterZones,
                onCenterLocation: _centerOnCurrentLocation,
              ),
            ),

            // Best Zone FAB
            Positioned(
              bottom: 2.h,
              right: 4.w,
              child: BestZoneFabWidget(onPressed: _navigateToBestZone),
            ),

            // Zone Legend
            if (!_isFullScreen)
              Positioned(
                bottom: 2.h,
                left: 4.w,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Zone Legend',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      _buildLegendItem(theme, Colors.green, 'High (>70%)'),
                      SizedBox(height: 0.5.h),
                      _buildLegendItem(theme, Colors.orange, 'Medium (40-70%)'),
                      SizedBox(height: 0.5.h),
                      _buildLegendItem(theme, Colors.red, 'Low (<40%)'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build legend item
  Widget _buildLegendItem(ThemeData theme, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4.w,
          height: 2.h,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.sp),
        ),
      ],
    );
  }
}
