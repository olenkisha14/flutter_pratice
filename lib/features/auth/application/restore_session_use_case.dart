import 'package:recipe_app/features/auth/domain/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/user.dart';

class RestoreSessionUseCase {
  final AuthRepository repository;
  final bool validateWithServer;

  const new({required this.repository, this.validateWithServer = false});

  Future<User?> execute() =>
      repository.restoreSession(validateWithServer: validateWithServer);
}