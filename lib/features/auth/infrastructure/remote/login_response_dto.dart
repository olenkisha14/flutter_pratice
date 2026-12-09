import 'package:recipe_app/features/auth/infrastructure/remote/user_dto.dart';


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