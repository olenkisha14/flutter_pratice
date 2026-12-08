import 'package:flutter_practice/features/items/domain/item.dart';

/// Contrato de los items. Lo usan home, detail y search.
abstract class ItemRepository {
  /// `category` null → todos. `query` null → sin filtro de texto.
  Future<List<Item>> getItems({String? category, String? query});

  /// Busca en el API, guarda en la caché local y responde desde la caché
  /// (funciona sin internet con lo que ya se buscó antes).
  Future<List<Item>> searchItems(String query);

  Future<Item> getItemById(int id);

  Future<List<String>> getCategories();
}
