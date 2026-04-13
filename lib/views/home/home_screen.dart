// lib/views/home/home_screen.dart
// Main map screen showing Nairobi parking locations

import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/parking_location_model.dart';
import '../../providers/app_providers.dart';
import '../../services/location_service.dart';
import '../../widgets/parking_detail_sheet.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/active_booking_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  BitmapDescriptor? _availableMarker;
  BitmapDescriptor? _occupiedMarker;
  BitmapDescriptor? _almostFullMarker;
  bool _isMapReady = false;
  StreamSubscription? _locationSub;

  static const CameraPosition _nairobiCBD = CameraPosition(
    target: LatLng(AppConstants.nairobiLat, AppConstants.nairobiLng),
    zoom: AppConstants.defaultZoom,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initLocation();
    _loadCustomMarkers();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapController?.dispose();
    _locationSub?.cancel();
    super.dispose();
  }

  Future<void> _loadCustomMarkers() async {
    // Create custom marker bitmaps
    _availableMarker = await _createCustomMarker(AppTheme.availableColor);
    _occupiedMarker = await _createCustomMarker(AppTheme.occupiedColor);
    _almostFullMarker = await _createCustomMarker(AppTheme.reservedColor);
  }

  Future<BitmapDescriptor> _createCustomMarker(Color color) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    const size = Size(48, 48);

    final paint = Paint()..color = color;
    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // Draw shadow
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2 + 2),
      20,
      shadowPaint,
    );

    // Draw main circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      20,
      paint,
    );

    // Draw white 'P' text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'P',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        size.width / 2 - textPainter.width / 2,
        size.height / 2 - textPainter.height / 2,
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(48, 48);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  Future<void> _initLocation() async {
    try {
      ref.read(userLocationProvider.notifier).setLoading();
      final position = await LocationService.getCurrentLocation();
      if (position != null) {
        ref
            .read(userLocationProvider.notifier)
            .setLocation(position.latitude, position.longitude);

        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            AppConstants.defaultZoom,
          ),
        );
      }
    } catch (e) {
      ref.read(userLocationProvider.notifier).setError(e.toString());
    }
  }

  void _updateMarkers(List<ParkingLocationModel> parkings) {
    if (!_isMapReady) return;
    final newMarkers = <Marker>{};

    for (final parking in parkings) {
      BitmapDescriptor markerIcon;
      if (!parking.isAvailable) {
        markerIcon = _occupiedMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      } else if (parking.availableSlots <= 5) {
        markerIcon = _almostFullMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      } else {
        markerIcon = _availableMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      }

      newMarkers.add(
        Marker(
          markerId: MarkerId(parking.id),
          position: LatLng(parking.latitude, parking.longitude),
          icon: markerIcon,
          infoWindow: InfoWindow(
            title: parking.name,
            snippet:
                '${parking.availableSlots} slots • KES ${parking.currentPrice.toInt()}/hr',
          ),
          onTap: () => _showParkingDetail(parking),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _markers.clear();
        _markers.addAll(newMarkers);
      });
    }
  }

  void _showParkingDetail(ParkingLocationModel parking) {
    ref.read(selectedParkingProvider.notifier).state = parking;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ParkingDetailSheet(parking: parking),
    );
  }

  void _centerOnUserLocation() async {
    final location = ref.read(userLocationProvider);
    if (location.hasLocation) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(location.latitude!, location.longitude!),
          AppConstants.markerZoom,
        ),
      );
    } else {
      await _initLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch parking locations and update markers
    ref.listen(parkingLocationsProvider, (_, next) {
      next.whenData(_updateMarkers);
    });

    final activeBooking = ref.watch(activeBookingProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: _nairobiCBD,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            style: isDark ? _darkMapStyle : null,
            compassEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              _isMapReady = true;
              // Trigger marker update
              ref.read(parkingLocationsProvider).whenData(_updateMarkers);
            },
            onTap: (_) {
              // Close search keyboard on map tap
              FocusScope.of(context).unfocus();
            },
          ),

          // Top Search Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                ParkingSearchBar(
                  onParkingSelected: (parking) {
                    _showParkingDetail(parking);
                    _mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(parking.latitude, parking.longitude),
                        AppConstants.markerZoom,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Active Booking Banner
          activeBooking.when(
            data: (booking) {
              if (booking == null) return const SizedBox.shrink();
              return Positioned(
                bottom: 100,
                left: 16,
                right: 16,
                child: ActiveBookingBanner(booking: booking),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => const SizedBox.shrink(),
          ),

          // Floating Action Buttons (right side)
          Positioned(
            right: 16,
            bottom: activeBooking.asData?.value != null ? 200 : 120,
            child: Column(
              children: [
                _buildFAB(
                  icon: Icons.my_location,
                  onTap: _centerOnUserLocation,
                  tooltip: 'My Location',
                ),
                const SizedBox(height: 12),
                _buildFAB(
                  icon: Icons.filter_list,
                  onTap: _showFilterSheet,
                  tooltip: 'Filter',
                ),
                const SizedBox(height: 12),
                _buildFAB(
                  icon: Icons.refresh,
                  onTap: () => ref.refresh(parkingLocationsProvider),
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),

          // Map Legend
          Positioned(
            left: 16,
            bottom: activeBooking.asData?.value != null ? 200 : 120,
            child: _buildLegend(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLegendItem(AppTheme.availableColor, 'Available'),
          const SizedBox(height: 4),
          _buildLegendItem(AppTheme.reservedColor, 'Almost Full'),
          const SizedBox(height: 4),
          _buildLegendItem(AppTheme.occupiedColor, 'Full'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _FilterSheet(),
    );
  }

  static const _darkMapStyle = '''
    [{"elementType":"geometry","stylers":[{"color":"#0d1f14"}]},
     {"elementType":"labels.text.fill","stylers":[{"color":"#8ec3b9"}]},
     {"elementType":"labels.text.stroke","stylers":[{"color":"#1a3b26"}]},
     {"featureType":"road","elementType":"geometry","stylers":[{"color":"#1e3024"}]},
     {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#255436"}]},
     {"featureType":"water","elementType":"geometry","stylers":[{"color":"#0a2515"}]}]
    ''';
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  double _maxPrice = 500;
  bool _availableOnly = false;

  @override
  void initState() {
    super.initState();
    _maxPrice = ref.read(priceFilterProvider) ?? 500;
    _availableOnly = ref.read(availableOnlyFilterProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Filter Parking', style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          Text('Max Price: KES ${_maxPrice.toInt()}/hr',
              style: theme.textTheme.titleSmall),
          Slider(
            value: _maxPrice,
            min: 50,
            max: 500,
            divisions: 9,
            activeColor: AppTheme.primaryGreen,
            label: 'KES ${_maxPrice.toInt()}',
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Available slots only'),
            value: _availableOnly,
            activeThumbColor: AppTheme.primaryGreen,
            onChanged: (v) => setState(() => _availableOnly = v),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(priceFilterProvider.notifier).state = null;
                    ref.read(availableOnlyFilterProvider.notifier).state =
                        false;
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(priceFilterProvider.notifier).state = _maxPrice;
                    ref.read(availableOnlyFilterProvider.notifier).state =
                        _availableOnly;
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
