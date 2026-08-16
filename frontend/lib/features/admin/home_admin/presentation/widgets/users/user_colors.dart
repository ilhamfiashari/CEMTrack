import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';

class UserColors {
  // Warna struktural (latar & teks) - dibuat sebagai getter (bukan const)
  // supaya ikut berubah sesuai ThemeCubit.isDarkActive; syntax pemanggilan
  // (`UserColors.background`) tetap sama di semua widget yang memakainya.
  static Color get background => ThemeCubit.isDarkActive
      ? const Color(0xFF121212)
      : const Color(0xFFF8F9FB);
  static Color get cardBg =>
      ThemeCubit.isDarkActive ? const Color(0xFF1E1E1E) : Colors.white;
  static Color get textPrimary =>
      ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);
  static Color get textSecondary =>
      ThemeCubit.isDarkActive ? Colors.grey.shade400 : const Color(0xFF6B7280);
  static Color get border =>
      ThemeCubit.isDarkActive ? Colors.white12 : Colors.grey.shade200;

  // Status Colors - kontrasnya sudah aman di kedua tema (dipakai sebagai
  // badge tinted-background + teks warna sama), jadi tetap const.
  static const Color activeGreen = Color(0xFF00B050);
  static const Color inactiveRed = Color(0xFFFF3B30);
  static const Color bluePrimary = Color(0xFF3B41E3);

  // Role Colors
  static const Color adminPurple = Color(0xFF673AB7);
  static const Color superadminGold = Color(0xFFB8860B);

  // Metrics Colors
  static const Color co2Green = Color(0xFF00B050);
  static const Color ch4Blue = Color(0xFF2D74FF);
  static const Color n2oPurple = Color(0xFF673AB7);
  static const Color distanceOrange = Color(0xFFFF9800);
  static const Color ecoScoreBlue = Color(0xFF1A237E);
}
