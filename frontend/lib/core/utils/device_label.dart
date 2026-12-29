/// Heuristik sederhana (bukan library parsing penuh) untuk meringkas user
/// agent mentah jadi "Chrome di Windows"/"Safari di iOS" - dipakai
/// riwayat aktivitas, sesi aktif dan percobaan login.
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
