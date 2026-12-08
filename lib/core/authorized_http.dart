import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/core/session_storage.dart';
import 'package:http/http.dart' as http;

/// Wrapper HTTP para rutas que requieren autenticación (token Bearer).
///
/// Evita duplicar lógica en cada `*_api.dart`:
///   1. Inyecta automáticamente `Authorization: Bearer <token>`.
///   2. Ante un HTTP 401, invalida la sesión local y dispara la redirección
///      al login mediante `session.expire()`.
///
/// Recibe la URL COMPLETA del endpoint: cada `*_api.dart` define la suya.
///
/// Utilizado por cart, favorites y comments (POST).
/// Las rutas públicas (items, GET comments) usan el paquete `http` directo.
class AuthorizedHttp {
  final SessionStorage session;

  const new({required this.session});

  // 📡 Cabeceras estándar JSON + Bearer. Si el API usa otro header
  // (ej. "x-access-token"), ajústalo SOLO aquí.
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

  // Verifica si el servidor rechazó el token por expiración o invalidez.
  Future<void> _checkUnauthorized(http.Response response) async {
    if (response.statusCode == HttpStatus.unauthorized) {
      await session.expire();
      throw Exception('Tu sesión ha caducado, inicia sesión de nuevo');
    }
  }
}
