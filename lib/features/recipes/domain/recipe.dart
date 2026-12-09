class Recipe {
  final int id;
  final String name;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final String cuisine;
  final int caloriesPerServing;
  final List<String> tags;
  final String image;
  final double rating;
  final int reviewCount;
  final List<String> mealType;

  const new({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.difficulty,
    this.ingredients = const [],
    this.instructions = const [],
    this.prepTimeMinutes = 0,
    this.cookTimeMinutes = 0,
    this.servings = 0,
    this.caloriesPerServing = 0,
    this.tags = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.mealType = const []
  });
}
