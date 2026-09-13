import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';

// Signature 8 byte pertama file PNG asli - selalu sama persis di setiap
// file PNG, dipakai untuk deteksi "sungguhan gambar atau bukan".
final _pngSignature = Uint8List.fromList(
    [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3, 4]);

// 3 byte pertama file JPEG asli - selalu FF D8 FF.
final _jpegSignature = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0, 1, 2, 3, 4]);

XFile _fakeFile(String path, Uint8List bytes) =>
    XFile.fromData(bytes, path: path);

void main() {
  group('ImageFileValidator.validate', () {
    test('menerima PNG asli dengan ekstensi .png', () async {
      final error = await ImageFileValidator.validate(
          _fakeFile('foto.png', _pngSignature));
      expect(error, isNull);
    });

    test('menerima JPEG asli dengan ekstensi .jpg', () async {
      final error = await ImageFileValidator.validate(
          _fakeFile('foto.jpg', _jpegSignature));
      expect(error, isNull);
    });

    test('menolak file yang lebih besar dari batas ukuran', () async {
      final bigBytes = Uint8List.fromList([
        ..._jpegSignature,
        ...List.filled(3 * 1024 * 1024, 0),
      ]);
      final error = await ImageFileValidator.validate(
        _fakeFile('foto.jpg', bigBytes),
        maxSizeInBytes: 2 * 1024 * 1024,
      );
      expect(error, contains('2MB'));
    });

    test('menolak ekstensi yang bukan JPG/PNG (mis. .gif)', () async {
      final error = await ImageFileValidator.validate(
          _fakeFile('foto.gif', _pngSignature));
      expect(error, contains('JPG atau PNG'));
    });

    test(
        'menolak file berekstensi .jpg tapi isinya BUKAN gambar sungguhan '
        '(pemalsuan ekstensi)', () async {
      // File teks biasa diganti nama jadi foto.jpg - skenario persis yang
      // diminta untuk dicek: ekstensi dipalsukan, isi byte bukan gambar.
      final notAnImage =
          Uint8List.fromList('ini bukan gambar, cuma teks biasa'.codeUnits);
      final error = await ImageFileValidator.validate(
          _fakeFile('foto.jpg', notAnImage));
      expect(error, isNotNull);
      expect(error, contains('tidak dikenali'));
    });

    test(
        'menolak file .exe yang cuma diganti nama ekstensinya jadi .png',
        () async {
      // MZ header - signature awal file executable Windows (.exe) asli.
      final exeBytes =
          Uint8List.fromList([0x4D, 0x5A, 0x90, 0x00, 0x03, 0x00, 0x00, 0x00]);
      final error = await ImageFileValidator.validate(
          _fakeFile('malware.png', exeBytes));
      expect(error, isNotNull);
      expect(error, contains('tidak dikenali'));
    });
  });
}
