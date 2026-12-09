import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/saved/domain/saved_recipe_repository.dart';

class GetSavedRecipesUseCase {
  final SavedRecipeRepository repository;

  const new({required this.repository});

  Future<List<Recipe>> execute() => repository.getAll();
}