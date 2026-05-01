import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/auth_storage.dart';
import '../core/currency_formatter.dart';
import '../core/firestore_service.dart';
import '../core/location_service.dart';
import '../core/models/driver.dart';
import '../core/models/ride.dart';
import 'company_code_screen.dart';
import 'profile_screen.dart';
import 'earnings_screen.dart';
import 'available_rides_screen.dart';

class DriverHomeScreenPro extends StatefulWidget {
  const DriverHomeScreenPro({super.key});

  @override
  State<DriverHomeScreenPro> createState() => _DriverHomeScreenProState();
}

class _DriverHomeScreenProState extends State<DriverHomeScreenPro> {
  final FirestoreService _firestoreService = FirestoreService();

  bool _online = false;
  StreamSubscription<Position>? _positionSubscription;
  Driver? _driver;
  final List<Ride> _activeRides = [];
  String _countryCode = 'GB';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    await _loadCountryCode();
    await _loadCurrentLocation();
    await _loadDriverData();
    _startLiveTracking();
  }

  Future<void> _loadCountryCode() async {
    final cc = await AuthStorage.getCountryCode();
    if (!mounted) return;
    setState(() {
      _countryCode = CurrencyFormatter.normalizeCountryCode(cc);
    });
  }

  Future<void> _loadDriverData() async {
    try {
      final driverId = await AuthStorage.getDriverId();
      if (driverId != null) {
        final driver = await _firestoreService.getDriver(driverId);
        if (mounted) {
          setState(() {
            _driver = driver;
          });
        }
      }
    } catch (e) {
      // Log error: Error loading driver data
    }
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentPosition()
          .timeout(const Duration(seconds: 12), onTimeout: () {
        throw TimeoutException('Location request timed out');
      });

      if (!mounted || position == null) return;

      // Update Firestore with current location
      if (_driver != null) {
        await _firestoreService.updateDriverLocation(
          _driver!.id,
          position.latitude,
          position.longitude,
        );
      }
    } catch (e) {
      // Log error: Failed to get location
    }
  }

  void _startLiveTracking() {
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      if (mounted) {
        // Update location in Firestore
        _updateLocationInFirebase(position);
      }
    });
  }

  Future<void> _updateLocationInFirebase(Position position) async {
    try {
      final driverId = await AuthStorage.getDriverId();
      if (driverId != null) {
        await _firestoreService.updateDriverLocation(
          driverId,
          position.latitude,
          position.longitude,
        );
      }
    } catch (e) {
      // Log error: Error updating location
    }
  }

  Future<void> _toggleOnlineStatus() async {
    final newStatus = !_online;
    setState(() {
      _online = newStatus;
    });

    try {
      final driverId = await AuthStorage.getDriverId();
      if (driverId != null) {
        await _firestoreService.setDriverOnline(driverId, newStatus);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status updated locally. Sync will retry.'),
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    try {
      await AuthStorage.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CompanyCodeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header with online/offline toggle
          _buildHeaderCard(),
          const SizedBox(height: 16),
          // Stats cards
          _buildStatsCards(),
          const SizedBox(height: 16),
          // Quick actions
          _buildQuickActions(),
          const SizedBox(height: 16),
          // Active rides section
          _buildActiveRidesSection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LaneCab • ${_driver?.name ?? 'Driver'}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _online ? '🟢 Online' : '🔴 Offline',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white24,
                    backgroundImage: _driver?.profileImageUrl.isNotEmpty == true
                        ? NetworkImage(_driver!.profileImageUrl)
                        : null,
                    child: _driver?.profileImageUrl.isEmpty != false
                        ? const Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Online/Offline toggle
            Container(
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(30),
              ),
              child: MaterialButton(
                onPressed: _toggleOnlineStatus,
                minWidth: double.infinity,
                height: 50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _online
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _online ? 'Go Offline' : 'Go Online',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildStatCard(
            'Rating',
            _driver?.rating.toStringAsFixed(1) ?? '0.0',
            const Icon(Icons.star, color: Colors.amber, size: 28),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Trips',
            '${_driver?.totalTrips ?? 0}',
            const Icon(Icons.local_taxi, color: Colors.blue, size: 28),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Earnings',
            _money((_driver?.totalEarnings ?? 0).toDouble()),
            const Icon(Icons.payments, color: Colors.green, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Icon icon) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            icon,
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a1a1a),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildQuickActionButton(
            'Available Rides',
            Icons.list,
            Colors.blue,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AvailableRidesScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildQuickActionButton(
            'Earnings',
            Icons.analytics,
            Colors.green,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EarningsScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildQuickActionButton(
            'Support',
            Icons.headset_mic,
            Colors.orange,
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support feature coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1a1a1a),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveRidesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Active Rides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a1a),
            ),
          ),
          const SizedBox(height: 12),
          _activeRides.isEmpty
              ? Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: const [
                        Icon(Icons.local_taxi_outlined,
                            size: 48, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'No active rides',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _activeRides.length,
                  itemBuilder: (context, index) {
                    final ride = _activeRides[index];
                    return _buildRideCard(ride);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildRideCard(Ride ride) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ride.passengerName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      ride.passengerRating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, size: 18, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From: ${ride.pickupAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'To: ${ride.dropoffAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _money(ride.fare),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                '${ride.distance.toStringAsFixed(1)} km',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Home', Colors.blue),
          _buildNavItem(Icons.history, 'History', Colors.grey),
          _buildNavItem(Icons.person, 'Profile', Colors.grey),
          GestureDetector(
            onTap: _logout,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.logout, color: Colors.red),
                const SizedBox(height: 4),
                const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _money(double value) =>
      CurrencyFormatter.formatByCountry(value, countryCode: _countryCode);
}
