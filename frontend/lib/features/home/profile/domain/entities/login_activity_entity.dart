class LoginActivityEntity {
  final String? ipAddress;
  final String? userAgent;
  final DateTime? loggedInAt;

  /// Kota/negara dari alamat IP login terakhir (mis. "Jakarta, Indonesia") -
  /// null kalau IP-nya privat/lokal (dev lokal) atau layanan lookup-nya
  /// gagal, BUKAN berarti error - kartu Aktivitas Akun cukup menampilkan
  /// "Tidak diketahui" untuk kasus ini.
  final String? location;

  /// "Aktif sekarang" - selalu terisi kalau data ini berhasil dimuat sama
  /// sekali (endpoint-nya butuh token yang masih valid), jadi bukan status
  /// yang benar-benar dicek per baris.
  final String? sessionStatus;

  /// "Google" atau "Email & Password", dari provider akun pengguna.
  final String? loginMethod;

  /// Label relatif Bahasa Indonesia ("Baru saja", "5 menit lalu", dst.)
  /// dari waktu login terakhir - sudah diformat di backend.
  final String? lastActive;

  const LoginActivityEntity({
    this.ipAddress,
    this.userAgent,
    this.loggedInAt,
    this.location,
    this.sessionStatus,
    this.loginMethod,
    this.lastActive,
  });

  /// Ringkasan perangkat dari user agent mentah - heuristik sederhana
  /// (bukan library parsing penuh) cukup untuk menampilkan "Chrome di
  /// Windows"/"Safari di iOS" di kartu Aktivitas Akun.
  String get deviceLabel {
    final ua = userAgent;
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
}
