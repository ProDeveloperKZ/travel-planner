import 'dart:io';

import 'package:flutter/material.dart';

class ProfilePhotoCard extends StatelessWidget {
  const ProfilePhotoCard({
    super.key,
    required this.avatarPath,
    required this.onChoosePhoto,
    required this.onClearPhoto,
  });

  final String? avatarPath;
  final VoidCallback onChoosePhoto;
  final VoidCallback onClearPhoto;

  @override
  Widget build(BuildContext context) {
    final hasFile = avatarPath != null && File(avatarPath!).existsSync();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: hasFile ? FileImage(File(avatarPath!)) : null,
              child: hasFile
                  ? null
                  : const Icon(Icons.person_outline, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Traveller profile',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    hasFile ? 'Photo saved offline' : 'No profile photo yet',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onChoosePhoto, child: const Text('Photo')),
            if (hasFile)
              IconButton(
                tooltip: 'Remove photo',
                onPressed: onClearPhoto,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
