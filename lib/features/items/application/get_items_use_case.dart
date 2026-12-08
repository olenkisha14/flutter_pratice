import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/domain/item_repository.dart';

/// Lista de Home. `category` null → todas las categorías.
class GetItemsUseCase {
  final ItemRepository repository;

  const new({required this.repository});

  Future<List<Item>> execute({String? category}) =>
      repository.getItems(category: category);
}
