// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../config/app_constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Nairobi'));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // FIX: 'settings' is now a named parameter
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _createNotificationChannels();
  }

  static Future<void> _createNotificationChannels() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.bookingChannelId,
        AppConstants.bookingChannelName,
        description: 'Notifications for parking bookings',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.paymentChannelId,
        AppConstants.paymentChannelName,
        description: 'Notifications for payment updates',
        importance: Importance.high,
      ),
    );
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to relevant screen
  }

  /// Show booking confirmation notification
  static Future<void> showBookingConfirmation({
    required String parkingName,
    required String duration,
    required double amount,
  }) async {
    // FIX: id, title, body, notificationDetails are now named parameters
    await _notifications.show(
      id: 1,
      title: '✅ Booking Confirmed!',
      body: '$parkingName • $duration • KES ${amount.toStringAsFixed(0)}',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.bookingChannelId,
          AppConstants.bookingChannelName,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(
            'Your parking spot at $parkingName has been reserved for $duration. '
                'Total: KES ${amount.toStringAsFixed(0)}',
          ),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Schedule expiry reminder notification
  static Future<void> scheduleExpiryReminder({
    required String bookingId,
    required String parkingName,
    required DateTime expiryTime,
  }) async {
    final reminderTime = expiryTime.subtract(AppConstants.reminderBefore);
    if (reminderTime.isBefore(DateTime.now())) return;

    // FIX: id, title, body, scheduledDate, notificationDetails are now named parameters
    await _notifications.zonedSchedule(
      id: bookingId.hashCode,
      title: '⏰ Parking Expiring Soon!',
      body: 'Your parking at $parkingName expires in 15 minutes. Extend now?',
      scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.bookingChannelId,
          AppConstants.bookingChannelName,
          importance: Importance.high,
          priority: Priority.high,
          actions: [
            const AndroidNotificationAction('extend', 'Extend'),
            const AndroidNotificationAction('dismiss', 'Dismiss'),
          ],
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Show payment success notification
  static Future<void> showPaymentSuccess({
    required double amount,
    required String receiptNumber,
  }) async {
    await _notifications.show(
      id: 2,
      title: '💰 Payment Successful',
      body:
      'KES ${amount.toStringAsFixed(0)} paid via M-Pesa. Receipt: $receiptNumber',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.paymentChannelId,
          AppConstants.paymentChannelName,
          importance: Importance.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Cancel all notifications for a booking
  static Future<void> cancelBookingNotifications(String bookingId) async {
    await _notifications.cancel(id: bookingId.hashCode);
  }
}