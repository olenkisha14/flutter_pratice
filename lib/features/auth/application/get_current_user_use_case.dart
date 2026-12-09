import 'package:recipe_app/features/auth/domain/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/user.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  User? execute() => repository.currentUser();
}