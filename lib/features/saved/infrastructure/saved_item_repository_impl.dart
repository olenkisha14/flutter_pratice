import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/infrastructure/local/item_entity.dart';
import 'package:flutter_practice/features/saved/domain/saved_item_repository.dart';
import 'package:flutter_practice/features/saved/infrastructure/local/saved_item_dao.dart';

class SavedItemRepositoryImpl implements SavedItemRepository {
  final SavedItemDao dao;

  const new({required this.dao});

  @override
  Future<List<Item>> getAll() async {
    final entities = await dao.getAll();
    return entities.map((entity) => entity.toDomain()).toList();
  }

  @override
  Future<bool> isSaved(int itemId) => dao.exists(itemId);

  @override
  Future<void> save(Item item) => dao.insert(ItemEntity.fromDomain(item));

  @override
  Future<void> remove(int itemId) => dao.delete(itemId);
}
