import '../../core/api/api_exception.dart';
import 'shopping_list.dart';

sealed class ShoppingState {
  const ShoppingState();
}

final class ShoppingLoading extends ShoppingState {
  const ShoppingLoading();
}

final class ShoppingLoaded extends ShoppingState {
  const ShoppingLoaded(this.items);

  final List<ShoppingItem> items;

  bool get isEmpty => items.isEmpty;
}

final class ShoppingFailed extends ShoppingState {
  const ShoppingFailed(this.error);

  final ApiException error;
}
