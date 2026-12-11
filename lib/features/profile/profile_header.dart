import 'package:material_ui/material_ui.dart';

import 'profile_avatar.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.photoPath,
    required this.username,
    required this.busy,
    required this.onChangePhoto,
  });

  final String? photoPath;
  final String? username;
  final bool busy;
  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = username;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.primary, width: 3),
          ),
          child: ProfileAvatar(path: photoPath, radius: 60),
        ),
        const SizedBox(height: 16),
        if (name != null) ...[
          Text(name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: busy ? null : onChangePhoto,
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.photo_camera),
          label: const Text('Change photo'),
        ),
      ],
    );
  }
}
