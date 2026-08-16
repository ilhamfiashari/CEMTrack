import 'package:flutter/material.dart';

import '../../../../core/theme/theme_cubit.dart';

class DashboardColors {
  // Warna struktural (latar & teks) - ini yang bikin dashboard admin
  // kelihatan tetap terang meski mode gelap dipilih, karena sebelumnya
  // konstan dan tidak pernah menyesuaikan tema. Sekarang dibuat sebagai
  // getter (bukan const) supaya ikut berubah sesuai ThemeCubit.isDarkActive
  // - syntax pemanggilannya (`DashboardColors.background`) tetap sama
  // persis di semua widget yang sudah memakainya.
  static Color get background => ThemeCubit.isDarkActive
      ? const Color(0xFF121212)
      : const Color(0xFFF8F9FB);
  static Color get cardBackground =>
      ThemeCubit.isDarkActive ? const Color(0xFF1E1E1E) : Colors.white;
  static Color get textPrimary =>
      ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);
  static Color get textSecondary =>
      ThemeCubit.isDarkActive ? Colors.grey.shade400 : const Color(0xFF6B7280);

  // Garis pembatas kartu & grid chart - dulu hardcoded Colors.grey.shade200
  // di banyak tempat, jadi nyaris tak kelihatan (garis abu terang di atas
  // kartu gelap) sekaligus tidak nyambung dengan kartu gelap di sekitarnya.
  static Color get border =>
      ThemeCubit.isDarkActive ? Colors.white24 : Colors.grey.shade200;
  static Color get gridLine =>
      ThemeCubit.isDarkActive ? Colors.white12 : Colors.grey.shade200;

  // Warna aksen ikon/badge - kontrasnya sudah aman terhadap ikon putih di
  // atasnya baik di mode terang maupun gelap, jadi sengaja TETAP const.
  static const Color co2Green = Color(0xFF00B050);
  static const Color ch4Blue = Color(0xFF2D74FF);
  static const Color n2oPurple = Color(0xFF673AB7);

  static const Color iconBlue = Color(0xFF6B8AFF);
  static const Color iconOrange = Color(0xFFFF9800);
  static const Color iconPurple = Color(0xFF4527A0);

  // Latar pucat untuk blok Diesel/Bensin di kartu Total Emisi - di mode
  // gelap dibuat versi redup dari warna aksen yang sama (bukan tetap pucat
  // terang, yang akan menyilaukan di atas latar gelap).
  static Color get lightGreenBg => ThemeCubit.isDarkActive
      ? co2Green.withAlpha(40)
      : const Color(0xFFE8F5E9);
  static Color get lightBlueBg =>
      ThemeCubit.isDarkActive ? ch4Blue.withAlpha(40) : const Color(0xFFE3F2FD);
  static Color get lightPurpleBg => ThemeCubit.isDarkActive
      ? n2oPurple.withAlpha(40)
      : const Color(0xFFF3E5F5);
}
