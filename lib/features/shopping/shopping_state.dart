import '../../core/api/api_exception.dart';
import 'shopping_list.dart';

sealed class ShoppingState {
  const ShoppingState();
}

final class ShoppingLoading extends ShoppingState {
  const ShoppingLoading();
}

final class ShoppingLoaded extends ShoppingState {
  const ShoppingLoaded(this.items, this.groups);

  /// Общий список (режим All).
  final List<ShoppingItem> items;

  /// Список по блюдам (режим By meal).
  final List<ShoppingGroup> groups;

  bool get isEmpty => items.isEmpty;
}

final class ShoppingFailed extends ShoppingState {
  const ShoppingFailed(this.error);

  final ApiException error;
}
