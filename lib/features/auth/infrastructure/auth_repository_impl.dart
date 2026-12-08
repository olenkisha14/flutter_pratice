import 'package:flutter_practice/core/session_storage.dart';
import 'package:flutter_practice/features/auth/domain/auth_repository.dart';
import 'package:flutter_practice/features/auth/domain/user.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/auth_api.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/login_request_dto.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/register_request_dto.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/user_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;
  final SessionStorage session;

  const new({required this.api, required this.session});

  @override
  Future<User> login(String email, String password) async {
    final dto = await api.login(
      LoginRequestDto(email: email, password: password),
    );

    // Guarda token + usuario EN DISCO → la sesión sobrevive al cerrar la app.
    await session.save(
      token: dto.token,
      userId: dto.user.id,
      // Si el API no devuelve el email, usamos el que escribió el usuario.
      email: dto.user.email.isEmpty ? email : dto.user.email,
      firstName: dto.user.firstName,
      lastName: dto.user.lastName,
    );
    return currentUser()!;
  }

  // 🔌 REGISTER
  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return api.register(
      RegisterRequestDto(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<User?> restoreSession({required bool validateWithServer}) async {
    if (!session.isLoggedIn) return null;

    // Modo A: confiamos en el token guardado.
    if (!validateWithServer) return currentUser();

    // Modo B: preguntamos al servidor si el token sigue siendo válido.
    try {
      final UserDto? dto = await api.me(session.token!);
      if (dto == null) {
        await session.clear(); // token vencido/inválido
        return null;
      }
      // Refresca los datos por si cambiaron en el servidor.
      await session.save(
        token: session.token!,
        userId: dto.id,
        email: dto.email,
        firstName: dto.firstName,
        lastName: dto.lastName,
      );
      return currentUser();
    } catch (_) {
      // Sin conexión: dejamos entrar con la sesión guardada (como modo A).
      return currentUser();
    }
  }

  @override
  User? currentUser() {
    if (!session.isLoggedIn) return null;
    return User(
      id: session.userId,
      email: session.email,
      firstName: session.firstName,
      lastName: session.lastName,
    );
  }

  @override
  Future<void> logout() => session.clear();
}
