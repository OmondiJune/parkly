// lib/views/home/payment_screen.dart
// M-Pesa STK Push payment screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../models/parking_location_model.dart';
import '../../config/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../services/notification_service.dart';
import 'booking_success_screen.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final ParkingLocationModel parking;
  final int durationHours;
  final DateTime startTime;
  final double totalAmount;

  const PaymentScreen({
    super.key,
    required this.parking,
    required this.durationHours,
    required this.startTime,
    required this.totalAmount,
  });

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _phoneController = TextEditingController();
  bool _isProcessing = false;
  String _paymentStep = '';

  @override
  void initState() {
    super.initState();
    // Pre-fill with user's phone number
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider).asData?.value;
      if (user != null && user.phone.isNotEmpty) {
        _phoneController.text = user.phone;
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _initiatePayment() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your M-Pesa phone number')),
      );
      return;
    }

    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    setState(() {
      _isProcessing = true;
      _paymentStep = 'Creating booking...';
    });

    try {
      // Step 1: Create booking
      final parkingService = ref.read(parkingServiceProvider);
      final booking = await parkingService.createBooking(
        userId: user.id,
        parkingId: widget.parking.id,
        startTime: widget.startTime,
        durationMinutes: widget.durationHours * 60,
        totalAmount: widget.totalAmount,
      );

      setState(() => _paymentStep = 'Initiating M-Pesa payment...');

      // Step 2: Initiate M-Pesa STK Push
      final mpesaService = ref.read(mpesaServiceProvider);
      final mpesaResponse = await mpesaService.initiateStkPush(
        phoneNumber: phone,
        amount: widget.totalAmount,
        bookingId: booking.id,
        accountReference: 'ParkNairobi-${booking.id.substring(0, 6).toUpperCase()}',
      );

      if (!mpesaResponse.success) {
        // Cancel booking if payment failed
        await parkingService.cancelBooking(booking.id, widget.parking.id);
        throw Exception(mpesaResponse.message);
      }

      setState(() => _paymentStep = 'Waiting for M-Pesa confirmation...');

      // Step 3: Create payment record
      final paymentId = await mpesaService.createPaymentRecord(
        userId: user.id,
        bookingId: booking.id,
        amount: widget.totalAmount,
        phoneNumber: phone,
        checkoutRequestId: mpesaResponse.checkoutRequestId,
      );

      // Step 4: Simulate payment confirmation (in production, use webhook)
      await Future.delayed(const Duration(seconds: 2));
      final receiptNumber =
          'QJE${const Uuid().v4().substring(0, 8).toUpperCase()}';

      setState(() => _paymentStep = 'Confirming payment...');

      // Step 5: Confirm payment and activate booking
      await mpesaService.confirmPayment(
        paymentId: paymentId,
        mpesaReceiptNumber: receiptNumber,
      );

      await parkingService.confirmBooking(booking.id, paymentId);

      // Step 6: Schedule reminder notification
      await NotificationService.scheduleExpiryReminder(
        bookingId: booking.id,
        parkingName: widget.parking.name,
        expiryTime: booking.endTime,
      );

      // Step 7: Show success notification
      await NotificationService.showBookingConfirmation(
        parkingName: widget.parking.name,
        duration: '${widget.durationHours}h',
        amount: widget.totalAmount,
      );

      // Navigate to success screen
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => BookingSuccessScreen(
              booking: booking.copyWith(
                status: 'active',
                paymentId: paymentId,
              ),
              receiptNumber: receiptNumber,
            ),
          ),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: _isProcessing
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
      ),
      body: _isProcessing
          ? _buildProcessingView(theme)
          : _buildPaymentForm(theme),
    );
  }

  Widget _buildPaymentForm(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // M-Pesa Logo Header
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'M\nPESA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Pay with M-Pesa',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  'Lipa Na M-Pesa - Safaricom',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ).animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),
          const SizedBox(height: 32),

          // Amount Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryGreen,
                  AppTheme.primaryGreen.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'KES ${widget.totalAmount.toInt()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.durationHours}h at ${widget.parking.name}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
          const SizedBox(height: 28),

          Text('M-Pesa Phone Number', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: '0712 345 678',
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 16),
                  const Text('🇰🇪 +254',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Container(
                    height: 24,
                    width: 1,
                    color: Colors.grey.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: AppTheme.accentBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'You will receive an STK Push on this number. Enter your M-Pesa PIN to confirm.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _initiatePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.phone_android, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Send STK Push',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 16),

          // Secure Payment Note
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                Icon(Icons.lock, size: 12, color: theme.textTheme.bodySmall?.color),
                Text('Powered by Safaricom Daraja API',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingView(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated loader
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryGreen,
                  strokeWidth: 3,
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .scaleXY(begin: 1, end: 1.1, duration: 800.ms)
                .then()
                .scaleXY(begin: 1.1, end: 1, duration: 800.ms),
            const SizedBox(height: 32),
            Text(
              'Processing Payment',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              _paymentStep,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(),
            const SizedBox(height: 24),
            Text(
              'Please do not close this screen',
              style: TextStyle(
                color: AppTheme.warningAmber,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
