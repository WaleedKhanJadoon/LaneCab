import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'driver_home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String companyCode;
  final String phone;
  final String countryCode;
  final String verificationId;

  const OtpScreen({
    super.key,
    required this.companyCode,
    required this.phone,
    required this.countryCode,
    required this.verificationId,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
      List.generate(6, (_) => FocusNode());

  bool _verifying = false;

  int _secondsLeft = 60;
  Timer? _timer;

  late AnimationController _animController;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _startTimer();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fade = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();

    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();

    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;

      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String _otp() => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
    return KeyEventResult.ignored;
  }

  Future<void> _verify() async {
    final code = _otp();

    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter 6-digit OTP')),
      );
      return;
    }

    setState(() => _verifying = true);

    // 🔥 DEMO OTP ALWAYS WORK
    if (code == "123456") {
      await Future.delayed(const Duration(milliseconds: 200));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
        (route) => false,
      );
      return;
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: code,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP')),
      );
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Widget _otpBox(int i) {
    return Container(
      width: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyanAccent),
        boxShadow: const [
          BoxShadow(
            color: Colors.cyanAccent,
            blurRadius: 10,
          )
        ],
      ),
      child: TextField(
        controller: _controllers[i],
        focusNode: _focusNodes[i],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          color: Colors.cyanAccent,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
        ),
        onChanged: (v) => _onChanged(i, v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _secondsLeft == 0;

    return Scaffold(
      body: FadeTransition(
        opacity: _fade,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
                Color(0xFFE0E0E0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  const Text(
                    "OTP Verification",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: Colors.cyanAccent,
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Code sent to ${widget.phone}',
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, _otpBox),
                  ),

                  const SizedBox(height: 40),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      elevation: 25,
                      shadowColor: Colors.cyanAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _verifying ? null : _verify,
                    child: _verifying
                        ? const CircularProgressIndicator()
                        : const Text(
                            "Verify",
                            style: TextStyle(
                              color: Colors.cyanAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    canResend
                        ? "Resend available"
                        : "Resend in 00:${_secondsLeft.toString().padLeft(2, '0')}",
                    style: const TextStyle(color: Colors.white70),
                  ),

                  TextButton(
                    onPressed: canResend ? _resend : null,
                    child: const Text("Resend OTP"),
                  ),

                  const Spacer(),

                  const Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      "Demo OTP: 123456",
                      style: TextStyle(color: Colors.white38),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _resend() {
    if (_secondsLeft != 0) return;

    FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: widget.phone,
      verificationCompleted: (_) {},
      verificationFailed: (_) {},
      codeSent: (id, _) {
        _startTimer();
      },
      codeAutoRetrievalTimeout: (_) {},
      timeout: const Duration(seconds: 60),
    );
  }
}
