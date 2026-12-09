import 'package:recipe_app/features/recipes/domain/recipe.dart';

class RecipeDetailState {
  final Recipe? recipe;
  final bool isLoading;
  final String? errorMessage;
  final bool isSaved;
  final int quantity;


  final String? message;

  const RecipeDetailState({
    this.recipe,
    this.isLoading = true,
    this.errorMessage,
    this.isSaved = false,
    this.quantity = 1,
    this.message,
  });

  RecipeDetailState copyWith({
    Recipe? recipe,
    bool? isLoading,
    String? errorMessage,
    bool? isFavorite,
    bool? isSaved,
    int? quantity,
    String? message,
  }) {
    return RecipeDetailState(
      recipe: recipe ?? this.recipe,
      isLoading: isLoading ?? this.isLoading,
      isSaved: isSaved ?? this.isSaved,
      quantity: quantity ?? this.quantity,
      errorMessage: errorMessage,
      message: message,
    );
  }
}
