import 'package:flutter_practice/features/cart/domain/cart_item.dart';

sealed class CartState {
  const CartState();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartSuccess extends CartState {
  final List<CartItem> items;

  const CartSuccess(this.items);

  /// Total del carrito (se muestra en la parte inferior).
  double get total => items.fold<double>(0, (sum, item) => sum + item.subtotal);
}

class CartFailure extends CartState {
  final String message;

  const CartFailure(this.message);
}
