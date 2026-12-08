import 'package:flutter_practice/features/comments/domain/comment.dart';

/// Lista + formulario a la vez → clase con copyWith.
class CommentsState {
  final bool isLoading;
  final String? errorMessage;
  final List<Comment> comments;
  final bool isSending;

  /// Mensaje de una sola vez para el SnackBar.
  final String? message;

  /// Cambia cada vez que se publica uno → la página limpia el formulario.
  final int sentCount;

  const CommentsState({
    this.isLoading = true,
    this.errorMessage,
    this.comments = const [],
    this.isSending = false,
    this.message,
    this.sentCount = 0,
  });

  /// Promedio de estrellas (0 si no hay comentarios).
  double get averageRating => comments.isEmpty
      ? 0
      : comments.fold<int>(0, (sum, c) => sum + c.rating) / comments.length;

  CommentsState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Comment>? comments,
    bool? isSending,
    String? message,
    int? sentCount,
  }) {
    return CommentsState(
      isLoading: isLoading ?? this.isLoading,
      comments: comments ?? this.comments,
      isSending: isSending ?? this.isSending,
      sentCount: sentCount ?? this.sentCount,
      // errorMessage y message NO se copian: se limpian en cada emit.
      errorMessage: errorMessage,
      message: message,
    );
  }
}
