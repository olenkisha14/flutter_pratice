import 'package:flutter_practice/features/items/domain/item.dart';

/// 🔌 SAVED
sealed class SavedItemsState {
  const SavedItemsState();
}

class SavedItemsLoading extends SavedItemsState {
  const SavedItemsLoading();
}

class SavedItemsSuccess extends SavedItemsState {
  final List<Item> items;

  const SavedItemsSuccess(this.items);
}

class SavedItemsFailure extends SavedItemsState {
  final String message;

  const SavedItemsFailure(this.message);
}
