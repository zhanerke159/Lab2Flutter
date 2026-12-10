import 'dart:async';

import 'package:material_ui/material_ui.dart';

class CatalogueSearchField extends StatefulWidget {
  const CatalogueSearchField({
    super.key,
    required this.initialText,
    required this.onSubmitted,
    this.debounce = const Duration(milliseconds: 400),
  });

  final String initialText;
  final ValueChanged<String> onSubmitted;
  final Duration debounce;

  @override
  State<CatalogueSearchField> createState() => _CatalogueSearchFieldState();
}

class _CatalogueSearchFieldState extends State<CatalogueSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Каждое нажатие сбрасывает таймер: запрос уйдёт только после паузы.
  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onSubmitted(text));
  }

  /// Enter: ждать паузу не нужно, отправляем сразу.
  void _onSubmitted(String text) {
    _timer?.cancel();
    widget.onSubmitted(text);
  }

  void _clear() {
    _controller.clear();
    _onSubmitted('');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: _onChanged,
        onSubmitted: _onSubmitted,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: 'Search meals',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.close),
            onPressed: _clear,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
