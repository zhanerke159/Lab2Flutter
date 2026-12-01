import 'package:material_ui/material_ui.dart';

/// Картинка блюда с заглушкой, если её нет или она не загрузилась.
/// TheMealDB отдаёт размеры: small, medium, large (добавляются к ссылке).
class MealImage extends StatelessWidget {
  const MealImage({
    super.key,
    required this.url,
    required this.height,
    this.width,
    this.variant = 'small',
  });

  final String? url;
  final double height;
  final double? width;
  final String variant;

  @override
  Widget build(BuildContext context) {
    final placeholder = SizedBox(
      width: width,
      height: height,
      child: const Icon(Icons.restaurant),
    );
    final thumb = url;
    if (thumb == null) return placeholder;
    return Image.network(
      '$thumb/$variant',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
