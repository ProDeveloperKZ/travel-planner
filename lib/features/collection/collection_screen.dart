import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/api_error_view.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_view.dart';
import 'collection_model.dart';
import 'trip.dart';
import 'trip_form_screen.dart';
import 'widgets/trip_card.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Future<void> _openForm(BuildContext context, {Trip? existing}) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(existing: existing),
      ),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved "${saved.title}".')));
  }

  Future<void> _confirmAndDelete(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Remove "${trip.title}" from your collection?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<CollectionModel>().deleteTrip(trip.id);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _buildBody(BuildContext context, CollectionModel model) {
    if (model.loading && model.items.isEmpty) {
      return const LoadingView(label: 'Loading your trips...');
    }
    if (model.error != null && model.items.isEmpty) {
      return ApiErrorView(
        error: model.error!,
        onRetry: () => unawaited(model.load()),
      );
    }
    if (model.items.isEmpty) {
      return EmptyStateView(
        icon: Icons.luggage_outlined,
        message: 'No trips planned yet. Add your first adventure!',
        actionLabel: 'Plan a trip',
        onAction: () => unawaited(_openForm(context)),
      );
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: model.items.length,
        itemBuilder: (context, i) {
          final trip = model.items[i];
          return TripCard(
            trip: trip,
            onTap: () => unawaited(_openForm(context, existing: trip)),
            onDelete: () => unawaited(_confirmAndDelete(context, trip)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CollectionModel>();
    return Scaffold(
      body: _buildBody(context, model),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_openForm(context)),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
    );
  }
}
