import 'package:flutter_practice/features/auth/domain/auth_repository.dart';

/// 🔌 REGISTER: si el examen no pide registro, borra este archivo
/// (y su bloque en el DI).
class RegisterUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  /// Valida en la app lo que el backend también validaría, para dar un
  /// mensaje claro sin esperar la respuesta del servidor.
  Future<void> execute({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final cleanEmail = email.trim();
    if (firstName.trim().isEmpty ||
        lastName.trim().isEmpty ||
        cleanEmail.isEmpty ||
        password.isEmpty) {
      throw Exception('Completa todos los campos');
    }
    // ⚠️ CAMBIA: reglas de validación que pida el enunciado.
    if (!cleanEmail.contains('@')) {
      throw Exception('Ingresa un correo válido');
    }
    if (password != confirmPassword) {
      throw Exception('Las contraseñas no coinciden');
    }
    return repository.register(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: cleanEmail,
      password: password,
    );
  }
}
