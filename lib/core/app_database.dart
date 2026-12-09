import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';


class AppDatabase {

  static const _databaseName = 'recipe.db';

  static const _databaseVersion = 1;

  static const recipesTable = 'recipes';

  static const savedRecipesTable = 'saved_recipes';

  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }


  Future<void> _onCreate(Database db, int version) async {
    await _createRecipeTables(db);
  }


  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createRecipeTables(db);
  }

  Future<void> _createRecipeTables(Database db) async {
    for (final table in [ recipesTable, savedRecipesTable]) {
      await db.execute('''
        CREATE TABLE $table (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          ingredients TEXT NOT NULL,
          instructions TEXT NOT NULL,
          prepTimeMinutes INTEGER NOT NULL,
          cookTimeMinutes INTEGER NOT NULL,
          servings INTEGER NOT NULL,
          difficulty TEXT NOT NULL,
          cuisine TEXT NOT NULL,
          caloriesPerServing INTEGER NOT NULL,
          tags TEXT NOT NULL,
          image TEXT NOT NULL,
          rating REAL NOT NULL,
          reviewCount INTEGER NOT NULL,
          mealType TEXT NOT NULL
        )
      ''');
    }
  }
}