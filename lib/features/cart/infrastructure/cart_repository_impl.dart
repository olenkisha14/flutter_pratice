import 'package:flutter_practice/features/cart/domain/cart_item.dart';
import 'package:flutter_practice/features/cart/domain/cart_repository.dart';
import 'package:flutter_practice/features/cart/infrastructure/remote/cart_api.dart';
import 'package:flutter_practice/features/cart/infrastructure/remote/update_cart_request_dto.dart';

class CartRepositoryImpl implements CartRepository {
  final CartApi api;

  const new({required this.api});

  @override
  Future<List<CartItem>> getCart() async {
    final dtos = await api.getCart();
    return dtos
        .map(
          (dto) => CartItem(
            itemId: dto.itemId,
            title: dto.title,
            price: dto.price,
            image: dto.image,
            quantity: dto.quantity,
          ),
        )
        .toList();
  }

  @override
  Future<void> setQuantity(int itemId, int quantity) {
    return api.updateItem(
      UpdateCartRequestDto(itemId: itemId, quantity: quantity),
    );
  }
}
