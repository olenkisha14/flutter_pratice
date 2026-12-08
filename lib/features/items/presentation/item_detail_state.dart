import 'package:flutter_practice/features/items/domain/item.dart';

/// El detalle tiene varias cosas que cambian a la vez (item, favorito,
/// cantidad), por eso es una clase con copyWith en vez de una sealed class.
class ItemDetailState {
  final Item? item;
  final bool isLoading;
  final String? errorMessage;
  final bool isFavorite;
  final bool isSaved; // 🔌 SAVED
  final int quantity;

  /// Mensaje de una sola vez para el SnackBar ("Agregado al carrito").
  final String? message;

  const ItemDetailState({
    this.item,
    this.isLoading = true,
    this.errorMessage,
    this.isFavorite = false,
    this.isSaved = false,
    this.quantity = 1,
    this.message,
  });

  ItemDetailState copyWith({
    Item? item,
    bool? isLoading,
    String? errorMessage,
    bool? isFavorite,
    bool? isSaved,
    int? quantity,
    String? message,
  }) {
    return ItemDetailState(
      item: item ?? this.item,
      isLoading: isLoading ?? this.isLoading,
      isFavorite: isFavorite ?? this.isFavorite,
      isSaved: isSaved ?? this.isSaved,
      quantity: quantity ?? this.quantity,
      // errorMessage y message NO se copian: se limpian en cada emit.
      errorMessage: errorMessage,
      message: message,
    );
  }
}
