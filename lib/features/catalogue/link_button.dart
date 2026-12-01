import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Кнопка, открывающая https-ссылку во внешнем приложении.
/// Результат launchUrl проверяется: нет приложения — понятное сообщение.
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    required this.url,
    this.icon = Icons.open_in_new,
  });

  final String label;
  final String url;
  final IconData icon;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      _showError(context);
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) _showError(context);
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Could not open the link')));
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _open(context),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
