import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../domain/job_notification.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../../../app.dart';
import '../presentation/job_offer_dialog.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../../app_controller.dart';
import '../../../core/location/location_tracker.dart';
import '../../bookings/domain/booking.dart';

class JobNotificationService {
  static final JobNotificationService _instance =
      JobNotificationService._internal();

  factory JobNotificationService() {
    return _instance;
  }

  JobNotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final List<JobNotification> _localNotifications = [];

  /// Initialize Firebase Messaging
  Future<void> initializeMessaging() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotificationsPlugin.initialize(initSettings);

    // Request permissions (iOS only)
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    // Get FCM token
    final token = await _messaging.getToken();
    debugPrint('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      _handleJobNotification(message);
    });

    // Handle background/opened messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Message clicked! Opening job details');
      _handleJobNotificationClick(message);
    });

    // Handle notifications opened from background
    _handleBackgroundMessage();
  }

  void _handleBackgroundMessage() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  Future<void> _handleJobNotification(RemoteMessage message) async {
    debugPrint('Notification: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
    debugPrint('Data: ${message.data}');

    final context = navigatorKey.currentState?.context;
    if (context != null) {
      final appController = Provider.of<AppController>(context, listen: false);
      
      // CONSTRAINT 1: Active Job Check
      final hasActiveJob = appController.bookings.any((b) => 
        b.status == BookingStatus.onTheWay || 
        b.status == BookingStatus.arrived || 
        b.status == BookingStatus.pickedUp || 
        b.status == BookingStatus.onTrip
      );
      if (hasActiveJob) {
        debugPrint('Job rejected: Driver already has an active booking');
        return; // Silently ignore the job offer
      }

      // CONSTRAINT 2: 15km Radius Check
      final locationTracker = Provider.of<LocationTracker>(context, listen: false);
      final driverPos = await locationTracker.current();
      if (driverPos != null) {
        final jobLat = double.tryParse(message.data['pickupLat']?.toString() ?? '');
        final jobLng = double.tryParse(message.data['pickupLng']?.toString() ?? '');
        
        if (jobLat != null && jobLng != null) {
          final distance = Geolocator.distanceBetween(
              driverPos.latitude, driverPos.longitude, jobLat, jobLng);
          
          if (distance > 15000) { // 15km in meters
             debugPrint('Job rejected: Pickup is more than 15km away (${(distance / 1000).toStringAsFixed(1)} km)');
             return;
          }
        }
      }
    }

    // Parse job data from notification
    final jobId = message.data['jobId'] ?? '';
    final jobTitle = message.notification?.title ?? 'New Job';
    final jobBody = message.notification?.body ?? '';

    // Trigger local system notification panel popup
    const androidDetails = AndroidNotificationDetails(
      'job_channel',
      'Job Offers',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    _localNotificationsPlugin.show(
      DateTime.now().millisecond,
      jobTitle,
      jobBody,
      notificationDetails,
      payload: jobId,
    );

    // Show notification in app
    _showJobNotificationDialog(jobId, jobTitle, jobBody);
  }

  void _handleJobNotificationClick(RemoteMessage message) {
    final jobId = message.data['jobId'] ?? '';
    if (jobId.isNotEmpty) {
      // Navigate to job details
      // This will be handled by the app's routing system
    }
  }

  void _showJobNotificationDialog(String jobId, String title, String body) {
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => JobOfferDialog(
          jobId: jobId,
          title: title,
          body: body,
          onAccept: () {
            Navigator.pop(ctx);
            // Handle accept logic
          },
          onDecline: () {
            Navigator.pop(ctx);
            // Handle decline logic
          },
        ),
      );
    }
  }

  /// Subscribe driver to job offers topic
  Future<void> subscribeToJobOffers(String driverId) async {
    await _messaging.subscribeToTopic('job-offers-$driverId');
    debugPrint('Subscribed to job-offers-$driverId');
  }

  /// Unsubscribe from job offers
  Future<void> unsubscribeFromJobOffers(String driverId) async {
    await _messaging.unsubscribeFromTopic('job-offers-$driverId');
    debugPrint('Unsubscribed from job-offers-$driverId');
  }

  /// Listen to real-time job updates
  Stream<JobNotification> watchJobNotifications(String jobId) {
    return _firestore
        .collection('jobs')
        .doc(jobId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => JobNotification.fromFirestore(doc))
            .first);
  }

  /// Get job notification history
  Future<List<JobNotification>> getJobNotifications(String jobId) async {
    final snapshot = await _firestore
        .collection('jobs')
        .doc(jobId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => JobNotification.fromFirestore(doc))
        .toList();
  }

  /// Mark notification as read
  Future<void> markAsRead(String jobId, String notificationId) async {
    await _firestore
        .collection('jobs')
        .doc(jobId)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  /// Get unread notifications count
  Future<int> getUnreadCount(String driverId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .where('driverId', isEqualTo: driverId)
        .where('isRead', isEqualTo: false)
        .get();

    return snapshot.size;
  }

  /// Watch unread notifications in real-time
  Stream<int> watchUnreadCount(String driverId) {
    return _firestore
        .collection('notifications')
        .where('driverId', isEqualTo: driverId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Future<List<JobNotification>> getDriverNotifications(String driverId) async {
    if (driverId.trim().isEmpty) return const [];

    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('driverId', isEqualTo: driverId)
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      final remote = snapshot.docs
          .map((doc) => JobNotification.fromFirestore(doc))
          .toList();
      if (remote.isNotEmpty) {
        return remote;
      }
    } catch (error) {
      debugPrint('Falling back to local notifications: $error');
    }

    final local = _localNotifications
        .where((item) => item.driverId == driverId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (local.isNotEmpty) {
      return local;
    }

    return _seedNotifications(driverId);
  }

  Future<void> sendDemoNotification({
    required String driverId,
    required JobNotificationType type,
    String? jobId,
    String? body,
  }) async {
    final notification = JobNotification(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      jobId: jobId ?? 'DEMO-204',
      driverId: driverId,
      type: type.value,
      title: type.title,
      body: body ?? _defaultBody(type),
      data: {
        'jobId': jobId ?? 'DEMO-204',
        'source': 'dispatcher_desk',
      },
      timestamp: DateTime.now(),
      isRead: false,
    );

    _localNotifications.removeWhere((item) => item.id == notification.id);
    _localNotifications.insert(0, notification);

    try {
      await _firestore
          .collection('notifications')
          .add(notification.toFirestore());
    } catch (error) {
      debugPrint('Stored demo notification locally only: $error');
    }

    if (type == JobNotificationType.jobOffer) {
      _showJobNotificationDialog(
        notification.jobId,
        notification.title,
        notification.body,
      );
    }
  }

  List<JobNotification> _seedNotifications(String driverId) {
    final now = DateTime.now();
    return [
      JobNotification(
        id: 'seed-1',
        jobId: 'BK-1001',
        driverId: driverId,
        type: JobNotificationType.jobOffer.value,
        title: JobNotificationType.jobOffer.title,
        body:
            'Dispatch assigned a new airport pickup. Review details and accept.',
        data: const {'priority': 'high'},
        timestamp: now.subtract(const Duration(minutes: 6)),
      ),
      JobNotification(
        id: 'seed-2',
        jobId: 'BK-1001',
        driverId: driverId,
        type: JobNotificationType.arrived.value,
        title: JobNotificationType.arrived.title,
        body: 'Office reminder: tap Arrived when you reach the pickup point.',
        data: const {'priority': 'normal'},
        timestamp: now.subtract(const Duration(minutes: 18)),
        isRead: true,
      ),
      JobNotification(
        id: 'seed-3',
        jobId: 'BK-0998',
        driverId: driverId,
        type: JobNotificationType.tripCompleted.value,
        title: JobNotificationType.tripCompleted.title,
        body: 'Dispatcher confirmed your previous drop-off and fare closure.',
        data: const {'priority': 'normal'},
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
    ];
  }

  String _defaultBody(JobNotificationType type) {
    switch (type) {
      case JobNotificationType.jobOffer:
        return 'Dispatch sent a new job to your queue.';
      case JobNotificationType.jobAccepted:
        return 'Dispatcher marked the job as confirmed for your vehicle.';
      case JobNotificationType.tripStarted:
        return 'Office is tracking this trip as active.';
      case JobNotificationType.arrived:
        return 'Dispatcher asks you to confirm arrival at the pickup point.';
      case JobNotificationType.tripCompleted:
        return 'Trip closure received from office.';
      case JobNotificationType.driverRejected:
        return 'Dispatcher noted that this request was declined.';
      case JobNotificationType.driverCancelled:
        return 'Office cancelled the active dispatch request.';
    }
  }
}

/// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
}
