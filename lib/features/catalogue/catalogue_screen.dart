import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'catalogue_body.dart';
import 'catalogue_notifier.dart';
import 'catalogue_search_field.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch только в build: экран перерисуется при смене состояния.
    final notifier = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Meals')),
      body: Column(
        children: [
          CatalogueSearchField(
            initialText: notifier.query,
            // read в колбэке: подписываться на изменения тут не нужно.
            onSubmitted: context.read<CatalogueNotifier>().search,
          ),
          Expanded(child: CatalogueBody(state: notifier.state)),
        ],
      ),
    );
  }
}
