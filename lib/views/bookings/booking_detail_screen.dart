// lib/views/bookings/booking_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/booking_model.dart';
import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../services/location_service.dart';

class BookingDetailScreen extends ConsumerWidget {
  final BookingModel booking;
  const BookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(booking.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          if (booking.status == 'active')
            IconButton(
              icon: const Icon(Icons.cancel_outlined),
              onPressed: () => _confirmCancel(context, ref),
              tooltip: 'Cancel Booking',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Icon(_statusIcon(booking.status), color: statusColor, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    booking.parkingName,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.parkingAddress,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      booking.status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Timing Card
            _buildCard(
              theme,
              title: 'Timing',
              child: Column(
                children: [
                  _infoRow(theme, Icons.play_arrow_rounded, 'Start Time',
                      DateFormat('dd MMM yyyy, hh:mm a').format(booking.startTime)),
                  const Divider(height: 20),
                  _infoRow(theme, Icons.stop_rounded, 'End Time',
                      DateFormat('dd MMM yyyy, hh:mm a').format(booking.endTime)),
                  const Divider(height: 20),
                  _infoRow(theme, Icons.timer_outlined, 'Duration',
                      '${booking.durationMinutes ~/ 60}h ${booking.durationMinutes % 60}m'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Payment Card
            _buildCard(
              theme,
              title: 'Payment',
              child: Column(
                children: [
                  _infoRow(theme, Icons.payments_outlined, 'Amount',
                      'KES ${booking.totalAmount.toInt()}',
                      valueColor: AppTheme.primaryGreen),
                  const Divider(height: 20),
                  _infoRow(theme, Icons.phone_android_outlined, 'Method',
                      'M-Pesa'),
                  if (booking.paymentId != null) ...[
                    const Divider(height: 20),
                    _infoRow(theme, Icons.receipt_outlined, 'Payment ID',
                        booking.paymentId!.substring(0, 12).toUpperCase()),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Booking Reference
            _buildCard(
              theme,
              title: 'Reference',
              child: Column(
                children: [
                  _infoRow(theme, Icons.tag, 'Booking ID',
                      booking.id.substring(0, 16).toUpperCase()),
                  if (booking.qrCode != null) ...[
                    const Divider(height: 20),
                    _infoRow(
                        theme, Icons.qr_code, 'Entry Code', booking.qrCode!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // QR Code if available
            if (booking.qrCode != null && booking.status == 'active') ...[
              _buildCard(
                theme,
                title: 'Entry QR Code',
                child: Column(
                  children: [
                    const Text(
                        'Show this at the parking entry/exit barrier'),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: booking.qrCode!,
                      version: QrVersions.auto,
                      size: 180,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(
                            ClipboardData(text: booking.qrCode!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Code copied to clipboard')),
                        );
                      },
                      child: Text(
                        booking.qrCode!,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Navigate Button
            if (booking.latitude != null && booking.status == 'active')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => LocationService.navigateToParking(
                    latitude: booking.latitude!,
                    longitude: booking.longitude!,
                    name: booking.parkingName,
                  ),
                  icon: const Icon(Icons.navigation_outlined),
                  label: const Text('Navigate to Parking'),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(ThemeData theme,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(
            color: AppTheme.primaryGreen,
            letterSpacing: 0.5,
          )),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(ThemeData theme, IconData icon, String label, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.textTheme.bodySmall?.color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text(
            'Are you sure you want to cancel this booking? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref
            .read(parkingServiceProvider)
            .cancelBooking(booking.id, booking.parkingId);
        if (!context.mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking cancelled successfully')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to cancel: $e')),
        );
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return AppTheme.availableColor;
      case 'pending':
        return AppTheme.reservedColor;
      case 'completed':
        return AppTheme.accentBlue;
      case 'cancelled':
        return AppTheme.errorRed;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.local_parking;
      case 'pending':
        return Icons.hourglass_empty;
      case 'completed':
        return Icons.check_circle_outline;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
