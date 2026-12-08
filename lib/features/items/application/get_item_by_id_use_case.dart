import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/domain/item_repository.dart';

/// El API tiene GET /api/items/{id}. Si en tu examen la lista ya trae
/// todos los datos del detalle, puedes saltarte este caso de uso y pasar
/// el Item directamente a la pantalla de detalle.
class GetItemByIdUseCase {
  final ItemRepository repository;

  const new({required this.repository});

  Future<Item> execute(int id) => repository.getItemById(id);
}
