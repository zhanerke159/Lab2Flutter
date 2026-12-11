import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../auth/sign_out_button.dart';
import 'photo_outcome.dart';
import 'photo_source.dart';
import 'profile_header.dart';
import 'profile_notifier.dart';
import 'edit_name_dialog.dart';
import 'profile_stats.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ProfileNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeader(
            photoPath: notifier.photoPath,
            username: notifier.username,
            busy: notifier.busy,
            onChangePhoto: () => _choose(context),
          ),
          const SizedBox(height: 24),
          const ProfileStats(),
          const SizedBox(height: 24),
          Card.outlined(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit name'),
                  onTap: () => _editName(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shopping_cart_outlined),
                  title: const Text('Shopping list'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.shopping),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.about),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Sign out'),
                  onTap: () => _confirmSignOut(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await signOutAndOpenLogin(context);
  }

  Future<void> _editName(BuildContext context) async {
    final notifier = context.read<ProfileNotifier>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(initial: notifier.username),
    );
    if (name == null) return;
    await notifier.setUsername(name);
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
