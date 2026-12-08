import 'package:flutter_practice/features/comments/domain/comment.dart';

/// 📡 JSON de cada comentario en GET /api/comments/{itemId}:
///   { "id": 1, "itemId": 1, "userId": 1, "userName": "John Doe",
///     "text": "...", "rating": 5, "createdAt": "2026-12-07T10:00:00+00:00" }
class CommentDto {
  final int id;
  final int itemId;
  final String userName;
  final String text;
  final int rating;
  final String? createdAt;

  const new({
    required this.id,
    required this.itemId,
    required this.userName,
    required this.text,
    required this.rating,
    this.createdAt,
  });

  factory CommentDto.fromJson(Map<String, dynamic> json) {
    return CommentDto(
      id: json['id'],
      itemId: json['itemId'] ?? 0,
      userName: json['userName'] ?? 'Anónimo', // 📡 p. ej. json['user']['name']
      text:
          json['text'] ??
          '', //                 📡 p. ej. json['comment'] / json['content']
      rating: (json['rating'] as num? ?? 0).toInt(), // 📡 acepta 4 o 4.0
      createdAt: json['createdAt'],
    );
  }

  Comment toDomain() => Comment(
    id: id,
    itemId: itemId,
    userName: userName,
    text: text,
    rating: rating,
    // tryParse → si la fecha no viene o tiene otro formato, queda null.
    createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
  );
}
