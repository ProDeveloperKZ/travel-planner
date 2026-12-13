import 'package:flutter/material.dart';

import '../country.dart';

class CountryCultureCard extends StatelessWidget {
  const CountryCultureCard({
    super.key,
    required this.country,
    required this.onOpenMap,
  });

  final Country country;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: const Text('Currency'),
            subtitle: Text(country.primaryCurrencyLabel),
          ),
          ListTile(
            leading: const Icon(Icons.translate_outlined),
            title: const Text('Languages'),
            subtitle: Text(country.languagesSummary),
          ),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Timezones'),
            subtitle: Text(
              country.timezones.isEmpty ? 'N/A' : country.timezones.join(', '),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Open on map'),
            subtitle: Text(country.mapUrl),
            trailing: const Icon(Icons.open_in_new),
            onTap: onOpenMap,
          ),
        ],
      ),
    );
  }
}
