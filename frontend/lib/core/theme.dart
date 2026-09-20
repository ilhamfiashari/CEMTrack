import '../imports.dart';

/// Font bawaan aplikasi (dibundel di assets/google_fonts, lihat pubspec.yaml).
const kAppFontFamily = 'Inter';

/// Membangun tema aplikasi bersama.
///
/// Cakupan saat ini: chrome inti Material (Scaffold, AppBar, BottomNavigationBar,
/// Card, Dialog, teks default, tombol, TextField, SnackBar). Layar yang
/// memakai warna hardcoded sendiri (mis. DashboardColors, UserColors di
/// modul admin) belum ikut berubah lewat tema ini - itu di luar cakupan
/// perubahan ini dan perlu disesuaikan per-layar secara terpisah.
ThemeData appTheme({required bool isDark}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kPrimaryColor,
    brightness: isDark ? Brightness.dark : Brightness.light,
  );

  final scaffoldBg = isDark ? colorBlackSolid : kScaffoldColor;
  final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
  final onSurface = isDark ? Colors.white : const Color(0xFF1E232C);

  return ThemeData(
    useMaterial3: true,
    fontFamily: kAppFontFamily,
    brightness: isDark ? Brightness.dark : Brightness.light,
    colorScheme: colorScheme,
    primarySwatch: getPrimarySwatch(),
    scaffoldBackgroundColor: scaffoldBg,
    canvasColor: scaffoldBg,
    cardColor: surfaceColor,
    dividerColor: isDark ? Colors.white24 : Colors.grey.shade200,
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceColor,
      foregroundColor: onSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surfaceColor,
      selectedItemColor: kPrimaryColor,
      unselectedItemColor: isDark ? Colors.grey.shade500 : Colors.grey,
    ),
    cardTheme: CardThemeData(
      color: surfaceColor,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surfaceColor,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surfaceColor,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? const Color(0xFF2C2C2C) : null,
      contentTextStyle: TextStyle(color: isDark ? Colors.white : null),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: isDark,
      fillColor: isDark ? const Color(0xFF1E1E1E) : null,
    ),
    textTheme:
        (isDark ? Typography.whiteMountainView : Typography.blackMountainView)
            .apply(
      fontFamily: kAppFontFamily,
      bodyColor: onSurface,
      displayColor: onSurface,
    ),
  );
}
