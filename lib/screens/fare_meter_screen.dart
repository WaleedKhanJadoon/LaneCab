import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/company_config.dart';
import '../core/location_service.dart';
import 'map_screen.dart';

class FareMeterScreen extends StatefulWidget {
  final CompanyConfig config;

  const FareMeterScreen({super.key, required this.config});

  @override
  State<FareMeterScreen> createState() => _FareMeterScreenState();
}

class _FareMeterScreenState extends State<FareMeterScreen> {
  final Stopwatch _stopwatch = Stopwatch();
  StreamSubscription<Position>? _positionSubscription;

  bool _isRunning = false;
  bool _isPaused = false;

  double _totalDistanceMeters = 0.0;
  Position? _lastPosition;

  Timer? _timer;

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  double get _distanceKm => _totalDistanceMeters / 1000.0;
  double get _distanceMiles => _totalDistanceMeters / 1609.344;
  double get _elapsedMinutes => _stopwatch.elapsed.inSeconds / 60.0;

  double get _calculatedFare {
    if (!widget.config.fareMeterEnabled) return 0.0;
    final base = widget.config.fareMeterBaseFare;
    final distance = _distanceKm * widget.config.fareMeterPerKm;
    final time = _elapsedMinutes * widget.config.fareMeterPerMinute;
    final total = base + distance + time;
    return total < widget.config.fareMeterMinimum
        ? widget.config.fareMeterMinimum
        : total;
  }

  void _startMeter() async {
    final permission = await LocationService.ensurePermission();
    if (!permission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Need location permission to run fare meter'),
        ),
      );
      return;
    }

    _stopwatch.start();
    _isRunning = true;
    _isPaused = false;

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2,
      ),
    ).listen(_onPositionUpdate, onError: (error) {
      debugPrint('FareMeter location stream error: $error');
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });

    setState(() {});
  }

  void _onPositionUpdate(Position position) {
    if (!mounted || !_isRunning) return;

    if (_lastPosition != null) {
      final meters = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );
      _totalDistanceMeters += meters;
    }

    _lastPosition = position;
    setState(() {});
  }

  void _pauseMeter() {
    if (!_isRunning) return;
    _isPaused = true;
    _isRunning = false;
    _stopwatch.stop();
    _positionSubscription?.pause();
    setState(() {});
  }

  void _resumeMeter() {
    if (!_isPaused) return;
    _isRunning = true;
    _isPaused = false;
    _stopwatch.start();
    _positionSubscription?.resume();
    setState(() {});
  }

  void _stopMeter() {
    _isRunning = false;
    _isPaused = false;
    _stopwatch.stop();
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _timer?.cancel();
    setState(() {});
  }

  void _resetMeter() {
    _stopMeter();
    _totalDistanceMeters = 0;
    _lastPosition = null;
    _stopwatch.reset();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;

    if (!config.fareMeterEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fare Meter')),
        body: const Center(
          child: Text('Fare meter is not enabled for this company.'),
        ),
      );
    }

    final elapsed = _stopwatch.elapsed;
    final elapsedFormatted =
        '${elapsed.inHours.toString().padLeft(2, '0')}:${(elapsed.inMinutes % 60).toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Fare Meter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Company: ${config.companyCode}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text('Base fare: ${config.fareMeterBaseFare.toStringAsFixed(2)}'),
            Text('Per km: ${config.fareMeterPerKm.toStringAsFixed(2)}'),
            Text('Per min: ${config.fareMeterPerMinute.toStringAsFixed(2)}'),
            Text('Minimum fare: ${config.fareMeterMinimum.toStringAsFixed(2)}'),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Distance: ${_distanceKm.toStringAsFixed(3)} km / ${_distanceMiles.toStringAsFixed(3)} mi'),
                    const SizedBox(height: 8),
                    Text('Time: $elapsedFormatted'),
                    const SizedBox(height: 8),
                    Text('Fare: ${_calculatedFare.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MapScreen(),
                  ),
                );
              },
              child: const Text('View Trip Map'),
            ),
            const SizedBox(height: 12),
            if (!_isRunning && !_isPaused)
              ElevatedButton(
                  onPressed: _startMeter, child: const Text('Start Trip'))
            else if (_isRunning)
              ElevatedButton(
                  onPressed: _pauseMeter, child: const Text('Pause Trip'))
            else
              ElevatedButton(
                  onPressed: _resumeMeter, child: const Text('Resume Trip')),
            const SizedBox(height: 8),
            ElevatedButton(
                onPressed: _stopMeter, child: const Text('Stop Trip')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _resetMeter, child: const Text('Reset')),
            const Spacer(),
            const Text(
                'Hint: Keep your phone with app open while tracking trip.'),
          ],
        ),
      ),
    );
  }
}
