import 'package:recipe_app/core/app_database.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_entity.dart';
import 'package:sqflite/sqflite.dart';

class SavedRecipeDao {
  final AppDatabase database;

  const new({required this.database});

  Future<List<RecipeEntity>> getAll() async {
    final db = await database.database;
    final maps = await db.query(AppDatabase.savedRecipesTable, orderBy: 'name');
    return maps.map(RecipeEntity.fromMap).toList();
  }

  Future<bool> exists(int id) async {
    final db = await database.database;
    final maps = await db.query(
      AppDatabase.savedRecipesTable,
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<void> insert(RecipeEntity recipe) async {
    final db = await database.database;
    await db.insert(
      AppDatabase.savedRecipesTable,
      recipe.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(int id) async {
    final db = await database.database;
    await db.delete(
      AppDatabase.savedRecipesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}