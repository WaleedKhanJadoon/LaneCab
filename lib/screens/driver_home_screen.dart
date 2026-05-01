import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/app_session.dart';
import '../core/auth_storage.dart';
import '../core/location_service.dart';
import '../core/models/job.dart';
import 'company_code_screen.dart';
import 'fare_meter_screen.dart';
import 'job_offer_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool _online = true;
  bool _loggingOut = false;

  Position? _currentPosition;
  bool _loadingLocation = false;
  String? _locationError;
  StreamSubscription<Position>? _positionSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentLocation();
      _startLiveTracking();
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadCurrentLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationError = null;
    });

    try {
      final position = await LocationService.getCurrentPosition()
          .timeout(const Duration(seconds: 12), onTimeout: () {
        throw TimeoutException('Location request timed out');
      });

      if (!mounted) return;

      if (position == null) {
        setState(() {
          _locationError = 'Location permission not granted or GPS is off.';
          _loadingLocation = false;
        });
        return;
      }

      setState(() {
        _currentPosition = position;
        _loadingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _locationError = 'Failed to get location: $e';
        _loadingLocation = false;
      });
    }
  }

  Future<void> _startLiveTracking() async {
    final hasPermission = await LocationService.ensurePermission();

    if (!mounted) return;

    if (!hasPermission) {
      setState(() {
        _locationError = 'Location permission not granted or GPS is off.';
        _loadingLocation = false;
      });
      return;
    }

    _positionSubscription?.cancel();

    final stream = LocationService.getPositionStream();
    if (stream == null) return;

    _positionSubscription = stream.listen(
      (position) {
        if (!mounted || !_online) return;

        setState(() {
          _currentPosition = position;
          _loadingLocation = false;
          _locationError = null;
        });
      },
      onError: (error) {
        if (!mounted) return;

        setState(() {
          _locationError = 'Live tracking error: $error';
          _loadingLocation = false;
        });
      },
    );
  }

  Future<void> _stopLiveTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  Future<void> _endShift() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);

    setState(() => _online = false);
    await _stopLiveTracking();

    await AuthStorage.logout();
    appSession.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const CompanyCodeScreen()),
      (route) => false,
    );
  }

  void _openTestJobOffer() {
    if (!_online) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Go Online first to receive jobs.')),
      );
      return;
    }

    final job = Job(
      id: 'JOB001',
      pickupAddress: 'Airport Terminal 1',
      dropoffAddress: 'City Center, Main Street',
      pickupLatitude: 37.6188056,
      pickupLongitude: -122.3754167,
      dropoffLatitude: 37.7749,
      dropoffLongitude: -122.4194,
      passengerName: 'Mr Smith',
      notes: '2 passengers with luggage. Call on arrival.',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JobOfferScreen(job: job),
      ),
    );
  }

  Future<void> _toggleOnline(bool value) async {
    setState(() {
      _online = value;
    });

    if (value) {
      await _loadCurrentLocation();
      await _startLiveTracking();
    } else {
      await _stopLiveTracking();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = appSession.config;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LaneCab Driver Home'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Logout / End Shift',
            onPressed: _loggingOut ? null : _endShift,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Company: ${cfg?.companyCode ?? "-"}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    _online ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _online ? Colors.green : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed:
                        _loggingOut ? null : () => _toggleOnline(!_online),
                    icon: Icon(
                      _online ? Icons.toggle_off : Icons.toggle_on,
                    ),
                    label: Text(_online ? 'Go Offline' : 'Go Online'),
                  ),
                ],
              ),
              Text(
                _online
                    ? 'You are Online. You can receive jobs.'
                    : 'You are Offline. You won’t receive jobs.',
              ),
              const SizedBox(height: 18),
              if (_loadingLocation) const Text('Getting current location...'),
              if (_locationError != null)
                Text(
                  _locationError!,
                  style: const TextStyle(color: Colors.red),
                ),
              if (_currentPosition != null) ...[
                Text('Latitude: ${_currentPosition!.latitude}'),
                Text('Longitude: ${_currentPosition!.longitude}'),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loggingOut ? null : _endShift,
                  child: _loggingOut
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('End Shift'),
                ),
              ),
              const SizedBox(height: 14),
              if (cfg?.fareMeterEnabled == true) ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _loggingOut
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FareMeterScreen(config: cfg!),
                              ),
                            );
                          },
                    child: const Text('Fare Meter'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loggingOut ? null : _openTestJobOffer,
                  child: const Text('Test: Receive Job'),
                ),
              ),
              const Spacer(),
              const Text(
                'Privacy: tracking works only when you are Online.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
