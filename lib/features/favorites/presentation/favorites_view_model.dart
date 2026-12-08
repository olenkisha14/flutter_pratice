import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_practice/features/favorites/application/set_favorite_use_case.dart';
import 'package:flutter_practice/features/favorites/presentation/favorites_state.dart';

class FavoritesViewModel extends Cubit<FavoritesState> {
  final GetFavoritesUseCase getFavoritesUseCase;
  final SetFavoriteUseCase setFavoriteUseCase;

  FavoritesViewModel({
    required this.getFavoritesUseCase,
    required this.setFavoriteUseCase,
  }) : super(const FavoritesLoading());

  Future<void> loadFavorites() async {
    emit(const FavoritesLoading());
    try {
      final favorites = await getFavoritesUseCase.execute();
      emit(FavoritesSuccess(favorites));
    } catch (e) {
      emit(FavoritesFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> removeFavorite(int itemId) async {
    // 1. Quita el ítem de la pantalla YA (Dismissible lo exige: si el ítem
    //    sigue en la lista un frame después de deslizarlo, Flutter lanza error).
    final current = state;
    if (current is FavoritesSuccess) {
      emit(
        FavoritesSuccess(
          current.favorites.where((i) => i.id != itemId).toList(),
        ),
      );
    }
    // 2. Luego lo quita en el servidor. Si falla, recarga la lista real.
    try {
      await setFavoriteUseCase.execute(itemId, false);
    } catch (_) {
      await loadFavorites();
    }
  }
}
