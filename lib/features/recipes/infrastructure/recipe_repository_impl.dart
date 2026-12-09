import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/domain/recipe_repository.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_dao.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_entity.dart';
import 'package:recipe_app/features/recipes/infrastructure/remote/recipe_api.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeApi api;
  final RecipeDao dao;

  const new({required this.api, required this.dao});

  @override
  Future<List<Recipe>> getRecipes() async {
    final dtos = await api.getRecipes();
    return dtos.map((dto) => dto.toDomain()).toList();
  }


  @override
  Future<Recipe> getRecipeById(int id) async {
    try {
      final dto = await api.getRecipeById(id);
      return dto.toDomain();
    } catch (_) {
      final cached = await dao.getById(id);
      if (cached == null) rethrow;
      return cached.toDomain();
    }
  }
}
