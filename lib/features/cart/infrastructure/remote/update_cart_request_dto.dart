/// Body de POST /api/cart.
/// 📡 JSON: { "itemId": 1, "quantity": 2 }
/// quantity > 0 → crea o actualiza · quantity = 0 → elimina.
class UpdateCartRequestDto {
  final int itemId;
  final int quantity;

  const new({required this.itemId, required this.quantity});

  Map<String, dynamic> toJson() => {
    'itemId': itemId, // 📡 nombre de la clave que pide el API
    'quantity': quantity,
  };
}
