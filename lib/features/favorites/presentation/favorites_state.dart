import 'package:flutter_practice/features/items/domain/item.dart';

sealed class FavoritesState {
  const FavoritesState();
}

class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

class FavoritesSuccess extends FavoritesState {
  final List<Item> favorites;

  const FavoritesSuccess(this.favorites);
}

class FavoritesFailure extends FavoritesState {
  final String message;

  const FavoritesFailure(this.message);
}
