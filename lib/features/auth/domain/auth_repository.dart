import 'package:flutter_practice/features/auth/domain/user.dart';

/// Contrato: QUÉ se puede hacer. El CÓMO está en AuthRepositoryImpl.
abstract class AuthRepository {
  /// Inicia sesión y GUARDA la sesión (token + usuario) en el teléfono.
  Future<User> login(String email, String password);

  // 🔌 REGISTER: si quitas el registro, borra este método.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  /// Sesión guardada al abrir la app. null = no hay sesión (ir al login).
  /// `validateWithServer`: true → confirma el token con GET /me (modo B).
  Future<User?> restoreSession({required bool validateWithServer});

  /// Usuario de la sesión actual (sin red). null si no hay sesión.
  User? currentUser();

  Future<void> logout();
}
