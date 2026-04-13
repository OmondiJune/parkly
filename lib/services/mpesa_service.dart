// lib/services/mpesa_service.dart
// Handles M-Pesa Daraja API integration for STK Push payments

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_constants.dart';

class MpesaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Generate M-Pesa OAuth token
  Future<String> _getAccessToken() async {
    final credentials = base64Encode(
      utf8.encode(
          '${AppConstants.mpesaConsumerKey}:${AppConstants.mpesaConsumerSecret}'),
    );

    final response = await http.get(
      Uri.parse(AppConstants.mpesaAuthUrl),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['access_token'];
    }
    throw Exception('Failed to get M-Pesa access token');
  }

  /// Generate M-Pesa password (Base64 encoded)
  String _generatePassword() {
    final timestamp = _getTimestamp();
    final rawPassword =
        '${AppConstants.mpesaBusinessShortCode}${AppConstants.mpesaPasskey}$timestamp';
    return base64Encode(utf8.encode(rawPassword));
  }

  /// Get formatted timestamp
  String _getTimestamp() {
    final now = DateTime.now();
    return '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }

  /// Initiate STK Push (Lipa Na M-Pesa Online)
  Future<MpesaResponse> initiateStkPush({
    required String phoneNumber,
    required double amount,
    required String bookingId,
    required String accountReference,
  }) async {
    try {
      // Sanitize phone number (convert 07xx to 2547xx)
      final sanitizedPhone = _sanitizePhone(phoneNumber);

      // Try real API first; fall back to simulation in development
      if (AppConstants.mpesaConsumerKey == 'YOUR_CONSUMER_KEY') {
        return _simulateMpesaPayment(
          phone: sanitizedPhone,
          amount: amount,
          bookingId: bookingId,
        );
      }

      final token = await _getAccessToken();
      final timestamp = _getTimestamp();

      final body = {
        'BusinessShortCode': AppConstants.mpesaBusinessShortCode,
        'Password': _generatePassword(),
        'Timestamp': timestamp,
        'TransactionType': 'CustomerPayBillOnline',
        'Amount': amount.toInt().toString(),
        'PartyA': sanitizedPhone,
        'PartyB': AppConstants.mpesaBusinessShortCode,
        'PhoneNumber': sanitizedPhone,
        'CallBackURL':
            'https://your-backend.com/mpesa/callback', // Replace with real callback
        'AccountReference': accountReference,
        'TransactionDesc': 'ParkNairobi Booking - $bookingId',
      };

      final response = await http.post(
        Uri.parse(AppConstants.mpesaSandboxUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['ResponseCode'] == '0') {
          return MpesaResponse(
            success: true,
            checkoutRequestId: data['CheckoutRequestID'],
            merchantRequestId: data['MerchantRequestID'],
            message: 'STK Push sent. Please check your phone.',
          );
        }
        return MpesaResponse(
          success: false,
          message: data['errorMessage'] ?? 'Payment initiation failed',
        );
      }

      throw Exception('M-Pesa API error: ${response.statusCode}');
    } catch (e) {
      // Return simulated response for development
      return _simulateMpesaPayment(
        phone: phoneNumber,
        amount: amount,
        bookingId: bookingId,
      );
    }
  }

  /// Simulate M-Pesa payment for development/testing
  MpesaResponse _simulateMpesaPayment({
    required String phone,
    required double amount,
    required String bookingId,
  }) {
    // Simulate successful payment
    return MpesaResponse(
      success: true,
      checkoutRequestId: 'ws_CO_${DateTime.now().millisecondsSinceEpoch}',
      merchantRequestId: 'MR_${bookingId.substring(0, 8)}',
      message: '[SIMULATION] STK Push sent to $phone. Enter PIN to confirm.',
      isSimulated: true,
    );
  }

  /// Store payment record in Firestore
  Future<String> createPaymentRecord({
    required String userId,
    required String bookingId,
    required double amount,
    required String phoneNumber,
    String status = 'pending',
    String? checkoutRequestId,
  }) async {
    final paymentRef = _firestore.collection(AppConstants.paymentsCollection).doc();
    await paymentRef.set({
      'user_id': userId,
      'booking_id': bookingId,
      'amount': amount,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
      'phone_number': phoneNumber,
      'payment_method': 'mpesa',
      'checkout_request_id': checkoutRequestId,
    });
    return paymentRef.id;
  }

  /// Confirm payment and update status
  Future<void> confirmPayment({
    required String paymentId,
    required String mpesaReceiptNumber,
  }) async {
    await _firestore
        .collection(AppConstants.paymentsCollection)
        .doc(paymentId)
        .update({
      'status': 'success',
      'mpesa_receipt_number': mpesaReceiptNumber,
      'confirmed_at': FieldValue.serverTimestamp(),
    });
  }

  /// Poll payment status (for production use webhook instead)
  Future<String> checkPaymentStatus(String checkoutRequestId) async {
    // In production, this would query the Daraja API or listen to webhook
    // For demo, simulate success after a delay
    await Future.delayed(const Duration(seconds: 3));
    return 'success';
  }

  /// Sanitize phone number to Safaricom format
  String _sanitizePhone(String phone) {
    phone = phone.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (phone.startsWith('07') || phone.startsWith('01')) {
      phone = '254${phone.substring(1)}';
    } else if (phone.startsWith('+254')) {
      phone = phone.substring(1);
    } else if (!phone.startsWith('254')) {
      phone = '254$phone';
    }
    return phone;
  }

  /// Get payment history for user
  Stream<List<Map<String, dynamic>>> streamPaymentHistory(String userId) {
    return _firestore
        .collection(AppConstants.paymentsCollection)
        .where('user_id', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final data = doc.data();
              return {'id': doc.id, ...data};
            }).toList());
  }
}

class MpesaResponse {
  final bool success;
  final String? checkoutRequestId;
  final String? merchantRequestId;
  final String message;
  final bool isSimulated;

  MpesaResponse({
    required this.success,
    this.checkoutRequestId,
    this.merchantRequestId,
    required this.message,
    this.isSimulated = false,
  });
}
