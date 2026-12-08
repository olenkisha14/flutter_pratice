import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/application/get_categories_use_case.dart';
import 'package:flutter_practice/features/items/application/get_items_use_case.dart';
import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/presentation/home_state.dart';
import 'package:flutter_practice/features/items/presentation/item_actions.dart';

class HomeViewModel extends Cubit<HomeState> {
  final GetItemsUseCase getItemsUseCase;
  final GetCategoriesUseCase getCategoriesUseCase;

  // Opcionales (ver item_actions.dart): null = esa feature no está instalada
  // y su botón no aparece en las cards.
  final LoadIdsAction? loadFavoriteIds; // 🔌 FAVORITES
  final SetFavoriteAction? setFavorite; // 🔌 FAVORITES
  final LoadIdsAction? loadSavedIds; // 🔌 SAVED
  final SetSavedAction? setSaved; // 🔌 SAVED

  HomeViewModel({
    required this.getItemsUseCase,
    required this.getCategoriesUseCase,
    this.loadFavoriteIds,
    this.setFavorite,
    this.loadSavedIds,
    this.setSaved,
  }) : super(const HomeState());

  /// La página los usa para mostrar u ocultar ❤️ y 🔖 en cada card.
  bool get canFavorite => setFavorite != null;
  bool get canSave => setSaved != null;

  /// Carga inicial: categorías + items de la categoría elegida + marcas.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    try {
      // Si las categorías fallan, la lista igual se muestra (sin chips).
      final categories = state.categories.isNotEmpty
          ? state.categories
          : await getCategoriesUseCase.execute().catchError((_) => <String>[]);
      final items = await getItemsUseCase.execute(
        category: state.selectedCategory,
      );
      emit(
        state.copyWith(isLoading: false, items: items, categories: categories),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return;
    }
    await refreshMarks();
  }

  /// Vuelve a consultar qué items tienen ❤️ y 🔖. Se llama al cargar y al
  /// volver del detalle (allí pudieron cambiar). Si una falla (p. ej. ❤️ sin
  /// sesión), la lista igual se ve, solo sin esa marca.
  Future<void> refreshMarks() async {
    try {
      final ids = await loadFavoriteIds?.call();
      if (ids != null && !isClosed) emit(state.copyWith(favoriteIds: ids));
    } catch (_) {}
    try {
      final ids = await loadSavedIds?.call();
      if (ids != null && !isClosed) emit(state.copyWith(savedIds: ids));
    } catch (_) {}
  }

  /// null → "Todas".
  Future<void> selectCategory(String? category) async {
    emit(state.copyWith(selectedCategory: () => category));
    await load();
  }

  // 🔌 FAVORITES: si borras la feature, puedes borrar también este método.
  Future<void> toggleFavorite(Item item) async {
    final set = setFavorite;
    if (set == null) return;
    final wasFavorite = state.favoriteIds.contains(item.id);
    // Optimista: cambia el ícono YA y, si el API falla, lo revierte.
    emit(state.copyWith(favoriteIds: _toggled(state.favoriteIds, item.id)));
    try {
      await set(item.id, !wasFavorite);
    } catch (e) {
      emit(
        state.copyWith(
          favoriteIds: _toggled(state.favoriteIds, item.id),
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  // 🔌 SAVED: si borras la feature, puedes borrar también este método.
  Future<void> toggleSaved(Item item) async {
    final set = setSaved;
    if (set == null) return;
    final wasSaved = state.savedIds.contains(item.id);
    emit(state.copyWith(savedIds: _toggled(state.savedIds, item.id)));
    try {
      await set(item, !wasSaved);
    } catch (e) {
      emit(
        state.copyWith(
          savedIds: _toggled(state.savedIds, item.id),
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  /// Copia del Set con `id` agregado o quitado (nunca se muta el estado).
  static Set<int> _toggled(Set<int> ids, int id) =>
      ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}
