import 'package:flutter_practice/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_practice/features/favorites/infrastructure/remote/favorite_api.dart';
import 'package:flutter_practice/features/favorites/infrastructure/remote/favorite_update_request_dto.dart';
import 'package:flutter_practice/features/items/domain/item.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteApi api;

  const new({required this.api});

  @override
  Future<List<Item>> getFavorites() async {
    final dtos = await api.getFavorites();
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<void> setFavorite(int itemId, bool isFavorite) {
    return api.setFavorite(
      FavoriteUpdateRequestDto(itemId: itemId, isFavorite: isFavorite),
    );
  }
}
