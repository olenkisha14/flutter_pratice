import 'package:flutter_practice/features/search/domain/search_history_repository.dart';

class SaveSearchQueryUseCase {
  final SearchHistoryRepository repository;

  const new({required this.repository});

  /// Lógica de negocio: no guardar textos vacíos y normalizar espacios.
  Future<void> execute(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    await repository.save(clean);
  }
}
