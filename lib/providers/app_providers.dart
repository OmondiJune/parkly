// lib/providers/app_providers.dart
// All Riverpod providers for state management

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/user_model.dart';
import '../models/parking_location_model.dart';
import '../models/booking_model.dart';
import '../services/auth_service.dart';
import '../services/parking_service.dart';
import '../services/mpesa_service.dart';

// ─── Service Providers ────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final parkingServiceProvider = Provider<ParkingService>((ref) => ParkingService());
final mpesaServiceProvider = Provider<MpesaService>((ref) => MpesaService());

// ─── Auth Providers ───────────────────────────────────────────────────────────

/// Firebase auth state stream
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges;
});

/// Current user profile from Firestore
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(authServiceProvider).userStream(user.uid);
    },
    loading: () => Stream.value(null),
    error: (error, stack) => Stream.value(null),
  );
});

/// Is user authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).asData?.value != null;
});

// ─── Theme Provider ───────────────────────────────────────────────────────────

final themeModeProvider = StateProvider<bool>((ref) => false); // false = light

// ─── Parking Providers ────────────────────────────────────────────────────────

/// All parking locations (real-time stream)
final parkingLocationsProvider =
    StreamProvider<List<ParkingLocationModel>>((ref) {
  return ref.read(parkingServiceProvider).streamParkingLocations();
});

/// Filter: search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Filter: max price
final priceFilterProvider = StateProvider<double?>((ref) => null);

/// Filter: available only
final availableOnlyFilterProvider = StateProvider<bool>((ref) => false);

/// Filtered parking locations
final filteredParkingProvider =
    Provider<AsyncValue<List<ParkingLocationModel>>>((ref) {
  final locations = ref.watch(parkingLocationsProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final maxPrice = ref.watch(priceFilterProvider);
  final availableOnly = ref.watch(availableOnlyFilterProvider);

  return locations.when(
    data: (list) {
      var filtered = list;

      if (query.isNotEmpty) {
        filtered = filtered
            .where((p) =>
                p.name.toLowerCase().contains(query) ||
                p.address.toLowerCase().contains(query))
            .toList();
      }

      if (maxPrice != null) {
        filtered = filtered.where((p) => p.pricePerHour <= maxPrice).toList();
      }

      if (availableOnly) {
        filtered = filtered.where((p) => p.isAvailable).toList();
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (e, s) => AsyncValue.error(e, s),
  );
});

/// Selected parking location
final selectedParkingProvider =
    StateProvider<ParkingLocationModel?>((ref) => null);

// ─── Booking Providers ────────────────────────────────────────────────────────

/// User bookings stream
final userBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return Stream.value([]);
  return ref.read(parkingServiceProvider).streamUserBookings(user.uid);
});

/// Active booking stream
final activeBookingProvider = StreamProvider<BookingModel?>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return Stream.value(null);
  return ref.read(parkingServiceProvider).streamActiveBooking(user.uid);
});

/// Past bookings (completed or cancelled)
final pastBookingsProvider = Provider<AsyncValue<List<BookingModel>>>((ref) {
  return ref.watch(userBookingsProvider).when(
        data: (bookings) => AsyncValue.data(bookings
            .where((b) =>
                b.status == 'completed' || b.status == 'cancelled')
            .toList()),
        loading: () => const AsyncValue.loading(),
        error: (e, s) => AsyncValue.error(e, s),
      );
});

// ─── Booking Form State ───────────────────────────────────────────────────────

class BookingFormState {
  final int durationHours;
  final double totalAmount;
  final bool isLoading;
  final String? error;

  BookingFormState({
    this.durationHours = 1,
    this.totalAmount = 0,
    this.isLoading = false,
    this.error,
  });

  BookingFormState copyWith({
    int? durationHours,
    double? totalAmount,
    bool? isLoading,
    String? error,
  }) {
    return BookingFormState(
      durationHours: durationHours ?? this.durationHours,
      totalAmount: totalAmount ?? this.totalAmount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BookingFormNotifier extends StateNotifier<BookingFormState> {
  BookingFormNotifier() : super(BookingFormState());

  void setDuration(int hours, double pricePerHour) {
    state = state.copyWith(
      durationHours: hours,
      totalAmount: hours * pricePerHour,
    );
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error, isLoading: false);
  }

  void reset() {
    state = BookingFormState();
  }
}

final bookingFormProvider =
    StateNotifierProvider<BookingFormNotifier, BookingFormState>(
  (ref) => BookingFormNotifier(),
);

// ─── Payment State ────────────────────────────────────────────────────────────

enum PaymentStatus { idle, processing, success, failed }

class PaymentState {
  final PaymentStatus status;
  final String? receiptNumber;
  final String? errorMessage;

  PaymentState({
    this.status = PaymentStatus.idle,
    this.receiptNumber,
    this.errorMessage,
  });
}

class PaymentNotifier extends StateNotifier<PaymentState> {
  PaymentNotifier() : super(PaymentState());

  void setProcessing() => state = PaymentState(status: PaymentStatus.processing);

  void setSuccess(String receipt) =>
      state = PaymentState(status: PaymentStatus.success, receiptNumber: receipt);

  void setFailed(String error) =>
      state = PaymentState(status: PaymentStatus.failed, errorMessage: error);

  void reset() => state = PaymentState();
}

final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentState>(
  (ref) => PaymentNotifier(),
);

// ─── Location Provider ────────────────────────────────────────────────────────

class UserLocationState {
  final double? latitude;
  final double? longitude;
  final bool isLoading;
  final String? error;

  UserLocationState({
    this.latitude,
    this.longitude,
    this.isLoading = false,
    this.error,
  });

  bool get hasLocation => latitude != null && longitude != null;
}

class UserLocationNotifier extends StateNotifier<UserLocationState> {
  UserLocationNotifier() : super(UserLocationState());

  void setLocation(double lat, double lng) {
    state = UserLocationState(latitude: lat, longitude: lng);
  }

  void setLoading() => state = UserLocationState(isLoading: true);

  void setError(String error) => state = UserLocationState(error: error);
}

final userLocationProvider =
    StateNotifierProvider<UserLocationNotifier, UserLocationState>(
  (ref) => UserLocationNotifier(),
);

// ─── Navigation Provider ──────────────────────────────────────────────────────

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
