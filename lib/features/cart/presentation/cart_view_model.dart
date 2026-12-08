import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_practice/features/cart/application/remove_from_cart_use_case.dart';
import 'package:flutter_practice/features/cart/application/update_cart_quantity_use_case.dart';
import 'package:flutter_practice/features/cart/domain/cart_item.dart';
import 'package:flutter_practice/features/cart/presentation/cart_state.dart';

class CartViewModel extends Cubit<CartState> {
  final GetCartUseCase getCartUseCase;
  final UpdateCartQuantityUseCase updateCartQuantityUseCase;
  final RemoveFromCartUseCase removeFromCartUseCase;

  CartViewModel({
    required this.getCartUseCase,
    required this.updateCartQuantityUseCase,
    required this.removeFromCartUseCase,
  }) : super(const CartLoading());

  Future<void> loadCart() async {
    emit(const CartLoading());
    await _refresh();
  }

  Future<void> increment(CartItem item) => _update(
    () => updateCartQuantityUseCase.execute(item.itemId, item.quantity + 1),
  );

  Future<void> decrement(CartItem item) => _update(
    () => updateCartQuantityUseCase.execute(item.itemId, item.quantity - 1),
  );

  Future<void> remove(CartItem item) =>
      _update(() => removeFromCartUseCase.execute(item.itemId));

  /// Ejecuta el cambio y recarga. Si el servidor lo rechaza (p. ej. sin
  /// stock), igual recarga: la lista vuelve a mostrar la cantidad real.
  Future<void> _update(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
    await _refresh();
  }

  /// Vuelve a pedir el carrito al servidor (fuente de verdad) sin mostrar
  /// el spinner, para que +/- no haga parpadear la lista.
  Future<void> _refresh() async {
    try {
      final items = await getCartUseCase.execute();
      emit(CartSuccess(items));
    } catch (e) {
      emit(CartFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
