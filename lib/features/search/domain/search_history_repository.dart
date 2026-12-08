/// Historial de búsquedas guardado en el teléfono (SQLite).
/// Solo guarda textos: los resultados siempre se piden al API.
abstract class SearchHistoryRepository {
  /// Más reciente primero.
  Future<List<String>> getHistory();

  /// Guarda (o sube arriba si ya existía).
  Future<void> save(String query);

  Future<void> delete(String query);

  Future<void> clear();
}
