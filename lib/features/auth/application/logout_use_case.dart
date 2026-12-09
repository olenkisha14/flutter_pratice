import 'package:recipe_app/features/auth/domain/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  Future<void> execute() => repository.logout();
}