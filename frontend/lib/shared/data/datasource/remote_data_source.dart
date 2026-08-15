
import '../../../imports.dart';

abstract class RemoteDataSource {
  Future<dynamic> post({required String endpoint, dynamic body});
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  });
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final DioClient _dioClient;

  RemoteDataSourceImpl(this._dioClient);

  @override
  Future<dynamic> post({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dioClient.post(endpoint: endpoint, body: body);
  }

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dioClient.get(
      endpoint: endpoint,
      queryParameters: queryParameters,
    );
  }
}
