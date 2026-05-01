import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../app_controller.dart';
import 'add_booking_screen.dart';

class FutureBookingsScreen extends StatelessWidget {
  const FutureBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final bookings = app.futureBookings;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Future Bookings', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: bookings.isEmpty
          ? const Center(child: Text('No future bookings scheduled', style: TextStyle(color: Colors.black54)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final b = bookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(b.passengerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF006B54).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                DateFormat('MMM d, h:mm a').format(b.time),
                                style: const TextStyle(color: Color(0xFF006B54), fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.phone, size: 16, color: Colors.black54),
                                const SizedBox(width: 8),
                                Text(b.passengerPhone, style: const TextStyle(color: Colors.black54)),
                              ],
                            ),
                            Text(b.carCategory, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.my_location, size: 18, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(child: Text(b.pickups.isNotEmpty ? b.pickups.first.label : '', style: const TextStyle(fontWeight: FontWeight.w500))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 18, color: Colors.red),
                            const SizedBox(width: 8),
                            Expanded(child: Text(b.dropoffs.isNotEmpty ? b.dropoffs.first.label : '', style: const TextStyle(fontWeight: FontWeight.w500))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => AddBookingScreen(existingBooking: b)),
                                    );
                                  },
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Edit'),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => app.deleteFutureBooking(b.id),
                                )
                              ],
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF006B54)),
                              onPressed: () {
                                app.shiftToActive(b.id);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shifted to Active Jobs')));
                              },
                              child: const Text('Start Now'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
