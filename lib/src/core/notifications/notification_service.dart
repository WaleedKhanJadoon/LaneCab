import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../features/bookings/domain/booking.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final Map<String, Timer> _timers = {};

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    
    await _plugin.initialize(initSettings);
    
    // Request permissions for Android 13+
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  }

  void scheduleFutureBookingReminder(Booking booking, DateTime time) {
    cancelReminder(booking.id); // Clear existing

    final delay = time.difference(DateTime.now());
    if (delay.isNegative) {
      // Fire immediately if in past
      _showNotification(booking);
    } else {
      _timers[booking.id] = Timer(delay, () {
        _showNotification(booking);
        _timers.remove(booking.id);
      });
    }
  }

  void cancelReminder(String bookingId) {
    _timers[bookingId]?.cancel();
    _timers.remove(bookingId);
  }

  Future<void> _showNotification(Booking booking) async {
    const androidDetails = AndroidNotificationDetails(
      'lane_cab_reminders',
      'Reminders',
      channelDescription: 'Future booking reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final pickup = booking.pickups.isNotEmpty ? booking.pickups.first.label : 'Pickup location';

    try {
      await _plugin.show(
        booking.id.hashCode,
        'Upcoming Trip Reminder',
        'Pickup for ${booking.passengerName} at $pickup is scheduled now!',
        details,
      );
    } catch (e) {
      debugPrint('Error showing notification: $e');
    }
  }

  Future<void> showNearbyJobAlert(Booking booking) async {
    const androidDetails = AndroidNotificationDetails(
      'lane_cab_nearby_jobs',
      'Nearby Jobs',
      channelDescription: 'Alerts for jobs found near your locality',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final pickup = booking.pickups.isNotEmpty ? booking.pickups.first.label : 'Nearby';

    try {
      await _plugin.show(
        booking.id.hashCode,
        'Job Found Nearby!',
        'New booking available at $pickup. Tap to view and accept.',
        details,
      );
    } catch (e) {
      debugPrint('Error showing nearby job notification: $e');
    }
  }
}
