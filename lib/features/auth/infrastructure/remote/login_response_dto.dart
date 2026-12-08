import 'package:flutter_practice/features/auth/infrastructure/remote/user_dto.dart';

/// DTO de RESPUESTA del login.
///
/// 📡 JSON (este API): { "token": "eyJ...", "user": { "id", "email", "firstName", "lastName" } }
///
/// 📡 Si tu API lo devuelve distinto, solo cambia `fromJson`:
///   - Datos SUELTOS:  { "token": "...", "firstName": "...", ... }
///       → user: UserDto.fromJson(json)
///   - Otro nombre de token: { "accessToken": "..." }
///       → token: json['accessToken']
///   - Sin datos de usuario: { "token": "..." }
///       → user: UserDto.fromJson(json['user'] ?? {})  (quedan vacíos, no rompe)
class LoginResponseDto {
  final String token;
  final UserDto user;

  const new({required this.token, required this.user});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      token: json['token'], // 📡 clave del token
      user: UserDto.fromJson(json['user'] ?? {}), // 📡 ¿anidado en "user"?
    );
  }
}
