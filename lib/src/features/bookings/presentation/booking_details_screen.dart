import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app_controller.dart';
import '../../calling/data/call_service.dart';
import '../domain/booking.dart';
import '../domain/booking_status_guard.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({
    super.key,
    required this.booking,
  });

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final session = app.session;
    final liveBooking = app.bookings
        .firstWhere((b) => b.id == booking.id, orElse: () => booking);
    final guard = BookingStatusGuard();
    final position = app.position;

    final canArrive = position != null &&
        guard
            .canArrive(
              booking: liveBooking,
              driverLat: position.latitude,
              driverLng: position.longitude,
            )
            .allowed;

    final canPickup = position != null &&
        guard
            .canPickup(
              booking: liveBooking,
              driverLat: position.latitude,
              driverLng: position.longitude,
            )
            .allowed;

    final canDropOff = position != null &&
        guard
            .canDropOff(
              booking: liveBooking,
              driverLat: position.latitude,
              driverLng: position.longitude,
            )
            .allowed;

    final dispatcher = context
        .read<CallService>()
        .getDispatcherContact(companyCode: session?.companyCode);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF115E59)],
            ),
          ),
        ),
        title: Text('Booking ${booking.id}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // HEADER CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  liveBooking.passengerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fare ${app.formatCurrency(liveBooking.fare)}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 🔥 BUTTON LAYOUT (JAIDAD SYSTEM 😄)
          Column(
            children: [
              // ROW 1 (50/50)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          _setStatus(context, BookingStatus.onTheWay),
                      child: const Text('On the Way'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: canArrive
                          ? () =>
                              _setStatus(context, BookingStatus.arrived)
                          : null,
                      child: const Text('Arrived'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ROW 2 (33/33/33)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: canPickup
                          ? () =>
                              _setStatus(context, BookingStatus.pickedUp)
                          : null,
                      child: const Text('Picked Up'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          _setStatus(context, BookingStatus.onTrip),
                      child: const Text('On Trip'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: canDropOff
                          ? () =>
                              _setStatus(context, BookingStatus.completed)
                          : null,
                      child: const Text('Drop Off'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // FULL WIDTH CANCEL 🔥
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _showCancelPopup(
                    context,
                    liveBooking,
                    dispatcher.name,
                  ),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 🔥 POPUP
  void _showCancelPopup(
      BuildContext context, Booking booking, String dispatcherName) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Cancel Booking?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 10),
              Text("Passenger: ${booking.passengerName}"),
              Text("Fare: ${booking.fare}"),
              Text("Dispatcher: $dispatcherName"),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Back"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Booking Cancelled")),
                        );
                      },
                      child: const Text("Cancel Ride"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _setStatus(
      BuildContext context, BookingStatus status) async {
    final message =
        await context.read<AppController>().updateStatus(booking.id, status);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? 'Status updated to ${status.name}'),
      ),
    );
  }
}

