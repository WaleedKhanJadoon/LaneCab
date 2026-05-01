import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';
import '../domain/call_log.dart';
import '../data/call_service.dart';

class CallLogScreen extends StatefulWidget {
  final CallService callService;

  const CallLogScreen({super.key, required this.callService});

  @override
  State<CallLogScreen> createState() => _CallLogScreenState();
}

class _CallLogScreenState extends State<CallLogScreen> {
  late Future<List<CallLog>> _callLogsFuture;

  @override
  void initState() {
    super.initState();
    _refreshCallLogs();
  }

  void _refreshCallLogs() {
    setState(() {
      _callLogsFuture = widget.callService.getRecentCalls();
    });
  }

  Future<void> _makeCall(String phoneNumber) async {
    await widget.callService.placeCall(
      contactName: 'Passenger',
      phoneNumber: phoneNumber,
    );
    _refreshCallLogs();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppController>().session;
    final dispatcher = widget.callService
        .getDispatcherContact(companyCode: session?.companyCode);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Call Center',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text('Passengers and dispatcher contact history',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear all logs?'),
                  content: const Text('This will delete all call history.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await widget.callService.clearCallLogs();
                        _refreshCallLogs();
                      },
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<CallLog>>(
        future: _callLogsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final logs = snapshot.data ?? [];

          final topSection = [
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFFB923C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.24),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.support_agent,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dispatcher.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dispatcher.phoneNumber,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFB45309),
                    ),
                    onPressed: () async {
                      await widget.callService.placeCall(
                        contactName: dispatcher.name,
                        phoneNumber: dispatcher.phoneNumber,
                      );
                      _refreshCallLogs();
                    },
                    icon: const Icon(Icons.call),
                    label: const Text('Call'),
                  ),
                ],
              ),
            ),
          ];

          if (logs.isEmpty) {
            return Center(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...topSection,
                  const SizedBox(height: 40),
                  Icon(Icons.phone_disabled, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Center(
                    child: Text('No call history',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                      child: Text(
                          'Dispatcher and passenger calls will appear here')),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: logs.length + 1,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              if (index == 0) {
                return topSection.first;
              }

              final log = logs[index - 1];
              final isIncoming = log.direction == 'incoming';

              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: (isIncoming ? Colors.green : Colors.blue)
                        .withValues(alpha: 0.18),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isIncoming ? Colors.green : Colors.blue,
                    child: Icon(
                      isIncoming ? Icons.call_received : Icons.call_made,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(log.passengerName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log.phoneNumber,
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        '${log.callTime.hour.toString().padLeft(2, '0')}:${log.callTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (log.duration.inSeconds > 0)
                        Text(
                          '${log.duration.inMinutes}m ${log.duration.inSeconds % 60}s',
                          style: const TextStyle(fontSize: 11),
                        ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.call),
                    onPressed: () => _makeCall(log.phoneNumber),
                  ),
                  onTap: () => _makeCall(log.phoneNumber),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
