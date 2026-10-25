import 'package:web/web.dart' as web;

/// Memuat ulang halaman web, supaya versi aplikasi terbaru (hasil deploy
/// selama maintenance) ikut termuat begitu maintenance berakhir.
void reloadPage() {
  web.window.location.reload();
}
