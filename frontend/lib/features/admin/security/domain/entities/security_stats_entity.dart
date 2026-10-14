/// Satu kartu ringkasan jumlah peran di puncak halaman "Keamanan & Akses".
class RoleStatEntity {
  final int total;
  final int newLast30Days;

  const RoleStatEntity({required this.total, required this.newLast30Days});

  factory RoleStatEntity.zero() =>
      const RoleStatEntity(total: 0, newLast30Days: 0);
}

/// `superadmin` sengaja nullable - backend menyembunyikannya dari admin
/// biasa (GET /admin/security/stats), sama seperti akun superadmin yang
/// tidak pernah tampil di Manajemen User untuk admin biasa.
class SecurityStatsEntity {
  final RoleStatEntity total;
  final RoleStatEntity admin;
  final RoleStatEntity user;
  final RoleStatEntity? superadmin;

  const SecurityStatsEntity({
    required this.total,
    required this.admin,
    required this.user,
    this.superadmin,
  });

  factory SecurityStatsEntity.empty() => SecurityStatsEntity(
        total: RoleStatEntity.zero(),
        admin: RoleStatEntity.zero(),
        user: RoleStatEntity.zero(),
      );
}
