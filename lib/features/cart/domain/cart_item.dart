/// Entidad: un item dentro del carrito.
class CartItem {
  final int itemId;
  final String title;
  final double price;
  final String image;
  final int quantity;

  const new({
    required this.itemId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });

  /// Regla de negocio simple que pertenece a la entidad.
  double get subtotal => price * quantity;
}
