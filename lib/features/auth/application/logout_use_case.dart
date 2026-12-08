import 'package:flutter_practice/features/auth/domain/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  Future<void> execute() => repository.logout();
}
