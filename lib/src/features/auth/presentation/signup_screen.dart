import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();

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
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF006B54)),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF8FAF9),
              const Color(0xFF006B54).withOpacity(0.04),
              const Color(0xFFF8FAF9),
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
                            const SizedBox(height: 10),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF006B54).withOpacity(0.08),
                                ),
                                child: const Icon(Icons.person_add_rounded, size: 48, color: Color(0xFF006B54)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Join LaneCab Pro",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Text(
                              "Submit your application to the dispatcher",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black45,
                              ),
                            ),
                            const SizedBox(height: 32),

                            _input(_name, 'Full Name', icon: Icons.person_outline),
                            const SizedBox(height: 12),

                            _input(
                              _email, 
                              'Email Address', 
                              icon: Icons.email_outlined,
                              isEmail: true,
                            ),
                            const SizedBox(height: 12),

                            _countryPickerTile(context),
                            const SizedBox(height: 12),

                            _input(
                              _mobile,
                              'Mobile Number',
                              prefix: _countryCode.isEmpty ? '+00 ' : '$_dialCode ',
                              isPhone: true,
                              icon: Icons.phone_android_outlined,
                            ),

                            const SizedBox(height: 32),

                            ElevatedButton(
                              onPressed: _submitRequest,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: const Color(0xFF006B54),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'SUBMIT REGISTRATION',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            const Text(
                              "After approval, you will receive your unique Driver ID and Company Code via email.",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, color: Colors.black38, height: 1.4),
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
      {bool isEmail = false, bool isPhone = false, String? prefix, IconData? icon}) {
    return TextFormField(
      controller: c,
      keyboardType: isEmail ? TextInputType.emailAddress : (isPhone ? TextInputType.phone : TextInputType.text),
      style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14),
      decoration: InputDecoration(
        prefixText: prefix,
        prefixIcon: icon != null ? Icon(icon, size: 18, color: const Color(0xFF006B54).withOpacity(0.6)) : null,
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
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (isEmail) {
          final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
          if (!emailRegExp.hasMatch(v)) return 'Enter a valid email';
        }
        return null;
      },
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

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_countryCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a country')));
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFF006B54))),
    );

    // Simulate network delay for dispatcher request
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    Navigator.pop(context); // Pop loading

    // Show Success Dialog
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle_outline, color: Color(0xFF006B54), size: 60),
            SizedBox(height: 16),
            Text("Request Sent", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "Hello ${_name.text.split(' ').first}, your application has been sent to our Dispatcher Console. \n\nWe will verify your documents and send your Driver ID & Company Code to ${_email.text} once approved.",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to login
            },
            child: const Text("BACK TO LOGIN", style: TextStyle(color: Color(0xFF006B54), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
