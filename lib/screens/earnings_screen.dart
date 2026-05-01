
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../src/app_controller.dart';
import '../src/features/bookings/domain/booking.dart';

class EarningsScreen extends StatefulWidget {
const EarningsScreen({super.key});

@override
State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
late String _selectedPeriod;

@override
void initState() {
super.initState();
_selectedPeriod = 'daily';
}

@override
Widget build(BuildContext context) {
final app = context.watch<AppController>();
final bookings = app.bookings;
final currencySymbol = app.currencySymbol;

return Scaffold(
appBar: AppBar(
title: const Text('Earnings'),
),
body: SafeArea(
child: ListView(
padding: const EdgeInsets.all(14),
children: [
_buildPeriodSelector(),
const SizedBox(height: 16),
_buildEarningsSummary(app, currencySymbol),
const SizedBox(height: 20),
_buildEarningsBreakdown(app, currencySymbol),
const SizedBox(height: 20),
_buildTopEarningDays(bookings, currencySymbol),
const SizedBox(height: 20),
_buildRidesByHour(bookings),
],
),
),
);
}

Widget _buildPeriodSelector() {
return Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
children: [
_periodButton('Today', 'daily'),
_periodButton('Weekly', 'weekly'),
_periodButton('Monthly', 'monthly'),
],
);
}

Widget _periodButton(String label, String value) {
final isSelected = _selectedPeriod == value;

return ElevatedButton(
onPressed: () => setState(() => _selectedPeriod = value),
style: ElevatedButton.styleFrom(
backgroundColor: isSelected ? Colors.green : Colors.grey[300],
),
child: Text(
label,
style: TextStyle(
color: isSelected ? Colors.white : Colors.black,
),
),
);
}

Widget _buildEarningsSummary(AppController app, String currencySymbol) {
double total = 0;
int trips = 0;

if (_selectedPeriod == 'daily') {
total = app.dailyEarnings;
trips = app.bookings
    .where((b) => b.status == BookingStatus.completed)
    .length;
} else {
total = app.weeklyEarnings;
trips = app.completedCount;
}

final avg = trips > 0 ? total / trips : 0;

return Card(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
children: [
Text(
'$currencySymbol${total.toStringAsFixed(0)}',
style: const TextStyle(
fontSize: 26,
fontWeight: FontWeight.bold,
color: Colors.green),
),
const SizedBox(height: 10),
Text('Trips: $trips'),
Text('Avg/Trip: $currencySymbol${avg.toStringAsFixed(0)}'),
],
),
),
);
}

Widget _buildEarningsBreakdown(AppController app, String currencySymbol) {
final total = app.dailyEarnings;

return Card(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
children: [
_breakdownRow('Base Fare', total * 0.6, total, currencySymbol),
_breakdownRow('Surge', total * 0.25, total, currencySymbol),
_breakdownRow('Tips', total * 0.15, total, currencySymbol),
],
),
),
);
}

Widget _breakdownRow(String label, double amount, double total, String currencySymbol) {
final percentage = total > 0 ? amount / total : 0;

return Padding(
padding: const EdgeInsets.symmetric(vertical: 8),
child: Column(
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label),
Text('$currencySymbol${amount.toStringAsFixed(0)}'),
],
),
  LinearProgressIndicator(
    value: percentage.clamp(0.0, 1.0).toDouble(),
  ),
],
),
);
}

Widget _buildTopEarningDays(List<Booking> bookings, String currencySymbol) {
final completed =
bookings.where((b) => b.status == BookingStatus.completed).toList();

if (completed.isEmpty) return const SizedBox();

final map = <DateTime, double>{};

for (var b in completed) {
final d = DateTime(b.time.year, b.time.month, b.time.day);
map[d] = (map[d] ?? 0) + b.fare;
}

final sorted = map.entries.toList()
..sort((a, b) => b.value.compareTo(a.value));

return Card(
child: Column(
children: sorted.take(5).map((e) {
return ListTile(
title: Text('${e.key.day}/${e.key.month}/${e.key.year}'),
trailing: Text('$currencySymbol${e.value.toStringAsFixed(0)}'),
);
}).toList(),
),
);
}

Widget _buildRidesByHour(List<Booking> bookings) {
final completed =
bookings.where((b) => b.status == BookingStatus.completed).toList();

if (completed.isEmpty) return const SizedBox();

final map = <int, int>{};

for (var b in completed) {
map[b.time.hour] = (map[b.time.hour] ?? 0) + 1;
}

return Card(
child: Wrap(
children: List.generate(24, (i) {
final count = map[i] ?? 0;
return Padding(
padding: const EdgeInsets.all(4),
child: Column(
children: [
Container(
height: 40,
width: 20,
color: count > 0 ? Colors.blue : Colors.grey,
),
Text('$i', style: const TextStyle(fontSize: 10)),
],
),
);
}),
),
);
}
}

