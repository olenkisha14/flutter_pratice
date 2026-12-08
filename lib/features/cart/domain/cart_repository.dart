import 'package:flutter_practice/features/cart/domain/cart_item.dart';

/// En este API el carrito vive en el SERVIDOR (requiere token).
/// Si en tu examen el carrito es local (TiendaGo), el contrato es el mismo:
/// solo cambia la implementación (CartDao en vez de CartApi). Esa es la
/// ventaja de tener el contrato en domain.
abstract class CartRepository {
  Future<List<CartItem>> getCart();

  /// Fija la cantidad de un item. quantity = 0 → lo quita del carrito.
  Future<void> setQuantity(int itemId, int quantity);
}
