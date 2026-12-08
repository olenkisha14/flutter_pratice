import 'package:flutter_practice/features/search/domain/search_history_repository.dart';

class GetSearchHistoryUseCase {
  final SearchHistoryRepository repository;

  const new({required this.repository});

  Future<List<String>> execute() => repository.getHistory();
}
