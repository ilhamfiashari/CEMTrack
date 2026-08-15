import '../imports.dart';

/// Membangun tema aplikasi bersama.
///
/// Menggunakan flag light/dark sederhana untuk memilih warna dasar dan opsi Material.
ThemeData appTheme({required bool isDark}) {
  return ThemeData(
    scaffoldBackgroundColor: isDark ? colorBlack : kScaffoldColor,
    primarySwatch: getPrimarySwatch(),
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
  );
}
