import 'package:flutter/material.dart';

import 'theme_cubit.dart';

/// The colours of CEMTrack, for the light and the dark theme.
///
/// One ground, one ink and one accent: the green of the logo. Further hues
/// belong to data ([co2], [ch4], [n2o]) and to status, never to decoration.
@immutable
class AppPalette {
  const AppPalette({
    required this.ground,
    required this.surface,
    required this.sunken,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.accent,
    required this.accentTint,
    required this.button,
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.danger,
    required this.dangerTint,
    required this.warning,
    required this.warningTint,
    required this.info,
    required this.infoTint,
  });

  /// Page behind panels, panels on it, and wells inside a panel.
  final Color ground;
  final Color surface;
  final Color sunken;

  /// Borders of panels and rows, and of controls.
  final Color line;
  final Color lineStrong;

  /// Text: main, secondary, and notes. All pass 4.5:1 on [surface].
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;

  /// Links, selected marks and icons that mean something.
  final Color accent;
  final Color accentTint;

  /// Fill of the one primary button; its label is white in both themes.
  final Color button;

  /// The three gases, the same everywhere.
  final Color co2;
  final Color ch4;
  final Color n2o;

  final Color danger;
  final Color dangerTint;
  final Color warning;
  final Color warningTint;
  final Color info;
  final Color infoTint;

  static const light = AppPalette(
    ground: Color(0xFFF5F7F5),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFEDF1ED),
    line: Color(0xFFE1E7E2),
    lineStrong: Color(0xFFC6D0C9),
    ink: Color(0xFF13211A),
    inkSoft: Color(0xFF4E5E55),
    inkFaint: Color(0xFF66756C),
    accent: Color(0xFF14743D),
    accentTint: Color(0xFFE3F1E7),
    button: Color(0xFF14743D),
    co2: Color(0xFF1C8A4B),
    ch4: Color(0xFFE09A2B),
    n2o: Color(0xFF1A78AE),
    danger: Color(0xFFB9342B),
    dangerTint: Color(0xFFFBEAE8),
    warning: Color(0xFF8F5600),
    warningTint: Color(0xFFFBF0DC),
    info: Color(0xFF1F6A8C),
    infoTint: Color(0xFFE4F0F5),
  );

  static const dark = AppPalette(
    ground: Color(0xFF0F1311),
    surface: Color(0xFF171C19),
    sunken: Color(0xFF1F2622),
    line: Color(0xFF29312C),
    lineStrong: Color(0xFF3E4942),
    ink: Color(0xFFEAF0EC),
    inkSoft: Color(0xFFB0BCB5),
    inkFaint: Color(0xFF8E9B93),
    accent: Color(0xFF62C98A),
    accentTint: Color(0xFF1B3325),
    button: Color(0xFF1F8349),
    co2: Color(0xFF2F9E62),
    ch4: Color(0xFFC98A2B),
    n2o: Color(0xFF3A8CC0),
    danger: Color(0xFFF08A80),
    dangerTint: Color(0xFF3A2120),
    warning: Color(0xFFE5AC4F),
    warningTint: Color(0xFF352A17),
    info: Color(0xFF7DBFDD),
    infoTint: Color(0xFF1A2E38),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  /// For code without a context; follows the app's own theme switch.
  static AppPalette get current => ThemeCubit.isDarkActive ? dark : light;

  /// Radii of a panel and of a control inside it.
  static const panelRadius = 20.0;
  static const controlRadius = 12.0;

  /// Digits of equal width, for figures that stand in columns or change.
  static const figures = [FontFeature.tabularFigures()];
}
