import 'package:recipe_app/core/session_storage.dart';
import 'package:recipe_app/features/auth/domain/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/user.dart';
import 'package:recipe_app/features/auth/infrastructure/remote/auth_api.dart';
import 'package:recipe_app/features/auth/infrastructure/remote/login_request_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;
  final SessionStorage session;

  const new({required this.api, required this.session});

  @override
  Future<User> login(String email, String password) async {
    final dto = await api.login(
      LoginRequestDto(email: email, password: password),
    );

    await session.save(
      token: dto.token,
      userId: dto.user.id,
      email: dto.user.email.isEmpty ? email : dto.user.email,
      firstName: dto.user.firstName,
      lastName: dto.user.lastName,
    );
    return currentUser()!;
  }


  @override
  Future<User?> restoreSession({required bool validateWithServer}) async {
    if (!session.isLoggedIn) return null;

    if (!validateWithServer) return currentUser();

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