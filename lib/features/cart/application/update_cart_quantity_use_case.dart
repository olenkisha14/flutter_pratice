import 'package:flutter_practice/features/cart/domain/cart_repository.dart';

/// Botones +/- del carrito.
class UpdateCartQuantityUseCase {
  final CartRepository repository;

  const new({required this.repository});

  /// Si la cantidad baja de 1, el item se elimina (quantity = 0).
  Future<void> execute(int itemId, int quantity) {
    return repository.setQuantity(itemId, quantity < 0 ? 0 : quantity);
  }
}
