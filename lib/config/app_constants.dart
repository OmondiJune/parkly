// lib/config/app_constants.dart
// Central configuration for app-wide constants

class AppConstants {
  // App Info
  static const String appName = 'ParkNairobi';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@parknairobi.co.ke';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String parkingLocationsCollection = 'parking_locations';
  static const String bookingsCollection = 'bookings';
  static const String paymentsCollection = 'payments';
  static const String reviewsCollection = 'reviews';

  // Booking Status
  static const String statusActive = 'active';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
  static const String statusPending = 'pending';

  // Payment Status
  static const String paymentPending = 'pending';
  static const String paymentSuccess = 'success';
  static const String paymentFailed = 'failed';

  // Nairobi CBD Center Coordinates
  static const double nairobiLat = -1.2921;
  static const double nairobiLng = 36.8219;

  // Map Settings
  static const double defaultZoom = 14.0;
  static const double markerZoom = 16.0;

  // Pricing
  static const double minHours = 0.5;
  static const double maxHours = 24.0;

  // Notification Channels
  static const String bookingChannelId = 'booking_channel';
  static const String bookingChannelName = 'Booking Notifications';
  static const String paymentChannelId = 'payment_channel';
  static const String paymentChannelName = 'Payment Notifications';

  // Mpesa Config (replace with real values)
  static const String mpesaBusinessShortCode = '174379'; // Sandbox shortcode
  static const String mpesaPasskey =
      'bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919';
  static const String mpesaSandboxUrl =
      'https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest';
  static const String mpesaAuthUrl =
      'https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials';
  static const String mpesaConsumerKey =
      'YOUR_CONSUMER_KEY'; // Replace with actual key
  static const String mpesaConsumerSecret =
      'YOUR_CONSUMER_SECRET'; // Replace with actual secret

  // Google Maps API Key (set in AndroidManifest.xml / Info.plist)
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // SharedPreferences Keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefUserId = 'user_id';

  // Durations
  static const Duration sessionCheckInterval = Duration(minutes: 1);
  static const Duration reminderBefore = Duration(minutes: 15);
  static const Duration splashDuration = Duration(seconds: 3);
}
