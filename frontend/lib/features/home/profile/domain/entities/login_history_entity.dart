/// Satu baris tabel Riwayat Login di layar Profil.
class LoginHistoryEntryEntity {
  final int id;
  final String? ipAddress;
  final String? userAgent;
  final DateTime? loggedInAt;
  final String? location;

  /// True hanya untuk baris paling baru di halaman pertama - lihat
  /// penjelasan yang sama di AuthController::myLoginLogs (backend).
  final bool isCurrentSession;

  const LoginHistoryEntryEntity({
    required this.id,
    this.ipAddress,
    this.userAgent,
    this.loggedInAt,
    this.location,
    this.isCurrentSession = false,
  });

  String get deviceLabel => deviceLabelFromUserAgent(userAgent);
}

class LoginHistoryPageEntity {
  final List<LoginHistoryEntryEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const LoginHistoryPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory LoginHistoryPageEntity.empty() => const LoginHistoryPageEntity(
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
      );
}

/// Heuristik sederhana (bukan library parsing penuh) untuk meringkas user
/// agent mentah jadi "Chrome di Windows"/"Safari di iOS" - dipakai
/// [LoginHistoryEntryEntity.deviceLabel] di tabel riwayat login.
String deviceLabelFromUserAgent(String? ua) {
  if (ua == null || ua.isEmpty) return 'Tidak diketahui';

  final browser = switch (ua) {
    _ when ua.contains('Edg/') => 'Edge',
    _ when ua.contains('OPR/') || ua.contains('Opera') => 'Opera',
    _ when ua.contains('Chrome/') => 'Chrome',
    _ when ua.contains('CriOS') => 'Chrome',
    _ when ua.contains('Firefox/') => 'Firefox',
    _ when ua.contains('Safari/') => 'Safari',
    _ => 'Browser',
  };

  final os = switch (ua) {
    _ when ua.contains('Windows') => 'Windows',
    _ when ua.contains('Mac OS X') || ua.contains('Macintosh') => 'macOS',
    _ when ua.contains('Android') => 'Android',
    _ when ua.contains('iPhone') || ua.contains('iPad') => 'iOS',
    _ when ua.contains('Linux') => 'Linux',
    _ => null,
  };

  return os != null ? '$browser di $os' : browser;
}
