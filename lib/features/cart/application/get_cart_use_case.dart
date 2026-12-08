import 'package:flutter_practice/features/cart/domain/cart_item.dart';
import 'package:flutter_practice/features/cart/domain/cart_repository.dart';

class GetCartUseCase {
  final CartRepository repository;

  const new({required this.repository});

  Future<List<CartItem>> execute() => repository.getCart();
}
