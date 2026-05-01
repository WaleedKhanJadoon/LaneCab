import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JobNotification {
  final String id;
  final String jobId;
  final String driverId;
  final String
      type; // 'job_offer', 'job_accepted', 'trip_started', 'arrived', 'trip_completed'
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;
  final String? actionUrl;

  JobNotification({
    required this.id,
    required this.jobId,
    required this.driverId,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
    this.isRead = false,
    this.actionUrl,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'jobId': jobId,
      'driverId': driverId,
      'type': type,
      'title': title,
      'body': body,
      'data': data,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'actionUrl': actionUrl,
    };
  }

  // Create from Firestore document
  factory JobNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JobNotification(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      driverId: data['driverId'] ?? '',
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      data: data['data'] ?? {},
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
      actionUrl: data['actionUrl'],
    );
  }

  // Create from FCM RemoteMessage
  factory JobNotification.fromRemoteMessage({
    required String jobId,
    required String driverId,
    required String type,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) {
    return JobNotification(
      id: '',
      jobId: jobId,
      driverId: driverId,
      type: type,
      title: title,
      body: body,
      data: data,
      timestamp: DateTime.now(),
    );
  }
}

enum JobNotificationType {
  jobOffer,
  jobAccepted,
  tripStarted,
  arrived,
  tripCompleted,
  driverRejected,
  driverCancelled,
}

extension JobNotificationTypeExt on JobNotificationType {
  String get value {
    switch (this) {
      case JobNotificationType.jobOffer:
        return 'job_offer';
      case JobNotificationType.jobAccepted:
        return 'job_accepted';
      case JobNotificationType.tripStarted:
        return 'trip_started';
      case JobNotificationType.arrived:
        return 'arrived';
      case JobNotificationType.tripCompleted:
        return 'trip_completed';
      case JobNotificationType.driverRejected:
        return 'driver_rejected';
      case JobNotificationType.driverCancelled:
        return 'driver_cancelled';
    }
  }

  String get title {
    switch (this) {
      case JobNotificationType.jobOffer:
        return '🎉 New Job Offer!';
      case JobNotificationType.jobAccepted:
        return '✅ Job Accepted';
      case JobNotificationType.tripStarted:
        return '🚕 Trip Started';
      case JobNotificationType.arrived:
        return '📍 You have arrived';
      case JobNotificationType.tripCompleted:
        return '🎊 Trip Completed!';
      case JobNotificationType.driverRejected:
        return '❌ Job Rejected';
      case JobNotificationType.driverCancelled:
        return '⛔ Trip Cancelled';
    }
  }

  Color getColor() {
    switch (this) {
      case JobNotificationType.jobOffer:
        return Color(0xFF4CAF50);
      case JobNotificationType.jobAccepted:
        return Color(0xFF2196F3);
      case JobNotificationType.tripStarted:
        return Color(0xFFFF9800);
      case JobNotificationType.arrived:
        return Color(0xFF9C27B0);
      case JobNotificationType.tripCompleted:
        return Color(0xFF8BC34A);
      case JobNotificationType.driverRejected:
        return Color(0xFFF44336);
      case JobNotificationType.driverCancelled:
        return Color(0xFF607D8B);
    }
  }
}
