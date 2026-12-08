/// Body de POST /api/comments.
/// 📡 JSON: { "itemId": 1, "text": "...", "rating": 5 }
class CreateCommentRequestDto {
  final int itemId;
  final String text;
  final int rating;

  const new({required this.itemId, required this.text, required this.rating});

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'text': text, // 📡 p. ej. 'comment' / 'content'
    'rating': rating,
  };
}
