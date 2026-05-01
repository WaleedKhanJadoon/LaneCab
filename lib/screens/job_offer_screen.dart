import 'package:flutter/material.dart';
import '../core/models/job.dart';
import 'job_details_screen.dart';

class JobOfferScreen extends StatelessWidget {
  final Job job;

  const JobOfferScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Offer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'New Job!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Passenger: ${job.passengerName}'),
            const SizedBox(height: 10),
            Text('Pickup: ${job.pickupAddress}'),
            const SizedBox(height: 10),
            Text('Dropoff: ${job.dropoffAddress}'),
            const SizedBox(height: 10),
            Text('Notes: ${job.notes}'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                // ✅ Accept -> go to Active Job screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JobDetailsScreen(job: job),
                  ),
                );
              },
              child: const Text('Accept'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                // Decline -> back to home
                Navigator.pop(context);
              },
              child: const Text('Decline'),
            ),
          ],
        ),
      ),
    );
  }
}
