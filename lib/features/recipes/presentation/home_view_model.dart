import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/application/get_recipes_use_case.dart';
import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/presentation/home_state.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_actions.dart';

class HomeViewModel extends Cubit<HomeState> {
  final GetRecipesUseCase getRecipesUseCase;
  final LoadIdsAction? loadSavedIds; 
  final SetSavedAction? setSaved; 

  HomeViewModel({
    required this.getRecipesUseCase,
    this.loadSavedIds,
    this.setSaved,
  }) : super(const HomeState());

  bool get canSave => setSaved != null;

  /// Carga inicial: categorías + recipes de la categoría elegida + marcas.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    try {
      
      final recipes = await getRecipesUseCase.execute();
      emit(
        state.copyWith(isLoading: false, recipes: recipes),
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

  Future<void> refreshMarks() async {
    try {
      final ids = await loadSavedIds?.call();
      if (ids != null && !isClosed) emit(state.copyWith(savedIds: ids));
    } catch (_) {}
  }

  Future<void> toggleSaved(Recipe recipe) async {
    final set = setSaved;
    if (set == null) return;
    final wasSaved = state.savedIds.contains(recipe.id);
    emit(state.copyWith(savedIds: _toggled(state.savedIds, recipe.id)));
    try {
      await set(recipe, !wasSaved);
    } catch (e) {
      emit(
        state.copyWith(
          savedIds: _toggled(state.savedIds, recipe.id),
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  static Set<int> _toggled(Set<int> ids, int id) =>
      ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}