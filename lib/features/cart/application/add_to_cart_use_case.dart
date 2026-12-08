import 'package:flutter_practice/features/cart/domain/cart_repository.dart';

class AddToCartUseCase {
  final CartRepository repository;

  const new({required this.repository});

  /// Lógica de negocio: "si ya existe, incrementar la cantidad".
  /// El API FIJA la cantidad (no suma), así que primero vemos cuánto había.
  Future<void> execute(int itemId, int quantity) async {
    final cart = await repository.getCart();
    int current = 0;
    for (final item in cart) {
      if (item.itemId == itemId) current = item.quantity;
    }
    await repository.setQuantity(itemId, current + quantity);
  }
}
