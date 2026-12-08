import 'package:flutter_practice/features/favorites/domain/favorite_repository.dart';

/// Para pintar el ♥ lleno o vacío al abrir el detalle.
/// El API no tiene "GET /favorites/{id}", así que se busca en la lista.
class IsFavoriteUseCase {
  final FavoriteRepository repository;

  const new({required this.repository});

  Future<bool> execute(int itemId) async {
    final favorites = await repository.getFavorites();
    return favorites.any((item) => item.id == itemId);
  }
}
