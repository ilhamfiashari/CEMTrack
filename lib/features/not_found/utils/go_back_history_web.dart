import 'package:web/web.dart' as web;

/// Kembali ke entri riwayat browser sebelumnya - ini yang membuat tombol
/// "kembali" di halaman 404 benar-benar mendarat di halaman terakhir yang
/// berhasil terbuka (apa pun rute/rolenya: user, admin, atau superadmin),
/// bukan selalu ke satu halaman tetap. go_router mendaftarkan setiap
/// `context.go()` sebagai entri riwayat browser baru, jadi navigasi ke
/// route yang salah masih meninggalkan jejak yang bisa ditelusuri balik
/// lewat History API ini.
///
/// [fallback] dipanggil kalau tidak ada riwayat untuk ditelusuri balik
/// (mis. link 404 dibuka langsung sebagai halaman pertama di tab ini).
void goBackInHistory(void Function() fallback) {
  if (web.window.history.length > 1) {
    web.window.history.back();
  } else {
    fallback();
  }
}
