import 'package:flutter_practice/core/app_database.dart';
import 'package:sqflite/sqflite.dart';

/// Consultas SQLite de la tabla `search_history` (creada en AppDatabase).
class SearchHistoryDao {
  final AppDatabase appDatabase;

  // ⚠️ CAMBIA: cuántas búsquedas recientes mostrar.
  static const _limit = 15;

  const new({required this.appDatabase});

  Future<List<String>> getAll() async {
    final db = await appDatabase.database;
    final rows = await db.query(
      AppDatabase.searchHistoryTable,
      orderBy: 'createdAt DESC',
      limit: _limit,
    );
    return rows.map((row) => row['query'] as String).toList();
  }

  /// `replace`: si el texto ya existe (es PRIMARY KEY), lo reemplaza con la
  /// fecha nueva → no se duplica y sube al primer lugar.
  Future<void> insert(String query) async {
    final db = await appDatabase.database;
    await db.insert(AppDatabase.searchHistoryTable, {
      'query': query,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String query) async {
    final db = await appDatabase.database;
    await db.delete(
      AppDatabase.searchHistoryTable,
      where: 'query = ?',
      whereArgs: [query],
    );
  }

  Future<void> deleteAll() async {
    final db = await appDatabase.database;
    await db.delete(AppDatabase.searchHistoryTable);
  }
}
