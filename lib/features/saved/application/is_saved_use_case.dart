import 'package:flutter_practice/features/saved/domain/saved_item_repository.dart';

/// Para pintar el 🔖 lleno o vacío al abrir el detalle.
class IsSavedUseCase {
  final SavedItemRepository repository;

  const new({required this.repository});

  Future<bool> execute(int itemId) => repository.isSaved(itemId);
}
