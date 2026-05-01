import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dashboard_screen.dart'; // For PlaceholderScreen if needed
import '../../common/presentation/placeholder_screen.dart';
import '../../bookings/presentation/bookings_screen.dart';
import '../../bookings/presentation/add_booking_screen.dart';
import '../../bookings/presentation/history_screen.dart';
import '../../calling/presentation/call_log_screen.dart';
import '../../calling/presentation/dispatcher_desk_screen.dart';
import '../../expenses/presentation/expenses_screen.dart';
import '../../expenses/data/expense_service.dart';
import '../../calling/data/call_service.dart';
import '../../fare_meter/presentation/fare_meter_screen.dart';
import '../../map/presentation/map_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../earnings/presentation/earnings_screen.dart';
import '../../bookings/presentation/future_bookings_screen.dart';

class MenuGridScreen extends StatelessWidget {
  const MenuGridScreen({super.key});

  Widget _buildCallLogScreen() {
    return Consumer<CallService>(
      builder: (context, callService, _) {
        return CallLogScreen(callService: callService);
      },
    );
  }

  Widget _buildExpensesScreen() {
    return Consumer<ExpenseService>(
      builder: (context, expenseService, _) {
        return ExpensesScreen(expenseService: expenseService);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <_MenuItem>[
      _MenuItem('Map', Icons.map, const MapScreen(), const Color(0xFF2196F3)),
      _MenuItem(
        'Bookings',
        Icons.list_alt,
        const BookingsScreen(),
        const Color(0xFF4CAF50),
      ),
      _MenuItem(
        'Add Booking',
        Icons.add_box_outlined,
        const AddBookingScreen(),
        const Color(0xFF9C27B0),
      ),
      _MenuItem(
        'Call Logs',
        Icons.call_received,
        _buildCallLogScreen(),
        const Color(0xFFFF9800),
      ),
      _MenuItem(
        'History',
        Icons.history,
        const HistoryScreen(),
        const Color(0xFFF44336),
      ),
      _MenuItem(
        'Future Booking',
        Icons.event_available,
        const FutureBookingsScreen(),
        const Color(0xFFFFC107),
      ),
      _MenuItem(
        'Bidding Jobs',
        Icons.gavel,
        PlaceholderScreen(
          title: 'Bidding Jobs',
          subtitle: 'Bidding flow and smart suggestions module.',
        ),
        const Color(0xFF00BCD4),
      ),
      _MenuItem(
        'Office Messages',
        Icons.message_outlined,
        const DispatcherDeskScreen(),
        const Color(0xFF673AB7),
      ),
      _MenuItem(
        'My Expenses',
        Icons.receipt_long,
        _buildExpensesScreen(),
        const Color(0xFFE91E63),
      ),
      _MenuItem(
        'Profile',
        Icons.person_outline,
        const ProfileScreen(),
        const Color(0xFF3F51B5),
      ),
      _MenuItem(
        'Earnings',
        Icons.bar_chart,
        const EarningsScreen(),
        const Color(0xFF8BC34A),
      ),
      _MenuItem(
        'Fare Meter',
        Icons.speed,
        const FareMeterScreen(),
        const Color(0xFF009688),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('All Services', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.9,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              return _AnimatedGridItem(
                index: index,
                item: items[index],
              );
            },
          ),
        ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.label, this.icon, this.screen, this.color);

  final String label;
  final IconData icon;
  final Widget screen;
  final Color color;
}

class _AnimatedGridItem extends StatefulWidget {
  final int index;
  final _MenuItem item;

  const _AnimatedGridItem({required this.index, required this.item});

  @override
  State<_AnimatedGridItem> createState() => _AnimatedGridItemState();
}

class _AnimatedGridItemState extends State<_AnimatedGridItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart));

    Future.delayed(Duration(milliseconds: 50 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          decoration: BoxDecoration(
            color: widget.item.color.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.15 : 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.item.color.withValues(alpha: 0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => widget.item.screen),
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.item.icon, size: 28, color: widget.item.color),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
