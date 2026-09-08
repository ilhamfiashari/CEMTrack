// Notifikasi Web Notifications API selama pengukuran berlangsung di web -
// tidak ada konsep "foreground service" di browser, jadi ini pakai
// `Notification` bawaan browser sebagai padanan paling dekat. Implementasi
// sebenarnya cuma tersedia di web (dart:html/package:web tidak ada di
// mobile/desktop), sama seperti pola di go_back_history.dart.
export 'tracking_web_notification_stub.dart'
    if (dart.library.html) 'tracking_web_notification_web.dart';
