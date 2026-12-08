import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/application/get_item_by_id_use_case.dart';
import 'package:flutter_practice/features/items/presentation/item_actions.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_state.dart';

// Las firmas de las acciones (IsFavoriteAction, SetSavedAction...) están en
// item_actions.dart: las comparten Home y Detail.

class ItemDetailViewModel extends Cubit<ItemDetailState> {
  final GetItemByIdUseCase getItemByIdUseCase;

  // Opcionales: null = esa feature no está instalada.
  final IsFavoriteAction? isFavorite;
  final SetFavoriteAction? setFavorite;
  final IsSavedAction? isSaved;
  final SetSavedAction? setSaved;
  final AddToCartAction? addToCartAction;

  ItemDetailViewModel({
    required this.getItemByIdUseCase,
    this.isFavorite,
    this.setFavorite,
    this.isSaved,
    this.setSaved,
    this.addToCartAction,
  }) : super(const ItemDetailState());

  /// La página los usa para mostrar u ocultar el botón ❤️ y "Add to cart".
  bool get canFavorite => setFavorite != null;
  bool get canSave => setSaved != null;
  bool get canAddToCart => addToCartAction != null;

  Future<void> loadItem(int id) async {
    emit(state.copyWith(isLoading: true));
    try {
      final item = await getItemByIdUseCase.execute(id);
      emit(state.copyWith(item: item, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return;
    }
    // El ❤️ se consulta aparte: si falla (p. ej. sin sesión) el detalle
    // igual se muestra, solo con el corazón vacío.
    try {
      final favorite = await isFavorite?.call(id) ?? false;
      emit(state.copyWith(isFavorite: favorite));
    } catch (_) {}
    // 🔌 SAVED: igual que el ❤️, pero local (no falla sin sesión).
    try {
      final saved = await isSaved?.call(id) ?? false;
      emit(state.copyWith(isSaved: saved));
    } catch (_) {}
  }

  void increment() {
    final stock = state.item?.stock ?? 0;
    if (state.quantity < stock) {
      emit(state.copyWith(quantity: state.quantity + 1));
    }
  }

  void decrement() {
    if (state.quantity > 1) emit(state.copyWith(quantity: state.quantity - 1));
  }

  // 🔌 FAVORITES: si borras la feature, puedes borrar también este método.
  Future<void> toggleFavorite() async {
    final item = state.item;
    final set = setFavorite;
    if (item == null || set == null) return;
    final newValue = !state.isFavorite;
    try {
      await set(item.id, newValue);
      emit(
        state.copyWith(
          isFavorite: newValue,
          message: newValue ? 'Agregado a favoritos' : 'Quitado de favoritos',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(message: e.toString().replaceFirst('Exception: ', '')),
      );
    }
  }

  // 🔌 SAVED: si borras la feature, puedes borrar también este método.
  Future<void> toggleSaved() async {
    final item = state.item;
    final set = setSaved;
    if (item == null || set == null) return;
    final newValue = !state.isSaved;
    try {
      await set(item, newValue);
      emit(
        state.copyWith(
          isSaved: newValue,
          message: newValue
              ? 'Guardado en el teléfono'
              : 'Quitado de guardados',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(message: e.toString().replaceFirst('Exception: ', '')),
      );
    }
  }

  // 🔌 CART: si borras la feature, puedes borrar también este método.
  Future<void> addToCart() async {
    final item = state.item;
    final add = addToCartAction;
    if (item == null || add == null) return;
    try {
      await add(item.id, state.quantity);
      emit(state.copyWith(message: 'Agregado al carrito (${state.quantity})'));
    } catch (e) {
      emit(
        state.copyWith(message: e.toString().replaceFirst('Exception: ', '')),
      );
    }
  }
}
