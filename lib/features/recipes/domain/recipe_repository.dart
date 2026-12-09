import 'package:recipe_app/features/recipes/domain/recipe.dart';

abstract class RecipeRepository {
  Future<List<Recipe>> getRecipes();

  Future<Recipe> getRecipeById(int id);
}
