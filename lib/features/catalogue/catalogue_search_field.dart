import 'package:material_ui/material_ui.dart';

/// Поле поиска: запрос уходит, когда нажали Done/Search на клавиатуре.
class CatalogueSearchField extends StatefulWidget {
  const CatalogueSearchField({
    super.key,
    required this.initialText,
    required this.onSubmitted,
  });

  final String initialText;
  final ValueChanged<String> onSubmitted;

  @override
  State<CatalogueSearchField> createState() => _CatalogueSearchFieldState();
}

class _CatalogueSearchFieldState extends State<CatalogueSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSubmitted,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          hintText: 'Search meals',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
