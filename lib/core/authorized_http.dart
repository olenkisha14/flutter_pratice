import 'dart:convert';
import 'dart:io';

import 'package:recipe_app/core/session_storage.dart';
import 'package:http/http.dart' as http;

class AuthorizedHttp {
  final SessionStorage session;

  const new({required this.session});

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${session.token}',
  };

  Future<http.Response> get(String url) async {
    final response = await http.get(Uri.parse(url), headers: _headers);
    await _checkUnauthorized(response);
    return response;
  }

  Future<http.Response> post(String url, Object body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: _headers,
      body: jsonEncode(body),
    );
    await _checkUnauthorized(response);
    return response;
  }

  Future<void> _checkUnauthorized(http.Response response) async {
    if (response.statusCode == HttpStatus.unauthorized) {
      await session.expire();
      throw Exception('Tu sesión ha caducado, inicia sesión de nuevo');
    }
  }
}