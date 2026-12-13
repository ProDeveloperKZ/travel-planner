import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../collection_model.dart';

class TripCountBadge extends StatelessWidget {
  const TripCountBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // Use select instead of watch so this badge only rebuilds when the trip
    // count changes, ignoring unrelated loading/mutating state updates.
    final count = context.select<CollectionModel, int>(
      (model) => model.items.length,
    );
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(icon),
    );
  }
}
