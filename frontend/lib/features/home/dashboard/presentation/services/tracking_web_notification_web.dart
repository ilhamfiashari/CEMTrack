// Implementasi web asli, pakai Web Notifications API lewat package:web.
// Browser tidak punya konsep foreground service seperti Android (proses
// yang dijamin tetap hidup selama notifikasi tampil) - ini murni notifikasi
// biasa yang diperbarui isinya selama tab masih terbuka. Kalau tab
// ditutup/dinonaktifkan browser saat di-minimize di HP, pembaruan berhenti
// sampai tab aktif lagi.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

const String _notificationTag = 'cemtrack-tracking';

// Notification API tidak menyediakan cara membaca instance yang sedang
// tampil, jadi referensi ke instance TERAKHIR disimpan sendiri di sini
// supaya bisa ditutup manual saat pengukuran berhenti.
web.Notification? _activeNotification;
DateTime? _lastUpdateAt;

// Diperbarui tiap detik dari DashboardBloc, tapi membuat objek Notification
// baru semahal itu tidak perlu tiap detik - throttle ke sekali per 5 detik
// supaya tidak membebani browser dengan notifikasi yang dibuat ulang terus
// menerus.
const Duration _minUpdateInterval = Duration(seconds: 5);

Future<void> requestWebNotificationPermission() async {
  if (!_isNotificationSupported()) return;
  if (web.Notification.permission == 'default') {
    await web.Notification.requestPermission().toDart;
  }
}

void showOrUpdateWebTrackingNotification({
  required double distance,
  required double co2,
  required double ch4,
  required double n2o,
}) {
  if (!_isNotificationSupported()) return;
  if (web.Notification.permission != 'granted') return;

  final now = DateTime.now();
  if (_lastUpdateAt != null &&
      now.difference(_lastUpdateAt!) < _minUpdateInterval) {
    return;
  }
  _lastUpdateAt = now;

  // Tag yang sama + renotify:false membuat browser mengganti notifikasi
  // yang sudah tampil secara diam-diam (tanpa suara/getar ulang), mirip
  // `onlyAlertOnce` di sisi Android.
  _activeNotification = web.Notification(
    'Mengukur emisi • ${distance.toStringAsFixed(2)} km',
    web.NotificationOptions(
      tag: _notificationTag,
      body: 'CO2 ${co2.toStringAsFixed(2)} g · '
          'CH4 ${ch4.toStringAsFixed(2)} g · '
          'N2O ${n2o.toStringAsFixed(2)} g',
      renotify: false,
      silent: true,
    ),
  );
}

void closeWebTrackingNotification() {
  _activeNotification?.close();
  _activeNotification = null;
  _lastUpdateAt = null;
}

bool _isNotificationSupported() {
  // Beberapa browser (mis. sebagian browser mobile) tidak mengekspos
  // window.Notification sama sekali - constructor/property statis akan
  // melempar kalau dipanggil begitu saja, jadi cek keberadaannya dulu.
  return globalContext.has('Notification');
}
