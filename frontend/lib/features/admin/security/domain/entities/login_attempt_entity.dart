import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart'
    show deviceLabelFromUserAgent;

class LoginAttemptUserEntity {
  final int id;
  final String name;
  final String role;

  const LoginAttemptUserEntity({
    required this.id,
    required this.name,
    required this.role,
  });
}

/// Satu baris tab "Login Attempt" - mencakup percobaan BERHASIL maupun
/// GAGAL (termasuk ke email yang tidak terdaftar, [user] null) - beda dari
/// ActivityLogType.login yang hanya mencatat login yang berhasil.
class LoginAttemptEntity {
  final int id;
  final String email;
  final LoginAttemptUserEntity? user;
  final String? ipAddress;
  final String? userAgent;
  final bool successful;
  final String? reason;
  final DateTime? createdAt;

  const LoginAttemptEntity({
    required this.id,
    required this.email,
    this.user,
    this.ipAddress,
    this.userAgent,
    required this.successful,
    this.reason,
    this.createdAt,
  });

  String get deviceLabel => deviceLabelFromUserAgent(userAgent);
}

class LoginAttemptPageEntity {
  final List<LoginAttemptEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  const LoginAttemptPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  factory LoginAttemptPageEntity.empty() => const LoginAttemptPageEntity(
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        perPage: 10,
      );
}
