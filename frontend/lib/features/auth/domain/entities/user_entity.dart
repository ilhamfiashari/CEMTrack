class UserEntity {
  final int id;
  final String name;
  final String userName;
  final String email;
  final String? role;
  final String? imageUrl;
  final bool isActive;

  UserEntity({
    required this.id,
    required this.name,
    required this.userName,
    required this.email,
    this.role,
    this.imageUrl,
    this.isActive = true,
  });
}
