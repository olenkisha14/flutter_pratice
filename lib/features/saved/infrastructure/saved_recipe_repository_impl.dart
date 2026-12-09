import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_entity.dart';
import 'package:recipe_app/features/saved/domain/saved_recipe_repository.dart';
import 'package:recipe_app/features/saved/infrastructure/local/saved_recipe_dao.dart';

class SavedRecipeRepositoryImpl implements SavedRecipeRepository {
  final SavedRecipeDao dao;

  const new({required this.dao});

  @override
  Future<List<Recipe>> getAll() async {
    final entities = await dao.getAll();
    return entities.map((entity) => entity.toDomain()).toList();
  }

  @override
  Future<bool> isSaved(int recipeId) => dao.exists(recipeId);

  @override
  Future<void> save(Recipe recipe) => dao.insert(RecipeEntity.fromDomain(recipe));

  @override
  Future<void> remove(int recipeId) => dao.delete(recipeId);
}