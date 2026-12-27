import '../imports.dart';

/// Font bawaan aplikasi (dibundel di assets/google_fonts, lihat pubspec.yaml).
const kAppFontFamily = 'Plus Jakarta Sans';

/// Tema aplikasi: warna dari [AppPalette], permukaan datar dengan garis 1px,
/// satu warna aksen, tanpa gradien.
ThemeData appTheme({required bool isDark}) {
  final p = isDark ? AppPalette.dark : AppPalette.light;
  final brightness = isDark ? Brightness.dark : Brightness.light;
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: kPrimaryColor,
        brightness: brightness,
      ).copyWith(
        primary: p.accent,
        onPrimary: isDark ? p.ground : Colors.white,
        primaryContainer: p.accentTint,
        onPrimaryContainer: p.ink,
        secondary: p.info,
        secondaryContainer: p.sunken,
        onSecondaryContainer: p.ink,
        tertiary: p.warning,
        error: p.danger,
        surface: p.surface,
        onSurface: p.ink,
        onSurfaceVariant: p.inkSoft,
        surfaceContainerLowest: p.surface,
        surfaceContainerLow: p.surface,
        surfaceContainer: p.surface,
        surfaceContainerHigh: p.surface,
        surfaceContainerHighest: p.sunken,
        surfaceTint: Colors.transparent,
        outline: p.lineStrong,
        outlineVariant: p.line,
      );
  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppPalette.controlRadius),
  );
  final panel = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppPalette.panelRadius),
    side: BorderSide(color: p.line),
  );
  const label = TextStyle(
    fontFamily: kAppFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: kAppFontFamily,
    // The typeface is spaced for text sizes as it is.
    typography: Typography.material2021(
      platform: defaultTargetPlatform,
      englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
    ),
    brightness: brightness,
    colorScheme: colorScheme,
    primarySwatch: getPrimarySwatch(),
    scaffoldBackgroundColor: p.ground,
    canvasColor: p.surface,
    cardColor: p.surface,
    dividerColor: p.line,
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: p.surface,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: p.line)),
      titleTextStyle: TextStyle(
        fontFamily: kAppFontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: p.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: panel,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: panel,
      titleTextStyle: TextStyle(
        fontFamily: kAppFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: p.ink,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: p.lineStrong,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: Colors.black38,
      shape: panel,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: isDark ? p.lineStrong : p.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(
        fontFamily: kAppFontFamily,
        fontSize: 12,
        color: Colors.white,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: control,
      backgroundColor: isDark ? p.sunken : p.ink,
      contentTextStyle: const TextStyle(
        fontFamily: kAppFontFamily,
        color: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.button,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: control,
        textStyle: label,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.button,
        foregroundColor: Colors.white,
        shape: control,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.lineStrong),
        shape: control,
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        shape: control,
        textStyle: label,
      ),
    ),
    // Only the default border: `enabledBorder` and the like set here would
    // draw a box inside every field that asks for `InputBorder.none`. The
    // colours come from the outline, primary and error of the scheme.
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: p.inkFaint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      ),
    ),
    textTheme:
        (isDark ? Typography.whiteMountainView : Typography.blackMountainView)
            .apply(
              fontFamily: kAppFontFamily,
              bodyColor: p.ink,
              displayColor: p.ink,
            ),
  );
}
