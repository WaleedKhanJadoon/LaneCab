import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../calling/data/call_service.dart';
import '../../../core/location/location_tracker.dart';
import '../../../app_controller.dart';
import '../../bookings/domain/booking.dart';

class MapScreen extends StatefulWidget {
  final Booking? activeBooking;

  const MapScreen({super.key, this.activeBooking});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;
  late LocationTracker locationTracker;
  late AppController appController;
  StreamSubscription? positionSubscription;

  final Set<Marker> markers = {};
  final Set<Polyline> polylines = {};
  LatLng? driverPosition;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    locationTracker = context.read<LocationTracker>();
    appController = context.read<AppController>();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    // Get initial position
    final position = await locationTracker.current();
    if (position != null) {
      setState(() {
        driverPosition = LatLng(position.latitude, position.longitude);
      });
      _addDriverMarker(driverPosition!);
      if (_isMapReady) _centerMap(driverPosition!);
    }

    // Listen to position updates
    positionSubscription = locationTracker.startBackgroundLikeTracking().listen(
      (position) {
        final newPosition = LatLng(position.latitude, position.longitude);
        setState(() {
          driverPosition = newPosition;
        });
        _updateDriverMarker(newPosition);

        // If there's an active booking, draw route
        if (widget.activeBooking != null && driverPosition != null) {
          _updateRoute();
        }
      },
      onError: (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location error: $e'),
              backgroundColor: Colors.red.shade400,
            ),
          );
        }
      },
    );

    // Add booking markers if active
    if (widget.activeBooking != null) {
      _addBookingMarkers();
    }
  }

  void _addDriverMarker(LatLng position) {
    setState(() {
      markers.removeWhere((m) => m.markerId.value == 'driver');
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: position,
          infoWindow: const InfoWindow(title: 'You (Biker)'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    });
  }

  void _updateDriverMarker(LatLng position) {
    setState(() {
      markers.removeWhere((m) => m.markerId.value == 'driver');
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: position,
          infoWindow: const InfoWindow(title: 'You (Biker)'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    });
  }

  void _addBookingMarkers() {
    if (widget.activeBooking == null) return;

    final booking = widget.activeBooking!;

    // Pickup markers
    for (final pickup in booking.pickups) {
      markers.add(
        Marker(
          markerId: MarkerId('pickup-${pickup.label}'),
          position: LatLng(pickup.lat, pickup.lng),
          infoWindow: InfoWindow(
            title: 'Pickup: ${pickup.label}',
          ),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }

    // Dropoff markers
    for (final dropoff in booking.dropoffs) {
      markers.add(
        Marker(
          markerId: MarkerId('dropoff-${dropoff.label}'),
          position: LatLng(dropoff.lat, dropoff.lng),
          infoWindow: InfoWindow(
            title: 'Dropoff: ${dropoff.label}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }
  }

  void _updateRoute() {
    if (widget.activeBooking == null || driverPosition == null) return;

    final booking = widget.activeBooking!;
    LatLng? routeEnd;

    // Route to first pickup if not yet picked up
    if ((booking.status == BookingStatus.accepted ||
            booking.status == BookingStatus.onTheWay ||
            booking.status == BookingStatus.arrived) &&
        booking.pickups.isNotEmpty) {
      final firstPickup = booking.pickups.first;
      routeEnd = LatLng(firstPickup.lat, firstPickup.lng);
    }
    // Route to first dropoff if picked up
    else if (booking.status == BookingStatus.pickedUp ||
        booking.status == BookingStatus.onTrip) {
      if (booking.dropoffs.isNotEmpty) {
        final firstDropoff = booking.dropoffs.first;
        routeEnd = LatLng(firstDropoff.lat, firstDropoff.lng);
      }
    }

    if (routeEnd != null && driverPosition != null) {
      setState(() {
        polylines.clear();
        polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: [driverPosition!, routeEnd!],
            color: Colors.greenAccent,
            width: 5,
            geodesic: true,
          ),
        );
      });
    }
  }

  void _centerMap(LatLng position) {
    mapController.animateCamera(
      CameraUpdate.newLatLng(position),
    );
  }

  void _fitAllMarkers() {
    if (markers.isEmpty) return;

    double minLat = markers.first.position.latitude;
    double maxLat = markers.first.position.latitude;
    double minLng = markers.first.position.longitude;
    double maxLng = markers.first.position.longitude;

    for (final marker in markers) {
      minLat =
          minLat > marker.position.latitude ? marker.position.latitude : minLat;
      maxLat =
          maxLat < marker.position.latitude ? marker.position.latitude : maxLat;
      minLng = minLng > marker.position.longitude
          ? marker.position.longitude
          : minLng;
      maxLng = maxLng < marker.position.longitude
          ? marker.position.longitude
          : maxLng;
    }

    mapController.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        100,
      ),
    );
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppController>().session;
    final dispatcher = context
        .read<CallService>()
        .getDispatcherContact(companyCode: session?.companyCode);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF2196F3),
                const Color(0xFF1976D2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Live Map',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text(
              widget.activeBooking != null
                  ? 'Active Ride • ${widget.activeBooking!.id}'
                  : 'Your Location',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          if (driverPosition != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.my_location, color: Colors.white),
                onPressed: () => _centerMap(driverPosition!),
                tooltip: 'Center on my location',
              ),
            ),
          if (markers.length > 1)
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.fit_screen, color: Colors.white),
                onPressed: _fitAllMarkers,
                tooltip: 'Fit all markers',
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              mapController = controller;
              _isMapReady = true;
              if (driverPosition != null) {
                _centerMap(driverPosition!);
              }
            },
            initialCameraPosition: CameraPosition(
              target: driverPosition ?? const LatLng(37.7749, -122.4194),
              zoom: 15,
            ),
            markers: markers,
            polylines: polylines,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
          ),
          // Route Info Card
          if (widget.activeBooking != null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, size: 18, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.activeBooking!.passengerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            context
                                .watch<AppController>()
                                .formatCurrency(widget.activeBooking!.fare),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        if (widget.activeBooking!.status != BookingStatus.completed &&
                            widget.activeBooking!.status != BookingStatus.rejected)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: () async {
                              final lat = widget.activeBooking!.pickups.first.lat;
                              final lng = widget.activeBooking!.pickups.first.lng;
                              final url = Uri.parse('google.navigation:q=$lat,$lng');
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url);
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Could not launch Google Maps')),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.navigation, size: 16),
                            label: const Text('Navigate'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: Colors.green),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.activeBooking!.pickups.first.label,
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.flag_circle,
                            size: 14, color: Colors.red),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.activeBooking!.dropoffs.last.label,
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (widget.activeBooking != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 18,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await context.read<CallService>().placeCall(
                                contactName:
                                    widget.activeBooking!.passengerName,
                                phoneNumber:
                                    widget.activeBooking!.passengerPhone,
                              );
                        },
                        icon: const Icon(Icons.call),
                        label: const Text('Passenger'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await context.read<CallService>().placeCall(
                                contactName: dispatcher.name,
                                phoneNumber: dispatcher.phoneNumber,
                              );
                        },
                        icon: const Icon(Icons.support_agent),
                        label: const Text('Dispatcher'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
