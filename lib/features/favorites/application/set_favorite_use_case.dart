import 'package:flutter_practice/features/favorites/domain/favorite_repository.dart';

/// Marca (true) o desmarca (false) un favorito. Lo usan el ❤️ del detalle
/// y el "eliminar" de la pantalla de favoritos.
class SetFavoriteUseCase {
  final FavoriteRepository repository;

  const new({required this.repository});

  Future<void> execute(int itemId, bool isFavorite) =>
      repository.setFavorite(itemId, isFavorite);
}
