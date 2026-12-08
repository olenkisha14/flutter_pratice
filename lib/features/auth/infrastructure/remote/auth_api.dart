import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/features/auth/infrastructure/remote/login_request_dto.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/login_response_dto.dart';
// 🔌 REGISTER
import 'package:flutter_practice/features/auth/infrastructure/remote/register_request_dto.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/user_dto.dart';
import 'package:http/http.dart' as http;

/// Cliente HTTP encargado de las peticiones de autenticación y registro.
class AuthApi {
  // ⚠️ CAMBIA: URL completa del recurso (sin "/" final).
  //   - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  //   - Web / Escritorio / Simulador iOS: http://localhost:8003
  static const _baseUrl = 'http://10.0.2.2:8003/api/users';

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Future<LoginResponseDto> login(LoginRequestDto request) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: _jsonHeaders,
      body: jsonEncode(request.toJson()),
    );

    // 📡 ¿200 o 201? Revisa en Swagger qué código devuelve el login.
    if (response.statusCode == HttpStatus.ok) {
      return LoginResponseDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Credenciales inválidas');
  }

  // 🔌 REGISTER: sin registro → borra este método.
  Future<void> register(RegisterRequestDto request) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: _jsonHeaders,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == HttpStatus.ok ||
        response.statusCode == HttpStatus.created) {
      return;
    }
    // 📡 409 = el correo ya existe (en este API). Otros APIs usan 400.
    if (response.statusCode == HttpStatus.conflict) {
      throw Exception('El correo ingresado ya se encuentra registrado');
    }
    throw Exception('No fue posible completar el registro');
  }

  /// 🔌 Modo B (con /me): valida el token actual; devuelve null si no es válido.
  /// Solo se usa con `validateWithServer: true` en el DI.
  /// Usa `http` directo en lugar de `AuthorizedHttp` para que un 401 durante el
  /// arranque no dispare el listener global de expiración de sesión.
  Future<UserDto?> me(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/me'),
      headers: {..._jsonHeaders, 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == HttpStatus.ok) {
      return UserDto.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == HttpStatus.unauthorized) return null;
    throw Exception('No se pudo validar la sesión');
  }
}
