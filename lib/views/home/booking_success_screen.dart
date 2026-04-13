// lib/views/home/booking_success_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../services/location_service.dart';

class BookingSuccessScreen extends ConsumerStatefulWidget {
  final BookingModel booking;
  final String receiptNumber;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
    required this.receiptNumber,
  });

  @override
  ConsumerState<BookingSuccessScreen> createState() =>
      _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = widget.booking.remainingTime;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _remaining = widget.booking.remainingTime);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              // Navigate to home tab
              ref.read(bottomNavIndexProvider.notifier).state = 0;
              Navigator.popUntil(context, (r) => r.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Success Animation
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle,
                  size: 60, color: AppTheme.primaryGreen),
            )
                .animate()
                .scale(begin: const Offset(0, 0), curve: Curves.elasticOut)
                .fadeIn(),
            const SizedBox(height: 16),
            Text(
              'Booking Confirmed! 🎉',
              style: theme.textTheme.headlineSmall,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 8),
            Text(
              'Your parking spot has been reserved',
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 32),

            // Timer Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00C853), Color(0xFF1B5E20)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'Time Remaining',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDuration(_remaining),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Expires ${DateFormat('hh:mm a').format(widget.booking.endTime)}',
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
            const SizedBox(height: 20),

            // Booking Details
            _buildDetailCard(theme),
            const SizedBox(height: 20),

            // QR Code
            if (widget.booking.qrCode != null) _buildQRCard(theme),
            const SizedBox(height: 20),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      if (widget.booking.latitude != null) {
                        LocationService.navigateToParking(
                          latitude: widget.booking.latitude!,
                          longitude: widget.booking.longitude!,
                          name: widget.booking.parkingName,
                        );
                      }
                    },
                    icon: const Icon(Icons.navigation_outlined, size: 18),
                    label: const Text('Navigate'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(bottomNavIndexProvider.notifier).state = 1;
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('My Bookings'),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking Details', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          _detailRow(theme, 'Location', widget.booking.parkingName),
          _detailRow(theme, 'Address', widget.booking.parkingAddress),
          _detailRow(
            theme,
            'Start Time',
            DateFormat('dd MMM, hh:mm a').format(widget.booking.startTime),
          ),
          _detailRow(
            theme,
            'End Time',
            DateFormat('dd MMM, hh:mm a').format(widget.booking.endTime),
          ),
          _detailRow(
            theme,
            'Amount Paid',
            'KES ${widget.booking.totalAmount.toInt()}',
            valueColor: AppTheme.primaryGreen,
          ),
          _detailRow(
            theme,
            'M-Pesa Receipt',
            widget.receiptNumber,
            valueColor: AppTheme.accentBlue,
          ),
          _detailRow(
            theme,
            'Booking ID',
            widget.booking.id.substring(0, 12).toUpperCase(),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(ThemeData theme, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Flexible(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text('Entry QR Code', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Show this code at the parking entry/exit',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          QrImageView(
            data: widget.booking.qrCode!,
            version: QrVersions.auto,
            size: 180,
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            widget.booking.qrCode!,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return '00:00:00';
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
