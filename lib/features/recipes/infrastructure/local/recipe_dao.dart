import 'package:recipe_app/core/app_database.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_entity.dart';
import 'package:sqflite/sqflite.dart';


class RecipeDao {
  final AppDatabase database;

  const new({required this.database});

  Future<void> insertAll(List<RecipeEntity> recipes) async {
    final db = await database.database;
    final batch = db.batch();
    for (final recipe in recipes) {
      batch.insert(
        AppDatabase.recipesTable,
        recipe.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<RecipeEntity?> getById(int id) async {
    final db = await database.database;
    final maps = await db.query(
      AppDatabase.recipesTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : RecipeEntity.fromMap(maps.first);
  }
}
