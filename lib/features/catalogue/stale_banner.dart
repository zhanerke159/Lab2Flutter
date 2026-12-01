import 'package:material_ui/material_ui.dart';

/// Баннер «данные из кэша». Показывается только когда нет сети.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: const Text('Offline: showing saved meals'),
      leading: const Icon(Icons.cloud_off),
      actions: const [SizedBox.shrink()],
    );
  }
}
