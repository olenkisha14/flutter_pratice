import 'package:flutter_practice/features/cart/domain/cart_repository.dart';

class RemoveFromCartUseCase {
  final CartRepository repository;

  const new({required this.repository});

  /// En este API, eliminar = poner la cantidad en 0.
  Future<void> execute(int itemId) => repository.setQuantity(itemId, 0);
}
