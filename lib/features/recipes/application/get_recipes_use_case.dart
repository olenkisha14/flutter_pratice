import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/domain/recipe_repository.dart';

class GetRecipesUseCase {
  final RecipeRepository repository;

  const new({required this.repository});

  Future<List<Recipe>> execute() =>
      repository.getRecipes();
}
