import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_controller.dart';

class FareMeterScreen extends StatelessWidget {
  const FareMeterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final config = app.companyConfig;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fare Meter'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: config == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D47A1).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFF0D47A1).withValues(alpha: 0.24),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Company ${config.companyCode}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Fare meter rates for this company are shown below.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _rateTile('Base Fare',
                        app.formatCurrency(config.fareMeterBaseFare)),
                    _rateTile(
                        'Per Km', app.formatCurrency(config.fareMeterPerKm)),
                    _rateTile('Per Minute',
                        app.formatCurrency(config.fareMeterPerMinute)),
                    _rateTile('Minimum Fare',
                        app.formatCurrency(config.fareMeterMinimum)),
                    const SizedBox(height: 18),
                    Text(
                      'Pickup / drop radius: ${config.pickupDropoffRadiusMeters}m',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _rateTile(String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
