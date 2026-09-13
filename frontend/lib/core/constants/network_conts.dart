class NetworkConsts {
  // Testing lokal (Chrome/web, backend `php artisan serve` di :8000):
  static const baseUrl = 'http://127.0.0.1:8000/api';
  static const baseUrlStorage = 'http://127.0.0.1:8000';

  // Testing lokal dari emulator Android (10.0.2.2 = alias loopback host):
  // static const baseUrl = 'http://10.0.2.2:8000/api';
  // static const baseUrlStorage = 'http://10.0.2.2:8000';

  // Produksi - WAJIB diaktifkan lagi (dan dua baris di atas dikomentari)
  // sebelum deploy/build rilis mana pun.
  // Semua platform memakai HTTPS agar token dan data perjalanan tidak
  // dikirim melalui koneksi HTTP yang tidak terenkripsi.
  // static const baseUrl = 'https://cemtrack.id/api';
  // static const baseUrlStorage = 'https://cemtrack.id';

  static const connectionTimeout = Duration(minutes: 1);
  static const receiveTimeout = Duration(minutes: 1);

  static const loginEndpoint = '/auth/login';
  static const logoutEndpoint = '/auth/logout';
  static const userEndpoint = '/auth/user';
  static const activeAttendanceEndpoint = '/attendances/active';
  static const checkInEndpoint = '/attendances/check_in';
  static const checkOutEndpoint = '/attendances/check_out';
  static const productsEndpoint = '/products';
  static const stockOpnamesEndpoint = '/stock_opnames';
  static const stockOpnameProductsEndpoint = '/stock_opname_products';
  static const productCategoriesEndpoint = '/product_categories';
  static const salesEndpoint = '/sales';
  static const samplingsEndpoint = '/samplings';
  static const samplingProductsEndpoint = '/sampling_products';
  static const updateEndpoint = '/materials';
  static const updateCategoriesEndpoint = '/material_categories';
  static const notificationsEndpoint = '/notifications';
  static const brandDisplayGuidelines = '/display_guidelines';
  static const brandDisplayEndpoint = '/brand_displays';
  static const brandDisplayValidateEndpoint = '/brand_displays/validate';

  /// Mengubah path foto tersimpan (mis. dari field `photo`) jadi URL utuh
  /// yang bisa dipakai [CachedNetworkImage].
  ///
  /// Menangani dua kelas data lama yang sebelumnya bikin gambar gagal
  /// dimuat (tampil sebagai logo placeholder di user & admin):
  /// - `photo` null/kosong/string literal "null" -> null (biar caller
  ///   tampilkan placeholder tanpa sempat coba fetch network sama sekali).
  /// - `photo` sudah berupa URL utuh (mis. data lama era dummy/seed yang
  ///   nyimpan link eksternal seperti placeholder.com) -> dipakai apa
  ///   adanya, TIDAK digabung lagi dengan [baseUrlStorage] (sebelumnya
  ///   selalu digabung mentah-mentah jadi
  ///   "https://cemtrack.idhttps://..." yang jelas tidak bisa di-resolve).
  static String? resolveStorageUrl(String? path) {
    if (path == null || path.isEmpty || path == 'null') return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      // URL absolut yang menunjuk ke "/storage/..." MILIK BACKEND SENDIRI
      // (bukan link eksternal murni seperti placeholder.com dari data
      // dummy lama) - backend sempat membekukan host/port APP_URL saat
      // upload (mis. jadi "http://localhost/storage/..." tanpa port sama
      // sekali, beda dari baseUrlStorage yang sebenarnya dipakai di sini),
      // jadi foto lama yang sudah terlanjur tersimpan dengan host salah
      // tetap gagal dimuat walau backend sekarang sudah menyimpan path
      // relatif untuk upload baru. Ambil ulang cuma bagian path-nya
      // ("/storage/...") dan gabung ke baseUrlStorage yang aktif sekarang,
      // bukan percaya host yang sudah "beku" di URL lama.
      final storageIndex = path.indexOf('/storage/');
      if (storageIndex != -1) {
        return '$baseUrlStorage${path.substring(storageIndex)}';
      }
      return path;
    }
    return '$baseUrlStorage$path';
  }
}
