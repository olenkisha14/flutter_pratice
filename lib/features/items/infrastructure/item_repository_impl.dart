import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/domain/item_repository.dart';
import 'package:flutter_practice/features/items/infrastructure/local/item_dao.dart';
import 'package:flutter_practice/features/items/infrastructure/local/item_entity.dart';
import 'package:flutter_practice/features/items/infrastructure/remote/item_api.dart';

class ItemRepositoryImpl implements ItemRepository {
  final ItemApi api;
  final ItemDao dao;

  const new({required this.api, required this.dao});

  @override
  Future<List<Item>> getItems({String? category, String? query}) async {
    final dtos = await api.getItems(category: category, query: query);
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  /// Patrón superhero (offline-first):
  ///   1. Pide al API y guarda TODO lo que llega en sqflite.
  ///   2. Si el API falla (sin internet / servidor caído), sigue igual.
  ///   3. Responde SIEMPRE desde sqflite con LIKE → la búsqueda funciona sin
  ///      conexión con los items que ya se buscaron antes.
  /// Flujo de datos: JSON → ItemDto → Item → ItemEntity → fila SQLite → Item.
  @override
  Future<List<Item>> searchItems(String query) async {
    try {
      final dtos = await api.searchItems(query);
      final entities = dtos
          .map((dto) => ItemEntity.fromDomain(dto.toDomain()))
          .toList();
      await dao.insertAll(entities);
    } catch (_) {
      // Sin API: se usa solo lo que ya está guardado.
    }
    final local = await dao.search(query);
    return local.map((entity) => entity.toDomain()).toList();
  }

  /// Del API; si falla, de la caché (así un resultado buscado sin internet
  /// también abre su detalle).
  @override
  Future<Item> getItemById(int id) async {
    try {
      final dto = await api.getItemById(id);
      return dto.toDomain();
    } catch (_) {
      final cached = await dao.getById(id);
      if (cached == null) rethrow;
      return cached.toDomain();
    }
  }

  @override
  Future<List<String>> getCategories() => api.getCategories();
}
