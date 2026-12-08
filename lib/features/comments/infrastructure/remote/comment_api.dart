import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/core/authorized_http.dart';
import 'package:flutter_practice/features/comments/infrastructure/remote/comment_dto.dart';
import 'package:flutter_practice/features/comments/infrastructure/remote/create_comment_request_dto.dart';
import 'package:http/http.dart' as http;

/// GET es público (http normal) · POST es protegido (AuthorizedHttp).
class CommentApi {
  final AuthorizedHttp authorizedHttp;

  // ⚠️ CAMBIA: URL completa del recurso (sin "/" final).
  //   Otros APIs usan .../api/items/{id}/comments.
  //   - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  //   - Web / Escritorio / Simulador iOS: http://localhost:8003
  static const _baseUrl = 'http://10.0.2.2:8003/api/comments';

  const new({required this.authorizedHttp});

  /// GET /api/comments/{itemId}
  Future<List<CommentDto>> getComments(int itemId) async {
    final response = await http.get(Uri.parse('$_baseUrl/$itemId'));

    if (response.statusCode == HttpStatus.ok) {
      // 📡 { "count", "results": [...] }. Si viene [...] directo:
      //   final List jsons = jsonDecode(response.body);
      final json = jsonDecode(response.body);
      final List jsons = json['results'];
      return jsons.map((e) => CommentDto.fromJson(e)).toList();
    }
    throw Exception('No se pudieron cargar los comentarios');
  }

  /// POST /api/comments 🔒
  Future<void> addComment(CreateCommentRequestDto request) async {
    final response = await authorizedHttp.post(_baseUrl, request.toJson());

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception('No se pudo publicar el comentario');
    }
  }
}
