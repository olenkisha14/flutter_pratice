import 'package:flutter_practice/features/comments/domain/comment_repository.dart';

class AddCommentUseCase {
  final CommentRepository repository;

  const new({required this.repository});

  /// Lógica de negocio: validar antes de llamar al backend.
  Future<void> execute({
    required int itemId,
    required String text,
    required int rating,
  }) {
    final clean = text.trim();
    if (clean.isEmpty) throw Exception('Escribe un comentario');
    // ⚠️ CAMBIA: rango de la calificación si el enunciado pide otro.
    if (rating < 1 || rating > 5) throw Exception('Elige de 1 a 5 estrellas');
    return repository.addComment(itemId: itemId, text: clean, rating: rating);
  }
}
