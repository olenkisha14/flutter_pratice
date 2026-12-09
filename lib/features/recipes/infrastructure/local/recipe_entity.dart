import 'dart:convert';

import 'package:recipe_app/features/recipes/domain/recipe.dart';

class RecipeEntity {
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
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.caloriesPerServing,
    required this.tags,
    required this.rating,
    required this.reviewCount,
    required this.mealType
  });

  factory RecipeEntity.fromDomain(Recipe recipe) {
    return RecipeEntity(
      id: recipe.id,
      name: recipe.name,
      image: recipe.image,
      cuisine: recipe.cuisine,
      difficulty: recipe.difficulty,
      ingredients: recipe.ingredients,
      instructions: recipe.instructions,
      prepTimeMinutes: recipe.prepTimeMinutes,
      cookTimeMinutes: recipe.cookTimeMinutes,
      servings: recipe.servings,
      caloriesPerServing: recipe.caloriesPerServing,
      tags: recipe.tags,
      rating: recipe.rating,
      reviewCount: recipe.reviewCount,
      mealType: recipe.mealType,
      
    );
  }

  Recipe toDomain() => Recipe(
    id: id,
    name: name,
    image: image,
    cuisine: cuisine,
    difficulty: difficulty,
    ingredients: ingredients,
    instructions: instructions,
    prepTimeMinutes: prepTimeMinutes,
    cookTimeMinutes: cookTimeMinutes,
    servings: servings,
    caloriesPerServing: caloriesPerServing,
    tags: tags,
    rating: rating,
    reviewCount: reviewCount,
    mealType: mealType
  
  );

  /// Las claves son los NOMBRES DE COLUMNA de la tabla (app_database.dart).
  Map<String, dynamic> toMap() => {
  
    'id': id,
    'name': name,
    'image': image,
    'cuisine': cuisine,
    'difficulty': difficulty,
    'ingredients': jsonEncode(ingredients),
    'instructions': jsonEncode(instructions),
    'prepTimeMinutes': prepTimeMinutes,
    'cookTimeMinutes': cookTimeMinutes,
    'servings': servings,
    'caloriesPerServing': caloriesPerServing,
    'tags': jsonEncode(tags),
    'rating': rating,
    'reviewCount': reviewCount,
    'mealType': jsonEncode(mealType)
    
  };

  factory RecipeEntity.fromMap(Map<String, dynamic> map) {
    return RecipeEntity(
      id: map['id'] as int,
      name: map['name'] as String,
      image: map['image'] as String,
      cuisine: map['cuisine'] as String,
      difficulty: map['difficulty'] as String,
      ingredients: _decodeList(map['ingredients']),
      instructions: _decodeList(map['instructions']),
      prepTimeMinutes: map['prepTimeMinutes'] as int,
      cookTimeMinutes: map['cookTimeMinutes'] as int,
      servings: map['servings'] as int,
      caloriesPerServing: map['caloriesPerServing'] as int,
      tags: _decodeList(map['tags']),
      rating: (map['rating'] as num).toDouble(),
      reviewCount: map['reviewCount'] as int,
      mealType: _decodeList(map['mealType']),
      
    );
  }

  static List<String> _decodeList(Object? text) =>
      List<String>.from(jsonDecode(text as String? ?? '[]'));
}