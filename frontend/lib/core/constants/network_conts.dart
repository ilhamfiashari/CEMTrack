import 'package:flutter/foundation.dart';

class NetworkConsts {
  /// Server produksi. Selalu HTTPS supaya token dan data perjalanan tidak
  /// pernah lewat koneksi yang tidak terenkripsi.
  static const productionOrigin = 'https://cemtrack.id';

  /// Asal API. Aplikasi yang dibuka dari `localhost` memakai alamat halamannya
  /// sendiri: server lokal (web_dev_config.yaml atau tool/local_server.dart)
  /// meneruskan `/api` ke backend. Memanggil produksi langsung dari localhost
  /// selalu diblokir browser, karena CORS produksi memang hanya mengizinkan
  /// https://cemtrack.id.
  static final String baseUrlStorage = originFor(isWeb: kIsWeb, page: Uri.base);
  static final String baseUrl = '$baseUrlStorage/api';

  @visibleForTesting
  static String originFor({required bool isWeb, required Uri page}) {
    final isLocalPage = isWeb &&
        page.scheme.startsWith('http') &&
        (page.host == 'localhost' || page.host == '127.0.0.1');
    return isLocalPage ? page.origin : productionOrigin;
  }

  /// APK rilis Android yang dihosting di server (lihat scripts/publish_apk.sh).
  static const androidApkUrl =
      'https://cemtrack.id/storage/downloads/cemtrack.apk';

  /// Hash SHA-256 di samping APK. Lewat [baseUrlStorage], supaya halaman yang
  /// dibuka dari localhost juga bisa membacanya.
  static final String androidApkHashUrl =
      '$baseUrlStorage${Uri.parse(androidApkUrl).path}.sha256';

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
