import 'package:flutter_practice/features/comments/domain/comment.dart';

abstract class CommentRepository {
  /// Público (no necesita sesión).
  Future<List<Comment>> getComments(int itemId);

  /// Requiere sesión (token).
  Future<void> addComment({
    required int itemId,
    required String text,
    required int rating,
  });
}
