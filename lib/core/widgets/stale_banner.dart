import 'package:flutter/material.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRetry, this.savedAt, this.now});

  final VoidCallback onRetry;
  final DateTime? savedAt;
  final DateTime? now;

  String get _detail {
    final saved = savedAt;
    if (saved == null) {
      return 'Showing saved countries while offline.';
    }
    final minutes = (now ?? DateTime.now()).difference(saved).inMinutes;
    if (minutes <= 0) return 'Saved just now · offline.';
    if (minutes < 60) return 'Saved ${minutes}m ago · offline.';
    final hours = minutes ~/ 60;
    return 'Saved ${hours}h ago · offline.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 18, color: scheme.onTertiaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _detail,
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
