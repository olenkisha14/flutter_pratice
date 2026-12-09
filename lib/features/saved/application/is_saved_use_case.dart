import 'package:recipe_app/features/saved/domain/saved_recipe_repository.dart';

class IsSavedUseCase {
  final SavedRecipeRepository repository;

  const new({required this.repository});

  Future<bool> execute(int recipeId) => repository.isSaved(recipeId);
}