import 'package:flutter_practice/features/items/domain/item.dart';

/// Home tiene varias cosas a la vez (items, categorías, filtro elegido,
/// marcas ❤️/🔖), por eso es una clase con copyWith en vez de una sealed class.
class HomeState {
  final bool isLoading;
  final String? errorMessage;
  final List<Item> items;
  final List<String> categories;

  /// null = "Todas".
  final String? selectedCategory;

  /// 🔌 FAVORITES: ids con ❤️ (se consultan UNA vez para toda la lista).
  final Set<int> favoriteIds;

  /// 🔌 SAVED: ids con 🔖.
  final Set<int> savedIds;

  /// Mensaje de una sola vez para el SnackBar ("Guardado en el teléfono").
  final String? message;

  const HomeState({
    this.isLoading = true,
    this.errorMessage,
    this.items = const [],
    this.categories = const [],
    this.selectedCategory,
    this.favoriteIds = const {},
    this.savedIds = const {},
    this.message,
  });

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Item>? items,
    List<String>? categories,
    String? Function()? selectedCategory,
    Set<int>? favoriteIds,
    Set<int>? savedIds,
    String? message,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      categories: categories ?? this.categories,
      // Función para poder volver a null ("Todas"): copyWith(selectedCategory: () => null)
      selectedCategory: selectedCategory != null
          ? selectedCategory()
          : this.selectedCategory,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      savedIds: savedIds ?? this.savedIds,
      // errorMessage y message NO se copian: se limpian en cada emit.
      errorMessage: errorMessage,
      message: message,
    );
  }
}
