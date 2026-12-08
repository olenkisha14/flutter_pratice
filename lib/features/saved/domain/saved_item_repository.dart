import 'package:flutter_practice/features/items/domain/item.dart';

/// 🔌 SAVED — favoritos LOCALES (sqflite), tab "Guardados" con 🔖.
/// No necesitan cuenta ni internet: viven solo en este teléfono.
/// Son independientes del ❤️ (favoritos de la cuenta, feature favorites).
///
/// Se guarda una COPIA completa del item (no solo el id): así la tab se
/// muestra sin llamar al API.
abstract class SavedItemRepository {
  Future<List<Item>> getAll();

  Future<bool> isSaved(int itemId);

  Future<void> save(Item item);

  Future<void> remove(int itemId);
}
