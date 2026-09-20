import 'package:smart_emission_tracker/imports.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

/// Kontrol tampilan bersama untuk seluruh halaman autentikasi.
///
/// Mode tema dan bahasa sengaja diletakkan bersebelahan agar keduanya tetap
/// mudah ditemukan sebelum pengguna masuk ke aplikasi.
class AuthDisplayControls extends StatelessWidget {
  const AuthDisplayControls({
    super.key,
    this.compact = false,
    this.showApkDownload = false,
  });

  final bool compact;

  /// Tampilkan tombol unduh APK Android (hanya di halaman login, dan hanya
  /// muncul di browser non-iOS lewat [shouldShowApkDownload]).
  final bool showApkDownload;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showApkDownload &&
            shouldShowApkDownload(
              isWeb: kIsWeb,
              platform: defaultTargetPlatform,
            )) ...[
          AuthApkDownloadButton(compact: compact),
          SizedBox(width: compact ? 6 : 8),
        ],
        AuthThemeButton(compact: compact),
        SizedBox(width: compact ? 6 : 8),
        AuthLanguageButton(compact: compact),
      ],
    );
  }
}

/// APK hanya relevan untuk pengunjung web yang mungkin memakai Android atau
/// desktop (untuk dikirim ke ponsel). iOS tidak bisa memasang APK, dan aplikasi
/// native sudah terpasang sehingga tombolnya disembunyikan.
bool shouldShowApkDownload({
  required bool isWeb,
  required TargetPlatform platform,
}) {
  return isWeb && platform != TargetPlatform.iOS;
}

class AuthApkDownloadButton extends StatelessWidget {
  const AuthApkDownloadButton({super.key, this.compact = false});

  final bool compact;

  Future<void> _onTap(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.android, color: Color(0xFF3DDC84), size: 32),
        title: Text(l10n.authApkDialogTitle),
        content: Text(l10n.authApkDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.authApkDialogCancel),
          ),
          FilledButton.icon(
            key: const ValueKey('auth-apk-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(l10n.authApkDialogConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final launched = await launchUrl(
      Uri.parse(NetworkConsts.androidApkUrl),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!launched) {
      messenger
          ?.showSnackBar(SnackBar(content: Text(l10n.authApkDownloadFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? const Color(0xFFE5ECFF) : const Color(0xFF17325F);

    return Tooltip(
      message: l10n.authApkDownloadTooltip,
      child: Material(
        key: const ValueKey('auth-apk-button'),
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
          onTap: () => _onTap(context),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 9 : 12,
              vertical: compact ? 6 : 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.android,
                  size: compact ? 16 : 18,
                  color: const Color(0xFF3DDC84),
                ),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  Text(
                    l10n.authApkDownloadLabel,
                    style: TextStyle(
                      color: fg,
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
