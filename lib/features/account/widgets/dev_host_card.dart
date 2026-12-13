import 'package:flutter/material.dart';

class DevHostCard extends StatelessWidget {
  const DevHostCard({super.key, required this.activeHost, required this.onTap});

  final String activeHost;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        key: const ValueKey('dev-trips-host-tile'),
        leading: const Icon(Icons.developer_mode),
        title: const Text('Developer: Trips API host'),
        subtitle: Text(activeHost),
        trailing: const Icon(Icons.edit_outlined),
        onTap: onTap,
      ),
    );
  }
}

Future<String?> showDevTripsHostDialog(
  BuildContext context, {
  required String currentHost,
  required String defaultHost,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) =>
        _DevTripsHostDialog(currentHost: currentHost, defaultHost: defaultHost),
  );
}

class _DevTripsHostDialog extends StatefulWidget {
  const _DevTripsHostDialog({
    required this.currentHost,
    required this.defaultHost,
  });

  final String currentHost;
  final String defaultHost;

  @override
  State<_DevTripsHostDialog> createState() => _DevTripsHostDialogState();
}

class _DevTripsHostDialogState extends State<_DevTripsHostDialog> {
  late final TextEditingController _controller;

  static const List<String> _presets = [
    '10.0.2.2:3000',
    'localhost:3000',
    'example.invalid',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentHost);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Developer: Trips API host'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final preset in _presets)
                ActionChip(
                  label: Text(preset),
                  onPressed: () => Navigator.of(context).pop(preset),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Custom host',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text('Reset (${widget.defaultHost})'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
