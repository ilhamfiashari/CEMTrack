/// Kunci konstanta bersama yang digunakan di helper penyimpanan dan jaringan.
///
/// Menyimpan nilai ini secara terpusat mengurangi risiko penggunaan kunci tidak konsisten.
class CommonConstants {
  /// Kunci untuk menyimpan token autentikasi aplikasi.
  static const token = 'token';

  /// Kunci untuk menyimpan apakah aplikasi sudah pernah dibuka sebelumnya.
  static const isInit = 'isInit';

  /// Kunci untuk menyimpan data profil pengguna yang diserialisasi.
  static const userData = 'userData';

  /// Kunci untuk menyimpan identifier unik pengguna.
  static const userId = 'userId';

  /// Kunci untuk menyimpan role pengguna.
  static const role = 'role';

  /// Kunci untuk menyimpan preferensi mode tampilan (dark/light/system).
  static const themeMode = 'themeMode';

  /// Kunci untuk menyimpan preferensi bahasa aplikasi (kode locale, mis.
  /// 'id' atau 'en').
  static const appLocale = 'appLocale';

  /// Kunci untuk menyimpan preferensi aktif/nonaktif notifikasi perjalanan.
  static const notificationPrefEnabled = 'notificationPrefEnabled';

  /// Kunci preferensi satuan tampilan (metric / imperial).
  static const measurementUnit = 'measurementUnit';

  /// Kunci untuk menyimpan daftar signature notifikasi admin yang sudah
  /// ditandai dibaca (JSON list of String) - supaya status "sudah dibaca"
  /// bertahan setelah hard refresh, bukan cuma tersimpan di memori.
  static const adminNotificationsRead = 'adminNotificationsRead';

  /// Apakah pengukuran dimulai otomatis saat berkendara: 'true', 'false', atau
  /// kosong bila pengguna belum pernah ditanya.
  static const autoDriveEnabled = 'autoDriveEnabled';

  /// Id kendaraan yang dipakai pengukuran otomatis.
  static const autoDriveVehicle = 'autoDriveVehicle';

  /// Kunci untuk menyimpan email pengguna.
  static const email = 'email';

  /// Client ID Google untuk autentikasi server (diperlukan untuk Android).
  /// Dapatkan dari Firebase Console -> Authentication -> Google -> Web SDK configuration.
  static const googleServerClientId =
      '417808207068-9jtpmah2s1bsfvpf8fb6t9dq0cd2t52p.apps.googleusercontent.com';

  /// API key Geoapify (free tier, 3.000 credit/hari) - dipakai buat render
  /// gambar preview rute statis di popup "Rute Perjalanan". Ini token
  /// publik yang memang didesain ikut ter-bundle di aplikasi client (mirip
  /// googleServerClientId di atas) - kalau perlu diganti/di-revoke, generate
  /// baru dari https://myprojects.geoapify.com/.
  static const geoapifyApiKey = 'd8fdbf272c8e4ca5a484c1d0d4b0c904';
}
