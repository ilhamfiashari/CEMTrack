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
class ThemeCubit extends Cubit<ThemeMode> with WidgetsBindingObserver {
  ThemeCubit(super.initial) {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Banyak layar membaca [isDarkActive] (static) saat build, jadi tidak ikut
  /// dibangun ulang ketika MaterialApp hanya mengganti ThemeData - akibatnya
  /// setelah memilih Terang/Gelap sebagian layar tetap memakai warna lama
  /// (mis. halaman Pengaturan tetap gelap sementara sheet-nya sudah terang).
  /// Tandai seluruh pohon widget kotor setelah state berganti supaya semua
  /// layar dibangun ulang dengan mode yang baru.
  @override
  void onChange(Change<ThemeMode> change) {
    super.onChange(change);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void mark(Element element) {
        element.markNeedsBuild();
        element.visitChildren(mark);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(mark);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }

  /// Saat mode aktif "ikuti sistem" dan brightness OS berubah (mis. jadwal
  /// dark mode otomatis di HP menyala), layar yang sudah terbuka perlu tahu
  /// supaya langsung ganti tampilan tanpa perlu reload manual. Cubit.emit
  /// no-op kalau state baru == state sebelumnya (di sini [ThemeMode.system]
  /// adalah instance enum yang sama persis, jadi listener tidak akan
  /// di-notify walau resolusinya - gelap/terang - sudah berubah). Makanya
  /// dipantulkan lewat mode lawannya dulu supaya emit berikutnya dianggap
  /// perubahan asli oleh listener; keduanya jalan sinkron dalam frame yang
  /// sama jadi tidak sempat ke-render sebagai flicker.
  @override
  void didChangePlatformBrightness() {
    if (state != ThemeMode.system) return;

    final isDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
    emit(isDark ? ThemeMode.light : ThemeMode.dark);
    emit(ThemeMode.system);
  }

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
