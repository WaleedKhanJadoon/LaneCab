import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../core/company_config.dart';
import '../core/company_config_fake.dart';
import '../core/currency_formatter.dart';
import 'core/location/location_tracker.dart';
import 'features/auth/data/auth_models.dart';
import 'features/auth/data/auth_service.dart';
import 'features/bookings/domain/booking.dart';
import 'features/bookings/domain/booking_status_guard.dart';
import 'core/notifications/notification_service.dart';

class AppController extends ChangeNotifier {
    /// Save the current session/progress to history before logout
    Future<void> saveSessionToHistory() async {
      // Example: Save session to a local list, file, or database
      // This is a placeholder. Replace with your actual history logic.
      if (_session != null) {
        // TODO: Implement actual history saving logic here
        debugPrint('Session saved to history: \\${_session!.driverId}');
      }
      // Optionally notify listeners or update a history catalogue window
    }
  AppController({
    required AuthService authService,
    required LocationTracker locationTracker,
  })  : _authService = authService,
        _locationTracker = locationTracker;

  final AuthService _authService;
  final LocationTracker _locationTracker;
  final BookingStatusGuard _guard = BookingStatusGuard();

  DriverSession? _session;
  CompanyConfig? _companyConfig;
  bool _otpVerified = false;
  Position? _position;
  bool _onDuty = false;
  bool _dutyUpdating = false;
  final _loading = false;
  StreamSubscription<Position>? _positionSub;

  final List<Booking> _bookings = [
    Booking(
      id: 'BK-1001',
      passengerName: 'Alex Brown',
      passengerPhone: '+447700900123',
      fare: 24.5,
      time: DateTime.now(),
      status: BookingStatus.accepted,
      pickups: const [
        TripStop(label: 'Central Station', lat: 51.5077, lng: -0.1246),
      ],
      dropoffs: const [
        TripStop(label: 'Airport Terminal 1', lat: 51.47, lng: -0.4543),
      ],
      carCategory: '4 Seater Standard',
    ),
    Booking(
      id: 'BK-1002',
      passengerName: 'Sara Noor',
      passengerPhone: '+97150111222',
      fare: 16.0,
      time: DateTime.now(),
      status: BookingStatus.accepted,
      pickups: const [
        TripStop(label: 'Museum Road', lat: 51.503, lng: -0.12),
      ],
      dropoffs: const [
        TripStop(label: 'Riverside Tower', lat: 51.512, lng: -0.09),
        TripStop(label: 'West End Plaza', lat: 51.51, lng: -0.19),
      ],
      carCategory: '8 Seater Minibus',
    ),
  ];

  DriverSession? get session => _session;
  CompanyConfig? get companyConfig => _companyConfig;
  bool get fareMeterEnabled => _companyConfig?.fareMeterEnabled ?? false;
  bool get otpVerified => _otpVerified;
  Position? get position => _position;
  bool get onDuty => _onDuty;
  bool get dutyUpdating => _dutyUpdating;
  bool get loading => _loading;
  List<Booking> get bookings => List.unmodifiable(_bookings);

  List<Booking> get pendingOffers {
    if (!_onDuty || activeJob != null) return [];
    return _bookings.where((b) => b.status == BookingStatus.accepted).toList(growable: false);
  }

  Booking? get activeJob {
    try {
      return _bookings.firstWhere((b) =>
          b.status == BookingStatus.onTheWay ||
          b.status == BookingStatus.arrived ||
          b.status == BookingStatus.pickedUp ||
          b.status == BookingStatus.onTrip);
    } catch (_) {
      return null;
    }
  }

  List<Booking> get historyBookings => _bookings
      .where((b) => b.status == BookingStatus.completed ||
          b.status == BookingStatus.rejected)
      .toList(growable: false);

  List<Booking> get futureBookings => _bookings
      .where((b) => b.status == BookingStatus.scheduled)
      .toList(growable: false);

  void addFutureBooking(Booking b) {
    _bookings.insert(0, b.copyWith(status: BookingStatus.scheduled));
    NotificationService().scheduleFutureBookingReminder(b, b.time);
    notifyListeners();
  }

  void updateFutureBooking(Booking b) {
    final idx = _bookings.indexWhere((existing) => existing.id == b.id);
    if (idx != -1) {
      _bookings[idx] = b.copyWith(status: BookingStatus.scheduled);
      NotificationService().scheduleFutureBookingReminder(b, b.time);
      notifyListeners();
    }
  }

  void deleteFutureBooking(String id) {
    _bookings.removeWhere((b) => b.id == id);
    NotificationService().cancelReminder(id);
    notifyListeners();
  }

  void shiftToActive(String id) {
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx != -1) {
      _bookings[idx] = _bookings[idx].copyWith(status: BookingStatus.accepted);
      NotificationService().cancelReminder(id);
      notifyListeners();
    }
  }

  Future<String?> acceptPendingBooking(String bookingId) async {
    if (activeJob != null) return 'Finish your current job first';
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return 'Booking not found';
    _bookings[idx] = _bookings[idx].copyWith(status: BookingStatus.onTheWay);
    notifyListeners();
    return null;
  }

  Future<void> rejectPendingBooking(String bookingId) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(status: BookingStatus.rejected);
    notifyListeners();
  }

  DriverSession? _normalizeSessionCountry(DriverSession? s) {
    if (s == null) return null;
    final cc = CurrencyFormatter.normalizeCountryCode(s.countryCode);
    if (cc == s.countryCode) return s;
    return DriverSession(
      mobile: s.mobile,
      companyCode: s.companyCode,
      driverId: s.driverId,
      countryCode: cc,
      token: s.token,
      rememberMe: s.rememberMe,
    );
  }

  Future<void> bootstrap() async {
    _session = _normalizeSessionCountry(await _authService.restoreSession());
    _otpVerified = _session != null;
    if (_session != null) {
      _companyConfig = await CompanyConfigFakeApi.fetch(_session!.companyCode);
    }
    notifyListeners();
  }

  Future<void> login({
    required String mobile,
    required String companyCode,
    required String driverId,
    required String countryCode,
    required bool rememberMe,
  }) async {
    _session = DriverSession(
      mobile: mobile,
      companyCode: companyCode,
      driverId: driverId,
      countryCode: CurrencyFormatter.normalizeCountryCode(countryCode),
      token: 'token-${DateTime.now().millisecondsSinceEpoch}',
      rememberMe: rememberMe,
    );

    if (rememberMe) {
      await _authService.saveSession(_session!);
    }

    _otpVerified = false;
    _companyConfig = await CompanyConfigFakeApi.fetch(companyCode);

    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _session = null;
    _companyConfig = null;
    _otpVerified = false;
    _onDuty = false;
    await _positionSub?.cancel();
    _positionSub = null;
    notifyListeners();
  }

  String sendOtp() {
    return _authService.generateOtp();
  }

  DateTime? get otpExpiresAt => _authService.otpExpiresAt;

  bool verifyOtp(String otp) {
    final ok = _authService.verifyOtp(otp);
    if (ok) {
      _otpVerified = true;
      notifyListeners();
    }
    return ok;
  }

  Future<String?> setOnDuty(bool value) async {
    if (_dutyUpdating) return 'Please wait...';
    _dutyUpdating = true;
    notifyListeners();

    if (!value) {
      _onDuty = false;
      await _positionSub?.cancel();
      _positionSub = null;
      _dutyUpdating = false;
      notifyListeners();
      return null;
    }

    // Check permissions with timeout
    try {
      final allowed = await _locationTracker
          .ensurePermissions()
          .timeout(const Duration(seconds: 5));
      if (!allowed) {
        _onDuty = false;
        _dutyUpdating = false;
        notifyListeners();
        return 'Location permission required to go online';
      }
    } catch (e) {
      _onDuty = false;
      _dutyUpdating = false;
      notifyListeners();
      return 'Location check timeout. Try again.';
    }

    // Get current position
    try {
      _position = await _locationTracker.current();
    } catch (e) {
      _dutyUpdating = false;
      notifyListeners();
      return 'Could not get location. Try again.';
    }

    // Set online and start tracking
    _onDuty = true;
    await _positionSub?.cancel();
    _positionSub = _locationTracker.startBackgroundLikeTracking().listen(
      (pos) {
        if (_position != null && fareMeterEnabled) {
          final job = activeJob;
          if (job != null && job.status == BookingStatus.onTrip) {
            final distMeters = Geolocator.distanceBetween(_position!.latitude, _position!.longitude, pos.latitude, pos.longitude);
            if (distMeters > 5) { // Only update if moved more than 5 meters to avoid GPS drift
              final distKm = distMeters / 1000;
              final fareIncrease = distKm * (_companyConfig?.fareMeterPerKm ?? 12.0);
              final idx = _bookings.indexWhere((b) => b.id == job.id);
              if (idx != -1) {
                _bookings[idx] = _bookings[idx].copyWith(fare: _bookings[idx].fare + fareIncrease);
              }
            }
          }
        }
        _position = pos;
        notifyListeners();
      },
      onError: (_) {
        _onDuty = false;
        _dutyUpdating = false;
        notifyListeners();
      },
    );

    _dutyUpdating = false;
    notifyListeners();
    return null;
  }

  Future<String?> updateStatus(
      String bookingId, BookingStatus newStatus) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return 'Booking not found';
    final booking = _bookings[idx];

    if (_position == null) return 'Enable on-duty GPS first';

    StatusDecision decision;
    if (newStatus == BookingStatus.arrived) {
      decision = _guard.canArrive(
        booking: booking,
        driverLat: _position!.latitude,
        driverLng: _position!.longitude,
      );
    } else if (newStatus == BookingStatus.pickedUp) {
      decision = _guard.canPickup(
        booking: booking,
        driverLat: _position!.latitude,
        driverLng: _position!.longitude,
      );
    } else if (newStatus == BookingStatus.completed) {
      decision = _guard.canDropOff(
        booking: booking,
        driverLat: _position!.latitude,
        driverLng: _position!.longitude,
      );
    } else {
      decision = const StatusDecision(allowed: true);
    }

    if (!decision.allowed) return decision.message ?? 'Cannot update now';

    _bookings[idx] = _bookings[idx].copyWith(status: newStatus);
    notifyListeners();
    return null;
  }

  Future<void> completeBooking({
    required String bookingId,
    required double rating,
    required String feedback,
  }) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      _bookings[idx] = _bookings[idx].copyWith(
        status: BookingStatus.completed,
        // Assuming we add rating/feedback to Booking model or just log it here for now
      );
      debugPrint('Booking $bookingId completed with rating $rating and feedback: $feedback');
      notifyListeners();
    }
  }

  Future<void> addBooking(Booking booking) async {
    _bookings.insert(0, booking);
    notifyListeners();
  }

  double get dailyEarnings {
    final now = DateTime.now();
    return _bookings
        .where((b) => b.status == BookingStatus.completed)
        .where((b) =>
            b.time.year == now.year &&
            b.time.month == now.month &&
            b.time.day == now.day)
        .fold(0.0, (sum, b) => sum + b.fare);
  }

  double get weeklyEarnings {
    return _bookings
        .where((b) => b.status == BookingStatus.completed)
        .fold(0.0, (sum, b) => sum + b.fare);
  }

  int get completedCount =>
      _bookings.where((b) => b.status == BookingStatus.completed).length;

  String get selectedCountryCode =>
      CurrencyFormatter.normalizeCountryCode(_session?.countryCode);

  String get currencySymbol =>
      CurrencyFormatter.currencySymbolForCountry(selectedCountryCode);

  String formatCurrency(double value) =>
      CurrencyFormatter.formatByCountry(value, countryCode: selectedCountryCode);

  /// Check if session has expired (e.g. background for > 15 mins)
  Future<bool> checkSessionTimeout() async {
    if (_session == null) return false;
    
    final lastActive = _session!.lastActiveAt;
    if (lastActive == null) return false;

    final diff = DateTime.now().difference(lastActive);
    // User requested 15-30 mins range. Let's pick 20 mins for safety.
    if (diff.inMinutes >= 20) {
      debugPrint('Session expired after ${diff.inMinutes} minutes of inactivity.');
      await logout();
      return true; // Session expired
    }
    
    // Still valid, update last active
    updateLastActive();
    return false;
  }

  void updateLastActive() {
    if (_session != null) {
      _session = DriverSession(
        mobile: _session!.mobile,
        companyCode: _session!.companyCode,
        driverId: _session!.driverId,
        countryCode: _session!.countryCode,
        token: _session!.token,
        rememberMe: _session!.rememberMe,
        lastActiveAt: DateTime.now(),
      );
      if (_session!.rememberMe) {
        _authService.saveSession(_session!);
      }
      notifyListeners();
    }
  }

  /// Simulate finding a job nearby for an offline rider
  Future<void> simulateNearbyJobFound() async {
    if (_onDuty) return; // Only for offline/off-duty riders

    // Simulate finding a job within radius
    final job = Booking(
      id: 'BK-SOS-${DateTime.now().millisecondsSinceEpoch}',
      passengerName: 'Nearby Passenger',
      passengerPhone: '+123456789',
      fare: 25.0,
      time: DateTime.now(),
      status: BookingStatus.accepted,
      pickups: const [TripStop(label: 'Nearby Point A', lat: 0, lng: 0)],
      dropoffs: const [TripStop(label: 'Nearby Point B', lat: 0, lng: 0)],
      carCategory: 'Standard',
    );

    // In a real app, this would be a push notification. 
    // Here we use the notification service to alert the driver.
    NotificationService().showNearbyJobAlert(job);
    
    // Add to bookings list so it shows up when they log in/go online
    _bookings.insert(0, job);
    notifyListeners();
  }
}
