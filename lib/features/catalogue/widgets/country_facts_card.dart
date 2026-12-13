import 'package:flutter/material.dart';

import '../country.dart';

class CountryFactsCard extends StatelessWidget {
  const CountryFactsCard({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final density = country.density;
    final areaText = country.area == null
        ? 'N/A'
        : '${country.area!.toStringAsFixed(0)} km²';
    final densityText = density == null
        ? 'N/A'
        : '${density.toStringAsFixed(1)} / km²';

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.location_city_outlined),
            title: const Text('Capital'),
            subtitle: Text(country.capital ?? 'N/A'),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Region'),
            subtitle: Text(
              country.subregion.isEmpty
                  ? country.region
                  : '${country.region} · ${country.subregion}',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text('Population & Density'),
            subtitle: Text(
              '${country.population} ($densityText, area $areaText)',
            ),
          ),
        ],
      ),
    );
  }
}
