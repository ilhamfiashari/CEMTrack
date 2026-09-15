import 'package:flutter/foundation.dart';

import '../../injections.dart';
import '../constants/common_constants.dart';
import '../network/dio_client.dart';
import '../utils/common_utils.dart';

/// Sumber kebenaran TUNGGAL status login yang bisa dibaca SECARA SINKRON.
///
/// Dibutuhkan karena penjaga rute GoRouter (`redirect`) harus mengembalikan
/// keputusan seketika - ia tidak bisa menunggu `Future` dari secure storage.
/// Tanpa ini, satu-satunya pemeriksaan login ada di SplashScreen (yang cuma
/// jalan di path '/'), sehingga siapa pun bisa mengetik '/admin/home' atau
/// '/home' langsung di address bar dan halamannya tetap ter-render - baru
/// gagal belakangan saat request API balas 401/403. Halaman yang sempat
/// tampil itulah yang terlihat "kebuka sekilas".
///
/// Nilainya di-hydrate SEKALI sebelum `runApp()` (pola yang sama dengan
/// ThemeCubit/LocaleCubit di main.dart) lalu dijaga tetap sinkron lewat
/// [signIn]/[signOut]. Sebagai [ChangeNotifier], instance ini dipasang
/// sebagai `refreshListenable` router supaya penjaga rute langsung
/// dievaluasi ulang begitu status login berubah.
///
/// CATATAN KEAMANAN: ini murni penjaga sisi KLIEN (mencegah UI yang tidak
/// berhak ikut ter-render). Otorisasi sebenarnya tetap ditegakkan server
/// lewat middleware `auth:sanctum` + `admin`/`superadmin` di backend -
/// peran yang tersimpan di perangkat tidak pernah dipercaya sebagai izin.
class AuthSession extends ChangeNotifier {
  String _token = '';
  String _role = '';

  /// True kalau perangkat menyimpan token sesi (belum tentu masih valid di
  /// server - server tetap yang memutuskan lewat 401).
  bool get isLoggedIn => _token.isNotEmpty;

  /// True untuk role 'admin' maupun 'superadmin' - keduanya boleh membuka
  /// area /admin (lihat AdminMiddleware di backend yang memakai daftar
  /// yang sama).
  bool get isAdmin => _role == 'admin' || _role == 'superadmin';

  String get role => _role;

  /// Membaca status login yang tersimpan. Dipanggil sekali dari `main()`
  /// SEBELUM `runApp()` supaya frame pertama pun sudah dijaga.
  Future<void> hydrate() async {
    _token =
        await CommonUtils.readFromSecureStorage(key: CommonConstants.token);
    _role = await CommonUtils.readFromSecureStorage(key: CommonConstants.role);
    notifyListeners();
  }

  /// Memastikan sesi yang tersimpan MASIH sah menurut server, dan memakai
  /// role versi SERVER - bukan yang tersimpan di perangkat.
  ///
  /// Penting khususnya di web: secure storage di sana berujung pada
  /// localStorage yang bisa disunting pemilik browser. Tanpa langkah ini,
  /// seseorang tinggal menulis role='admin' di localStorage untuk membuat
  /// penjaga rute meloloskan kerangka halaman admin (datanya tetap ditolak
  /// server dengan 403, tapi tampilannya terlanjur muncul - persis yang
  /// tidak diinginkan).
  ///
  /// Token yang sudah dicabut membuat DioClient membalas 401 dan memanggil
  /// [signOut] otomatis. Kalau yang gagal cuma jaringan (offline), status
  /// lokal sengaja dipertahankan supaya aplikasi tetap bisa dibuka - server
  /// tetap jadi penjaga sesungguhnya di setiap request berikutnya.
  Future<void> verifyWithServer() async {
    if (_token.isEmpty) return;

    try {
      final response = await sl<DioClient>().get(endpoint: '/user');
      final serverRole = response is Map ? response['role']?.toString() : null;

      if (serverRole != null && serverRole.isNotEmpty && serverRole != _role) {
        _role = serverRole;
        await CommonUtils.writeToSecureStorage(
          key: CommonConstants.role,
          value: serverRole,
        );
        notifyListeners();
      }
    } catch (_) {
      // Sengaja diabaikan: 401 sudah ditangani DioClient (memanggil
      // signOut), sisanya kemungkinan gangguan jaringan.
    }
  }

  /// Dipanggil setelah login berhasil - menyimpan kredensial sekaligus
  /// memperbarui status in-memory yang dibaca penjaga rute.
  Future<void> signIn({required String token, required String role}) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.token,
      value: token,
    );
    if (role.isNotEmpty) {
      await CommonUtils.writeToSecureStorage(
        key: CommonConstants.role,
        value: role,
      );
    }

    _token = token;
    _role = role;
    notifyListeners();
  }

  /// Menghapus sesi (logout manual maupun paksa saat server balas 401).
  ///
  /// SATU-SATUNYA jalan keluar yang benar: membersihkan secure storage DAN
  /// status in-memory sekaligus. Kalau hanya storage yang dibersihkan,
  /// penjaga rute masih mengira pengguna login sampai aplikasi di-restart.
  Future<void> signOut() async {
    _token = '';
    _role = '';
    await CommonUtils.clearSecureStorage();
    notifyListeners();
  }
}
