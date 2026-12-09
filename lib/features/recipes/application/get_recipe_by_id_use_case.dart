import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/domain/recipe_repository.dart';

class GetRecipeByIdUseCase {
  final RecipeRepository repository;

  const new({required this.repository});

  Future<Recipe> execute(int id) => repository.getRecipeById(id);
}
