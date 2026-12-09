import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/saved/domain/saved_recipe_repository.dart';


class SetSavedUseCase {
  final SavedRecipeRepository repository;

  const new({required this.repository});

  Future<void> execute(Recipe recipe, bool saved) =>
      saved ? repository.save(recipe) : repository.remove(recipe.id);
}