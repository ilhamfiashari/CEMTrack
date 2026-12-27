import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';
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
          // Halaman bertukar isi di panggung yang sama, jadi tombol ini
          // menyusut dan melebar, bukan hilang mendadak.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SizeTransition(
                axis: Axis.horizontal,
                alignment: Alignment.centerRight,
                sizeFactor: animation,
                child: child,
              ),
            ),
            child:
                showApkDownload &&
                    shouldShowApkDownload(
                      isWeb: kIsWeb,
                      platform: defaultTargetPlatform,
                      maintenanceActive: maintenance?.isActive ?? false,
                    )
                ? Padding(
                    padding: EdgeInsets.only(right: compact ? 6 : 8),
                    child: AuthApkDownloadButton(compact: compact),
                  )
                : const SizedBox.shrink(),
          ),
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
      NetworkConsts.androidApkHashUrl,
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
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 408),
        icon: Icon(
          Icons.android,
          color: AppPalette.of(context).accent,
          size: 28,
        ),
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
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.authApkDownloadFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Tooltip(
      message: l10n.authApkDownloadTooltip,
      child: AuthControlSurface(
        key: const ValueKey('auth-apk-button'),
        icon: Icons.android,
        label: compact ? null : l10n.authApkDownloadLabel,
        onTap: () => _onTap(context),
      ),
    );
  }
}

/// The face of every display control: a quiet square button that reads on the
/// form panel as well as on the landscape.
class AuthControlSurface extends StatelessWidget {
  const AuthControlSurface({
    super.key,
    required this.icon,
    this.label,
    this.onTap,
  });

  final IconData icon;
  final String? label;

  /// Null when a parent, such as a popup menu, takes the tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final content = Container(
      height: 36,
      constraints: const BoxConstraints(minWidth: 36),
      padding: EdgeInsets.symmetric(horizontal: label == null ? 8 : 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: palette.inkSoft),
          if (label != null) ...[
            const SizedBox(width: 6),
            Text(
              label!,
              style: TextStyle(
                color: palette.ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFeatures: AppPalette.figures,
                shadows: const [],
              ),
            ),
          ],
        ],
      ),
    );
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        side: BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

class AuthThemeButton extends StatelessWidget {
  const AuthThemeButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
          message: '${l10n.settingsDisplayMode}: $label',
          child: AuthControlSurface(
            key: const ValueKey('auth-theme-button'),
            icon: icon,
            onTap: () => ThemeModeDialog.show(context),
          ),
        );
      },
    );
  }
}

/// Tombol ubah bahasa untuk halaman-halaman autentikasi (Splash, Login,
/// Register, Lupa Password).
class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) => AuthControlSurface(
        icon: Icons.language_rounded,
        label: locale.languageCode == 'en' ? 'EN' : 'ID',
        onTap: () => LanguageDialog.show(context),
      ),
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
  bool _showHash = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);

    return SizedBox(
      width: double.maxFinite,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.body,
              style: TextStyle(fontSize: 14, height: 1.5, color: p.inkSoft),
            ),
            FutureBuilder<String?>(
              future: _hash,
              builder: (context, snapshot) {
                final hash = snapshot.data;
                if (hash == null) return const SizedBox.shrink();
                return _hashSection(context, hash);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// One line until it is asked for; few people compare a checksum.
  Widget _hashSection(BuildContext context, String hash) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Column(
      key: const ValueKey('auth-apk-hash'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        TextButton(
          key: const ValueKey('auth-apk-hash-toggle'),
          style: TextButton.styleFrom(
            foregroundColor: p.ink,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 44),
          ),
          onPressed: () => setState(() => _showHash = !_showHash),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.authApkHashTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                _showHash ? Icons.expand_less : Icons.expand_more,
                size: 20,
                color: p.inkSoft,
              ),
            ],
          ),
        ),
        if (_showHash)
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            decoration: BoxDecoration(
              color: p.sunken,
              borderRadius: BorderRadius.circular(AppPalette.controlRadius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        style: Theme.of(context).textTheme.bodySmall,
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
          ),
      ],
    );
  }
}
