import 'package:smart_emission_tracker/imports.dart';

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

  Future<dynamic> getMyLoginActivity();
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
      // XFile ASLI dari image_picker langsung, bukan dibangun ulang dari
      // String path - sebelumnya kode ini membuat XFile baru cuma dari
      // path (XFile(photoPath)) tanpa nama file, jadi field `name`-nya
      // selalu kosong ('') dan setiap unggah foto profil gagal lolos
      // validasi backend (mimes:jpg,jpeg,png butuh ekstensi dari nama
      // file) TANPA pesan error yang jelas - respons tetap "berhasil"
      // untuk field lain, tapi foto tidak pernah benar-benar tersimpan.
      // Meneruskan XFile aslinya (sama seperti alur unggah foto kendaraan
      // yang sudah terbukti berhasil) menghindari masalah ini sama
      // sekali.
      queryParameters['photo'] = MultipartFile.fromBytes(
        await photo.readAsBytes(),
        filename: photo.name,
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

  @override
  Future<dynamic> getMyLoginActivity() async {
    final response = await client.get(endpoint: '/login-logs/me');
    return response;
  }
}
