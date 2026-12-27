import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_palette.dart';

/// Warna tab "Laporan" admin; semuanya berasal dari [AppPalette].
class ReportColors {
  static AppPalette get _p => AppPalette.current;

  static Color get cardBg => _p.surface;
  static Color get border => _p.line;
  static Color get divider => _p.line;
  static Color get chipBg => _p.sunken;
  static Color get textPrimary => _p.ink;
  static Color get textSecondary => _p.inkSoft;

  /// Latar netral untuk ikon; warna hanya dipakai pada data.
  static Color iconBg(Color accent, Color lightBg) => _p.sunken;
}
