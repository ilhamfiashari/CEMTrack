import 'package:smart_emission_tracker/imports.dart';

abstract class ProfileRemoteDataSource {
  Future<dynamic> updateProfile({
    required String name,
    String? photoPath,
  });

  Future<dynamic> getAbout();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient client;

  ProfileRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> updateProfile({
    required String name,
    String? photoPath,
  }) async {
    final queryParameters = <String, dynamic>{
      'name': name,
    };

    if (photoPath != null) {
      // XFile.path bisa berupa blob: URL (web) atau path filesystem asli
      // (mobile) - XFile.readAsBytes() menangani keduanya, beda dengan
      // MultipartFile.fromFile yang butuh path filesystem sungguhan.
      final xFile = XFile(photoPath);
      queryParameters['photo'] = MultipartFile.fromBytes(
        await xFile.readAsBytes(),
        filename: xFile.name,
      );
    }

    final response = await client.postMultipartForm(
      endpoint: '/user',
      body: queryParameters,
    );
    return response;
  }

  @override
  Future<dynamic> getAbout() async {
    final response = await client.get(endpoint: '/about');
    return response;
  }
}
