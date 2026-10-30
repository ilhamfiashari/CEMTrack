import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';
import 'atmosphere_weather_button.dart';

/// Kontrol tampilan bersama untuk seluruh halaman autentikasi.
///
/// Mode tema dan bahasa sengaja diletakkan bersebelahan agar keduanya tetap
/// mudah ditemukan sebelum pengguna masuk ke aplikasi.
class AuthDisplayControls extends StatelessWidget {
  const AuthDisplayControls({
    super.key,
    this.compact = false,
    this.showApkDownload = false,
    this.showWeather = false,
  });

  final bool compact;
  final bool showWeather;

  /// Tampilkan tombol unduh APK Android (hanya di halaman login, dan hanya
  /// muncul di browser non-iOS lewat [shouldShowApkDownload]).
  final bool showApkDownload;

  @override
  Widget build(BuildContext context) {
    final maintenance = sl.isRegistered<MaintenanceController>()
        ? sl<MaintenanceController>()
        : null;

    // Selama maintenance tombol unduh APK disembunyikan (server juga menolak
    // unduhannya dengan 503; ini supaya pengunjung tidak melihat tombol mati).
    return ListenableBuilder(
      listenable: Listenable.merge([if (maintenance != null) maintenance]),
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showWeather) ...[
            const AtmosphereWeatherButton(),
            SizedBox(width: compact ? 6 : 8),
          ],
          if (showApkDownload &&
              shouldShowApkDownload(
                isWeb: kIsWeb,
                platform: defaultTargetPlatform,
                maintenanceActive: maintenance?.isActive ?? false,
              )) ...[
            AuthApkDownloadButton(compact: compact),
            SizedBox(width: compact ? 6 : 8),
          ],
          AuthThemeButton(compact: compact),
          SizedBox(width: compact ? 6 : 8),
          AuthLanguageButton(compact: compact),
        ],
      ),
    );
  }
}

/// APK hanya relevan untuk pengunjung web yang mungkin memakai Android atau
/// desktop (untuk dikirim ke ponsel). iOS tidak bisa memasang APK, dan aplikasi
/// native sudah terpasang sehingga tombolnya disembunyikan.
///
/// Selama [maintenanceActive] tombolnya disembunyikan - server juga menolak
/// unduhannya (503), jadi tombol yang tampil hanya akan berujung galat.
bool shouldShowApkDownload({
  required bool isWeb,
  required TargetPlatform platform,
  bool maintenanceActive = false,
}) {
  return isWeb && platform != TargetPlatform.iOS && !maintenanceActive;
}

/// Mengambil hash SHA-256 APK terbaru dari server (file `.sha256` diunggah
/// bersama APK oleh scripts/publish_apk.sh, jadi selalu cocok dengan APK yang
/// sedang dihosting). Mengembalikan null bila gagal/format tidak valid -
/// dialog tetap berfungsi tanpa bagian hash.
Future<String?> fetchApkSha256() async {
  try {
    final res = await Dio().get<String>(
      '${NetworkConsts.androidApkUrl}.sha256',
      queryParameters: {'t': DateTime.now().millisecondsSinceEpoch},
      options: Options(
        responseType: ResponseType.plain,
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );
    final m = RegExp(r'^\s*([0-9a-fA-F]{64})\b').firstMatch(res.data ?? '');
    return m?.group(1)!.toLowerCase();
  } catch (_) {
    return null;
  }
}

class AuthApkDownloadButton extends StatelessWidget {
  const AuthApkDownloadButton({
    super.key,
    this.compact = false,
    this.hashLoader = fetchApkSha256,
  });

  final bool compact;

  /// Bisa diganti di tes supaya tidak memanggil jaringan.
  final Future<String?> Function() hashLoader;

  Future<void> _onTap(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.android, color: Color(0xFF3DDC84), size: 32),
        title: Text(l10n.authApkDialogTitle),
        content: _ApkDialogContent(
          body: l10n.authApkDialogBody,
          hashLoader: hashLoader,
        ),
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

/// Isi dialog unduh APK: petunjuk + kartu hash SHA-256 (bila berhasil dimuat).
class _ApkDialogContent extends StatefulWidget {
  const _ApkDialogContent({required this.body, required this.hashLoader});

  final String body;
  final Future<String?> Function() hashLoader;

  @override
  State<_ApkDialogContent> createState() => _ApkDialogContentState();
}

class _ApkDialogContentState extends State<_ApkDialogContent> {
  late final Future<String?> _hash = widget.hashLoader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.body),
          FutureBuilder<String?>(
            future: _hash,
            builder: (context, snapshot) {
              final hash = snapshot.data;
              if (hash == null) return const SizedBox.shrink();
              return Container(
                key: const ValueKey('auth-apk-hash'),
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1A2942)
                      : const Color(0xFFF3F7F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF40516D)
                        : const Color(0xFFDDE9E3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.authApkHashTitle,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            hash,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.authApkHashHint,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.authApkHashCopy,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: hash));
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(content: Text(l10n.authApkHashCopied)),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
