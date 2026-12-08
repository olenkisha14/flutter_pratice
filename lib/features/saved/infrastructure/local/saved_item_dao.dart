import 'package:flutter_practice/core/app_database.dart';
// Reutiliza la fila de items: la tabla saved_items tiene las MISMAS columnas
// (listas como jsonEncode, subclase `details` aplanada).
import 'package:flutter_practice/features/items/infrastructure/local/item_entity.dart';
import 'package:sqflite/sqflite.dart';

/// Consultas SQLite de la tabla `saved_items` (creada en AppDatabase).
class SavedItemDao {
  final AppDatabase database;

  const new({required this.database});

  Future<List<ItemEntity>> getAll() async {
    final db = await database.database;
    // ⚠️ CAMBIA (opcional): orden de la lista ('title', 'price DESC'...).
    final maps = await db.query(AppDatabase.savedItemsTable, orderBy: 'title');
    return maps.map(ItemEntity.fromMap).toList();
  }

  Future<bool> exists(int id) async {
    final db = await database.database;
    final maps = await db.query(
      AppDatabase.savedItemsTable,
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  /// `replace`: guardar dos veces el mismo id actualiza la copia.
  Future<void> insert(ItemEntity item) async {
    final db = await database.database;
    await db.insert(
      AppDatabase.savedItemsTable,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(int id) async {
    final db = await database.database;
    await db.delete(
      AppDatabase.savedItemsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
