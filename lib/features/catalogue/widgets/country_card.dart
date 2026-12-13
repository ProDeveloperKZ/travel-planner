import 'package:flutter/material.dart';

import '../country.dart';

class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country, required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            country.flagEmoji ?? country.alpha2Code,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(country.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${country.capital ?? 'No capital'} · ${country.region}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          country.alpha3Code,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
