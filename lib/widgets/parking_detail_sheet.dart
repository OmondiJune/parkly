// lib/widgets/parking_detail_sheet.dart
// Bottom sheet showing parking details and booking form

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/parking_location_model.dart';
import '../config/app_theme.dart';
import '../providers/app_providers.dart';
import '../services/location_service.dart';
import '../views/home/booking_screen.dart';

class ParkingDetailSheet extends ConsumerWidget {
  final ParkingLocationModel parking;

  const ParkingDetailSheet({super.key, required this.parking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userLocation = ref.watch(userLocationProvider);

    double? distance;
    if (userLocation.hasLocation) {
      distance = LocationService.calculateDistance(
        startLat: userLocation.latitude!,
        startLng: userLocation.longitude!,
        endLat: parking.latitude,
        endLng: parking.longitude,
      );
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            parking.name,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  parking.address,
                                  style: theme.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Availability Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: parking.isAvailable
                            ? AppTheme.availableColor.withValues(alpha: 0.1)
                            : AppTheme.occupiedColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        parking.availabilityLabel,
                        style: TextStyle(
                          color: parking.isAvailable
                              ? AppTheme.availableColor
                              : AppTheme.occupiedColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms),

                const SizedBox(height: 20),

                // Stats Row
                Row(
                  children: [
                    _buildStat(
                      theme,
                      icon: Icons.local_parking,
                      value: '${parking.availableSlots}/${parking.totalSlots}',
                      label: 'Available',
                      color: AppTheme.primaryGreen,
                    ),
                    _buildStat(
                      theme,
                      icon: Icons.payments_outlined,
                      value: 'KES ${parking.currentPrice.toInt()}',
                      label: 'Per Hour',
                      color: AppTheme.accentOrange,
                    ),
                    if (distance != null)
                      _buildStat(
                        theme,
                        icon: Icons.near_me_outlined,
                        value: LocationService.formatDistance(distance)
                            .split(' ')[0],
                        label: distance < 1 ? 'meters' : 'km away',
                        color: AppTheme.accentBlue,
                      ),
                    _buildStat(
                      theme,
                      icon: Icons.star,
                      value: parking.rating.toStringAsFixed(1),
                      label: '${parking.reviewCount} reviews',
                      color: Colors.amber,
                    ),
                  ],
                ).animate().fadeIn(delay: 100.ms),

                // Dynamic Pricing Notice
                if (parking.isDynamicPricing) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.warningAmber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.trending_up,
                            size: 16, color: AppTheme.warningAmber),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Dynamic pricing active. Peak hours: 7–9 AM & 5–7 PM',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.warningAmber,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Availability Bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Occupancy', style: theme.textTheme.titleSmall),
                        Text(
                          '${(parking.occupancyRate * 100).toInt()}% full',
                          style: TextStyle(
                            color: _getOccupancyColor(parking.occupancyRate),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: parking.occupancyRate,
                        backgroundColor:
                            AppTheme.primaryGreen.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation(
                            _getOccupancyColor(parking.occupancyRate)),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Amenities
                if (parking.amenities.isNotEmpty) ...[
                  Text('Amenities', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: parking.amenities
                        .map((a) => _buildAmenityChip(theme, a))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // Hours
                Row(
                  children: [
                    Icon(
                      parking.isOpen24Hours
                          ? Icons.access_time_filled
                          : Icons.access_time,
                      size: 16,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      parking.isOpen24Hours
                          ? 'Open 24 Hours'
                          : '${parking.openTime} – ${parking.closeTime}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    // Navigate Button
                    OutlinedButton.icon(
                      onPressed: () => LocationService.navigateToParking(
                        latitude: parking.latitude,
                        longitude: parking.longitude,
                        name: parking.name,
                      ),
                      icon: const Icon(Icons.navigation_outlined, size: 18),
                      label: const Text('Navigate'),
                    ),
                    const SizedBox(width: 12),
                    // Reserve Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: parking.isAvailable
                            ? () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BookingScreen(parking: parking),
                                  ),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                        label: Text(
                            parking.isAvailable ? 'Reserve Now' : 'Lot Full'),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(
    ThemeData theme, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAmenityChip(ThemeData theme, String amenity) {
    final iconData = _amenityIcon(amenity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: 14, color: AppTheme.primaryGreen),
          const SizedBox(width: 4),
          Text(
            amenity,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  IconData _amenityIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('cctv')) return Icons.videocam_outlined;
    if (lower.contains('ev') || lower.contains('charging')) return Icons.ev_station_outlined;
    if (lower.contains('covered')) return Icons.garage_outlined;
    if (lower.contains('security') || lower.contains('guard')) return Icons.security_outlined;
    if (lower.contains('wifi')) return Icons.wifi;
    if (lower.contains('valet')) return Icons.person_outlined;
    if (lower.contains('disabled')) return Icons.accessible_outlined;
    return Icons.check_circle_outlined;
  }

  Color _getOccupancyColor(double rate) {
    if (rate >= 0.9) return AppTheme.occupiedColor;
    if (rate >= 0.7) return AppTheme.reservedColor;
    return AppTheme.availableColor;
  }
}
