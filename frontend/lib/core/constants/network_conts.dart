class NetworkConsts {
  // Testing lokal (Chrome/web, backend `php artisan serve` di :8000):
  // static const baseUrl = 'http://127.0.0.1:8000/api';
  // static const baseUrlStorage = 'http://127.0.0.1:8000';

  // Testing lokal dari emulator Android (10.0.2.2 = alias loopback host):
  // static const baseUrl = 'http://10.0.2.2:8000/api';
  // static const baseUrlStorage = 'http://10.0.2.2:8000';

  // Produksi - WAJIB diaktifkan (dan dua baris di atas dikomentari)
  // sebelum deploy/build rilis mana pun.
  // Semua platform memakai HTTPS agar token dan data perjalanan tidak
  // dikirim melalui koneksi HTTP yang tidak terenkripsi.
  static const baseUrl = 'https://cemtrack.id/api';
  static const baseUrlStorage = 'https://cemtrack.id';

  /// APK rilis Android yang dihosting di server (lihat scripts/publish_apk.sh).
  static const androidApkUrl =
      'https://cemtrack.id/storage/downloads/cemtrack.apk';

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
    final value = path?.trim();
    if (value == null || value.isEmpty || value.toLowerCase() == 'null') {
      return null;
    }
    final uri = Uri.tryParse(value);
    final storedPath = uri?.path ?? value;
    final normalizedPath =
        storedPath.startsWith('/') ? storedPath : '/$storedPath';

    // Foto lokal lewat API agar mendapat CORS di Flutter web dan tetap
    // tersedia meskipun public/storage belum dibuat di server deployment.
    // Data lama dengan host APP_URL yang salah ikut dinormalisasi.
    if (normalizedPath.startsWith('/storage/')) {
      return '$baseUrlStorage/api/media/${normalizedPath.substring(9)}';
    }
    if (normalizedPath.startsWith('/api/media/')) {
      return '$baseUrlStorage$normalizedPath';
    }
    if (uri?.hasScheme == true) return value;
    return '$baseUrlStorage$normalizedPath';
  }
}
