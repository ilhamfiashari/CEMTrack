// Helper lintas platform untuk kembali ke halaman sebelumnya di riwayat
// navigasi - implementasi sebenarnya beda antara web (browser history) dan
// mobile/desktop (tidak ada konsep itu, langsung fallback).
export 'go_back_history_stub.dart'
    if (dart.library.html) 'go_back_history_web.dart';
