import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/saved/application/get_saved_recipes_use_case.dart';
import 'package:recipe_app/features/saved/application/set_saved_use_case.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_state.dart';

/// 🔌 SAVED
class SavedRecipesViewModel extends Cubit<SavedRecipesState> {
  final GetSavedRecipesUseCase getSavedRecipesUseCase;
  final SetSavedUseCase setSavedUseCase;

  SavedRecipesViewModel({
    required this.getSavedRecipesUseCase,
    required this.setSavedUseCase,
  }) : super(const SavedRecipesLoading());

  Future<void> loadSaved() async {
    emit(const SavedRecipesLoading());
    try {
      emit(SavedRecipesSuccess(await getSavedRecipesUseCase.execute()));
    } catch (e) {
      emit(SavedRecipesFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> remove(Recipe recipe) async {
    // 1. Fuera de la pantalla YA (Dismissible lo exige).
    final current = state;
    if (current is SavedRecipesSuccess) {
      emit(
        SavedRecipesSuccess(current.recipes.where((i) => i.id != recipe.id).toList()),
      );
    }
    // 2. Luego de sqflite. Si falla, recarga la lista real.
    try {
      await setSavedUseCase.execute(recipe, false);
    } catch (_) {
      await loadSaved();
    }
  }
}