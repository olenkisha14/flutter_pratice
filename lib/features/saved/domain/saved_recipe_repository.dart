import 'package:recipe_app/features/recipes/domain/recipe.dart';

abstract class SavedRecipeRepository {
  Future<List<Recipe>> getAll();

  Future<bool> isSaved(int recipeId);

  Future<void> save(Recipe recipe);

  Future<void> remove(int recipeId);
}