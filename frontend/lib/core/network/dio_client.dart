import '../../imports.dart';
import '../maintenance/maintenance_controller.dart';

/// Detail error HTTP yang diperlukan alur tertentu, misalnya waktu tunggu
/// request OTP. [toString] tetap hanya mengembalikan pesan agar pemanggil lama
/// tidak berubah perilakunya.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  final String message;
  final int? statusCode;
  final dynamic data;

  @override
  String toString() => message;
}

/// Wrapper klien HTTP untuk permintaan jaringan.
///
/// Memusatkan panggilan API, manajemen token, dan penanganan error dasar.
class DioClient {
  late final Dio _dio;
  late final BaseOptions options;

  DioClient({Dio? dio}) {
    options = BaseOptions(
      baseUrl: NetworkConsts.baseUrl,
      connectTimeout: NetworkConsts.connectionTimeout,
      receiveTimeout: NetworkConsts.receiveTimeout,
      responseType: ResponseType.json,
      headers: {HttpHeaders.acceptHeader: 'application/json'},
    );

    _dio = dio ?? Dio(options);
    _dio.options = options;
    _dio.interceptors.addAll([
      // 503 `maintenance: true` dari endpoint mana pun = server sedang
      // maintenance dan akun ini bukan admin: umumkan ke penjaga rute supaya
      // layar maintenance tampil. Error tetap diteruskan ke pemanggil.
      InterceptorsWrapper(onError: (e, handler) {
        final body = e.response?.data;
        if (e.response?.statusCode == 503 &&
            body is Map &&
            body['maintenance'] == true &&
            sl.isRegistered<MaintenanceController>()) {
          sl<MaintenanceController>().reportBlocked(body);
        }
        handler.next(e);
      }),
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        error: true,
        compact: true,
        maxWidth: 90,
        enabled: kDebugMode,
      ),
    ]);
  }

  /// Mengirim permintaan GET ke endpoint yang ditentukan.
  ///
  /// Secara otomatis melampirkan token bearer yang tersimpan dan mengembalikan
  /// data respons yang telah diparse atau melempar exception deskriptif.
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) rethrow;
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) _moveToLogin();

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengirim permintaan POST dengan konten body JSON.
  ///
  /// Menggunakan token bearer yang tersimpan untuk autentikasi dan mengembalikan data respons.
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      final options = Options(
        headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
      );

      final response = await _dio.post(endpoint, data: body, options: options);
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401 && endpoint != '/login') {
        _moveToLogin();
        return;
      }

      throw ApiException(
        message: _getExceptionMessage(e: e),
        statusCode: e.response?.statusCode,
        data: e.response?.data,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengirim permintaan PATCH dengan konten body JSON.
  ///
  /// Menggunakan token bearer yang tersimpan untuk autentikasi dan mengembalikan data respons.
  Future<dynamic> patch({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
    CancelToken? cancelToken,
  }) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      final options = Options(
        headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
      );

      final response = await _dio.patch(
        endpoint,
        data: body,
        options: options,
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401 && endpoint != '/login') {
        _moveToLogin();
        return;
      }

      throw _getExceptionMessage(e: e);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengunggah satu file ke endpoint yang ditentukan.
  ///
  /// File dikirim sebagai multipart form data dan menggunakan autentikasi.
  Future<dynamic> postFile({
    required String endpoint,
    required String path,
    required String name,
  }) async {
    FormData formData = FormData.fromMap({
      "avatar": await MultipartFile.fromFile(path, filename: name),
    });

    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      final response = await _dio.post(endpoint, data: formData);
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) {
        _moveToLogin();
        return;
      }

      if (e.response == null) {
        throw Exception(e.message);
      }

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengirim data multipart form ke server.
  ///
  /// Berguna untuk permintaan yang mencakup file dan field biasa.
  Future<dynamic> postMultipartForm({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    FormData formData = FormData.fromMap(body);

    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      final response = await _dio.post(endpoint, data: formData);
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) {
        _moveToLogin();
      }

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengirim permintaan PUT dengan konten body JSON.
  ///
  /// Memperbarui resource di server dan mengembalikan data respons.
  Future<dynamic> put({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      final response = await _dio.put(endpoint, data: body);
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) {
        _moveToLogin();
        return;
      }

      if (e.response == null) {
        throw Exception(e.message);
      }

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengirim permintaan DELETE dengan payload body opsional.
  ///
  /// Digunakan untuk menghapus resource dan menangani respons server.
  Future<dynamic> delete({
    required String endpoint,
    Function? onError,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      final response = await _dio.delete(
        endpoint,
        data: body,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) {
        _moveToLogin();
        return;
      }

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengunduh byte mentah dari URL dan menyimpannya ke file lokal.
  ///
  /// Menggunakan token autentikasi saat tersedia.
  Future downloadFile({required String url, required String savePath}) async {
    try {
      final token = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.token,
      );
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';

      Response response = await _dio.get(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: false,
        ),
      );

      File file = File(savePath);
      var raf = file.openSync(mode: FileMode.write);

      raf.writeFromSync(response.data);
      await raf.close();
    } on DioException catch (e) {
      if (e.response == null) throw Exception(e.message);
      if (e.response!.statusCode == 401) {
        _moveToLogin();
        return;
      }

      throw Exception(_getExceptionMessage(e: e));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Mengambil teks error dari respons server di dalam Dio exception.
  ///
  /// Menangani baik format `{"message": "..."}` maupun format error
  /// validasi ala Laravel `{"errors": {"field": ["pesan"]}}`, dengan
  /// fallback pesan generik agar tidak pernah melempar null/tipe salah.
  String _getExceptionMessage({required DioException e}) {
    final data = e.response?.data;

    if (data is Map) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;

      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
        if (firstError is String && firstError.isNotEmpty) return firstError;
      }
    }

    return 'Terjadi kesalahan, silakan coba lagi.';
  }

  /// Menghapus kredensial yang tersimpan dan mengarahkan aplikasi ke layar login.
  ///
  /// Lewat [AuthSession.signOut] (bukan clearSecureStorage langsung) supaya
  /// status login in-memory ikut dikosongkan - penjaga rute lalu langsung
  /// menendang halaman mana pun yang sedang terbuka, termasuk area admin.
  void _moveToLogin() async {
    // Jalur penanganan error tidak boleh ikut melempar error. AuthSession
    // baru terdaftar setelah bootstrap di main() (dan sengaja tidak
    // didaftarkan di sebagian widget test), jadi kalau 401 datang sebelum
    // itu, kredensialnya tetap harus terhapus - cukup tanpa pembaruan
    // status in-memory yang memang belum ada pembacanya.
    if (sl.isRegistered<AuthSession>()) {
      await sl<AuthSession>().signOut();
    } else {
      await CommonUtils.clearSecureStorage();
    }

    final context = rootNavigatorKey.currentContext;
    if (context != null && context.mounted) {
      context.go(Routes.login);
    }
  }
}
