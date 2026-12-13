import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';
import 'widgets/country_culture_card.dart';
import 'widgets/country_facts_card.dart';
import 'widgets/country_hero_header.dart';

class CatalogueDetailScreen extends StatefulWidget {
  const CatalogueDetailScreen({
    super.key,
    required this.country,
    this.onAddToTrips,
    this.launcher,
  });

  final Country country;
  final void Function(Country country)? onAddToTrips;
  final Future<bool> Function(Uri uri)? launcher;

  @override
  State<CatalogueDetailScreen> createState() => _CatalogueDetailScreenState();
}

class _CatalogueDetailScreenState extends State<CatalogueDetailScreen> {
  final Completer<void> _cancel = Completer<void>();
  late Country _country;

  @override
  void initState() {
    super.initState();
    _country = widget.country;
    unawaited(_refreshDetail());
  }

  Future<void> _refreshDetail() async {
    try {
      final repo = context.read<CountryRepository>();
      final fresh = await repo.getByCode(
        _country.alpha3Code,
        cancelTrigger: _cancel.future,
      );
      if (!mounted) return;
      setState(() => _country = fresh);
    } on CancelledException {
      return;
    } on ApiException {
      return;
    } on ProviderNotFoundException {
      return;
    }
  }

  @override
  void dispose() {
    if (!_cancel.isCompleted) {
      _cancel.complete();
    }
    super.dispose();
  }

  Future<void> _openMap() async {
    final uri = Uri.parse(_country.mapUrl);
    final open = widget.launcher ?? launchUrl;
    final launched = await open(uri);
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open map link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_country.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CountryHeroHeader(country: _country),
          const SizedBox(height: 12),
          CountryFactsCard(country: _country),
          const SizedBox(height: 12),
          CountryCultureCard(
            country: _country,
            onOpenMap: () => unawaited(_openMap()),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: widget.onAddToTrips == null
                ? null
                : () => widget.onAddToTrips!(_country),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add to my trips'),
          ),
        ],
      ),
    );
  }
}
