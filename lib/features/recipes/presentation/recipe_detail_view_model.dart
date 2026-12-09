import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/application/get_recipe_by_id_use_case.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_actions.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_state.dart';

class RecipeDetailViewModel extends Cubit<RecipeDetailState> {
  final GetRecipeByIdUseCase getRecipeByIdUseCase;
  final IsSavedAction? isSaved;
  final SetSavedAction? setSaved;

  RecipeDetailViewModel({
    required this.getRecipeByIdUseCase,
    this.isSaved,
    this.setSaved,
  }) : super(const RecipeDetailState());

  bool get canSave => setSaved != null;

  Future<void> loadRecipe(int id) async {
    emit(state.copyWith(isLoading: true));
    try {
      final recipe = await getRecipeByIdUseCase.execute(id);
      emit(state.copyWith(recipe: recipe, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return;
    }
    try {
      final saved = await isSaved?.call(id) ?? false;
      emit(state.copyWith(isSaved: saved));
    } catch (_) {}
  }

  Future<void> toggleSaved() async {
    final recipe = state.recipe;
    final set = setSaved;
    if (recipe == null || set == null) return;
    final newValue = !state.isSaved;
    try {
      await set(recipe, newValue);
      emit(
        state.copyWith(
          isSaved: newValue,
          message: newValue
              ? 'Guardado en el teléfono'
              : 'Quitado de guardados',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(message: e.toString().replaceFirst('Exception: ', '')),
      );
    }
  }

}