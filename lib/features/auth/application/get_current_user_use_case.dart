import 'package:flutter_practice/features/auth/domain/auth_repository.dart';
import 'package:flutter_practice/features/auth/domain/user.dart';

/// Usuario logueado (p. ej. para el saludo "Hola, John" en Home).
class GetCurrentUserUseCase {
  final AuthRepository repository;

  const new({required this.repository});

  User? execute() => repository.currentUser();
}
