import 'package:flutter_practice/features/items/domain/item.dart';

/// Estado de la búsqueda:
///   - `query` vacío  → se muestra el HISTORIAL.
///   - `query` con texto → se muestran los RESULTADOS.
class SearchState {
  final String query;
  final List<String> history;
  final List<Item> results;
  final bool isSearching;
  final String? errorMessage;

  const SearchState({
    this.query = '',
    this.history = const [],
    this.results = const [],
    this.isSearching = false,
    this.errorMessage,
  });

  bool get showHistory => query.trim().isEmpty;

  SearchState copyWith({
    String? query,
    List<String>? history,
    List<Item>? results,
    bool? isSearching,
    String? errorMessage,
  }) {
    return SearchState(
      query: query ?? this.query,
      history: history ?? this.history,
      results: results ?? this.results,
      isSearching: isSearching ?? this.isSearching,
      // errorMessage NO se copia: se limpia en cada emit.
      errorMessage: errorMessage,
    );
  }
}
