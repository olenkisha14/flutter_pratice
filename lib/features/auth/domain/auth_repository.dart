import 'package:recipe_app/features/auth/domain/user.dart';

abstract class AuthRepository {
  Future<User> login(String email, String password);

  Future<User?> restoreSession({required bool validateWithServer});

  User? currentUser();

  Future<void> logout();
}