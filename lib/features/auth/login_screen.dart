import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/app_routes.dart';
import '../profile/profile_notifier.dart';
import 'auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthNotifier>().busy;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  _usernameField(),
                  const SizedBox(height: 16),
                  _passwordField(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy ? null : _submit,
                      child: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _usernameField() {
    return TextFormField(
      controller: _username,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Username',
        helperText: 'Test user: emilys',
        border: OutlineInputBorder(),
      ),
      validator: (value) => (value == null || value.trim().isEmpty)
          ? 'Enter your username'
          : null,
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _password,
      obscureText: _hidden,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        labelText: 'Password',
        helperText: 'Test password: emilyspass',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Enter your password' : null,
    );
  }

  String _message(ApiException error) => error is ClientException
      ? 'Wrong username or password.'
      : apiErrorText(error);

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    final auth = context.read<AuthNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final username = _username.text.trim();
      await auth.signIn(username, _password.text);
      if (!mounted) return;
      await context.read<ProfileNotifier>().setUsername(username);
      if (!mounted) return;
      unawaited(
        navigator.pushNamedAndRemoveUntil(AppRoutes.catalogue, (_) => false),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_message(error))));
    }
  }
}
