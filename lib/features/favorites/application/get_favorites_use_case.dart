import 'package:flutter_practice/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_practice/features/items/domain/item.dart';

class GetFavoritesUseCase {
  final FavoriteRepository repository;

  const new({required this.repository});

  Future<List<Item>> execute() => repository.getFavorites();
}
