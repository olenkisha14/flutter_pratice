import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/saved/domain/saved_item_repository.dart';

/// Guarda (true) o quita (false). Recibe el Item COMPLETO porque se guarda
/// una copia en sqflite (a diferencia del ❤️, que solo manda el id al API).
class SetSavedUseCase {
  final SavedItemRepository repository;

  const new({required this.repository});

  Future<void> execute(Item item, bool saved) =>
      saved ? repository.save(item) : repository.remove(item.id);
}
