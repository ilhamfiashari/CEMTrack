import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/shared/data/datasource/profile_remote_datasource.dart';

class _CapturingDioClient extends DioClient {
  Map<String, dynamic>? capturedBody;

  @override
  Future<dynamic> postMultipartForm({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    capturedBody = body;
    return {
      'data': {'photo': '/storage/users/saved.jpg'}
    };
  }
}

void main() {
  test(
      'updateProfile meneruskan XFile ASLI (bukan dibangun ulang dari path '
      'string) - sebelumnya XFile(photoPath) yang dibangun ulang punya '
      '.name kosong ("") karena constructor itu tidak diberi parameter '
      '`name`, jadi setiap unggah foto profil ditolak validasi backend '
      '(mimes butuh ekstensi dari nama file) tanpa error yang terlihat',
      () async {
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    final capturingClient = _CapturingDioClient();
    sl.registerSingleton<DioClient>(capturingClient);
    addTearDown(() {
      if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    });

    // XFile.fromData di VM/io (dipakai `flutter test`) menurunkan .name
    // dari basename `path`, BUKAN dari parameter `name` (beda dengan versi
    // web-nya, yang doc comment-nya sendiri bilang "name ignored... only
    // to match the web version") - jadi path di sini yang menentukan nama
    // file yang benar-benar terbaca oleh kode produksi (photo.name).
    final photo = XFile.fromData(
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3, 4, 5]),
      path: 'foto-profil.jpg',
      mimeType: 'image/jpeg',
    );

    final datasource = ProfileRemoteDataSourceImpl(capturingClient);
    await datasource.updateProfile(name: 'Budi Santoso', photo: photo);

    expect(capturingClient.capturedBody, isNotNull);
    final sentPhoto = capturingClient.capturedBody!['photo'];
    expect(sentPhoto, isA<MultipartFile>());
    // Nama file yang benar-benar terkirim ke backend harus sama dengan
    // nama file asli - BUKAN kosong seperti bug sebelumnya.
    expect((sentPhoto as MultipartFile).filename, 'foto-profil.jpg');
    expect(sentPhoto.contentType.toString(), 'image/jpeg');
  });
}
