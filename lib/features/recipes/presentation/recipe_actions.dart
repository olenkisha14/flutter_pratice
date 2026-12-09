import 'package:recipe_app/features/recipes/domain/recipe.dart';


typedef LoadIdsAction = Future<Set<int>> Function();

typedef IsSavedAction = Future<bool> Function(int recipeId);

typedef SetSavedAction = Future<void> Function(Recipe recipe, bool saved);
