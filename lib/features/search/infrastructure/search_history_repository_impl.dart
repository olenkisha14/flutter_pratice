import 'package:flutter_practice/features/search/domain/search_history_repository.dart';
import 'package:flutter_practice/features/search/infrastructure/local/search_history_dao.dart';

class SearchHistoryRepositoryImpl implements SearchHistoryRepository {
  final SearchHistoryDao dao;

  const new({required this.dao});

  @override
  Future<List<String>> getHistory() => dao.getAll();

  @override
  Future<void> save(String query) => dao.insert(query);

  @override
  Future<void> delete(String query) => dao.delete(query);

  @override
  Future<void> clear() => dao.deleteAll();
}
