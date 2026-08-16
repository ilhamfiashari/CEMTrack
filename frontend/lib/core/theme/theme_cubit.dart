import '../../imports.dart';

/// Mengelola preferensi mode tampilan (terang/gelap/ikuti sistem) untuk
/// seluruh aplikasi - dipakai bersama oleh sisi user dan admin karena
/// keduanya berbagi satu [MaterialApp] di root.
///
/// State awal WAJIB di-resolve sebelum `runApp()` (lihat [loadInitial] yang
/// dipanggil dari main()) - bukan dimuat async di dalam constructor. Kalau
/// dimuat async setelah widget tree pertama kali dibangun, banyak Text yang
/// pakai `styleTextBlack()`/`styleTextGrey()` (tidak reaktif terhadap
/// InheritedWidget seperti Theme.of(context)) akan sempat ke-render dengan
/// warna hasil tebakan awal (ThemeMode.system) lalu tidak pernah refresh
/// lagi walau preferensi gelap sudah ke-load - teksnya jadi gelap-di-atas-
/// gelap dan tidak kebaca.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(super.initial);

  static Future<ThemeMode> loadInitial() async {
    final saved = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.themeMode,
    );
    return parseThemeMode(saved);
  }

  Future<void> changeTheme(ThemeMode mode) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.themeMode,
      value: mode.name,
    );
    emit(mode);
  }

  static ThemeMode parseThemeMode(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  /// Dipakai oleh palet warna custom per-layar (mis. DashboardColors) yang
  /// tidak punya akses ke Theme.of(context) atau sengaja dibuat sebagai
  /// static const/getter. Aman dipanggil kapan saja setelah main() karena
  /// instance ini didaftarkan sebagai singleton sebelum runApp().
  static bool get isDarkActive {
    final mode = sl<ThemeCubit>().state;
    if (mode == ThemeMode.dark) return true;
    if (mode == ThemeMode.light) return false;
    return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
  }
}
