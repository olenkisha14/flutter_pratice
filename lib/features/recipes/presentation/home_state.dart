import 'package:recipe_app/features/recipes/domain/recipe.dart';

class HomeState {
  final bool isLoading;
  final String? errorMessage;
  final List<Recipe> recipes;
  final Set<int> savedIds;
  final String? message;

  const HomeState({
    this.isLoading = true,
    this.errorMessage,
    this.recipes = const [],
    this.savedIds = const {},
    this.message,
  });

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Recipe>? recipes,
    List<String>? categories,
    String? Function()? selectedCategory,
    Set<int>? favoriteIds,
    Set<int>? savedIds,
    String? message,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      recipes: recipes ?? this.recipes,
      savedIds: savedIds ?? this.savedIds,
      errorMessage: errorMessage,
      message: message,
    );
  }
}