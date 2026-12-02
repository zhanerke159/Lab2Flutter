import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import 'auth_notifier.dart';

/// Выход: удаляет токен и возвращает на экран входа.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Sign out',
      icon: const Icon(Icons.logout),
      onPressed: () => _signOut(context),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthNotifier>();
    final navigator = Navigator.of(context);
    await auth.signOut();
    unawaited(navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false));
  }
}