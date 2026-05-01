import 'package:flutter/material.dart';
import '../core/auth_storage.dart';
import '../core/firestore_service.dart';
import '../core/models/driver.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  Driver? _driver;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDriver();
  }

  Future<void> _loadDriver() async {
    try {
      final driverId = await AuthStorage.getDriverId();
      if (driverId != null) {
        final driver = await _firestoreService.getDriver(driverId);
        setState(() {
          _driver = driver;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF667EEA),
        title: const Text('Profile'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _driver == null
              ? Center(
                  child: Text('Failed to load profile'),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Profile header
                      Container(
                        color: const Color(0xFF667EEA),
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white24,
                              backgroundImage:
                                  _driver!.profileImageUrl.isNotEmpty
                                      ? NetworkImage(_driver!.profileImageUrl)
                                      : null,
                              child: _driver!.profileImageUrl.isEmpty
                                  ? const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _driver!.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  _driver!.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    '${_driver!.reviewCount} reviews',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_driver!.totalTrips} trips completed',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Personal information
                      _buildSection(
                        'Personal Information',
                        [
                          _buildInfoRow('Name', _driver!.name),
                          _buildInfoRow('Phone', _driver!.phone),
                          _buildInfoRow('Email', _driver!.email),
                          _buildInfoRow(
                            'Member Since',
                            _driver!.createdAt.toString().split(' ')[0],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Vehicle information
                      _buildSection(
                        'Vehicle Information',
                        [
                          _buildInfoRow('Model', _driver!.vehicleModel),
                          _buildInfoRow('Number', _driver!.vehicleNumber),
                          _buildInfoRow('Color', _driver!.vehicleColor),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Bank information
                      _buildSection(
                        'Bank Information',
                        [
                          _buildInfoRow('Bank Name', _driver!.bankName),
                          _buildInfoRow(
                              'Account Name', _driver!.bankAccountName),
                          _buildInfoRow(
                            'Account Number',
                            _driver!.bankAccountNumber.replaceRange(
                              0,
                              _driver!.bankAccountNumber.length - 4,
                              '*' * (_driver!.bankAccountNumber.length - 4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a1a),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1a1a1a),
            ),
          ),
        ],
      ),
    );
  }
}
