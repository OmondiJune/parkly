// lib/models/booking_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;
  final String parkingId;
  final String parkingName;
  final String parkingAddress;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // active, completed, cancelled
  final double totalAmount;
  final String? paymentId;
  final String? qrCode;
  final double? latitude;
  final double? longitude;
  final int durationMinutes;

  BookingModel({
    required this.id,
    required this.userId,
    required this.parkingId,
    required this.parkingName,
    required this.parkingAddress,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    this.paymentId,
    this.qrCode,
    this.latitude,
    this.longitude,
    required this.durationMinutes,
  });

  bool get isActive => status == 'active' && endTime.isAfter(DateTime.now());
  bool get isCompleted => status == 'completed' || endTime.isBefore(DateTime.now());
  bool get isCancelled => status == 'cancelled';

  Duration get remainingTime {
    if (!isActive) return Duration.zero;
    return endTime.difference(DateTime.now());
  }

  bool get isExpiringSoon {
    return isActive && remainingTime.inMinutes <= 15;
  }

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      userId: data['user_id'] ?? '',
      parkingId: data['parking_id'] ?? '',
      parkingName: data['parking_name'] ?? '',
      parkingAddress: data['parking_address'] ?? '',
      startTime: (data['start_time'] as Timestamp).toDate(),
      endTime: (data['end_time'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      totalAmount: (data['total_amount'] as num?)?.toDouble() ?? 0,
      paymentId: data['payment_id'],
      qrCode: data['qr_code'],
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      durationMinutes: data['duration_minutes'] ?? 60,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'parking_id': parkingId,
        'parking_name': parkingName,
        'parking_address': parkingAddress,
        'start_time': Timestamp.fromDate(startTime),
        'end_time': Timestamp.fromDate(endTime),
        'status': status,
        'total_amount': totalAmount,
        'payment_id': paymentId,
        'qr_code': qrCode,
        'latitude': latitude,
        'longitude': longitude,
        'duration_minutes': durationMinutes,
      };

  BookingModel copyWith({
    String? status,
    String? paymentId,
    DateTime? endTime,
    int? durationMinutes,
    double? totalAmount,
  }) {
    return BookingModel(
      id: id,
      userId: userId,
      parkingId: parkingId,
      parkingName: parkingName,
      parkingAddress: parkingAddress,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentId: paymentId ?? this.paymentId,
      qrCode: qrCode,
      latitude: latitude,
      longitude: longitude,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }
}

// lib/models/payment_model.dart
class PaymentModel {
  final String id;
  final String userId;
  final String bookingId;
  final double amount;
  final String status; // pending, success, failed
  final DateTime timestamp;
  final String? mpesaReceiptNumber;
  final String? phoneNumber;
  final String paymentMethod;

  PaymentModel({
    required this.id,
    required this.userId,
    required this.bookingId,
    required this.amount,
    required this.status,
    required this.timestamp,
    this.mpesaReceiptNumber,
    this.phoneNumber,
    this.paymentMethod = 'mpesa',
  });

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      userId: data['user_id'] ?? '',
      bookingId: data['booking_id'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      status: data['status'] ?? 'pending',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      mpesaReceiptNumber: data['mpesa_receipt_number'],
      phoneNumber: data['phone_number'],
      paymentMethod: data['payment_method'] ?? 'mpesa',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'booking_id': bookingId,
        'amount': amount,
        'status': status,
        'timestamp': Timestamp.fromDate(timestamp),
        'mpesa_receipt_number': mpesaReceiptNumber,
        'phone_number': phoneNumber,
        'payment_method': paymentMethod,
      };
}
