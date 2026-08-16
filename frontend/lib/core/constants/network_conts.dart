import 'package:flutter/foundation.dart' show kIsWeb;

class NetworkConsts {
  // static const baseUrl = 'http://10.0.2.2:8000/api';
  // static const baseUrlStorage = 'http://10.0.2.2:8000';
  // Web wajib pakai https (di-proxy lewat domain yang sama) karena browser
  // memblokir request http:// dari halaman https:// (mixed content).
  static const baseUrl =
      kIsWeb ? 'https://cemtrack.id/api' : 'http://103.247.10.78/api';
  static const baseUrlStorage =
      kIsWeb ? 'https://cemtrack.id' : 'http://103.247.10.78';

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
      return path;
    }
    return '$baseUrlStorage$path';
  }
}
