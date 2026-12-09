import 'dart:convert';
import 'dart:io';

import 'package:recipe_app/features/auth/infrastructure/remote/login_request_dto.dart';
import 'package:recipe_app/features/auth/infrastructure/remote/login_response_dto.dart';
import 'package:http/http.dart' as http;

class AuthApi {
  static const _baseUrl = 'https://recipeapp-frgjf0fdcna7gtck.eastus-01.azurewebsites.net/api/users';

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Future<LoginResponseDto> login(LoginRequestDto request) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: _jsonHeaders,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == HttpStatus.ok) {
      return LoginResponseDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Credenciales inválidas');
  }

}