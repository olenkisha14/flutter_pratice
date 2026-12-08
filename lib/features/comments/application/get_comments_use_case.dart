import 'package:flutter_practice/features/comments/domain/comment.dart';
import 'package:flutter_practice/features/comments/domain/comment_repository.dart';

class GetCommentsUseCase {
  final CommentRepository repository;

  const new({required this.repository});

  Future<List<Comment>> execute(int itemId) => repository.getComments(itemId);
}
