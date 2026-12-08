import 'package:flutter_practice/features/items/domain/item_repository.dart';

/// Chips de categoría en Home.
/// ⚠️ Si tu API no tiene endpoint de categorías, cámbialo por una lista fija
/// o sácalas de los items: items.map((i) => i.category).toSet().toList().
class GetCategoriesUseCase {
  final ItemRepository repository;

  const new({required this.repository});

  Future<List<String>> execute() => repository.getCategories();
}
