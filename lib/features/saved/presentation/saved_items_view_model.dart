import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/saved/application/get_saved_items_use_case.dart';
import 'package:flutter_practice/features/saved/application/set_saved_use_case.dart';
import 'package:flutter_practice/features/saved/presentation/saved_items_state.dart';

/// 🔌 SAVED
class SavedItemsViewModel extends Cubit<SavedItemsState> {
  final GetSavedItemsUseCase getSavedItemsUseCase;
  final SetSavedUseCase setSavedUseCase;

  SavedItemsViewModel({
    required this.getSavedItemsUseCase,
    required this.setSavedUseCase,
  }) : super(const SavedItemsLoading());

  Future<void> loadSaved() async {
    emit(const SavedItemsLoading());
    try {
      emit(SavedItemsSuccess(await getSavedItemsUseCase.execute()));
    } catch (e) {
      emit(SavedItemsFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> remove(Item item) async {
    // 1. Fuera de la pantalla YA (Dismissible lo exige).
    final current = state;
    if (current is SavedItemsSuccess) {
      emit(
        SavedItemsSuccess(current.items.where((i) => i.id != item.id).toList()),
      );
    }
    // 2. Luego de sqflite. Si falla, recarga la lista real.
    try {
      await setSavedUseCase.execute(item, false);
    } catch (_) {
      await loadSaved();
    }
  }
}
