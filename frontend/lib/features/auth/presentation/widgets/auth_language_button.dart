import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

/// Kontrol tampilan bersama untuk seluruh halaman autentikasi.
///
/// Mode tema dan bahasa sengaja diletakkan bersebelahan agar keduanya tetap
/// mudah ditemukan sebelum pengguna masuk ke aplikasi.
class AuthDisplayControls extends StatelessWidget {
  const AuthDisplayControls({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthThemeButton(compact: compact),
        SizedBox(width: compact ? 6 : 8),
        AuthLanguageButton(compact: compact),
      ],
    );
  }
}

class AuthThemeButton extends StatelessWidget {
  const AuthThemeButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: sl<ThemeCubit>(),
      builder: (context, mode) {
        final icon = switch (mode) {
          ThemeMode.light => Icons.light_mode_outlined,
          ThemeMode.dark => Icons.dark_mode_outlined,
          ThemeMode.system => Icons.brightness_auto_outlined,
        };
        final label = switch (mode) {
          ThemeMode.light => l10n.themeModeLightLabel,
          ThemeMode.dark => l10n.themeModeDarkLabel,
          ThemeMode.system => l10n.themeModeSystemLabel,
        };

        return Tooltip(
          message: l10n.settingsDisplayMode,
          child: Material(
            key: const ValueKey('auth-theme-button'),
            color: isDark ? const Color(0xE61A2942) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
              side: BorderSide(
                color:
                    isDark ? const Color(0xFF40516D) : const Color(0xFFDDE9E3),
              ),
            ),
            elevation: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => ThemeModeBottomSheet.show(context),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 12,
                  vertical: compact ? 6 : 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: compact ? 16 : 18,
                      color: isDark
                          ? const Color(0xFFE5ECFF)
                          : const Color(0xFF17325F),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFE5ECFF)
                              : const Color(0xFF17325F),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Tombol ubah bahasa untuk halaman-halaman autentikasi (Splash, Login,
/// Register, Lupa Password).
///
/// Dipakai sebagai bagian dari alur layout NORMAL (bukan overlay/Positioned
/// mengambang di atas konten) - selalu ditempatkan sebaris dengan
/// [CemTrackBrand] lewat Row(mainAxisAlignment: spaceBetween) atau sejenisnya,
/// supaya ruangnya benar-benar dicadangkan oleh layout dan tidak bisa
/// menimpa teks apa pun, betapapun pendek tinggi layarnya - beda dari
/// pendekatan Positioned tetap di pojok yang risikonya tumpang tindih kalau
/// konten di baliknya ikut men-scroll.
class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key, this.compact = false});

  /// Dipakai di layout mobile/sempit - ukuran lebih kecil supaya seimbang
  /// dengan CemTrackBrand(compact: true) di sebelahnya.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        final label = locale.languageCode == 'en' ? 'EN' : 'ID';

        return Material(
          color: isDark ? const Color(0xE61A2942) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(
              color: isDark ? const Color(0xFF40516D) : const Color(0xFFDDE9E3),
            ),
          ),
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => LanguageBottomSheet.show(context),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 6 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: compact ? 16 : 18,
                    color: isDark
                        ? const Color(0xFFE5ECFF)
                        : const Color(0xFF17325F),
                  ),
                  SizedBox(width: compact ? 4 : 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFE5ECFF)
                          : const Color(0xFF17325F),
                      fontSize: compact ? 12 : 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
