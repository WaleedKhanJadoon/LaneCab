import '../../../core/utils/haversine.dart';
import 'booking.dart';

class StatusDecision {
  const StatusDecision({
    required this.allowed,
    this.message,
  });

  final bool allowed;
  final String? message;
}

class BookingStatusGuard {
  static const double radiusMeters = 100;

  StatusDecision canArrive({
    required Booking booking,
    required double driverLat,
    required double driverLng,
  }) {
    if (booking.status != BookingStatus.onTheWay &&
        booking.status != BookingStatus.accepted) {
      return const StatusDecision(
          allowed: false, message: 'Invalid status flow');
    }

    final nextPickup = _nextPending(booking.pickups);
    if (nextPickup == null) {
      return const StatusDecision(allowed: false, message: 'No pickup pending');
    }

    final distance =
        Haversine.meters(driverLat, driverLng, nextPickup.lat, nextPickup.lng);
    if (distance > radiusMeters) {
      return const StatusDecision(
        allowed: false,
        message: 'Reach location to continue',
      );
    }

    return const StatusDecision(allowed: true);
  }

  StatusDecision canPickup({
    required Booking booking,
    required double driverLat,
    required double driverLng,
  }) {
    if (booking.status != BookingStatus.arrived) {
      return const StatusDecision(allowed: false, message: 'Arrive first');
    }
    return canArrive(
        booking: booking, driverLat: driverLat, driverLng: driverLng);
  }

  StatusDecision canDropOff({
    required Booking booking,
    required double driverLat,
    required double driverLng,
  }) {
    if (booking.status != BookingStatus.onTrip &&
        booking.status != BookingStatus.pickedUp) {
      return const StatusDecision(allowed: false, message: 'Pickup first');
    }

    final nextDrop = _nextPending(booking.dropoffs);
    if (nextDrop == null) {
      return const StatusDecision(allowed: false, message: 'No drop pending');
    }

    final distance =
        Haversine.meters(driverLat, driverLng, nextDrop.lat, nextDrop.lng);
    if (distance > radiusMeters) {
      return const StatusDecision(
        allowed: false,
        message: 'Reach location to continue',
      );
    }

    return const StatusDecision(allowed: true);
  }

  TripStop? _nextPending(List<TripStop> stops) {
    for (final stop in stops) {
      if (!stop.completed) return stop;
    }
    return null;
  }
}
