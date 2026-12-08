import 'package:flutter_practice/features/search/domain/search_history_repository.dart';

class DeleteSearchQueryUseCase {
  final SearchHistoryRepository repository;

  const new({required this.repository});

  Future<void> execute(String query) => repository.delete(query);
}
