import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';
import 'signup_screen.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  final _companyCode = TextEditingController();
  final _driverId = TextEditingController();
  final _password = TextEditingController();

  bool _rememberMe = true;

  String _countryName = '';
  String _countryFlag = '';
  String _countryCode = '';
  String _dialCode = '+00';

  late AnimationController _animController;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));

    _fade = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _animController.forward();
  }

  @override
  void dispose() {
    _mobile.dispose();
    _companyCode.dispose();
    _driverId.dispose();
    _password.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF8FAF9), // Lightest
              const Color(0xFF006B54).withOpacity(0.04), // Subtle Emerald tint
              const Color(0xFFF8FAF9), // Lightest again
            ],
          ),
        ),
        child: FadeTransition(
        opacity: _fade,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),
                          // Logo Icon (Smaller & Muted)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF006B54).withOpacity(0.08),
                              ),
                              child: const Icon(Icons.local_taxi_rounded, size: 48, color: Color(0xFF006B54)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "LaneCab Pro",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Text(
                            "Driver Authentication Console",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                          ),

                          const SizedBox(height: 32),

                          _countryPickerTile(context),
                          const SizedBox(height: 12),

                          _input(
                            _mobile,
                            'Mobile Number',
                            prefix: _countryCode.isEmpty ? '+00 ' : '$_dialCode ',
                            isPhone: true,
                          ),

                          const SizedBox(height: 12),

                          _input(_companyCode, 'Company Code'),

                          const SizedBox(height: 12),

                          _input(_driverId, 'Driver ID'),

                          const SizedBox(height: 12),

                          _input(_password, 'Password', obscure: true),

                          Row(
                            children: [
                              SizedBox(
                                height: 24,
                                width: 24,
                                child: Checkbox(
                                  value: _rememberMe,
                                  activeColor: const Color(0xFF006B54),
                                  onChanged: (v) => setState(() => _rememberMe = v ?? true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Keep me logged in',
                                style: TextStyle(color: Colors.black54, fontSize: 13),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: _forgotPassword,
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: const Text(
                                  'Help?',
                                  style: TextStyle(color: Color(0xFF006B54), fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: const Color(0xFF006B54),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'AUTHORIZE ACCESS',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account? ",
                                style: TextStyle(color: Colors.black45, fontSize: 13),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const SignupScreen()),
                                  );
                                },
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: const Text(
                                  "Sign Up",
                                  style: TextStyle(color: Color(0xFF006B54), fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

  Widget _input(TextEditingController c, String label,
      {bool obscure = false, String? prefix, bool isPhone = false}) {
    return TextFormField(
      controller: c,
      obscureText: obscure,
      keyboardType:
          isPhone ? TextInputType.phone : TextInputType.text,
      style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14),
      decoration: InputDecoration(
        prefixText: prefix,
        prefixStyle: const TextStyle(
          color: Color(0xFF006B54),
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black38, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF006B54), width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 0.5),
        ),
      ),
      validator: (v) =>
          v == null || v.isEmpty ? 'Required' : null,
    );
  }

  Widget _countryPickerTile(BuildContext context) {
    return InkWell(
      onTap: () {
        showCountryPicker(
          context: context,
          showPhoneCode: true,
          countryListTheme: CountryListThemeData(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            backgroundColor: Colors.white,
            textStyle: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14),
            searchTextStyle: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14),
            inputDecoration: InputDecoration(
              hintText: 'Search Country',
              hintStyle: const TextStyle(color: Colors.black26, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF006B54), size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
            ),
          ),
          onSelect: (country) {
            setState(() {
              _countryName = country.name;
              _countryFlag = country.flagEmoji;
              _countryCode = country.countryCode;
              _dialCode = '+${country.phoneCode}';
            });
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Operating Country',
                    style: TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _countryName.isEmpty
                        ? 'Select Country'
                        : '$_countryFlag $_countryName ($_dialCode)',
                    style: const TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black26, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_countryCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a country')),
      );
      return;
    }

    final controller = context.read<AppController>();

    await controller.login(
      mobile: '$_dialCode${_mobile.text.trim()}',
      companyCode: _companyCode.text.trim().toUpperCase(),
      driverId: _driverId.text.trim().toUpperCase(),
      countryCode: _countryCode,
      rememberMe: _rememberMe,
    );

    final otp = controller.sendOtp();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Demo OTP: $otp')),
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OtpScreen()),
    );
  }

  void _forgotPassword() {
    final controller = context.read<AppController>();
    final otp = controller.sendOtp();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reset OTP: $otp')),
    );
  }
}
