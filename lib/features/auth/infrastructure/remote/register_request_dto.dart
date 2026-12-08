/// 🔌 REGISTER — DTO de ENVÍO de POST /api/users/register.
/// 📡 JSON: { "firstName", "lastName", "email", "password" }
/// Si el API pide otros campos (p. ej. "name" o "phone"), agrégalos aquí,
/// en RegisterUseCase y en el formulario de RegisterPage.
class RegisterRequestDto {
  final String firstName;
  final String lastName;
  final String email;
  final String password;

  const new({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'password': password,
  };
}
