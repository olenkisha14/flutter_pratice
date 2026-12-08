import 'package:flutter_practice/features/auth/domain/auth_repository.dart';
import 'package:flutter_practice/features/auth/domain/user.dart';

class LoginUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  /// Lógica de negocio: limpiar y validar antes de llamar al backend.
  Future<User> execute(String email, String password) {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw Exception('Ingresa tu correo y contraseña');
    }
    return repository.login(cleanEmail, password);
  }
}
