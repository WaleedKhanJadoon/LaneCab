import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';
import '../../bookings/domain/booking.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  late String _selectedPeriod; // 'daily', 'weekly', 'monthly'

  @override
  void initState() {
    super.initState();
    _selectedPeriod = 'daily';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final bookings = app.bookings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF8BC34A),
                const Color(0xFF689F38),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // U+1F4B0 money bag — use escape so the source never mojibakes as Latin-1
            Text('\u{1F4B0} Earnings',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text('Track your income',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400)),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: 16),
            _buildEarningsSummary(app),
            const SizedBox(height: 20),
            _buildEarningsBreakdown(app),
            const SizedBox(height: 20),
            _buildTopEarningDays(bookings),
            const SizedBox(height: 20),
            _buildRidesByHour(bookings),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8BC34A).withValues(alpha: 0.1),
            const Color(0xFF689F38).withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF8BC34A).withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _periodButton('\u{1F4C5} Today', 'daily'),
            _periodButton('\u{1F4CA} Weekly', 'weekly'),
            _periodButton('\u{1F4C8} Monthly', 'monthly'),
          ],
        ),
      ),
    );
  }

  Widget _periodButton(String label, String value) {
    final isSelected = _selectedPeriod == value;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    const Color(0xFF8BC34A),
                    const Color(0xFF689F38),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isSelected ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _selectedPeriod = value),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEarningsSummary(AppController app) {
    double total = 0;
    int trips = 0;
    double avgPerTrip = 0;

    if (_selectedPeriod == 'daily') {
      total = app.dailyEarnings;
      trips = app.bookings
          .where((b) => b.status == BookingStatus.completed)
          .where((b) =>
              b.time.year == DateTime.now().year &&
              b.time.month == DateTime.now().month &&
              b.time.day == DateTime.now().day)
          .length;
    } else {
      total = app.weeklyEarnings;
      trips = app.completedCount;
    }

    if (trips > 0) avgPerTrip = total / trips;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Earnings',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              app.formatCurrency(total),
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryMetric('Trips', trips.toString()),
                _summaryMetric(
                    'Avg/Trip', app.formatCurrency(avgPerTrip)),
                _summaryMetric(
                  'Efficiency',
                  '${(avgPerTrip * 10).toStringAsFixed(0)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildEarningsBreakdown(AppController app) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Earnings Breakdown',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _breakdownRow('Base Fare', app, app.dailyEarnings * 0.6),
            _breakdownRow('Surge Pricing', app, app.dailyEarnings * 0.25),
            _breakdownRow('Tips', app, app.dailyEarnings * 0.15),
          ],
        ),
      ),
    );
  }

  Widget _breakdownRow(String label, AppController app, double amount) {
    final percentage = amount > 0 ? (amount / (amount * 3)) * 100 : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(app.formatCurrency(amount)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(
                percentage > 60
                    ? Colors.green
                    : percentage > 30
                        ? Colors.orange
                        : Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopEarningDays(List<Booking> bookings) {
    final completedBookings =
        bookings.where((b) => b.status == BookingStatus.completed).toList();

    if (completedBookings.isEmpty) {
      return const SizedBox.shrink();
    }

    final byDay = <DateTime, double>{};
    for (final booking in completedBookings) {
      final date =
          DateTime(booking.time.year, booking.time.month, booking.time.day);
      byDay[date] = (byDay[date] ?? 0) + booking.fare;
    }

    final sorted = byDay.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = sorted.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Earning Days',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ...top5.map((entry) {
              final date = entry.key;
              final amount = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${date.day}/${date.month}/${date.year}'),
                    Text(
                      context.read<AppController>().formatCurrency(amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRidesByHour(List<Booking> bookings) {
    final completedBookings =
        bookings.where((b) => b.status == BookingStatus.completed).toList();

    if (completedBookings.isEmpty) {
      return const SizedBox.shrink();
    }

    final byHour = <int, int>{};
    for (final booking in completedBookings) {
      final hour = booking.time.hour;
      byHour[hour] = (byHour[hour] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trips by Hour',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  childAspectRatio: 1,
                ),
                itemCount: 24,
                itemBuilder: (context, index) {
                  final trips = byHour[index] ?? 0;
                  final maxTrips = byHour.values.isEmpty
                      ? 1
                      : byHour.values.reduce((a, b) => a > b ? a : b);

                  return Padding(
                    padding: const EdgeInsets.all(4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            color: trips > 0
                                ? Colors.blue.withValues(alpha: 
                                    (trips / (maxTrips == 0 ? 1 : maxTrips))
                                        .clamp(0, 1)
                                        .toDouble())
                                : Colors.grey.withValues(alpha: 0.2),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                          child: Text(
                            '$index',
                            style: const TextStyle(fontSize: 9),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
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



