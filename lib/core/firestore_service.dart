import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/driver.dart';
import 'models/ride.dart';
import 'models/rating.dart';
import 'models/transaction.dart' as txn;

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory FirestoreService() {
    return _instance;
  }

  FirestoreService._internal();

  // ==================== DRIVER ====================

  Future<Driver?> getDriver(String driverId) async {
    try {
      final doc = await _firestore.collection('drivers').doc(driverId).get();
      if (doc.exists) {
        return Driver.fromJson({...doc.data()!, 'id': doc.id});
      }
    } catch (e) {
      // Log error: Error getting driver
    }
    return null;
  }

  Future<void> updateDriver(String driverId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('drivers').doc(driverId).update(data);
    } catch (e) {
      // Log error: Error updating driver
    }
  }

  Future<void> createDriver(String driverId, Driver driver) async {
    try {
      await _firestore.collection('drivers').doc(driverId).set(driver.toJson());
    } catch (e) {
      // Log error: Error creating driver
    }
  }

  // ==================== RIDES ====================

  Stream<List<Ride>> getAvailableRides() {
    return _firestore
        .collection('rides')
        .where('status', isEqualTo: 'pending')
        .orderBy('requestedAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Ride.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  Stream<List<Ride>> getDriverRides(String driverId) {
    return _firestore
        .collection('rides')
        .where('driverId', isEqualTo: driverId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Ride.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  Stream<Ride?> getRide(String rideId) {
    return _firestore.collection('rides').doc(rideId).snapshots().map((doc) {
      if (doc.exists) {
        return Ride.fromJson({...doc.data()!, 'id': doc.id});
      }
      return null;
    });
  }

  Future<void> acceptRide(String rideId, String driverId) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'driverId': driverId,
        'status': 'accepted',
        'acceptedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Log error: Error accepting ride
    }
  }

  Future<void> startRide(String rideId) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'started',
        'startedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Log error: Error starting ride
    }
  }

  Future<void> completeRide(String rideId) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'completed',
        'completedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Log error: Error completing ride
    }
  }

  Future<void> cancelRide(String rideId, String reason) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'cancelled',
        'cancellationReason': reason,
      });
    } catch (e) {
      // Log error: Error cancelling ride
    }
  }

  // ==================== RATINGS ====================

  Future<List<Rating>> getDriverRatings(String driverId) async {
    try {
      final snapshot = await _firestore
          .collection('ratings')
          .where('toUserId', isEqualTo: driverId)
          .orderBy('ratedAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Rating.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      // Log error: Error getting ratings
    }
    return [];
  }

  Future<void> submitRating(Rating rating) async {
    try {
      await _firestore.collection('ratings').add(rating.toJson());
    } catch (e) {
      // Log error: Error submitting rating
    }
  }

  // ==================== TRANSACTIONS ====================

  Stream<List<txn.Transaction>> getDriverTransactions(String driverId) {
    return _firestore
        .collection('transactions')
        .where('driverId', isEqualTo: driverId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => txn.Transaction.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  Future<void> createTransaction(txn.Transaction transaction) async {
    try {
      await _firestore.collection('transactions').add(transaction.toJson());
    } catch (e) {
      // Log error: Error creating transaction
    }
  }

  // ==================== LOCATION TRACKING ====================

  Future<void> updateDriverLocation(
    String driverId,
    double latitude,
    double longitude,
  ) async {
    try {
      await _firestore.collection('drivers').doc(driverId).update({
        'location': GeoPoint(latitude, longitude),
        'lastLocationUpdate': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Log error: Error updating location
    }
  }

  Future<void> setDriverOnline(String driverId, bool online) async {
    try {
      await _firestore.collection('drivers').doc(driverId).update({
        'isOnline': online,
        'lastStatusUpdate': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Log error: Error updating online status
    }
  }
}
