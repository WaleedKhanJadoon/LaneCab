import 'package:flutter/material.dart';
import 'dart:async';
import '../../bookings/domain/booking.dart';

class VoipCallScreen extends StatefulWidget {
  final Booking booking;
  const VoipCallScreen({super.key, required this.booking});

  @override
  State<VoipCallScreen> createState() => _VoipCallScreenState();
}

class _VoipCallScreenState extends State<VoipCallScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;
  bool _connected = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(_animController);

    // Simulate answer after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _connected = true;
      });
      _animController.stop();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
      });
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String get _duration {
    final m = (_seconds / 60).floor().toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              widget.booking.passengerName,
              style: const TextStyle(color: Colors.black87, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _connected ? _duration : 'Ringing...',
              style: const TextStyle(color: Color(0xFF006B54), fontSize: 18),
            ),
            const SizedBox(height: 40),
            ScaleTransition(
              scale: _connected ? const AlwaysStoppedAnimation(1.0) : _pulseAnimation,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF006B54), width: 2),
                  color: const Color(0xFF006B54).withValues(alpha: 0.1),
                ),
                child: const Icon(Icons.person, size: 80, color: Color(0xFF006B54)),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _callButton(Icons.mic_off, Colors.black54, () {}),
                _callButton(Icons.call_end, Colors.red, () => Navigator.pop(context), size: 36),
                _callButton(Icons.volume_up, Colors.black54, () {}),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _callButton(IconData icon, Color color, VoidCallback onTap, {double size = 28}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Icon(icon, color: color, size: size),
      ),
    );
  }
}
