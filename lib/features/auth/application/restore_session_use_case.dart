import 'package:flutter_practice/features/auth/domain/auth_repository.dart';
import 'package:flutter_practice/features/auth/domain/user.dart';

/// Al abrir la app: ¿hay una sesión guardada? → ir directo a la app.
///
/// 🔌 DOS MODOS (se elige en el DI con `validateWithServer`):
///   - false (modo A, "solo login"): si hay token guardado, entra directo.
///     Si el token venció, el primer endpoint 🔒 responde 401 y
///     AuthorizedHttp manda al login. Sirve aunque el API NO tenga /me.
///   - true  (modo B, "con /me"): antes de entrar, valida el token con
///     GET /api/users/me. Solo si tu API tiene ese endpoint.
class RestoreSessionUseCase {
  final AuthRepository repository;
  final bool validateWithServer;

  const new({required this.repository, this.validateWithServer = false});

  Future<User?> execute() =>
      repository.restoreSession(validateWithServer: validateWithServer);
}
