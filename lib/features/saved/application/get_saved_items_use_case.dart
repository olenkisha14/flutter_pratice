import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/saved/domain/saved_item_repository.dart';

class GetSavedItemsUseCase {
  final SavedItemRepository repository;

  const new({required this.repository});

  Future<List<Item>> execute() => repository.getAll();
}
