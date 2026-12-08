/// Body de POST /api/favorites.
/// 📡 JSON: { "itemId": 3, "isFavorite": true }   (false = quitar)
/// Si tu API usa POST para agregar y DELETE /favorites/{id} para quitar,
/// cambia FavoriteApi.setFavorite (este DTO solo serviría para el POST).
class FavoriteUpdateRequestDto {
  final int itemId;
  final bool isFavorite;

  const new({required this.itemId, required this.isFavorite});

  Map<String, dynamic> toJson() => {'itemId': itemId, 'isFavorite': isFavorite};
}
