import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/domain/item_repository.dart';

/// Búsqueda por texto. Vive en items (es una consulta de items) y la usa la
/// feature search.
/// El repositorio hace lo mismo que superhero: API → sqflite → LIKE.
/// ⚠️ Si tu API NO tiene búsqueda, filtra en la app:
///   final all = await repository.getItems();
///   return all.where((i) => i.title.toLowerCase().contains(q)).toList();
class SearchItemsUseCase {
  final ItemRepository repository;

  const new({required this.repository});

  Future<List<Item>> execute(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    return repository.searchItems(q);
  }
}
