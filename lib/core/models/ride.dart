enum RideStatus { pending, accepted, started, completed, cancelled }

class Ride {
  final String id;
  final String driverId;
  final String passengerId;
  final String passengerName;
  final String passengerPhone;
  final String passengerProfileImage;
  final double passengerRating;
  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final double dropoffLatitude;
  final double dropoffLongitude;
  final double fare;
  final double distance;
  final int estimatedDuration; // in minutes
  final RideStatus status;
  final DateTime requestedAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String notes;
  final String? cancellationReason;
  final int passengers;
  final String paymentMethod; // 'cash', 'card', 'wallet'
  final bool isScheduled;
  final DateTime? scheduledTime;

  Ride({
    required this.id,
    required this.driverId,
    required this.passengerId,
    required this.passengerName,
    required this.passengerPhone,
    required this.passengerProfileImage,
    required this.passengerRating,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.dropoffLatitude,
    required this.dropoffLongitude,
    required this.fare,
    required this.distance,
    required this.estimatedDuration,
    required this.status,
    required this.requestedAt,
    required this.acceptedAt,
    required this.startedAt,
    required this.completedAt,
    required this.notes,
    required this.cancellationReason,
    required this.passengers,
    required this.paymentMethod,
    required this.isScheduled,
    required this.scheduledTime,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'] as String? ?? '',
      driverId: json['driverId'] as String? ?? '',
      passengerId: json['passengerId'] as String? ?? '',
      passengerName: json['passengerName'] as String? ?? '',
      passengerPhone: json['passengerPhone'] as String? ?? '',
      passengerProfileImage: json['passengerProfileImage'] as String? ?? '',
      passengerRating: (json['passengerRating'] as num?)?.toDouble() ?? 0.0,
      pickupAddress: json['pickupAddress'] as String? ?? '',
      dropoffAddress: json['dropoffAddress'] as String? ?? '',
      pickupLatitude: (json['pickupLatitude'] as num?)?.toDouble() ?? 0.0,
      pickupLongitude: (json['pickupLongitude'] as num?)?.toDouble() ?? 0.0,
      dropoffLatitude: (json['dropoffLatitude'] as num?)?.toDouble() ?? 0.0,
      dropoffLongitude: (json['dropoffLongitude'] as num?)?.toDouble() ?? 0.0,
      fare: (json['fare'] as num?)?.toDouble() ?? 0.0,
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      estimatedDuration: json['estimatedDuration'] as int? ?? 0,
      status: RideStatus.values
              .asNameMap()[json['status'] as String? ?? 'pending'] ??
          RideStatus.pending,
      requestedAt: json['requestedAt'] != null
          ? DateTime.tryParse(json['requestedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.tryParse(json['acceptedAt'] as String)
          : null,
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      cancellationReason: json['cancellationReason'] as String?,
      passengers: json['passengers'] as int? ?? 1,
      paymentMethod: json['paymentMethod'] as String? ?? 'cash',
      isScheduled: json['isScheduled'] as bool? ?? false,
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.tryParse(json['scheduledTime'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driverId': driverId,
      'passengerId': passengerId,
      'passengerName': passengerName,
      'passengerPhone': passengerPhone,
      'passengerProfileImage': passengerProfileImage,
      'passengerRating': passengerRating,
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'dropoffLatitude': dropoffLatitude,
      'dropoffLongitude': dropoffLongitude,
      'fare': fare,
      'distance': distance,
      'estimatedDuration': estimatedDuration,
      'status': status.name,
      'requestedAt': requestedAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'notes': notes,
      'cancellationReason': cancellationReason,
      'passengers': passengers,
      'paymentMethod': paymentMethod,
      'isScheduled': isScheduled,
      'scheduledTime': scheduledTime?.toIso8601String(),
    };
  }
}
