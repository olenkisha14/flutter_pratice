import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Administra la conexión única a SQLite y la creación/migración de tablas.
///
/// Registrada como singleton en GetIt para compartir la misma instancia en toda la app.
/// Cada DAO recibe esta clase por inyección y accede a `database`.
class AppDatabase {
  // ⚠️ CAMBIA: nombre del archivo de base de datos según la app del examen.
  static const _databaseName = 'catalog_local.db';

  // ⚠️ Nota: `onCreate` solo corre la primera vez que se instala la app. Si modificas
  // columnas luego, incrementa esta versión y maneja el cambio en `_onUpgrade`, o reinstala.
  // v1: search_history · v2: items (caché de búsqueda) + saved_items
  static const _databaseVersion = 2;

  // ⚠️ CAMBIA: una constante por tabla (los DAOs usan estas, no strings sueltos).
  // 🔌 SEARCH: tabla del historial de búsqueda.
  static const searchHistoryTable = 'search_history';

  // 🔌 ITEMS (caché): ítems consultados, para la búsqueda local tipo LIKE.
  static const itemsTable = 'items';

  // 🔌 SAVED: tabla de elementos guardados localmente.
  static const savedItemsTable = 'saved_items';

  Future<Database>? _database;

  // Abre la base de datos una única vez y reutiliza la conexión activa.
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

  // ⚠️ CAMBIA: una sentencia CREATE TABLE por tabla.
  // Tipos SQLite: INTEGER (int/bool), REAL (double), TEXT (String).
  Future<void> _onCreate(Database db, int version) async {
    // 🔌 SEARCH: historial de búsquedas. `query` como clave primaria evita duplicados
    // y actualiza la fecha. Sin search → borra este CREATE TABLE.
    await db.execute('''
      CREATE TABLE $searchHistoryTable (
        query TEXT PRIMARY KEY,
        createdAt INTEGER NOT NULL
      )
    ''');
    await _createItemTables(db);
  }

  /// Ejecutado cuando un usuario actualiza desde una versión anterior de esquema.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createItemTables(db);
  }

  Future<void> _createItemTables(Database db) async {
    // Ambas tablas almacenan el Item completo usando el esquema de ItemEntity.toMap.
    // 🔌 SAVED: sin saved → quita `savedItemsTable` de la lista del `for`.
    // Como SQLite no guarda listas ni objetos anidados nativamente:
    //   - List<String> se serializa a TEXT con jsonEncode.
    //   - Los campos de `details` se guardan en columnas planas (detailsAuthor, detailsYear...).
    // 💡 SIN SUBCLASE: las columnas serían author, year, contributors.
    // 💡 SOLO IMAGE: borra la columna `images` (queda solo `image`).
    for (final table in [itemsTable, savedItemsTable]) {
      await db.execute('''
        CREATE TABLE $table (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          subtitle TEXT NOT NULL,
          category TEXT NOT NULL,
          price REAL NOT NULL,
          stock INTEGER NOT NULL,
          rating REAL NOT NULL,
          image TEXT NOT NULL,
          description TEXT NOT NULL,
          tags TEXT NOT NULL,
          images TEXT NOT NULL,
          highlights TEXT NOT NULL,
          detailsAuthor TEXT NOT NULL,
          detailsYear INTEGER NOT NULL,
          detailsContributors TEXT NOT NULL
        )
      ''');
    }
  }
}
