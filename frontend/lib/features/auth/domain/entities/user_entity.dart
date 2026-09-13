class UserEntity {
  final int id;
  final String name;
  final String userName;
  final String email;
  final String? role;
  final String? imageUrl;
  final bool isActive;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? address;
  final String? provider;
  final DateTime? createdAt;
  final DateTime? passwordChangedAt;

  UserEntity({
    required this.id,
    required this.name,
    required this.userName,
    required this.email,
    this.role,
    this.imageUrl,
    this.isActive = true,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.provider,
    this.createdAt,
    this.passwordChangedAt,
  });
}
