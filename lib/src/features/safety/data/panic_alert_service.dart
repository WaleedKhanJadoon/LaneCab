import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class PanicAlert {
  final String id;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final String? message;
  final bool resolved;

  PanicAlert({
    required this.id,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.message,
    this.resolved = false,
  });

  String get locationUrl => 'https://maps.google.com/?q=$latitude,$longitude';
}

class EmergencyHotline {
  final String number;
  final String label;
  const EmergencyHotline({required this.number, required this.label});
}

class PanicAlertService {
  final FirebaseFirestore _firestore;

  PanicAlertService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  EmergencyHotline hotlineForCountry(String? countryCode) {
    final cc = (countryCode ?? 'GB').trim().toUpperCase();

    // Countries in your `CurrencyFormatter` map + sensible worldwide fallback.
    // We intentionally keep one number (the "best general" hotline) per country.
    const byCountry = <String, EmergencyHotline>{
      // Europe / UK
      'GB': EmergencyHotline(number: '999', label: 'Emergency (999)'),
      'EU': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'DE': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'FR': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'ES': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'IT': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'NL': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'BE': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'IE': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'PT': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'AT': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'GR': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'FI': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'SE': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'NO': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'DK': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'CH': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'PL': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'CZ': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'HU': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'RO': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'UA': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'TR': EmergencyHotline(number: '112', label: 'Emergency (112)'),

      // North America
      'US': EmergencyHotline(number: '911', label: 'Emergency (911)'),
      'CA': EmergencyHotline(number: '911', label: 'Emergency (911)'),
      'MX': EmergencyHotline(number: '911', label: 'Emergency (911)'),

      // South America (best general / medical-leaning where applicable)
      'BR': EmergencyHotline(number: '192', label: 'Ambulance (192)'),
      'AR': EmergencyHotline(number: '911', label: 'Emergency (911)'),
      'CL': EmergencyHotline(number: '131', label: 'Ambulance (131)'),
      'CO': EmergencyHotline(number: '123', label: 'Emergency (123)'),
      'PE': EmergencyHotline(number: '106', label: 'Ambulance (106)'),

      // Gulf / MENA (police emergency commonly used)
      'SA': EmergencyHotline(number: '999', label: 'Police (999)'),
      'AE': EmergencyHotline(number: '999', label: 'Police (999)'),
      'QA': EmergencyHotline(number: '999', label: 'Police (999)'),
      'KW': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'OM': EmergencyHotline(number: '9999', label: 'Emergency (9999)'),
      'BH': EmergencyHotline(number: '999', label: 'Emergency (999)'),
      'EG': EmergencyHotline(number: '122', label: 'Police (122)'),

      // South Asia
      // Pakistan: rescue/medical + fire response is commonly 1122 (provincial in practice, but best "first aid" match).
      // Pakistan: police 15; rescue/medical 1122 — primary dial for SOS security
      'PK': EmergencyHotline(number: '15', label: 'Police (15)'),
      'IN': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'BD': EmergencyHotline(number: '999', label: 'Emergency (999)'),
      'NP': EmergencyHotline(number: '100', label: 'Police (100)'),
      'LK': EmergencyHotline(number: '119', label: 'Emergency (119)'),

      // Africa
      'ZA': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'NG': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'KE': EmergencyHotline(number: '999', label: 'Emergency (999)'),

      // Asia / Pacific
      'JP': EmergencyHotline(number: '119', label: 'Ambulance/Fire (119)'),
      'CN': EmergencyHotline(number: '120', label: 'Ambulance (120)'),
      'SG': EmergencyHotline(number: '995', label: 'Ambulance/Fire (995)'),
      'MY': EmergencyHotline(number: '999', label: 'Emergency (999)'),
      'ID': EmergencyHotline(number: '112', label: 'Emergency (112)'),
      'TH': EmergencyHotline(number: '1669', label: 'Medical (1669)'),
      'PH': EmergencyHotline(number: '911', label: 'Emergency (911)'),
      'VN': EmergencyHotline(number: '115', label: 'Ambulance (115)'),
      'KR': EmergencyHotline(number: '119', label: 'Emergency (119)'),
      'AU': EmergencyHotline(number: '000', label: 'Emergency (000)'),
      'NZ': EmergencyHotline(number: '111', label: 'Emergency (111)'),
    };

    final hit = byCountry[cc];
    if (hit != null) return hit;

    // Worldwide safe fallback:
    // - Many countries support 112 (GSM / EU-style), while 911 is common in a few regions.
    // We default to 112 to cover "all over the world" better than guessing.
    return const EmergencyHotline(number: '112', label: 'Emergency (112)');
  }

  /// Create a panic alert with current location
  Future<PanicAlert?> createPanicAlert({
    required Position? currentPosition,
    String? message,
  }) async {
    if (currentPosition == null) {
      return null;
    }

    return PanicAlert(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      latitude: currentPosition.latitude,
      longitude: currentPosition.longitude,
      message: message,
    );
  }

  /// Call emergency services
  Future<void> callEmergency({required String? countryCode}) async {
    final hotline = hotlineForCountry(countryCode);
    final uri = Uri.parse('tel:${hotline.number}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Send location via SMS to dispatcher
  Future<void> sendLocationViaSms({
    required String dispatcherPhone,
    required String driverName,
    required double latitude,
    required double longitude,
  }) async {
    final message =
        'EMERGENCY: $driverName needs help. Location: https://maps.google.com/?q=$latitude,$longitude';
    final uri = Uri.parse(
      'sms:$dispatcherPhone?body=${Uri.encodeComponent(message)}',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Open location on map
  Future<void> shareLocationOnMap({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse('https://maps.google.com/?q=$latitude,$longitude');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Start a live SOS session and keep updating position in Firestore.
  ///
  /// No UI assumptions: callers can optionally open maps / dialers separately.
  Future<String> startLiveSos({
    required String driverId,
    required String countryCode,
    required Position initialPosition,
    String? message,
    Duration autoStopAfter = const Duration(minutes: 10),
  }) async {
    final now = DateTime.now();
    final doc = _firestore.collection('panic_alerts').doc();

    await doc.set({
      'driverId': driverId,
      'countryCode': countryCode,
      'createdAt': now.toIso8601String(),
      'active': true,
      'message': message,
      'hotline': hotlineForCountry(countryCode).number,
      'lastLat': initialPosition.latitude,
      'lastLng': initialPosition.longitude,
      'lastUpdatedAt': now.toIso8601String(),
    });

    final stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10,
      ),
    );

    final sub = stream.listen((pos) async {
      final t = DateTime.now().toIso8601String();
      try {
        await doc.update({
          'lastLat': pos.latitude,
          'lastLng': pos.longitude,
          'lastUpdatedAt': t,
        });
      } catch (_) {
        // If update fails (offline), keep listening; Firestore SDK will retry later.
      }
    });

    // Auto-stop to avoid infinite streaming if user forgets.
    Future<void>.delayed(autoStopAfter, () async {
      await stopLiveSos(doc.id);
      await sub.cancel();
    });

    return doc.id;
  }

  Future<void> stopLiveSos(String sosId) async {
    try {
      await _firestore.collection('panic_alerts').doc(sosId).update({
        'active': false,
        'stoppedAt': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Best-effort.
    }
  }
}
