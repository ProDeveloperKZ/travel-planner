import 'dart:async';

import 'package:flutter/material.dart';

import 'features/account/settings_screen.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/country.dart';
import 'features/collection/collection_screen.dart';
import 'features/collection/trip.dart';
import 'features/collection/trip_form_screen.dart';
import 'features/collection/widgets/trip_count_badge.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const List<String> _titles = [
    'Explore Countries',
    'My Trips',
    'Settings',
  ];

  Future<void> _addCountryToTrips(Country country) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(
          initialCountry: country.name,
          initialCountryCode: country.alpha3Code,
        ),
      ),
    );
    if (saved == null || !mounted) return;
    setState(() => _index = 1);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Planned "${saved.title}".')));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CatalogueScreen(
        onAddToTrips: (country) => unawaited(_addCountryToTrips(country)),
      ),
      const CollectionScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: TripCountBadge(icon: Icons.luggage_outlined),
            selectedIcon: TripCountBadge(icon: Icons.luggage),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
