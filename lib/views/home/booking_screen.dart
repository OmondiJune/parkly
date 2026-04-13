// lib/views/home/booking_screen.dart
// Booking form with duration selection and M-Pesa payment

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../models/parking_location_model.dart';
import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';
import 'payment_screen.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final ParkingLocationModel parking;

  const BookingScreen({super.key, required this.parking});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  int _selectedHours = 1;
  DateTime _startTime = DateTime.now();

  double get _totalAmount =>
      _selectedHours * widget.parking.currentPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reserve Parking'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Parking Info Card
            _buildParkingInfoCard(theme),
            const SizedBox(height: 20),

            // Duration Selector
            Text('Select Duration', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildDurationSelector(theme),
            const SizedBox(height: 20),

            // Start Time
            Text('Start Time', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildTimeSelector(theme),
            const SizedBox(height: 20),

            // Vehicle Info
            if (user != null) ...[
              Text('Vehicle', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              _buildVehicleCard(theme, user.carPlate, user.name),
              const SizedBox(height: 20),
            ],

            // Pricing Breakdown
            Text('Pricing', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildPricingCard(theme),
            const SizedBox(height: 32),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _proceedToPayment(context, user),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.payment, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Pay KES ${_totalAmount.toInt()} via M-Pesa',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 12),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.security, size: 14,
                      color: theme.textTheme.bodySmall?.color),
                  const SizedBox(width: 4),
                  Text(
                    'Secured payment via Safaricom M-Pesa',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingInfoCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_parking,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.parking.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.parking.address,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'KES ${widget.parking.currentPrice.toInt()}',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              Text('per hour', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSelector(ThemeData theme) {
    final durations = [1, 2, 3, 4, 6, 8, 12, 24];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: durations.map((hours) {
        final isSelected = _selectedHours == hours;
        return GestureDetector(
          onTap: () => setState(() => _selectedHours = hours),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryGreen
                  : AppTheme.primaryGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryGreen
                    : AppTheme.primaryGreen.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Text(
                  '$hours',
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.primaryGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                Text(
                  hours == 1 ? 'hour' : 'hours',
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white70
                        : AppTheme.primaryGreen.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeSelector(ThemeData theme) {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_startTime),
          builder: (context, child) => Theme(
            data: theme.copyWith(
              colorScheme: theme.colorScheme.copyWith(
                primary: AppTheme.primaryGreen,
              ),
            ),
            child: child!,
          ),
        );
        if (time != null && mounted) {
          setState(() {
            _startTime = DateTime(
              _startTime.year,
              _startTime.month,
              _startTime.day,
              time.hour,
              time.minute,
            );
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, color: AppTheme.primaryGreen),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, dd MMM yyyy').format(_startTime),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'Start: ${DateFormat('hh:mm a').format(_startTime)} — '
                  'End: ${DateFormat('hh:mm a').format(_startTime.add(Duration(hours: _selectedHours)))}',
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.edit_outlined, size: 18,
                color: theme.textTheme.bodySmall?.color),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard(ThemeData theme, String plate, String name) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.directions_car, color: AppTheme.accentBlue),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plate.isEmpty ? 'No plate set' : plate,
                  style: theme.textTheme.titleMedium),
              Text(name, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(ThemeData theme) {
    final baseAmount = _selectedHours * widget.parking.pricePerHour;
    final totalAmount = _totalAmount;
    final hasDiscount = totalAmount != baseAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          _buildPriceRow(
            theme,
            label: 'Base rate',
            value: 'KES ${widget.parking.pricePerHour.toInt()}/hr',
          ),
          _buildPriceRow(
            theme,
            label: 'Duration',
            value: '$_selectedHours ${_selectedHours == 1 ? 'hour' : 'hours'}',
          ),
          if (widget.parking.isDynamicPricing)
            _buildPriceRow(
              theme,
              label: 'Dynamic pricing',
              value: hasDiscount ? '×${widget.parking.peakPriceMultiplier}' : 'Standard rate',
              color: AppTheme.warningAmber,
            ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
              Text(
                'KES ${totalAmount.toInt()}',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(ThemeData theme,
      {required String label, required String value, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _proceedToPayment(BuildContext context, user) async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to make a booking')),
      );
      return;
    }

    if (user.carPlate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add your vehicle number plate in your profile'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          parking: widget.parking,
          durationHours: _selectedHours,
          startTime: _startTime,
          totalAmount: _totalAmount,
        ),
      ),
    );
  }
}
