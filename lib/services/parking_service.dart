// lib/services/parking_service.dart
// Manages all parking location operations with Firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/parking_location_model.dart';
import '../models/booking_model.dart';
import '../config/app_constants.dart';

class ParkingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream all parking locations (real-time updates)
  Stream<List<ParkingLocationModel>> streamParkingLocations() {
    return _firestore
        .collection(AppConstants.parkingLocationsCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ParkingLocationModel.fromFirestore(doc))
            .toList());
  }

  /// Get a single parking location
  Future<ParkingLocationModel?> getParkingLocation(String id) async {
    final doc = await _firestore
        .collection(AppConstants.parkingLocationsCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return ParkingLocationModel.fromFirestore(doc);
  }

  /// Stream a single parking location for real-time availability updates
  Stream<ParkingLocationModel?> streamParkingLocation(String id) {
    return _firestore
        .collection(AppConstants.parkingLocationsCollection)
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? ParkingLocationModel.fromFirestore(doc) : null);
  }

  /// Create a new parking reservation
  /// Uses Firestore transaction to prevent double-booking
  Future<BookingModel> createBooking({
    required String userId,
    required String parkingId,
    required DateTime startTime,
    required int durationMinutes,
    required double totalAmount,
  }) async {
    return await _firestore.runTransaction<BookingModel>((transaction) async {
      // Get the parking location
      final parkingRef = _firestore
          .collection(AppConstants.parkingLocationsCollection)
          .doc(parkingId);

      final parkingSnap = await transaction.get(parkingRef);

      if (!parkingSnap.exists) throw Exception('Parking location not found');

      final parking = ParkingLocationModel.fromFirestore(parkingSnap);

      // Check availability
      if (!parking.isAvailable) {
        throw Exception('No available slots at this parking location');
      }

      // Create booking document
      final endTime = startTime.add(Duration(minutes: durationMinutes));
      final bookingRef =
          _firestore.collection(AppConstants.bookingsCollection).doc();

      final qrCode = 'PKN-${bookingRef.id.substring(0, 8).toUpperCase()}';

      final booking = BookingModel(
        id: bookingRef.id,
        userId: userId,
        parkingId: parkingId,
        parkingName: parking.name,
        parkingAddress: parking.address,
        startTime: startTime,
        endTime: endTime,
        status: AppConstants.statusPending, // Pending until payment
        totalAmount: totalAmount,
        qrCode: qrCode,
        latitude: parking.latitude,
        longitude: parking.longitude,
        durationMinutes: durationMinutes,
      );

      // Write booking
      transaction.set(bookingRef, booking.toFirestore());

      // Decrement available slots
      transaction.update(parkingRef, {
        'available_slots': FieldValue.increment(-1),
      });

      return booking;
    });
  }

  /// Confirm booking after successful payment
  Future<void> confirmBooking(String bookingId, String paymentId) async {
    await _firestore
        .collection(AppConstants.bookingsCollection)
        .doc(bookingId)
        .update({
      'status': AppConstants.statusActive,
      'payment_id': paymentId,
    });
  }

  /// Cancel a booking and restore slot
  Future<void> cancelBooking(String bookingId, String parkingId) async {
    await _firestore.runTransaction((transaction) async {
      final bookingRef =
          _firestore.collection(AppConstants.bookingsCollection).doc(bookingId);
      final parkingRef = _firestore
          .collection(AppConstants.parkingLocationsCollection)
          .doc(parkingId);

      final bookingSnap = await transaction.get(bookingRef);
      if (!bookingSnap.exists) return;

      final booking = BookingModel.fromFirestore(bookingSnap);
      if (booking.status == AppConstants.statusCancelled) return;

      // Update booking status
      transaction.update(bookingRef, {'status': AppConstants.statusCancelled});

      // Restore parking slot
      transaction.update(parkingRef, {
        'available_slots': FieldValue.increment(1),
      });
    });
  }

  /// Complete a parking session
  Future<void> completeBooking(String bookingId) async {
    await _firestore
        .collection(AppConstants.bookingsCollection)
        .doc(bookingId)
        .update({'status': AppConstants.statusCompleted});
  }

  /// Extend parking duration
  Future<void> extendBooking({
    required String bookingId,
    required int additionalMinutes,
    required double additionalAmount,
  }) async {
    final bookingRef =
        _firestore.collection(AppConstants.bookingsCollection).doc(bookingId);

    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(bookingRef);
      final booking = BookingModel.fromFirestore(snap);

      final newEndTime =
          booking.endTime.add(Duration(minutes: additionalMinutes));
      final newDuration = booking.durationMinutes + additionalMinutes;
      final newTotal = booking.totalAmount + additionalAmount;

      transaction.update(bookingRef, {
        'end_time': Timestamp.fromDate(newEndTime),
        'duration_minutes': newDuration,
        'total_amount': newTotal,
      });
    });
  }

  /// Get user bookings stream
  Stream<List<BookingModel>> streamUserBookings(String userId) {
    return _firestore
        .collection(AppConstants.bookingsCollection)
        .where('user_id', isEqualTo: userId)
        .orderBy('start_time', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  /// Get active booking for user
  Stream<BookingModel?> streamActiveBooking(String userId) {
    return _firestore
        .collection(AppConstants.bookingsCollection)
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: AppConstants.statusActive)
        .limit(1)
        .snapshots()
        .map((snap) =>
            snap.docs.isNotEmpty ? BookingModel.fromFirestore(snap.docs.first) : null);
  }

  /// Seed parking data (for initial setup)
  Future<void> seedParkingData() async {
    final batch = _firestore.batch();
    final collection =
        _firestore.collection(AppConstants.parkingLocationsCollection);

    // Check if data already exists
    final existing = await collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    for (final data in nairobiParkingData) {
      final ref = collection.doc();
      batch.set(ref, {
        ...data,
        'created_at': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  /// Admin: Update parking availability manually
  Future<void> updateParkingAvailability(
      String parkingId, int availableSlots) async {
    await _firestore
        .collection(AppConstants.parkingLocationsCollection)
        .doc(parkingId)
        .update({'available_slots': availableSlots});
  }

  /// Admin: Add new parking location
  Future<void> addParkingLocation(ParkingLocationModel parking) async {
    await _firestore
        .collection(AppConstants.parkingLocationsCollection)
        .add(parking.toFirestore());
  }
}
