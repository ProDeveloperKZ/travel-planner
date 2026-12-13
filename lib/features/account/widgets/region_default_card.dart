import 'package:flutter/material.dart';

import '../../catalogue/widgets/region_filter_row.dart';

class RegionDefaultCard extends StatelessWidget {
  const RegionDefaultCard({
    super.key,
    required this.selectedRegion,
    required this.onChanged,
  });

  final String selectedRegion;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.public_outlined),
        title: const Text('Default catalogue region'),
        subtitle: Text(selectedRegion),
        trailing: DropdownButton<String>(
          value: RegionFilterRow.regions.contains(selectedRegion)
              ? selectedRegion
              : 'All',
          underline: const SizedBox.shrink(),
          items: [
            for (final r in RegionFilterRow.regions)
              DropdownMenuItem(value: r, child: Text(r)),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}
