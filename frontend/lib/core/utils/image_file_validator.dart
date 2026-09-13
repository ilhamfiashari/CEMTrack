import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

/// Validasi foto kendaraan sebelum diunggah - ukuran, ekstensi nama file,
/// DAN isi byte file sungguhan (magic number/signature).
///
/// Ekstensi nama file gampang dipalsukan (mis. `virus.exe` diganti nama
/// jadi `foto.jpg` sebelum diunggah) - kalau cuma mengandalkan nama file
/// atau MIME type yang dilaporkan browser/OS (keduanya juga bisa
/// dipalsukan), file semacam itu akan lolos padahal bukan gambar
/// sungguhan. [validate] membaca beberapa byte pertama file dan
/// mencocokkan dengan signature resmi JPEG/PNG supaya pemalsuan ekstensi
/// tetap ketahuan.
class ImageFileValidator {
  /// Satu batas ukuran yang sama untuk SEMUA unggahan gambar di app ini
  /// (foto profil maupun foto kendaraan) - sebelumnya beda-beda (2MB di
  /// sini, override manual 5MB khusus foto profil), sekarang diseragamkan.
  static const int defaultMaxBytes = 1 * 1024 * 1024; // 1MB
  static const _allowedExtensions = {'jpg', 'jpeg', 'png'};

  /// Null berarti valid - selain itu adalah pesan error siap tampil ke
  /// pengguna.
  static Future<String?> validate(
    XFile file, {
    int maxSizeInBytes = defaultMaxBytes,
  }) async {
    final size = await file.length();
    if (size >= maxSizeInBytes) {
      final maxMb = maxSizeInBytes / (1024 * 1024);
      final maxMbLabel = maxMb == maxMb.roundToDouble() ? maxMb.toInt() : maxMb;
      return 'Ukuran foto harus kurang dari ${maxMbLabel}MB.';
    }

    final ext =
        file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '';
    if (!_allowedExtensions.contains(ext)) {
      return 'Format foto harus JPG atau PNG.';
    }

    final bytes = await file.readAsBytes();
    if (!_looksLikeJpegOrPng(bytes)) {
      return 'File tidak dikenali sebagai gambar JPG/PNG yang valid '
          '(kemungkinan ekstensi file tidak sesuai isinya).';
    }

    return null;
  }

  /// Kirim byte asli beserta nama dan MIME gambar, termasuk di web saat
  /// path dari image_picker berupa blob URL dan bukan file dart:io.
  static Future<MultipartFile> toMultipartFile(XFile file) async {
    final error = await validate(file);
    if (error != null) throw Exception(error);

    final bytes = await file.readAsBytes();
    return MultipartFile.fromBytes(
      bytes,
      filename: file.name,
      contentType: DioMediaType('image', bytes[0] == 0x89 ? 'png' : 'jpeg'),
    );
  }

  static bool _looksLikeJpegOrPng(Uint8List bytes) {
    if (bytes.length < 8) return false;

    // JPEG/JFIF - 3 byte pertama SELALU FF D8 FF di setiap file JPEG asli.
    final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;

    // PNG - signature 8 byte tetap yang sama di setiap file PNG asli.
    final isPng = bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;

    return isJpeg || isPng;
  }
}
