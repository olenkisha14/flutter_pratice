/// 📡 JSON: forma del usuario que devuelve el API (en login y en /me):
///   { "id": 1, "email": "string", "firstName": "John", "lastName": "Doe" }
class UserDto {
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

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'], //                  📡 si no viene → null (no rompe)
      email: json['email'] ?? '', //      📡 otro nombre de clave? cámbialo aquí
      firstName: json['firstName'] ?? '', // 📡 p. ej. json['first_name']
      lastName: json['lastName'] ?? '', //   📡 p. ej. json['last_name']
    );
  }
}
