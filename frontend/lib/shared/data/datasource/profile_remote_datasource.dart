import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';

abstract class ProfileRemoteDataSource {
  Future<dynamic> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  });

  Future<dynamic> getAbout();

  Future<dynamic> getMyLoginHistory({int? page});
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient client;

  ProfileRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async {
    final queryParameters = <String, dynamic>{
      'name': name,
      if (phone != null) 'phone': phone,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (address != null) 'address': address,
    };

    if (photo != null) {
      queryParameters['photo'] =
          await ImageFileValidator.toMultipartFile(photo);
    }

    final response = await client.postMultipartForm(
      endpoint: '/user',
      body: queryParameters,
    );
    if (response is! Map || response['data'] is! Map) {
      throw Exception('Server tidak mengembalikan profil yang tersimpan.');
    }
    if (photo != null &&
        NetworkConsts.resolveStorageUrl(response['data']['photo'] as String?) ==
            null) {
      throw Exception('Foto profil belum tersimpan. Silakan coba kembali.');
    }
    return response;
  }

  @override
  Future<dynamic> getAbout() async {
    final response = await client.get(endpoint: '/about');
    return response;
  }

  @override
  Future<dynamic> getMyLoginHistory({int? page}) async {
    final response = await client.get(
      endpoint: '/login-logs/me/history',
      queryParameters: page != null ? {'page': page} : null,
    );
    return response;
  }
}
