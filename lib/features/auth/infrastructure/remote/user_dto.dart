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
      id: json['id'],            
      email: json['email'] ?? '', 
      firstName: json['firstName'] ?? '', 
      lastName: json['lastName'] ?? '', 
    );
  }
}