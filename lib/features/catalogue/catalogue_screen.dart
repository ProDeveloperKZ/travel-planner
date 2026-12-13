import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import 'catalogue_detail_screen.dart';
import 'catalogue_model.dart';
import 'country.dart';
import 'widgets/country_card.dart';
import 'widgets/country_search_bar.dart';
import 'widgets/region_filter_row.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key, this.onAddToTrips});

  final void Function(Country country)? onAddToTrips;

  void _openDetail(BuildContext context, Country country) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => CatalogueDetailScreen(
            country: country,
            onAddToTrips: onAddToTrips,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, CatalogueModel model) {
    if (model.loading && model.items.isEmpty) {
      return const LoadingView(label: 'Loading countries...');
    }
    if (model.error != null && model.items.isEmpty) {
      return ApiErrorView(
        error: model.error!,
        onRetry: () => unawaited(model.load()),
      );
    }
    if (model.items.isEmpty) {
      return EmptyStateView(
        message: 'No countries matched your search or region.',
        actionLabel: 'Reset filters',
        onAction: () => unawaited(model.setRegion('All')),
      );
    }
    return _CountriesCollectionView(
      items: model.items,
      onRefresh: model.load,
      onSelect: (c) => _openDetail(context, c),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Column(
      children: [
        CountrySearchBar(
          initialQuery: model.query,
          onChanged: model.setQueryDebounced,
          onSubmitted: (q) => unawaited(model.submitSearch(q)),
        ),
        RegionFilterRow(
          selectedRegion: model.region,
          onSelected: (r) => unawaited(model.setRegion(r)),
        ),
        if (model.fromCache)
          StaleBanner(
            savedAt: model.cacheSavedAt,
            onRetry: () => unawaited(model.load()),
          ),
        Expanded(child: _buildContent(context, model)),
      ],
    );
  }
}

class _CountriesCollectionView extends StatelessWidget {
  const _CountriesCollectionView({
    required this.items,
    required this.onRefresh,
    required this.onSelect,
  });

  final List<Country> items;
  final Future<void> Function() onRefresh;
  final void Function(Country country) onSelect;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            final crossAxisCount = constraints.maxWidth >= 900 ? 3 : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                mainAxisExtent: 86,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => CountryCard(
                country: items[i],
                onTap: () => onSelect(items[i]),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) =>
                CountryCard(country: items[i], onTap: () => onSelect(items[i])),
          );
        },
      ),
    );
  }
}
