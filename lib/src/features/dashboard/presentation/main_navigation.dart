import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';

// MAIN SCREENS
import 'menu_grid_screen.dart';
import '../../bookings/presentation/bookings_screen.dart';
import '../../earnings/presentation/earnings_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'dashboard_screen.dart';

// EXTRA FEATURES
import '../../fare_meter/presentation/fare_meter_screen.dart';
import '../../calling/presentation/dispatcher_desk_screen.dart';
import '../../calling/presentation/call_log_screen.dart';
import '../../expenses/presentation/expenses_screen.dart';
import '../../expenses/data/expense_service.dart';
import '../../calling/data/call_service.dart';

// 🔥 MAIN NAVIGATION
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 2;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const MenuGridScreen(),
      const BookingsScreen(),
      const DashboardScreen(),
      const EarningsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background behind everything
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF006B54),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white24,
                        child: Text(
                          context.watch<AppController>().session?.driverId[0].toUpperCase() ?? 'D',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (context.watch<AppController>().onDuty)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 14,
                            width: 14,
                            decoration: BoxDecoration(
                              color: Colors.greenAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF006B54), width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'LaneCab Pro',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          context.watch<AppController>().session?.driverId ?? 'Driver',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.black54),
              title: const Text('Settings', style: TextStyle(color: Colors.black87)),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.black54),
              title: const Text('About', style: TextStyle(color: Colors.black87)),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const Divider(color: Colors.black12),
            ListTile(
              leading: const Icon(Icons.verified, color: Color(0xFF006B54)),
              title: const Text('Version Info', style: TextStyle(color: Colors.black87)),
              subtitle: const Text('Build 2026-04-20.2', style: TextStyle(color: Colors.black54)),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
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
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: screens[_index],
        ),
      ),

      bottomNavigationBar: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _nav(Icons.more_horiz, 0),
            _nav(Icons.work, 1),

            // 👑 CENTER HOME
            GestureDetector(
              onTap: () => setState(() => _index = 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF006B54),
                  boxShadow: _index == 2
                      ? [
                          BoxShadow(
                            color: const Color(0xFF006B54).withValues(alpha: 0.4),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                      : [],
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.home,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),

            _nav(Icons.bar_chart, 3),
            _nav(Icons.person, 4),
          ],
        ),
      ),
    );
  }

  Widget _nav(IconData icon, int i) {
    final active = _index == i;

    return GestureDetector(
      onTap: () => setState(() => _index = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: active ? 28 : 24,
          color: active ? const Color(0xFF006B54) : Colors.black45,
          shadows: active
              ? [const Shadow(color: Colors.black12, blurRadius: 4)]
              : null,
        ),
      ),
    );
  }
}
