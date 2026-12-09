import 'package:recipe_app/features/auth/domain/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/user.dart';

class LoginUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  Future<User> execute(String email, String password) {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw Exception('Ingresa tu correo y contraseña');
    }
    return repository.login(cleanEmail, password);
  }
}