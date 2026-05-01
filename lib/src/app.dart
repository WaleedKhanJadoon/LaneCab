import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'features/dashboard/presentation/main_navigation.dart';

import 'app_controller.dart';
import 'core/location/location_tracker.dart';
import 'core/storage/secure_session_storage.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/otp_screen.dart';
import 'features/calling/data/call_service.dart';
import 'features/expenses/data/expense_service.dart';
import 'features/notifications/data/job_notification_service.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class LaneCabDriverApp extends StatelessWidget {
  const LaneCabDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppController(
            authService: AuthService(SecureSessionStorage()),
            locationTracker: LocationTracker(),
          )..bootstrap(),
        ),
        Provider(
          create: (_) => LocationTracker(),
        ),
        Provider(
          create: (_) =>
              CallService(secureStorage: const FlutterSecureStorage()),
        ),
        Provider(
          create: (_) =>
              ExpenseService(secureStorage: const FlutterSecureStorage()),
        ),
        Provider(
          create: (_) => JobNotificationService(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'LaneCab Driver',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: const Color(0xFFF8FAF9),
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xFF1B6A58)),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1B6A58),
                brightness: Brightness.dark,
              ),
            ),
            themeMode: themeProvider.themeMode,
            home: const _Root(),
          );
        },
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Check if session expired when app comes to foreground
      context.read<AppController>().checkSessionTimeout();
    } else if (state == AppLifecycleState.paused) {
      // Update last active when going to background
      context.read<AppController>().updateLastActive();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    if (controller.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (controller.session == null) return const LoginScreen();

    if (!controller.otpVerified) return const OtpScreen();

    return const MainNavigation();
  }
}

