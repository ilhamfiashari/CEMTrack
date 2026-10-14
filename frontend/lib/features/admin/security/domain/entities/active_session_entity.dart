import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart'
    show deviceLabelFromUserAgent;

class SessionUserEntity {
  final int id;
  final String name;
  final String email;
  final String role;

  const SessionUserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}

/// Satu baris tab "Sesi Aktif" - baris login_logs yang token Sanctum-nya
/// MASIH ada di server (lihat AdminSecurityController::sessions() di
/// backend), bukan sekadar riwayat login.
class ActiveSessionEntity {
  final int id;
  final SessionUserEntity? user;
  final String? ipAddress;
  final String? userAgent;
  final String? location;
  final DateTime? loggedInAt;
  final DateTime? lastUsedAt;

  const ActiveSessionEntity({
    required this.id,
    this.user,
    this.ipAddress,
    this.userAgent,
    this.location,
    this.loggedInAt,
    this.lastUsedAt,
  });

  String get deviceLabel => deviceLabelFromUserAgent(userAgent);
}

class ActiveSessionPageEntity {
  final List<ActiveSessionEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  const ActiveSessionPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  factory ActiveSessionPageEntity.empty() => const ActiveSessionPageEntity(
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        perPage: 10,
      );
}
