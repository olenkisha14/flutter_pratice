import 'package:flutter_practice/features/comments/domain/comment.dart';
import 'package:flutter_practice/features/comments/domain/comment_repository.dart';
import 'package:flutter_practice/features/comments/infrastructure/remote/comment_api.dart';
import 'package:flutter_practice/features/comments/infrastructure/remote/create_comment_request_dto.dart';

class CommentRepositoryImpl implements CommentRepository {
  final CommentApi api;

  const new({required this.api});

  @override
  Future<List<Comment>> getComments(int itemId) async {
    final dtos = await api.getComments(itemId);
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<void> addComment({
    required int itemId,
    required String text,
    required int rating,
  }) {
    return api.addComment(
      CreateCommentRequestDto(itemId: itemId, text: text, rating: rating),
    );
  }
}
