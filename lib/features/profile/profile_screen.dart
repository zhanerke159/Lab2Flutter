import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'photo_outcome.dart';
import 'photo_source.dart';
import 'profile_avatar.dart';
import 'profile_notifier.dart';
import '../../core/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ProfileNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileAvatar(path: notifier.photoPath),
            const SizedBox(height: 16),
            if (notifier.username != null) ...[
              Text(
                notifier.username!,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: notifier.busy ? null : () => _choose(context),
              icon: notifier.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_camera),
              label: const Text('Change photo'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.about),
              icon: const Icon(Icons.info_outline),
              label: const Text('About'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final notifier = context.read<ProfileNotifier>();
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    // Cancel (закрыли шторку) даёт null.
    if (source == null || !context.mounted) return;
    final outcome = await notifier.change(source);
    if (!context.mounted) return;
    await _report(context, outcome, notifier);
  }

  Future<void> _report(
    BuildContext context,
    PhotoOutcome outcome,
    ProfileNotifier notifier,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (outcome) {
      case PhotoOutcome.picked:
        messenger.showSnackBar(const SnackBar(content: Text('Photo updated')));
      case PhotoOutcome.cancelled:
        break;
      case PhotoOutcome.denied:
        messenger.showSnackBar(
          const SnackBar(content: Text('Camera permission is needed.')),
        );
      case PhotoOutcome.permanentlyDenied:
        final open = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Camera is blocked'),
            content: const Text('Allow the camera in the app settings.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Not now'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        if (open == true) await notifier.openSettings();
    }
  }
}
