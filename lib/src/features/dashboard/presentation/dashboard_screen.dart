import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;

import '../../../app_controller.dart';
import '../../bookings/domain/booking.dart';
import '../../calling/data/call_service.dart';
import '../../safety/data/panic_alert_service.dart';
import '../../communication/presentation/chat_screen.dart';
import '../../communication/presentation/voip_call_screen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  static String _buildStamp = 'Build 2026-04-20.2';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _pulseController = AnimationController(vsync: this, duration: Duration(seconds: 1))..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final status = await Permission.notification.status;
    if (status.isDenied || status.isPermanentlyDenied) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Notifications Required', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
          content: Text('LaneCab Pro needs notification permissions to alert you of new job offers immediately.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Skip')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Color(0xFF006B54)),
              onPressed: () {
                Navigator.pop(ctx);
                openAppSettings();
              },
              child: Text('Open Settings'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final session = app.session!;
    final callService = context.read<CallService>();
    final dispatcher = callService.getDispatcherContact(companyCode: session.companyCode);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Color(0xFF006B54)),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LaneCab Driver', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color)),
            Text(session.driverId, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Theme.of(context).textTheme.bodySmall?.color)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<AppController>().logout(),
            icon: Icon(Icons.logout, color: Theme.of(context).textTheme.bodySmall?.color),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.all(14),
              children: [
                _buildProfileStatusCard(app),
                SizedBox(height: 12),
                
                // Last Active Indicator (Like WhatsApp/Insta)
                if (session.lastActiveAt != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Last active: ${session.lastActiveAt!.hour.toString().padLeft(2, '0')}:${session.lastActiveAt!.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ),

                if (app.activeJob != null) ...[
                  _buildActiveJobCard(context, app.activeJob!, app),
                  SizedBox(height: 20),
                ],

                Row(
                  children: [
                    Expanded(child: _metricCard(context, 'Daily Earnings', app.formatCurrency(app.dailyEarnings), Icons.trending_up, Color(0xFF006B54))),
                    SizedBox(width: 10),
                    Expanded(child: _metricCard(context, 'Weekly', app.formatCurrency(app.weeklyEarnings), Icons.calendar_today, Colors.blue)),
                    SizedBox(width: 10),
                    Expanded(child: _metricCard(context, 'Trips', app.completedCount.toString(), Icons.local_taxi, Colors.orange)),
                  ],
                ),
                SizedBox(height: 20),
                _dispatchCallBar(context, app, dispatcherName: dispatcher.name, dispatcherPhone: dispatcher.phoneNumber),
                SizedBox(height: 20),
                // Promo Banner Removed per request
                _buildEmergencyButton(context, app),
                SizedBox(height: 120), // Padding for scroll
              ],
            ),
            
            if (app.pendingOffers.isNotEmpty)
              _buildIncomingOffersScrollableOverlay(context, app),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStatusCard(AppController app) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Driver Rating', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('4.8 ★', style: TextStyle(color: Color(0xFF006B54), fontSize: 28, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text('Offline', style: TextStyle(color: app.onDuty ? Colors.black38 : Colors.red, fontSize: 12, fontWeight: FontWeight.w700)),
                        SizedBox(width: 8),
                        Switch(
                          value: app.onDuty,
                          onChanged: app.dutyUpdating
                              ? null
                              : (value) async {
                                  final message = await context.read<AppController>().setOnDuty(value);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message ?? (value ? 'You are now online' : 'You are now offline'))));
                                },
                          activeColor: Color(0xFF006B54),
                        ),
                        SizedBox(width: 8),
                        Text('Online', style: TextStyle(color: app.onDuty ? Color(0xFF006B54) : Colors.black38, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    if (app.dutyUpdating)
                      Text('Updating status...', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 11)),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
              child: Text(
                app.position == null ? 'GPS: Acquiring location...' : 'GPS: ${app.position!.latitude.toStringAsFixed(4)}, ${app.position!.longitude.toStringAsFixed(4)}',
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveJobCard(BuildContext context, Booking job, AppController app) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Color(0xFF006B54)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Color(0xFF006B54).withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFF006B54),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) => Text('ACTIVE JOB', style: TextStyle(color: Colors.white.withOpacity(_pulseAnimation.value), fontWeight: FontWeight.bold, letterSpacing: 1.2, shadows: [Shadow(color: Colors.greenAccent, blurRadius: 10 * _pulseAnimation.value)])),
                ),
                Text(app.formatCurrency(job.fare), style: TextStyle(color: Theme.of(context).cardColor, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ),
          SizedBox(
            height: 180,
            child: app.position == null
                ? Center(child: CircularProgressIndicator())
                : GoogleMap(
                    initialCameraPosition: CameraPosition(target: LatLng(app.position!.latitude, app.position!.longitude), zoom: 14),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    markers: {
                      if (job.dropoffs.isNotEmpty)
                        Marker(markerId: MarkerId('dest'), position: LatLng(job.dropoffs.first.lat, job.dropoffs.first.lng)),
                    },
                    polylines: {
                      if (job.dropoffs.isNotEmpty)
                        Polyline(polylineId: PolylineId('route'), color: Colors.blueAccent, width: 5, points: [LatLng(app.position!.latitude, app.position!.longitude), LatLng(job.dropoffs.first.lat, job.dropoffs.first.lng)]),
                    },
                  ),
          ),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(job.passengerName, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16, fontWeight: FontWeight.bold)),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(4)),
                      child: Text(job.carCategory, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 10)),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Color(0xFF006B54)),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(booking: job))),
                        icon: Icon(Icons.chat_bubble_outline, size: 16),
                        label: Text('Message'),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: Color(0xFF006B54)),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VoipCallScreen(booking: job))),
                        icon: Icon(Icons.wifi_calling_3, size: 16),
                        label: Text('Wifi Call'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Color(0xFF006B54), padding: EdgeInsets.symmetric(vertical: 16)),
                    onPressed: () async {
                      if (job.status == BookingStatus.onTrip) {
                        _showRatingDialog(context, app, job.id);
                        return;
                      }

                      BookingStatus nextStatus = BookingStatus.completed;
                      if (job.status == BookingStatus.onTheWay) nextStatus = BookingStatus.arrived;
                      else if (job.status == BookingStatus.arrived) nextStatus = BookingStatus.pickedUp;
                      else if (job.status == BookingStatus.pickedUp) nextStatus = BookingStatus.onTrip;

                      final msg = await app.updateStatus(job.id, nextStatus);
                      if (msg != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    },
                    child: Text(_getActionText(job.status), style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context, AppController app, String bookingId) {
    double rating = 5.0;
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Trip Completed', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006B54))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How was the customer?', style: TextStyle(color: Colors.grey.shade600)),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  onPressed: () => setState(() => rating = index + 1.0),
                  icon: Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                )),
              ),
              SizedBox(height: 16),
              TextField(
                controller: feedbackController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a comment (optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF006B54)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Color(0xFF006B54)),
              onPressed: () async {
                await app.completeBooking(
                  bookingId: bookingId,
                  rating: rating,
                  feedback: feedbackController.text,
                );
                if (context.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Job successfully completed and verified!')),
                  );
                }
              },
              child: Text('Submit & Finish'),
            ),
          ],
        ),
      ),
    );
  }

  String _getActionText(BookingStatus status) {
    switch (status) {
      case BookingStatus.onTheWay: return 'I have Arrived';
      case BookingStatus.arrived: return 'Passenger Picked Up';
      case BookingStatus.pickedUp: return 'Start Trip';
      case BookingStatus.onTrip: return 'Complete Trip';
      default: return 'Action';
    }
  }

  Widget _metricCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
            SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color)),
          ],
        ),
      ),
    );
  }

  Widget _dispatchCallBar(BuildContext context, AppController app, {required String dispatcherName, required String dispatcherPhone}) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dispatcher Calls', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 8),
          Text('Call dispatch directly, or log an incoming dispatcher call to your driver line.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 13)),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: app.onDuty ? Color(0xFF006B54) : Colors.grey, padding: EdgeInsets.symmetric(vertical: 12)),
                  onPressed: app.onDuty ? () => context.read<CallService>().placeCall(contactName: dispatcherName, phoneNumber: dispatcherPhone) : () => _showOfflineSnack(context),
                  icon: Icon(Icons.support_agent, size: 18),
                  label: Text('Call Dispatcher', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: app.onDuty ? Color(0xFF006B54) : Colors.grey, padding: EdgeInsets.symmetric(vertical: 12)),
                  onPressed: app.onDuty ? () {
                    context.read<CallService>().logIncomingDispatcherCall(phoneNumber: dispatcherPhone);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Incoming call logged.')));
                  } : () => _showOfflineSnack(context),
                  icon: Icon(Icons.call_received, size: 18),
                  label: Text('Dispatcher Called', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showOfflineSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('You must be online to use this feature.')));
  }

  // Promo banner removed per request

  Widget _buildEmergencyButton(BuildContext context, AppController app) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final countryCode = app.session?.countryCode;
            final hotline = PanicAlertService().hotlineForCountry(countryCode);
            final pos = app.position;

            showDialog(
              context: context,
              builder: (ctx) => Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Panic Alert Active',
                        style: TextStyle(
                          color: Color(0xFFFF5252),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Security forces and your dispatcher will be notified of your exact coordinates.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.location_searching_rounded, color: Colors.red, size: 24),
                            const SizedBox(height: 8),
                            Text(
                              pos != null
                                  ? '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}'
                                  : 'Acquiring GPS...',
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (pos != null) {
                            PanicAlertService().sendLocationViaSms(
                              dispatcherPhone: app.companyConfig?.dispatcherPhone ?? "+447000000000",
                              driverName: app.session?.driverId ?? "Driver",
                              latitude: pos.latitude,
                              longitude: pos.longitude,
                            );
                          }
                        },
                        icon: const Icon(Icons.share_location_rounded, color: Colors.white, size: 18),
                        label: const Text('SHARE LOCATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade800,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (countryCode == 'PK') ...[
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            launchUrl(Uri.parse('tel:15'));
                          },
                          icon: const Icon(Icons.local_police_rounded, color: Colors.white, size: 18),
                          label: const Text('CALL POLICE (15)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            launchUrl(Uri.parse('tel:1122'));
                          },
                          icon: const Icon(Icons.medical_information_rounded, color: Colors.white, size: 18),
                          label: const Text('CALL RESCUE (1122)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ] else
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            PanicAlertService().callEmergency(countryCode: countryCode);
                          },
                          icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 18),
                          label: Text('CALL ${hotline.number}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text(
                          'DISMISS',
                          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.gpp_maybe_rounded, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Text(
                  'PANIC / EMERGENCY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Vertically Scrollable, non-overflowing compact popup
  Widget _buildIncomingOffersScrollableOverlay(BuildContext context, AppController app) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: EdgeInsets.only(bottom: 20, left: 16, right: 16),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: Offset(0, 10))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF006B54),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) => Icon(Icons.local_taxi, color: Colors.greenAccent.withOpacity(_pulseAnimation.value)),
                  ),
                  SizedBox(width: 8),
                  Text('New Job Offers', style: TextStyle(color: Theme.of(context).cardColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  Spacer(),
                  Text('${app.pendingOffers.length} Pending', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.all(12),
                itemCount: app.pendingOffers.length,
                separatorBuilder: (_, __) => Divider(height: 24),
                itemBuilder: (context, index) {
                  final offer = app.pendingOffers[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(app.formatCurrency(offer.fare), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF006B54))),
                          Text(offer.carCategory, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.my_location, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Expanded(child: Text(offer.pickups.isNotEmpty ? offer.pickups.first.label : 'N/A', style: TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: Colors.red),
                          SizedBox(width: 4),
                          Expanded(child: Text(offer.dropoffs.isNotEmpty ? offer.dropoffs.first.label : 'N/A', style: TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, padding: EdgeInsets.symmetric(vertical: 8)),
                              onPressed: () => app.rejectPendingBooking(offer.id),
                              child: Text('Reject', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: Color(0xFF006B54), padding: EdgeInsets.symmetric(vertical: 8)),
                              onPressed: () async {
                                final msg = await app.acceptPendingBooking(offer.id);
                                if (msg != null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                                }
                              },
                              child: Text('Accept', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



