import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'token': 'upload-test-token'});
  });

  DioClient failingClient({int? status}) {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      handler.reject(DioException(
        requestOptions: request,
        type: status == null
            ? DioExceptionType.connectionError
            : DioExceptionType.badResponse,
        message: 'Cannot connect to upload server',
        response: status == null
            ? null
            : Response(
                requestOptions: request,
                statusCode: status,
                data: {'message': 'Unauthenticated.'},
              ),
      ));
    }));
    return DioClient(dio: dio);
  }

  test(
      'upload network failure reports an error without dereferencing a null response',
      () async {
    await expectLater(
      failingClient()
          .postMultipartForm(endpoint: '/user', body: {'name': 'Test'}),
      throwsA(isA<Exception>().having(
          (error) => error.toString(), 'message', contains('Tidak dapat terhubung ke server'))),
    );
  });

  test('upload HTTP 401 throws instead of returning a false success', () async {
    await expectLater(
      failingClient(status: 401)
          .postMultipartForm(endpoint: '/user', body: {'name': 'Test'}),
      throwsA(isA<Exception>().having(
          (error) => error.toString(), 'message', contains('Unauthenticated'))),
    );
  });
}
