import 'package:flutter_practice/features/items/domain/item.dart';

/// Favoritos ASOCIADOS A LA CUENTA (viven en el servidor, requieren token).
/// Reutiliza la entidad Item de la feature items (domain puede depender de
/// otro domain; items es la feature base).
///
/// ⚠️ Si en tu examen los favoritos son LOCALES (SQLite), el contrato es el
/// mismo: solo cambia la implementación (un FavoriteDao en vez de
/// FavoriteApi). Mira el ejemplo de "lista de String en SQLite" en
/// core/app_database.dart.
abstract class FavoriteRepository {
  Future<List<Item>> getFavorites();

  /// true → agrega · false → quita.
  Future<void> setFavorite(int itemId, bool isFavorite);
}
