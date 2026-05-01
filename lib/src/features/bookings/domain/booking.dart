enum BookingTabType { newJobs, acceptedJobs }

enum BookingStatus {
  accepted,
  onTheWay,
  arrived,
  pickedUp,
  onTrip,
  completed,
  rejected,
  scheduled,
}

class TripStop {
  const TripStop({
    required this.label,
    required this.lat,
    required this.lng,
    this.completed = false,
  });

  final String label;
  final double lat;
  final double lng;
  final bool completed;

  TripStop copyWith({bool? completed}) {
    return TripStop(
      label: label,
      lat: lat,
      lng: lng,
      completed: completed ?? this.completed,
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.passengerName,
    required this.passengerPhone,
    required this.fare,
    required this.pickups,
    required this.dropoffs,
    required this.time,
    required this.status,
    this.carCategory = '4 Seater Standard',
    this.notes = '',
    this.luggageWeight = '< 5kg',
  });

  final String id;
  final String passengerName;
  final String passengerPhone;
  final double fare;
  final List<TripStop> pickups;
  final List<TripStop> dropoffs;
  final DateTime time;
  final BookingStatus status;
  final String carCategory;
  final String notes;
  final String luggageWeight;

  Booking copyWith({
    List<TripStop>? pickups,
    List<TripStop>? dropoffs,
    BookingStatus? status,
    String? carCategory,
    double? fare,
  }) {
    return Booking(
      id: id,
      passengerName: passengerName,
      passengerPhone: passengerPhone,
      fare: fare ?? this.fare,
      pickups: pickups ?? this.pickups,
      dropoffs: dropoffs ?? this.dropoffs,
      time: time,
      status: status ?? this.status,
      carCategory: carCategory ?? this.carCategory,
      notes: notes,
      luggageWeight: luggageWeight,
    );
  }
}
