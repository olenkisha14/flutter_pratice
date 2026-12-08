/// Forma exacta de cada ítem en GET /api/cart:
/// 📡 JSON:
///   { "count": 1, "total": 79.8, "results": [
///       { "itemId": 1, "title": "...", "price": 39.9, "image": "...", "quantity": 2 } ] }
class CartItemDto {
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

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    return CartItemDto(
      itemId:
          json['itemId'], //     📡 p. ej. json['productId'] / json['bookId']
      title: json['title'] ?? '',
      price: (json['price'] as num? ?? 0).toDouble(), // 📡 acepta int o double
      image: json['image'] ?? '', // 📡 p. ej. json['cover']
      quantity: json['quantity'] ?? 0,
    );
  }
}
