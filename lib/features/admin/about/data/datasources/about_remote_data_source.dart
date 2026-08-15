import 'package:smart_emission_tracker/imports.dart';

abstract class AboutRemoteDataSource {
  Future<dynamic> getAboutData();
  Future<dynamic> updateData({
    required String name,
    required String version,
    required String description,
  });
}

class AboutRemoteDataSourceImpl implements AboutRemoteDataSource {
  final DioClient _dioClient;

  AboutRemoteDataSourceImpl(this._dioClient);

  @override
  Future<dynamic> getAboutData() async {
    final response = await _dioClient.get(endpoint: '/about');
    return response;
  }

  @override
  Future<dynamic> updateData(
      {required String name,
      required String version,
      required String description}) async {
    final response = await _dioClient.post(endpoint: '/admin/about', body: {
      'appName': name,
      'version': version,
      'description': description
    });
    return response;
  }
}
