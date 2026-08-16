import 'package:flutter/material.dart';

import '../../../../../../core/theme/theme_cubit.dart';

/// Palet warna untuk seluruh widget di tab "Laporan" admin (kartu prediksi,
/// grafik tren, filter periode, dsb).
///
/// Sebelumnya semua warna di sini hardcoded terang (putih/pastel), jadi tab
/// Laporan tetap kelihatan terang meski mode gelap dipilih. Dibuat sebagai
/// getter (bukan const) supaya ikut berubah sesuai ThemeCubit.isDarkActive.
class ReportColors {
  static Color get cardBg =>
      ThemeCubit.isDarkActive ? const Color(0xFF1E1E1E) : Colors.white;
  static Color get border =>
      ThemeCubit.isDarkActive ? Colors.white12 : const Color(0xFFE2E8F0);
  static Color get divider =>
      ThemeCubit.isDarkActive ? Colors.white12 : const Color(0xFFF1F5F9);
  static Color get chipBg =>
      ThemeCubit.isDarkActive ? Colors.white10 : const Color(0xFFF1F5F9);
  static Color get textPrimary =>
      ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1E2661);
  static Color get textSecondary => ThemeCubit.isDarkActive
      ? Colors.grey.shade400
      : const Color(0xFF5A607F);

  /// Latar pucat untuk badge ikon berwarna (mis. hijau/biru/ungu muda) - di
  /// mode gelap dibuat versi redup dari warna aksen yang sama ([accent]),
  /// bukan tetap pucat terang ([lightBg]) yang akan menyilaukan di atas
  /// kartu gelap.
  static Color iconBg(Color accent, Color lightBg) =>
      ThemeCubit.isDarkActive ? accent.withAlpha(40) : lightBg;
}
