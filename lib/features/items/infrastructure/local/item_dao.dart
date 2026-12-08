import 'package:flutter_practice/core/app_database.dart';
import 'package:flutter_practice/features/items/infrastructure/local/item_entity.dart';
import 'package:sqflite/sqflite.dart';

/// Caché local de items (tabla `items`), como HeroDao en superhero:
/// lo que llega del API se guarda aquí y la búsqueda se hace con LIKE.
class ItemDao {
  final AppDatabase database;

  const new({required this.database});

  /// Inserta o reemplaza (mismo id → se actualiza con lo último del API).
  Future<void> insertAll(List<ItemEntity> items) async {
    final db = await database.database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        AppDatabase.itemsTable,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// ⚠️ CAMBIA: columnas por las que se busca. `?` evita inyección SQL.
  Future<List<ItemEntity>> search(String query) async {
    final db = await database.database;
    final maps = await db.query(
      AppDatabase.itemsTable,
      where: 'title LIKE ? OR subtitle LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'title',
    );
    return maps.map(ItemEntity.fromMap).toList();
  }

  /// null si el item nunca se guardó en la caché.
  Future<ItemEntity?> getById(int id) async {
    final db = await database.database;
    final maps = await db.query(
      AppDatabase.itemsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : ItemEntity.fromMap(maps.first);
  }
}
