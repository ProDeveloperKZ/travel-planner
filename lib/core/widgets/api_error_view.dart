import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ApiErrorView extends StatelessWidget {
  const ApiErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  (IconData, String) get _presentation => switch (error) {
    NoConnectionException() => (Icons.wifi_off, 'No connection'),
    UnauthorizedException() => (Icons.lock_outline, 'Session expired'),
    NotFoundException() => (Icons.search_off, 'Not found'),
    ServerException(:final statusCode) => (
      Icons.cloud_off,
      'Server error ($statusCode)',
    ),
    BadResponseException() => (Icons.error_outline, 'Unexpected response'),
    CancelledException() => (Icons.cancel_outlined, 'Request cancelled'),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, title) = _presentation;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
