import 'package:flutter/material.dart';
import 'phone_screen.dart';

// âœ… Add these
import '../core/app_session.dart';
import '../core/company_config_fake.dart';

class CompanyCodeScreen extends StatefulWidget {
  const CompanyCodeScreen({super.key});

  @override
  State<CompanyCodeScreen> createState() => _CompanyCodeScreenState();
}

class _CompanyCodeScreenState extends State<CompanyCodeScreen> {
  final _companyCode = TextEditingController();

  @override
  void dispose() {
    _companyCode.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final code = _companyCode.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter company code')),
      );
      return;
    }

    try {
      // âœ… 1) Load config (fake for now)
      final config = await CompanyConfigFakeApi.fetch(code);

      // âœ… 2) Store config globally
      appSession.setCompanyConfig(config);

      // âœ… 3) Navigate next (same as your existing code)
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PhoneScreen(companyCode: code),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading company: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),
              const Text(
                'LaneCab Driver',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your Company Code to continue',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _companyCode,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Company Code',
                  hintText: 'e.g. CAB001',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _continue,
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'Privacy: tracking works only when you are Online.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

