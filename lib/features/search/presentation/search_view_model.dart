import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/application/search_items_use_case.dart';
import 'package:flutter_practice/features/search/application/clear_search_history_use_case.dart';
import 'package:flutter_practice/features/search/application/delete_search_query_use_case.dart';
import 'package:flutter_practice/features/search/application/get_search_history_use_case.dart';
import 'package:flutter_practice/features/search/application/save_search_query_use_case.dart';
import 'package:flutter_practice/features/search/presentation/search_state.dart';

/// Busca en el API mientras escribes (con debounce) y guarda en el
/// historial SOLO cuando confirmas (Enter o tocas un resultado): así no se
/// llena de "a", "ab", "abc"...
///
/// Usa SearchItemsUseCase de items (dependencia intencional: buscar es una
/// consulta de items).
class SearchViewModel extends Cubit<SearchState> {
  final SearchItemsUseCase searchItemsUseCase;
  final GetSearchHistoryUseCase getSearchHistoryUseCase;
  final SaveSearchQueryUseCase saveSearchQueryUseCase;
  final DeleteSearchQueryUseCase deleteSearchQueryUseCase;
  final ClearSearchHistoryUseCase clearSearchHistoryUseCase;

  // ⚠️ CAMBIA (opcional): espera tras la última tecla antes de llamar al API.
  static const _debounce = Duration(milliseconds: 400);
  Timer? _timer;

  SearchViewModel({
    required this.searchItemsUseCase,
    required this.getSearchHistoryUseCase,
    required this.saveSearchQueryUseCase,
    required this.deleteSearchQueryUseCase,
    required this.clearSearchHistoryUseCase,
  }) : super(const SearchState());

  Future<void> loadHistory() async {
    final history = await getSearchHistoryUseCase.execute();
    emit(state.copyWith(history: history));
  }

  /// Cada tecla. Espera `_debounce` sin escribir y recién busca.
  void onQueryChanged(String query) {
    _timer?.cancel();
    emit(
      state.copyWith(query: query, results: query.trim().isEmpty ? [] : null),
    );
    if (query.trim().isEmpty) return;
    _timer = Timer(_debounce, () => _search(query));
  }

  /// Enter en el teclado o tocar una búsqueda del historial.
  Future<void> submit(String query) async {
    _timer?.cancel();
    emit(state.copyWith(query: query));
    await saveSearchQueryUseCase.execute(query);
    await loadHistory();
    await _search(query);
  }

  /// Al tocar un resultado también se guarda lo que se buscó.
  Future<void> rememberCurrentQuery() async {
    await saveSearchQueryUseCase.execute(state.query);
    await loadHistory();
  }

  Future<void> deleteFromHistory(String query) async {
    await deleteSearchQueryUseCase.execute(query);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await clearSearchHistoryUseCase.execute();
    await loadHistory();
  }

  Future<void> _search(String query) async {
    emit(state.copyWith(isSearching: true));
    try {
      final results = await searchItemsUseCase.execute(query);
      // Si el usuario siguió escribiendo, ignora esta respuesta vieja.
      if (isClosed || query != state.query) return;
      emit(state.copyWith(results: results, isSearching: false));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSearching: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
