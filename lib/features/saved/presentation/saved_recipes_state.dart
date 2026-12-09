import 'package:recipe_app/features/recipes/domain/recipe.dart';

sealed class SavedRecipesState {
  const SavedRecipesState();
}

class SavedRecipesLoading extends SavedRecipesState {
  const SavedRecipesLoading();
}

class SavedRecipesSuccess extends SavedRecipesState {
  final List<Recipe> recipes;

  const SavedRecipesSuccess(this.recipes);
}

class SavedRecipesFailure extends SavedRecipesState {
  final String message;

  const SavedRecipesFailure(this.message);
}