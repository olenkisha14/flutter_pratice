/// Entidad Comment: una reseña de un item.
class Comment {
  final int id;
  final int itemId;
  final String userName;
  final String text;
  final int rating; // 1..5

  /// null si el API no manda fecha o viene en un formato inesperado.
  final DateTime? createdAt;

  const new({
    required this.id,
    required this.itemId,
    required this.userName,
    required this.text,
    required this.rating,
    this.createdAt,
  });
}
