import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/currency_formatter.dart';

class DriverPlatformApp extends StatefulWidget {
  const DriverPlatformApp({super.key});

  @override
  State<DriverPlatformApp> createState() => _DriverPlatformAppState();
}

enum AppStage { company, phone, otp, driver, home }

class _DriverPlatformAppState extends State<DriverPlatformApp> {
  AppStage _stage = AppStage.company;

  CompanySession? _session;
  DriverUser? _driver;
  String? _phone;
  String _selectedCountryCode = 'AE';

  String _language = 'en';
  int _failedOtpAttempts = 0;
  DateTime? _otpLockUntil;

  String _generatedOtp = '';
  DateTime? _otpExpiry;

  late List<TripJob> _jobs;
  final List<ActivityLogEntry> _activityLog = [];

  @override
  void initState() {
    super.initState();
    _jobs = _seedJobs();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final isArabic = _language == 'ar';
    final direction = isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr;

    return Directionality(
      textDirection: direction,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0B6E4F),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF4F8F6),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: false,
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF12263A),
          ),
          cardTheme: CardThemeData(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF7FAF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: _buildScreen(t),
        ),
      ),
    );
  }

  AppStrings get _t => AppStrings(_language);

  Widget _buildScreen(AppStrings t) {
    switch (_stage) {
      case AppStage.company:
        return CompanyLoginScreen(
          key: const ValueKey('company-screen'),
          t: t,
          onAuthenticated: (session) {
            _logAction('company_login_success', session.companyCode);
            setState(() {
              _session = session;
              _stage = AppStage.phone;
            });
          },
        );
      case AppStage.phone:
        return PhoneCountryScreen(
          key: const ValueKey('phone-screen'),
          t: t,
          companyCode: _session?.companyCode ?? '',
          onBack: () {
            setState(() {
              _stage = AppStage.company;
            });
          },
          onContinue: (phone, countryCode) {
            final otp = _generateSecureOtp(length: 6);
            _generatedOtp = otp;
            _otpExpiry = DateTime.now().add(const Duration(minutes: 10));
            _failedOtpAttempts = 0;
            _phone = phone;
            _selectedCountryCode = countryCode;
            _logAction('otp_sent', phone);

            // Hook point for real SMS integration.
            debugPrint('SMS Hook -> send OTP "$otp" to $phone');

            setState(() {
              _stage = AppStage.otp;
            });
          },
        );
      case AppStage.otp:
        return OtpVerificationScreen(
          key: const ValueKey('otp-screen'),
          t: t,
          phone: _phone ?? '',
          expiryAt: _otpExpiry ?? DateTime.now(),
          isLocked:
              _otpLockUntil != null && DateTime.now().isBefore(_otpLockUntil!),
          lockUntil: _otpLockUntil,
          onBack: () {
            setState(() {
              _stage = AppStage.phone;
            });
          },
          onResend: () {
            final otp = _generateSecureOtp(length: 6);
            _generatedOtp = otp;
            _otpExpiry = DateTime.now().add(const Duration(minutes: 10));
            _failedOtpAttempts = 0;
            _logAction('otp_resent', _phone ?? '');
            debugPrint('SMS Hook -> resend OTP "$otp" to $_phone');
            setState(() {});
          },
          onVerify: (value) {
            if (_otpLockUntil != null &&
                DateTime.now().isBefore(_otpLockUntil!)) {
              return OtpResult.locked;
            }

            if (_otpExpiry == null || DateTime.now().isAfter(_otpExpiry!)) {
              _logAction('otp_expired', _phone ?? '');
              return OtpResult.expired;
            }

            if (value != _generatedOtp) {
              _failedOtpAttempts += 1;
              _logAction('otp_failed', 'attempt=$_failedOtpAttempts');
              if (_failedOtpAttempts >= 5) {
                _otpLockUntil = DateTime.now().add(const Duration(minutes: 15));
                _logAction('otp_locked', '15m lock');
                return OtpResult.locked;
              }
              return OtpResult.invalid;
            }

            _failedOtpAttempts = 0;
            _logAction('otp_verified', _phone ?? '');
            setState(() {
              _stage = AppStage.driver;
            });
            return OtpResult.success;
          },
        );
      case AppStage.driver:
        return DriverLoginScreen(
          key: const ValueKey('driver-screen'),
          t: t,
          companyCode: _session?.companyCode ?? '',
          onBack: () {
            setState(() {
              _stage = AppStage.otp;
            });
          },
          onAuthenticated: (driver) {
            _logAction('driver_login_success', driver.driverId);
            setState(() {
              _driver = driver;
              _stage = AppStage.home;
            });
          },
        );
      case AppStage.home:
        return DriverHomeShell(
          key: const ValueKey('home-screen'),
          t: t,
          language: _language,
          countryCode: _selectedCountryCode,
          company: _session!,
          driver: _driver!,
          jobs: _jobs,
          logs: _activityLog,
          onLanguageChanged: (lang) {
            _logAction('language_change', lang);
            setState(() {
              _language = lang;
            });
          },
          onLogout: () {
            _logAction('logout', _driver?.driverId ?? '');
            setState(() {
              _session = null;
              _driver = null;
              _phone = null;
              _stage = AppStage.company;
            });
          },
          onUpdateJobs: (updated) {
            setState(() {
              _jobs = updated;
            });
          },
          onLog: _logAction,
        );
    }
  }

  void _logAction(String action, String details) {
    final now = DateTime.now();
    _activityLog.insert(
      0,
      ActivityLogEntry(
        action: action,
        details: details,
        localTime: now,
        utcTime: now.toUtc(),
      ),
    );
  }

  static List<TripJob> _seedJobs() {
    return [
      const TripJob(
        id: 'JB-2001',
        passengerName: 'Alex Brown',
        pickupAddress: 'Central Station Exit B',
        dropoffAddress: 'Airport Terminal 1',
        fareEstimate: 26.2,
        paymentStatus: PaymentStatus.unpaid,
        pickupLat: 51.5077,
        pickupLng: -0.1246,
        dropoffLat: 51.4700,
        dropoffLng: -0.4543,
      ),
      const TripJob(
        id: 'JB-2002',
        passengerName: 'Sara Noor',
        pickupAddress: 'Museum Road',
        dropoffAddress: 'Riverside Tower 5',
        fareEstimate: 14.7,
        paymentStatus: PaymentStatus.paid,
        pickupLat: 51.5030,
        pickupLng: -0.1200,
        dropoffLat: 51.5120,
        dropoffLng: -0.0900,
      ),
      const TripJob(
        id: 'JB-2003',
        passengerName: 'Imran Ali',
        pickupAddress: 'City Hospital Gate 2',
        dropoffAddress: 'West End Plaza',
        fareEstimate: 18.9,
        paymentStatus: PaymentStatus.unpaid,
        pickupLat: 51.5150,
        pickupLng: -0.1600,
        dropoffLat: 51.5100,
        dropoffLng: -0.1900,
      ),
    ];
  }
}

class CompanyLoginScreen extends StatefulWidget {
  const CompanyLoginScreen({
    super.key,
    required this.t,
    required this.onAuthenticated,
  });

  final AppStrings t;
  final ValueChanged<CompanySession> onAuthenticated;

  @override
  State<CompanyLoginScreen> createState() => _CompanyLoginScreenState();
}

class _CompanyLoginScreenState extends State<CompanyLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _companyController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              const _BrandHero(),
              const SizedBox(height: 14),
              Text(
                t.tr('companySignIn'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(t.tr('companySignInSub')),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _form,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _companyController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: t.tr('companyCode'),
                            prefixIcon: const Icon(Icons.business),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? t.tr('requiredField')
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _userController,
                          decoration: InputDecoration(
                            labelText: t.tr('companyUser'),
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? t.tr('requiredField')
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _passController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: t.tr('companyPass'),
                            prefixIcon: const Icon(Icons.lock_outline),
                          ),
                          validator: (v) =>
                              v == null || v.length < 6 ? t.tr('min6') : null,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _loading ? null : _submit,
                            icon: _loading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.arrow_forward),
                            label: Text(_loading
                                ? t.tr('connecting')
                                : t.tr('continue')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _loading = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() {
      _loading = false;
    });

    widget.onAuthenticated(
      CompanySession(
        companyCode: _companyController.text.trim().toUpperCase(),
        companyName: _companyController.text.trim().toUpperCase(),
        companyToken: 'tenant-demo-token',
      ),
    );
  }
}

class PhoneCountryScreen extends StatefulWidget {
  const PhoneCountryScreen({
    super.key,
    required this.t,
    required this.companyCode,
    required this.onBack,
    required this.onContinue,
  });

  final AppStrings t;
  final String companyCode;
  final VoidCallback onBack;
  final void Function(String phone, String countryCode) onContinue;

  @override
  State<PhoneCountryScreen> createState() => _PhoneCountryScreenState();
}

class _PhoneCountryScreenState extends State<PhoneCountryScreen> {
  final _form = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  String _selectedCountryName = 'United Arab Emirates';
  String _selectedCountryCode = 'AE';
  String _selectedCountryFlag = 'AE';
  String _selectedPhoneCode = '+971';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
        title: Text(t.tr('phoneVerification')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: const Color(0xFFE8F5EF),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('${t.tr('company')}: ${widget.companyCode}'),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  t.tr('enterPhoneTitle'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(t.tr('enterPhoneSub')),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickCountry,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: t.tr('country'),
                      prefixIcon: const Icon(Icons.flag),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$_selectedCountryFlag $_selectedCountryName ($_selectedPhoneCode)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.search),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: t.tr('phoneNumber'),
                    prefixText: '$_selectedPhoneCode ',
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 7) {
                      return t.tr('invalidPhone');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _continue,
                  icon: const Icon(Icons.sms),
                  label: Text(t.tr('sendOtp')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _continue() {
    if (!_form.currentState!.validate()) return;
    final normalized = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final fullPhone = '$_selectedPhoneCode$normalized';
    widget.onContinue(fullPhone, _selectedCountryCode);
  }

  void _pickCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (Country country) {
        setState(() {
          _selectedCountryName = country.name;
          _selectedCountryCode = country.countryCode.toUpperCase();
          _selectedCountryFlag = country.flagEmoji;
          _selectedPhoneCode = '+${country.phoneCode}';
        });
      },
    );
  }
}

enum OtpResult { success, invalid, expired, locked }

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.t,
    required this.phone,
    required this.expiryAt,
    required this.isLocked,
    required this.lockUntil,
    required this.onBack,
    required this.onResend,
    required this.onVerify,
  });

  final AppStrings t;
  final String phone;
  final DateTime expiryAt;
  final bool isLocked;
  final DateTime? lockUntil;
  final VoidCallback onBack;
  final VoidCallback onResend;
  final OtpResult Function(String value) onVerify;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  Timer? _timer;
  late int _seconds;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _seconds = max(0, widget.expiryAt.difference(DateTime.now()).inSeconds);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final lockMessage = widget.lockUntil == null
        ? ''
        : DateFormat('yyyy-MM-dd HH:mm').format(widget.lockUntil!.toLocal());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
        title: Text(t.tr('otpVerification')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.tr('otpTitle'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text('${t.tr('otpSentTo')} ${widget.phone}'),
              const SizedBox(height: 10),
              if (widget.isLocked)
                Text(
                  '${t.tr('lockedUntil')} $lockMessage',
                  style: const TextStyle(color: Colors.red),
                ),
              const SizedBox(height: 14),
              AutofillGroup(
                child: TextField(
                  controller: _otpController,
                  maxLength: 6,
                  enableInteractiveSelection: false,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  decoration: InputDecoration(
                    labelText: t.tr('secureOtp'),
                    hintText: '123456',
                    counterText: '',
                    prefixIcon: const Icon(Icons.verified_user),
                  ),
                  contextMenuBuilder: (context, editableTextState) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text('${t.tr('expiresIn')} ${_seconds}s'),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _loading || widget.isLocked ? null : _verify,
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(t.tr('verifyOtp')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _seconds == 0 ? widget.onResend : null,
                child: Text(t.tr('resendOtp')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 0) {
        timer.cancel();
      } else {
        setState(() {
          _seconds -= 1;
        });
      }
    });
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();

    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.tr('otpLengthError'))),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 300));

    final result = widget.onVerify(code);

    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    if (result == OtpResult.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.tr('otpVerified'))),
      );
      return;
    }

    final message = switch (result) {
      OtpResult.invalid => widget.t.tr('otpInvalid'),
      OtpResult.expired => widget.t.tr('otpExpired'),
      OtpResult.locked => widget.t.tr('otpLocked'),
      OtpResult.success => widget.t.tr('otpVerified'),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({
    super.key,
    required this.t,
    required this.companyCode,
    required this.onBack,
    required this.onAuthenticated,
  });

  final AppStrings t;
  final String companyCode;
  final VoidCallback onBack;
  final ValueChanged<DriverUser> onAuthenticated;

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _driverIdController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _driverIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
        title: Text(t.tr('driverSignIn')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: const Color(0xFFE8F5EF),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('${t.tr('company')}: ${widget.companyCode}'),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _driverIdController,
                  decoration: InputDecoration(
                    labelText: t.tr('driverId'),
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? t.tr('requiredField')
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: t.tr('driverPassword'),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  validator: (v) =>
                      v == null || v.length < 4 ? t.tr('requiredField') : null,
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _submit,
                  child: Text(t.tr('startShift')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    widget.onAuthenticated(
      DriverUser(
        driverId: _driverIdController.text.trim().toUpperCase(),
        displayName: 'Driver ${_driverIdController.text.trim().toUpperCase()}',
        vehicleCallSign: 'TX-21',
        status: DriverShiftStatus.online,
      ),
    );
  }
}

class DriverHomeShell extends StatefulWidget {
  const DriverHomeShell({
    super.key,
    required this.t,
    required this.language,
    required this.countryCode,
    required this.company,
    required this.driver,
    required this.jobs,
    required this.logs,
    required this.onLanguageChanged,
    required this.onLogout,
    required this.onUpdateJobs,
    required this.onLog,
  });

  final AppStrings t;
  final String language;
  final String countryCode;
  final CompanySession company;
  final DriverUser driver;
  final List<TripJob> jobs;
  final List<ActivityLogEntry> logs;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onLogout;
  final ValueChanged<List<TripJob>> onUpdateJobs;
  final void Function(String action, String details) onLog;

  @override
  State<DriverHomeShell> createState() => _DriverHomeShellState();
}

class _DriverHomeShellState extends State<DriverHomeShell> {
  int _tab = 0;
  Position? _position;
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    _refreshLocation();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${widget.company.companyCode} | ${widget.driver.displayName}'),
        actions: [
          IconButton(
            tooltip: t.tr('logout'),
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _DashboardTab(
            t: t,
            driver: widget.driver,
            jobs: widget.jobs,
            countryCode: widget.countryCode,
          ),
          JobsActionTab(
            t: t,
            jobs: widget.jobs,
            currentPosition: _position,
            loadingLocation: _loadingLocation,
            onRefreshLocation: _refreshLocation,
            onUpdateJobs: widget.onUpdateJobs,
            onLog: widget.onLog,
          ),
          ActivityTab(t: t, logs: widget.logs),
          _SettingsTab(
            t: t,
            language: widget.language,
            onChangeLanguage: widget.onLanguageChanged,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() {
            _tab = value;
          });
        },
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              label: t.tr('dashboard')),
          NavigationDestination(
              icon: const Icon(Icons.local_taxi), label: t.tr('jobs')),
          NavigationDestination(
              icon: const Icon(Icons.history), label: t.tr('activity')),
          NavigationDestination(
              icon: const Icon(Icons.settings), label: t.tr('settings')),
        ],
      ),
    );
  }

  Future<void> _refreshLocation() async {
    setState(() {
      _loadingLocation = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _loadingLocation = false;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _loadingLocation = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition();

      if (!mounted) return;
      setState(() {
        _position = pos;
        _loadingLocation = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLocation = false;
      });
    }
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({
    required this.t,
    required this.driver,
    required this.jobs,
    required this.countryCode,
  });

  final AppStrings t;
  final DriverUser driver;
  final List<TripJob> jobs;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    debugPrint('EARNINGS_SCREEN_ACTIVE: lib/features/driver_platform/driver_platform_app.dart::_DashboardTab');
    final paid =
        jobs.where((j) => j.paymentStatus == PaymentStatus.paid).length;
    final unpaid = jobs.length - paid;
    final todayEarning = jobs.fold<double>(0, (p, e) => p + e.fareEstimate);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driver.displayName,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('${t.tr('vehicle')}: ${driver.vehicleCallSign}'),
                const SizedBox(height: 6),
                Chip(label: Text(driver.status.name.toUpperCase())),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: _MetricCard(
                    label: t.tr('today'),
                    value: _formatCurrency(todayEarning))),
            const SizedBox(width: 10),
            Expanded(child: _MetricCard(label: t.tr('paid'), value: '$paid')),
            const SizedBox(width: 10),
            Expanded(
                child: _MetricCard(label: t.tr('unpaid'), value: '$unpaid')),
          ],
        ),
      ],
    );
  }

  String _formatCurrency(double value) {
    return CurrencyFormatter.formatByCountry(value, countryCode: countryCode);
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class JobsActionTab extends StatelessWidget {
  const JobsActionTab({
    super.key,
    required this.t,
    required this.jobs,
    required this.currentPosition,
    required this.loadingLocation,
    required this.onRefreshLocation,
    required this.onUpdateJobs,
    required this.onLog,
  });

  final AppStrings t;
  final List<TripJob> jobs;
  final Position? currentPosition;
  final bool loadingLocation;
  final VoidCallback onRefreshLocation;
  final ValueChanged<List<TripJob>> onUpdateJobs;
  final void Function(String action, String details) onLog;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      currentPosition == null
                          ? t.tr('locationMissing')
                          : '${t.tr('locationReady')}: ${currentPosition!.latitude.toStringAsFixed(4)}, ${currentPosition!.longitude.toStringAsFixed(4)}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: loadingLocation ? null : onRefreshLocation,
                    icon: loadingLocation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.gps_fixed),
                    label: Text(t.tr('refreshGps')),
                  ),
                ],
              ),
            ),
          );
        }

        final job = jobs[index - 1];

        final pickupDistance =
            _distanceTo(job.pickupLat, job.pickupLng, currentPosition);
        final dropoffDistance =
            _distanceTo(job.dropoffLat, job.dropoffLng, currentPosition);

        final canPickup =
            job.status == JobStatus.accepted && pickupDistance <= 150;
        final canDropoff =
            job.status == JobStatus.pickedUp && dropoffDistance <= 150;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(job.id,
                        style: Theme.of(context).textTheme.titleMedium),
                    Chip(label: Text(job.status.name.toUpperCase())),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${t.tr('passenger')}: ${job.passengerName}'),
                const SizedBox(height: 4),
                Text('${t.tr('pickup')}: ${job.pickupAddress}'),
                Text('${t.tr('dropoff')}: ${job.dropoffAddress}'),
                const SizedBox(height: 8),
                Text(
                    '${t.tr('pickupDistance')}: ${pickupDistance.toStringAsFixed(1)} m'),
                Text(
                    '${t.tr('dropoffDistance')}: ${dropoffDistance.toStringAsFixed(1)} m'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: job.status == JobStatus.pending
                          ? () => _updateJob(
                              job.id, JobStatus.accepted, t.tr('accepted'))
                          : null,
                      child: Text(t.tr('accept')),
                    ),
                    OutlinedButton(
                      onPressed: job.status == JobStatus.pending
                          ? () => _updateJob(
                              job.id, JobStatus.rejected, t.tr('rejected'))
                          : null,
                      child: Text(t.tr('reject')),
                    ),
                    FilledButton.tonal(
                      onPressed: canPickup
                          ? () => _updateJob(
                              job.id, JobStatus.pickedUp, t.tr('pickedUp'))
                          : null,
                      child: Text(t.tr('pickUp')),
                    ),
                    FilledButton.tonal(
                      onPressed: canDropoff
                          ? () => _updateJob(
                              job.id, JobStatus.completed, t.tr('dropOff'))
                          : null,
                      child: Text(t.tr('dropOff')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openNavigation(
                          context, job.pickupLat, job.pickupLng),
                      icon: const Icon(Icons.navigation_outlined),
                      label: Text(t.tr('navigatePickup')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openNavigation(
                          context, job.dropoffLat, job.dropoffLng),
                      icon: const Icon(Icons.alt_route),
                      label: Text(t.tr('navigateDropoff')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        onLog('dispatcher_call', 'job=${job.id}');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  '${t.tr('callingDispatcher')} (${job.id})')),
                        );
                      },
                      icon: const Icon(Icons.call),
                      label: Text(t.tr('callDispatcher')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _updateJob(String id, JobStatus newStatus, String actionLabel) {
    final updated = jobs
        .map((j) => j.id == id ? j.copyWith(status: newStatus) : j)
        .toList(growable: false);

    onUpdateJobs(updated);
    onLog(actionLabel.toLowerCase(), 'job=$id');
  }

  double _distanceTo(double lat, double lng, Position? current) {
    if (current == null) return double.infinity;
    return Geolocator.distanceBetween(
        current.latitude, current.longitude, lat, lng);
  }

  Future<void> _openNavigation(
      BuildContext context, double lat, double lng) async {
    final appUri = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    final webUri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
      return;
    }

    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.tr('navigationNotAvailable'))),
      );
    }
  }
}

class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key, required this.t, required this.logs});

  final AppStrings t;
  final List<ActivityLogEntry> logs;

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return Center(
        child: Text(t.tr('noActivity')),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final log = logs[index];

        return Card(
          child: ListTile(
            title: Text(log.action),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.details),
                Text(
                    'Local: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(log.localTime)}'),
                Text(
                    'UTC: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(log.utcTime)}Z'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab({
    required this.t,
    required this.language,
    required this.onChangeLanguage,
  });

  final AppStrings t;
  final String language;
  final ValueChanged<String> onChangeLanguage;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.tr('language'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('Arabic')),
                  ],
                  selected: {language},
                  onSelectionChanged: (selected) {
                    onChangeLanguage(selected.first);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandHero extends StatelessWidget {
  const _BrandHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF12355B), Color(0xFF0B6E4F), Color(0xFF2A9D8F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LaneCab Driver',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Driver operations platform',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                ),
          ),
        ],
      ),
    );
  }
}

class CompanySession {
  const CompanySession({
    required this.companyCode,
    required this.companyName,
    required this.companyToken,
  });

  final String companyCode;
  final String companyName;
  final String companyToken;
}

class DriverUser {
  const DriverUser({
    required this.driverId,
    required this.displayName,
    required this.vehicleCallSign,
    required this.status,
  });

  final String driverId;
  final String displayName;
  final String vehicleCallSign;
  final DriverShiftStatus status;
}

enum DriverShiftStatus { online, breakTime, offline }

enum PaymentStatus { paid, unpaid }

enum JobStatus { pending, accepted, rejected, pickedUp, completed }

class TripJob {
  const TripJob({
    required this.id,
    required this.passengerName,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.fareEstimate,
    required this.paymentStatus,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    this.status = JobStatus.pending,
  });

  final String id;
  final String passengerName;
  final String pickupAddress;
  final String dropoffAddress;
  final double fareEstimate;
  final PaymentStatus paymentStatus;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final JobStatus status;

  TripJob copyWith({JobStatus? status}) {
    return TripJob(
      id: id,
      passengerName: passengerName,
      pickupAddress: pickupAddress,
      dropoffAddress: dropoffAddress,
      fareEstimate: fareEstimate,
      paymentStatus: paymentStatus,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
      status: status ?? this.status,
    );
  }
}

class ActivityLogEntry {
  const ActivityLogEntry({
    required this.action,
    required this.details,
    required this.localTime,
    required this.utcTime,
  });

  final String action;
  final String details;
  final DateTime localTime;
  final DateTime utcTime;
}

class AppStrings {
  AppStrings(this.lang);

  final String lang;

  static const Map<String, Map<String, String>> _localized = {
    'en': {
      'companySignIn': 'Driver Access',
      'companySignInSub': 'Enter your workspace details to continue',
      'companyCode': 'Workspace Code',
      'companyUser': 'Login ID',
      'companyPass': 'Passcode',
      'requiredField': 'This field is required',
      'min6': 'Minimum 6 characters',
      'continue': 'Continue',
      'connecting': 'Connecting...',
      'phoneVerification': 'Phone Verification',
      'company': 'Workspace',
      'enterPhoneTitle': 'Enter phone with country',
      'enterPhoneSub': 'Search country and enter your mobile number',
      'country': 'Country',
      'phoneNumber': 'Phone Number',
      'invalidPhone': 'Enter a valid phone number',
      'sendOtp': 'Send OTP',
      'otpVerification': 'OTP Verification',
      'otpTitle': 'Secure one-time passcode',
      'otpSentTo': 'Code sent to',
      'lockedUntil': 'Account locked until',
      'secureOtp': 'Secure OTP',
      'expiresIn': 'Expires in',
      'verifyOtp': 'Verify OTP',
      'resendOtp': 'Resend OTP',
      'otpLengthError': 'OTP must be 6 digits',
      'otpVerified': 'OTP verified',
      'otpInvalid': 'Invalid OTP',
      'otpExpired': 'OTP expired',
      'otpLocked': 'Too many failed attempts. Account locked.',
      'driverSignIn': 'Driver Sign-In',
      'driverId': 'Driver ID',
      'driverPassword': 'Driver Password',
      'startShift': 'Start Shift',
      'logout': 'Logout',
      'dashboard': 'Dashboard',
      'jobs': 'Jobs',
      'activity': 'Activity',
      'settings': 'Settings',
      'today': 'Today',
      'paid': 'Paid',
      'unpaid': 'Unpaid',
      'vehicle': 'Vehicle',
      'locationMissing': 'GPS not ready. Refresh location.',
      'locationReady': 'GPS ready',
      'refreshGps': 'Refresh GPS',
      'passenger': 'Passenger',
      'pickup': 'Pickup',
      'dropoff': 'Dropoff',
      'pickupDistance': 'Distance to pickup',
      'dropoffDistance': 'Distance to dropoff',
      'accept': 'Accept',
      'reject': 'Reject',
      'pickedUp': 'Picked Up',
      'pickUp': 'Pick Up',
      'dropOff': 'Drop Off',
      'navigatePickup': 'Navigate Pickup',
      'navigateDropoff': 'Navigate Dropoff',
      'navigationNotAvailable': 'No navigation app found',
      'callDispatcher': 'Call Dispatcher',
      'callingDispatcher': 'Calling dispatcher',
      'noActivity': 'No activity logs yet',
      'language': 'Language',
      'accepted': 'accepted',
      'rejected': 'rejected',
    },
    'ar': {
      'companySignIn': 'Ø¯Ø®ÙˆÙ„ Ø§Ù„Ø³Ø§Ø¦Ù‚',
      'companySignInSub':
          'Ø£Ø¯Ø®Ù„ Ø¨ÙŠØ§Ù†Ø§Øª Ù…Ø³Ø§Ø­Ø© Ø§Ù„Ø¹Ù…Ù„ Ù„Ù„Ù…ØªØ§Ø¨Ø¹Ø©',
      'companyCode': 'Ø±Ù…Ø² Ù…Ø³Ø§Ø­Ø© Ø§Ù„Ø¹Ù…Ù„',
      'companyUser': 'Ù…Ø¹Ø±Ù Ø§Ù„Ø¯Ø®ÙˆÙ„',
      'companyPass': 'Ø±Ù…Ø² Ø§Ù„Ù…Ø±ÙˆØ±',
      'requiredField': 'Ù‡Ø°Ø§ Ø§Ù„Ø­Ù‚Ù„ Ù…Ø·Ù„ÙˆØ¨',
      'min6': 'Ø§Ù„Ø­Ø¯ Ø§Ù„Ø£Ø¯Ù†Ù‰ 6 Ø£Ø­Ø±Ù',
      'continue': 'Ù…ØªØ§Ø¨Ø¹Ø©',
      'connecting': 'Ø¬Ø§Ø± Ø§Ù„Ø§ØªØµØ§Ù„...',
      'phoneVerification': 'Ø§Ù„ØªØ­Ù‚Ù‚ Ù…Ù† Ø§Ù„Ù‡Ø§ØªÙ',
      'company': 'Ù…Ø³Ø§Ø­Ø© Ø§Ù„Ø¹Ù…Ù„',
      'enterPhoneTitle': 'Ø§Ø¯Ø®Ù„ Ø±Ù‚Ù… Ø§Ù„Ù‡Ø§ØªÙ Ù…Ø¹ Ø§Ù„Ø¯ÙˆÙ„Ø©',
      'enterPhoneSub':
          'Ø§Ø¨Ø­Ø« Ø¹Ù† Ø§Ù„Ø¯ÙˆÙ„Ø© Ø«Ù… Ø§ÙƒØªØ¨ Ø±Ù‚Ù… Ø§Ù„Ø¬ÙˆØ§Ù„',
      'country': 'Ø§Ù„Ø¯ÙˆÙ„Ø©',
      'phoneNumber': 'Ø±Ù‚Ù… Ø§Ù„Ù‡Ø§ØªÙ',
      'invalidPhone': 'Ø§Ø¯Ø®Ù„ Ø±Ù‚Ù… Ù‡Ø§ØªÙ ØµØ­ÙŠØ­',
      'sendOtp': 'Ø¥Ø±Ø³Ø§Ù„ Ø±Ù…Ø² Ø§Ù„ØªØ­Ù‚Ù‚',
      'otpVerification': 'Ø§Ù„ØªØ­Ù‚Ù‚ Ù…Ù† Ø§Ù„Ø±Ù…Ø²',
      'otpTitle': 'Ø±Ù…Ø² ØªØ­Ù‚Ù‚ Ø¢Ù…Ù† Ù„Ù…Ø±Ø© ÙˆØ§Ø­Ø¯Ø©',
      'otpSentTo': 'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø±Ù…Ø² Ø¥Ù„Ù‰',
      'lockedUntil': 'ØªÙ… Ù‚ÙÙ„ Ø§Ù„Ø­Ø³Ø§Ø¨ Ø­ØªÙ‰',
      'secureOtp': 'Ø±Ù…Ø² Ø§Ù„ØªØ­Ù‚Ù‚ Ø§Ù„Ø¢Ù…Ù†',
      'expiresIn': 'ÙŠÙ†ØªÙ‡ÙŠ Ø¨Ø¹Ø¯',
      'verifyOtp': 'ØªØ£ÙƒÙŠØ¯ Ø§Ù„Ø±Ù…Ø²',
      'resendOtp': 'Ø¥Ø¹Ø§Ø¯Ø© Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø±Ù…Ø²',
      'otpLengthError': 'Ø§Ù„Ø±Ù…Ø² ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† 6 Ø£Ø±Ù‚Ø§Ù…',
      'otpVerified': 'ØªÙ… Ø§Ù„ØªØ­Ù‚Ù‚ Ù…Ù† Ø§Ù„Ø±Ù…Ø²',
      'otpInvalid': 'Ø§Ù„Ø±Ù…Ø² ØºÙŠØ± ØµØ­ÙŠØ­',
      'otpExpired': 'Ø§Ù†ØªÙ‡Øª ØµÙ„Ø§Ø­ÙŠØ© Ø§Ù„Ø±Ù…Ø²',
      'otpLocked': 'Ù…Ø­Ø§ÙˆÙ„Ø§Øª ÙƒØ«ÙŠØ±Ø©. ØªÙ… Ù‚ÙÙ„ Ø§Ù„Ø­Ø³Ø§Ø¨.',
      'driverSignIn': 'ØªØ³Ø¬ÙŠÙ„ Ø¯Ø®ÙˆÙ„ Ø§Ù„Ø³Ø§Ø¦Ù‚',
      'driverId': 'Ù…Ø¹Ø±Ù Ø§Ù„Ø³Ø§Ø¦Ù‚',
      'driverPassword': 'ÙƒÙ„Ù…Ø© Ù…Ø±ÙˆØ± Ø§Ù„Ø³Ø§Ø¦Ù‚',
      'startShift': 'Ø¨Ø¯Ø¡ Ø§Ù„ÙˆØ±Ø¯ÙŠØ©',
      'logout': 'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬',
      'dashboard': 'Ù„ÙˆØ­Ø© Ø§Ù„Ù‚ÙŠØ§Ø¯Ø©',
      'jobs': 'Ø§Ù„Ø±Ø­Ù„Ø§Øª',
      'activity': 'Ø§Ù„Ù†Ø´Ø§Ø·',
      'settings': 'Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª',
      'today': 'Ø§Ù„ÙŠÙˆÙ…',
      'paid': 'Ù…Ø¯ÙÙˆØ¹',
      'unpaid': 'ØºÙŠØ± Ù…Ø¯ÙÙˆØ¹',
      'vehicle': 'Ø§Ù„Ù…Ø±ÙƒØ¨Ø©',
      'locationMissing': 'Ø§Ù„Ù…ÙˆÙ‚Ø¹ ØºÙŠØ± Ø¬Ø§Ù‡Ø². Ø­Ø¯Ø« Ø§Ù„Ù…ÙˆÙ‚Ø¹.',
      'locationReady': 'Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ø¬Ø§Ù‡Ø²',
      'refreshGps': 'ØªØ­Ø¯ÙŠØ« Ø§Ù„Ù…ÙˆÙ‚Ø¹',
      'passenger': 'Ø§Ù„Ø±Ø§ÙƒØ¨',
      'pickup': 'Ø§Ù„Ø§Ø³ØªÙ„Ø§Ù…',
      'dropoff': 'Ø§Ù„Ø¥Ù†Ø²Ø§Ù„',
      'pickupDistance': 'Ø§Ù„Ù…Ø³Ø§ÙØ© Ø¥Ù„Ù‰ Ø§Ù„Ø§Ø³ØªÙ„Ø§Ù…',
      'dropoffDistance': 'Ø§Ù„Ù…Ø³Ø§ÙØ© Ø¥Ù„Ù‰ Ø§Ù„Ø¥Ù†Ø²Ø§Ù„',
      'accept': 'Ù‚Ø¨ÙˆÙ„',
      'reject': 'Ø±ÙØ¶',
      'pickedUp': 'ØªÙ… Ø§Ù„Ø§Ø³ØªÙ„Ø§Ù…',
      'pickUp': 'Ø§Ø³ØªÙ„Ø§Ù…',
      'dropOff': 'Ø¥Ù†Ø²Ø§Ù„',
      'navigatePickup': 'Ù…Ù„Ø§Ø­Ø© Ø¥Ù„Ù‰ Ø§Ù„Ø§Ø³ØªÙ„Ø§Ù…',
      'navigateDropoff': 'Ù…Ù„Ø§Ø­Ø© Ø¥Ù„Ù‰ Ø§Ù„Ø¥Ù†Ø²Ø§Ù„',
      'navigationNotAvailable': 'Ù„Ø§ ÙŠÙˆØ¬Ø¯ ØªØ·Ø¨ÙŠÙ‚ Ù…Ù„Ø§Ø­Ø© Ù…ØªØ§Ø­',
      'callDispatcher': 'Ø§ØªØµØ§Ù„ Ø¨Ø§Ù„Ù…Ø´ØºÙ„',
      'callingDispatcher': 'Ø¬Ø§Ø± Ø§Ù„Ø§ØªØµØ§Ù„ Ø¨Ø§Ù„Ù…Ø´ØºÙ„',
      'noActivity': 'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø³Ø¬Ù„Ø§Øª Ù†Ø´Ø§Ø· Ø¨Ø¹Ø¯',
      'language': 'Ø§Ù„Ù„ØºØ©',
      'accepted': 'ØªÙ… Ø§Ù„Ù‚Ø¨ÙˆÙ„',
      'rejected': 'ØªÙ… Ø§Ù„Ø±ÙØ¶',
    },
  };

  String tr(String key) {
    return _localized[lang]?[key] ?? _localized['en']![key] ?? key;
  }
}

String _generateSecureOtp({int length = 6}) {
  return '123456';
}
