import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';
import '../../notifications/data/job_notification_service.dart';
import '../../notifications/domain/job_notification.dart';
import '../data/call_service.dart';
import '../domain/dispatcher_contact.dart';

class DispatcherDeskScreen extends StatefulWidget {
  const DispatcherDeskScreen({super.key});

  @override
  State<DispatcherDeskScreen> createState() => _DispatcherDeskScreenState();
}

class _DispatcherDeskScreenState extends State<DispatcherDeskScreen> {
  int _refreshTick = 0;

  void _refresh() {
    setState(() {
      _refreshTick++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final session = app.session;
    final callService = context.read<CallService>();
    final notificationService = context.read<JobNotificationService>();
    final messenger = ScaffoldMessenger.of(context);
    final dispatcher =
        callService.getDispatcherContact(companyCode: session?.companyCode);
    final driverId = session?.driverId ?? '';

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5E35B1), Color(0xFF7E57C2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dispatcher Desk',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              'Driver callback line, office updates, and dispatch contact',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      body: ListView(
        key: ValueKey(_refreshTick),
        padding: const EdgeInsets.all(16),
        children: [
          _HeroCard(dispatcher: dispatcher),
          const SizedBox(height: 16),
          _DriverLineCard(
            driverId: session?.driverId ?? 'Unknown Driver',
            mobile: session?.mobile ?? 'No registered mobile',
            companyCode: session?.companyCode ?? 'N/A',
          ),
          const SizedBox(height: 16),
          _QuickActions(
            onIncomingCallLogged: () async {
              await callService.logIncomingDispatcherCall(
                phoneNumber: dispatcher.phoneNumber,
              );
              await notificationService.sendDemoNotification(
                driverId: driverId,
                type: JobNotificationType.jobAccepted,
                body:
                    'Dispatcher called your driver line and confirmed your next assignment.',
              );
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('Dispatcher callback logged.')),
              );
              _refresh();
            },
            onOfficeUpdateSent: () async {
              await notificationService.sendDemoNotification(
                driverId: driverId,
                type: JobNotificationType.jobOffer,
                body:
                    'New office update: proceed to terminal pickup zone B in 8 minutes.',
              );
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Dispatcher update sent to driver inbox.'),
                ),
              );
              _refresh();
            },
          ),
          const SizedBox(height: 16),
          _OfficeInbox(
            driverId: driverId,
            notificationService: notificationService,
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.dispatcher});

  final DispatcherContact dispatcher;

  @override
  Widget build(BuildContext context) {
    final callService = context.read<CallService>();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5E35B1), Color(0xFF311B92)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF311B92).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: Colors.white,
                  size: 28,
                ),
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
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dispatcher.region,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoPill(icon: Icons.call, label: dispatcher.phoneNumber),
              _InfoPill(
                icon: Icons.numbers,
                label: 'Ext ${dispatcher.extension}',
              ),
              _InfoPill(icon: Icons.schedule, label: dispatcher.officeHours),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF311B92),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            ),
            onPressed: () async {
              await callService.placeCall(
                contactName: dispatcher.name,
                phoneNumber: dispatcher.phoneNumber,
              );
            },
            icon: const Icon(Icons.call),
            label: const Text('Call Dispatcher Now'),
          ),
        ],
      ),
    );
  }
}

class _DriverLineCard extends StatelessWidget {
  const _DriverLineCard({
    required this.driverId,
    required this.mobile,
    required this.companyCode,
  });

  final String driverId;
  final String mobile;
  final String companyCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dispatcher Callback Line',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dispatcher can call this registered driver number from the office workflow or admin app.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          _MetaRow(label: 'Driver ID', value: driverId),
          _MetaRow(label: 'Company', value: companyCode),
          _MetaRow(label: 'Registered mobile', value: mobile),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onIncomingCallLogged,
    required this.onOfficeUpdateSent,
  });

  final Future<void> Function() onIncomingCallLogged;
  final Future<void> Function() onOfficeUpdateSent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            color: const Color(0xFF00897B),
            icon: Icons.phone_forwarded,
            title: 'Dispatcher Called Driver',
            subtitle: 'Log an incoming office call on the driver line',
            onTap: onIncomingCallLogged,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            color: const Color(0xFFF4511E),
            icon: Icons.campaign_outlined,
            title: 'Send Driver Update',
            subtitle: 'Push a dispatch instruction into the inbox',
            onTap: onOfficeUpdateSent,
          ),
        ),
      ],
    );
  }
}

class _OfficeInbox extends StatelessWidget {
  const _OfficeInbox({
    required this.driverId,
    required this.notificationService,
  });

  final String driverId;
  final JobNotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<JobNotification>>(
      future: notificationService.getDriverNotifications(driverId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <JobNotification>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Office Inbox',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text('No office updates yet.'),
              )
            else
              ...items.map((item) {
                final notificationType = JobNotificationType.values.firstWhere(
                  (candidate) => candidate.value == item.type,
                  orElse: () => JobNotificationType.jobOffer,
                );
                final color = notificationType.getColor();

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: item.isRead ? 0.06 : 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: color.withValues(alpha: 0.22)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child:
                            Icon(_iconForType(notificationType), color: color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(item.body),
                            const SizedBox(height: 8),
                            Text(
                              _formatTimestamp(item.timestamp),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  IconData _iconForType(JobNotificationType type) {
    switch (type) {
      case JobNotificationType.jobOffer:
        return Icons.local_taxi_outlined;
      case JobNotificationType.jobAccepted:
        return Icons.check_circle_outline;
      case JobNotificationType.tripStarted:
        return Icons.route_outlined;
      case JobNotificationType.arrived:
        return Icons.location_on_outlined;
      case JobNotificationType.tripCompleted:
        return Icons.flag_outlined;
      case JobNotificationType.driverRejected:
        return Icons.cancel_outlined;
      case JobNotificationType.driverCancelled:
        return Icons.block_outlined;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
