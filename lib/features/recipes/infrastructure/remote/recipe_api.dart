import 'dart:convert';
import 'dart:io';

import 'package:recipe_app/features/recipes/infrastructure/remote/recipe_dto.dart';
import 'package:http/http.dart' as http;

class RecipeApi {

  static const _baseUrl = 'https://recipeapp-frgjf0fdcna7gtck.eastus-01.azurewebsites.net/api/recipes';

  Future<List<RecipeDto>> getRecipes() async {
    final response = await http.get(
      Uri.parse(_baseUrl).replace(
      ),
    );

    if (response.statusCode == HttpStatus.ok) {
      final json = jsonDecode(response.body);
      final List jsons = json['results'];
      return jsons.map((e) => RecipeDto.fromJson(e)).toList();
    }
    throw Exception('No se pudieron cargar los productos');
  }
  
  Future<RecipeDto> getRecipeById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode == HttpStatus.ok) {
      return RecipeDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Producto no encontrado');
  }
}
