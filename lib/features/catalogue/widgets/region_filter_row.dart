import 'package:flutter/material.dart';

class RegionFilterRow extends StatelessWidget {
  const RegionFilterRow({
    super.key,
    required this.selectedRegion,
    required this.onSelected,
  });

  static const List<String> regions = [
    'All',
    'Asia',
    'Europe',
    'Americas',
    'Africa',
    'Oceania',
  ];

  final String selectedRegion;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: regions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final region = regions[index];
          return ChoiceChip(
            label: Text(region),
            selected: selectedRegion == region,
            onSelected: (_) => onSelected(region),
          );
        },
      ),
    );
  }
}
