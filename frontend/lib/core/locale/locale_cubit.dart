import '../../imports.dart';

/// Mengelola preferensi bahasa aplikasi (Indonesia/Inggris) untuk seluruh
/// aplikasi - satu [MaterialApp] di root dipakai bersama sisi User dan
/// Admin, sama seperti [ThemeCubit].
///
/// State awal WAJIB di-resolve sebelum `runApp()` (lihat [loadInitial],
/// dipanggil dari main()) - pola yang sama persis dengan ThemeCubit, supaya
/// build pertama widget tree langsung dapat locale yang benar tanpa
/// flicker/rebuild ganda.
///
/// Default 'id' (bukan mengikuti locale sistem perangkat) - aplikasi ini
/// sebelumnya SELALU Bahasa Indonesia apapun locale perangkatnya
/// (`supportedLocales` cuma berisi `id_ID`), jadi defaultnya dipertahankan
/// sama supaya pengguna yang belum pernah mengubah preferensi tidak
/// tiba-tiba melihat aplikasi berbahasa Inggris begitu saja.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(super.initial);

  static const supported = [Locale('id'), Locale('en')];

  static Future<Locale> loadInitial() async {
    final saved = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.appLocale,
    );
    return parseLocale(saved);
  }

  Future<void> changeLocale(Locale locale) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.appLocale,
      value: locale.languageCode,
    );
    emit(locale);
  }

  static Locale parseLocale(String value) {
    return switch (value) {
      'en' => const Locale('en'),
      _ => const Locale('id'),
    };
  }
}
