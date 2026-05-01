import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/google_maps_config.dart';
import '../core/models/job.dart';
import 'map_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final Job job;

  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  // 0 = accepted, 1 = arrived, 2 = picked up, 3 = completed
  int step = 0;
  Position? _currentPosition;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _loadCurrentPosition();
  }

  Future<void> _loadCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _locationError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = 'Location error: $e';
      });
    }
  }

  double _distanceFrom(double latitude, double longitude) {
    if (_currentPosition == null) return double.infinity;
    return Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      latitude,
      longitude,
    );
  }

  bool get _isAtPickup {
    return _distanceFrom(
            widget.job.pickupLatitude, widget.job.pickupLongitude) <=
        100;
  }

  bool get _isAtDropoff {
    return _distanceFrom(
            widget.job.dropoffLatitude, widget.job.dropoffLongitude) <=
        100;
  }

  Future<void> _openGoogleMaps(String address) async {
    final encoded = Uri.encodeComponent(address);

    final mapUrl = StringBuffer('https://www.google.com/maps/dir/?api=1');
    mapUrl.write('&destination=$encoded');
    mapUrl.write('&travelmode=driving');

    if (googleMapsApiKey.isNotEmpty &&
        googleMapsApiKey != 'YOUR_GOOGLE_MAPS_API_KEY_HERE') {
      mapUrl.write('&key=$googleMapsApiKey');
    }

    final uri = Uri.parse(mapUrl.toString());

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps')),
      );
    }
  }

  void _openMapView({required String? address}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapScreen(
          pickupAddress: (step < 2) ? address : null,
          dropoffAddress: (step >= 2) ? address : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    String statusText;

    if (step == 0) {
      statusText = 'Accepted - go to pickup';
    } else if (step == 1) {
      statusText = 'Arrived - waiting for passenger';
    } else if (step == 2) {
      statusText = 'Passenger onboard - go to dropoff';
    } else {
      statusText = 'Completed';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Job'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              statusText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 16),

            Text('Passenger: ${job.passengerName}'),
            const SizedBox(height: 8),

            Text('Pickup: ${job.pickupAddress}'),
            const SizedBox(height: 8),

            Text('Dropoff: ${job.dropoffAddress}'),
            const SizedBox(height: 8),

            Text('Notes: ${job.notes}'),
            const SizedBox(height: 10),
            if (_currentPosition != null) ...[
              Text(
                  'Distance to pickup: ${_distanceFrom(job.pickupLatitude, job.pickupLongitude).toStringAsFixed(1)} m'),
              Text(
                  'Distance to dropoff: ${_distanceFrom(job.dropoffLatitude, job.dropoffLongitude).toStringAsFixed(1)} m'),
              const SizedBox(height: 10),
            ],
            if (_locationError != null) ...[
              Text(_locationError!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 10),
            ],
            const Spacer(),

            /// STEP 0
            if (step == 0) ...[
              ElevatedButton(
                onPressed: () => _openGoogleMaps(job.pickupAddress),
                child: const Text('Navigate to Pickup'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _openMapView(address: job.pickupAddress),
                child: const Text('View on Map'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isAtPickup ? () => setState(() => step = 1) : null,
                child: const Text('Arrived'),
              ),
            ]

            /// STEP 1
            else if (step == 1) ...[
              ElevatedButton(
                onPressed: () => setState(() => step = 2),
                child: const Text('Picked Up'),
              ),
            ]

            /// STEP 2
            else if (step == 2) ...[
              ElevatedButton(
                onPressed: () => _openGoogleMaps(job.dropoffAddress),
                child: const Text('Navigate to Dropoff'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _openMapView(address: job.dropoffAddress),
                child: const Text('View on Map'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isAtDropoff ? () => setState(() => step = 3) : null,
                child: const Text('Complete Job'),
              ),
            ]

            /// STEP 3
            else ...[
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Home'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
