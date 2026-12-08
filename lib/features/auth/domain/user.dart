/// Entidad: el usuario tal como lo usa la app (no como lo manda el backend).
class User {
  final int? id;
  final String email;
  final String firstName;
  final String lastName;

  const new({
    this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => '$firstName $lastName'.trim();
}
