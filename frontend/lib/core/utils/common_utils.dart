import '../../imports.dart';
import 'image_file_validator.dart';

/// Utilitas pembantu untuk informasi perangkat, secure storage, dan umpan balik UI.
class CommonUtils {
  /// Foto harus kurang dari 1MB, sama dengan validasi unggahan.
  static const int maxImageSizeBytes = ImageFileValidator.defaultMaxBytes;

  /// Mengecek apakah ukuran file (dalam byte) tidak melebihi batas maksimal.
  static bool isFileSizeValid(
    int sizeInBytes, {
    int maxSizeInBytes = maxImageSizeBytes,
  }) {
    return sizeInBytes < maxSizeInBytes;
  }

  /// Mengembalikan nama perangkat yang dapat dibaca oleh manusia.
  static Future<String?> getDeviceName() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    // Platform.isAndroid/isIOS sendiri throw di web (dart:io tidak
    // didukung) - harus dicek kIsWeb dulu sebelum menyentuh Platform.
    if (kIsWeb) {
      WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
      return webBrowserInfo.userAgent;
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.model;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.utsname.machine;
    } else {
      WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
      return webBrowserInfo.userAgent;
    }
  }

  /// Mengembalikan identifier perangkat yang sesuai dengan platform saat ini.
  static Future<String> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (kIsWeb) {
      WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
      return webBrowserInfo.userAgent ?? '';
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.utsname.nodename;
    } else {
      WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
      return webBrowserInfo.userAgent ?? '';
    }
  }

  /// Menyimpan nilai string secara aman di perangkat.
  static Future writeToSecureStorage({
    required String key,
    required String value,
  }) async {
    const storage = FlutterSecureStorage();
    await storage.write(key: key, value: value);
  }

  /// Membaca nilai string dari secure storage berdasarkan kunci.
  static Future<String> readFromSecureStorage({required String key}) async {
    const storage = FlutterSecureStorage();
    return await storage.read(key: key) ?? '';
  }

  /// Menghapus semua nilai yang tersimpan di secure storage (dipanggil saat
  /// logout), kecuali preferensi perangkat dan status notifikasi admin yang
  /// sudah dibaca. Status itu sengaja dipertahankan agar tidak muncul lagi
  /// setelah admin logout lalu login kembali.
  static Future clearSecureStorage() async {
    const storage = FlutterSecureStorage();
    final themeMode = await storage.read(key: CommonConstants.themeMode);
    final adminNotificationsRead =
        await storage.read(key: CommonConstants.adminNotificationsRead);

    await storage.deleteAll();

    if (themeMode != null) {
      await storage.write(key: CommonConstants.themeMode, value: themeMode);
    }
    if (adminNotificationsRead != null) {
      await storage.write(
        key: CommonConstants.adminNotificationsRead,
        value: adminNotificationsRead,
      );
    }
  }

  /// Menampilkan pesan singkat. [bgColor] hanya menentukan jenisnya
  /// (berhasil, gagal, perlu diperhatikan): warnanya dipakai pada ikon, bukan
  /// memenuhi seluruh bilah.
  static void showSnackbar({
    required BuildContext context,
    required String content,
    Color? bgColor,
  }) {
    final (icon, color) = switch (bgColor) {
      null || colorSuccess => (AppIcons.checkCircleFill, AppPalette.dark.co2),
      colorDanger ||
      Colors.red => (AppIcons.warningCircleFill, AppPalette.dark.danger),
      _ => (AppIcons.infoFill, AppPalette.dark.warning),
    };
    final wide = MediaQuery.sizeOf(context).width >= 600;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: wide ? 440 : null,
        content: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            // Pesan dari exception membawa awalan yang tidak perlu dibaca.
            Expanded(child: Text(content.replaceFirst('Exception: ', ''))),
          ],
        ),
      ),
    );
  }
}
