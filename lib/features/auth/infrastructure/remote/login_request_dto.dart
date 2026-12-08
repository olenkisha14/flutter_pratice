/// DTO de ENVÍO: forma exacta del body que pide POST /api/users/login.
/// 📡 JSON: { "email": "...", "password": "..." }
/// Si el API pide "username" en vez de "email", cambia la clave aquí.
class LoginRequestDto {
  final String email;
  final String password;

  const new({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}
