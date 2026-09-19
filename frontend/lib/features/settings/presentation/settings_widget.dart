import 'dart:convert';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/settings/notification_prefs_cubit.dart';
import '../../../core/security/passkey_platform.dart';
import '../../../core/widgets/app_header_bar.dart';
import '../../../core/widgets/mini_stat_card.dart';
import '../../admin/home_admin/presentation/dashboard_colors.dart';
import '../../../imports.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_event.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/presentation/update_password/update_password_dialog.dart';
import '../../faq/presentation/faq_dialog.dart';
import '../../home/profile/presentation/widgets/about_dialog_widget.dart';
import '../../home/profile/presentation/widgets/profile_card.dart';
import '../../home/profile/presentation/widgets/profile_item_leading.dart';
import '../../../shared/presentation/widgets/theme_mode_bottom_sheet.dart';
import '../data/trip_pdf_exporter.dart';
import 'widgets/privacy_policy_dialog.dart';

/// Layar "Pengaturan" - dipetakan sebagai tab ke-7 (index 6) di HomeScreen,
/// sama seperti Beranda/Riwayat/dst. Selalu tampil di NavigationRail
/// desktop; di HP dicapai lewat Profile > Lainnya > Pengaturan (lihat
/// [onBack] - tab ini tidak punya slot di bottom nav supaya ikon tidak
/// terlalu padat di layar sempit).
///
/// Halaman ini (+ label navigasi & header semua tab) sudah memakai
/// [AppLocalizations] - bagian PERTAMA yang diterjemahkan ke Inggris
/// (lihat lib/l10n/) supaya toggle "Bahasa" di sini langsung terlihat
/// efeknya. Konten lain di aplikasi (isi form, pesan error, dst.) masih
/// Bahasa Indonesia untuk sementara - menyusul bertahap.
class SettingsWidget extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onHistoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;

  const SettingsWidget({
    super.key,
    required this.onBack,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
  });

  @override
  State<SettingsWidget> createState() => _SettingsWidgetState();
}

class _SettingsWidgetState extends State<SettingsWidget> {
  bool _isExporting = false;
  bool _isClearingCache = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationPrefsCubit>.value(
      value: sl<NotificationPrefsCubit>(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState.logoutSuccess) {
            context.go(Routes.login);
            sl<AuthSession>().signOut();
          }
          if (authState.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: authState.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        child: _SettingsBody(
          onBack: widget.onBack,
          onHistoryTap: widget.onHistoryTap,
          onProfileTap: widget.onProfileTap,
          onVehiclesTap: widget.onVehiclesTap,
          isExporting: _isExporting,
          isClearingCache: _isClearingCache,
          onExport: _exportPdf,
          onClearCache: _clearCache,
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    final success = await TripPdfExporter.export();
    if (!mounted) return;
    setState(() => _isExporting = false);
    CommonUtils.showSnackbar(
      context: context,
      content: success
          ? 'Riwayat perjalanan siap diunduh/disimpan sebagai PDF.'
          : 'Gagal mengekspor riwayat perjalanan. Coba lagi.',
      bgColor: success ? colorSuccess : colorDanger,
    );
  }

  Future<void> _clearCache() async {
    setState(() => _isClearingCache = true);
    try {
      await DefaultCacheManager().emptyCache();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {
      // Cache manager platform-specific storage kadang belum siap (mis.
      // langsung dipanggil di web) - biarkan tetap dianggap "bersih" dari
      // sisi pengguna karena imageCache in-memory tetap ke-clear di atas.
    }
    if (!mounted) return;
    setState(() => _isClearingCache = false);
    CommonUtils.showSnackbar(
      context: context,
      content: 'Cache aplikasi berhasil dibersihkan.',
    );
  }
}

class _SettingsBody extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onHistoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;
  final bool isExporting;
  final bool isClearingCache;
  final Future<void> Function() onExport;
  final Future<void> Function() onClearCache;

  const _SettingsBody({
    required this.onBack,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
    required this.isExporting,
    required this.isClearingCache,
    required this.onExport,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    final themeMode = context.watch<ThemeCubit>().state;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;

    // Padding SATU nilai yang sama di mobile maupun desktop (sebelumnya beda
    // - 24 rata di mobile vs 28/22/28/28 di desktop), disamakan dengan
    // dashboard lain (Riwayat/Statistik/Kendaraan Saya - lihat
    // DashboardColors) supaya margin tidak lagi terasa beda sendiri di
    // menu ini.
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
      children: [
        if (!isDesktop) ...[
          // Subjudul sengaja tidak ditampilkan di mobile - sama seperti
          // AppHeaderBar (dipakai tab lain).
          Row(
            children: [
              InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.arrow_back, color: textColor),
                ),
              ),
              Text(
                l10n.settingsTitle,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: textColor),
              ),
            ],
          ),
        ] else ...[
          AppHeaderBar(
            title: l10n.settingsTitle,
            subtitle: l10n.settingsSubtitle,
            onProfileTap: onProfileTap,
            onHistoryTap: onHistoryTap,
            onVehiclesTap: onVehiclesTap,
          ),
        ],
        // Disamakan dengan dashboard lain (Riwayat/Statistik/Kendaraan
        // Saya/Profil) - jarak header->kartu mini 22, kartu mini->section
        // berikutnya 18 (sebelumnya 16/8, terasa lebih mepet dari menu
        // lain).
        const SizedBox(height: 22),
        _StatusCardsRow(notifEnabled: notifEnabled),
        const SizedBox(height: 18),
        _AdaptiveRow(
          left: const _AccountSecurityCard(),
          right: _AppPreferencesCard(
            themeMode: themeMode,
            notifEnabled: notifEnabled,
          ),
        ),
        const SizedBox(height: 18),
        _AdaptiveRow(
          left: _HistoryDataCard(
            onHistoryTap: onHistoryTap,
            isExporting: isExporting,
            isClearingCache: isClearingCache,
            onExport: onExport,
            onClearCache: onClearCache,
          ),
          right: const _HelpInfoCard(),
        ),
        const _DangerZoneCard(),
        const SizedBox(height: 24),
      ],
    );

    return ColoredBox(
      color: DashboardColors.background,
      child: content,
    );
  }
}

/// Menyusun dua kartu bersebelahan di layar lebar (>= 760), atau ditumpuk
/// vertikal di layar sempit - dipakai berulang untuk pasangan section
/// Akun&Keamanan/Preferensi dan Riwayat&Data/Bantuan.
class _AdaptiveRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _AdaptiveRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 16),
          Expanded(child: right),
        ],
      );
    }
    return Column(children: [left, const SizedBox(height: 18), right]);
  }
}

/// Nama bahasa saat ini untuk ditampilkan (bukan cuma kode 'id'/'en') -
/// dipakai kartu status ringkas & baris "Bahasa" di Preferensi Aplikasi.
String _languageLabel(AppLocalizations l10n, Locale locale) =>
    locale.languageCode == 'en'
        ? l10n.languageEnglish
        : l10n.languageIndonesian;

class _StatusCardsRow extends StatelessWidget {
  final bool notifEnabled;

  const _StatusCardsRow({required this.notifEnabled});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = context.watch<LocaleCubit>().state;

    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.shield_outlined,
        iconColor: kSecondaryColor,
        label: l10n.settingsSecurityLabel,
        value: l10n.settingsSecurityValue,
        valueColor: colorSuccess,
        subtitle: l10n.settingsSecuritySubtitle,
      ),
      MiniStatCard(
        icon: Icons.notifications_none_rounded,
        iconColor: kPrimaryColor,
        label: l10n.settingsNotifLabel,
        value: notifEnabled
            ? l10n.settingsNotifActive
            : l10n.settingsNotifInactive,
        valueColor: notifEnabled ? colorSuccess : Colors.grey,
        subtitle: notifEnabled
            ? l10n.settingsNotifSubtitleOn
            : l10n.settingsNotifSubtitleOff,
      ),
      MiniStatCard(
        icon: Icons.sync_rounded,
        iconColor: colorInfo,
        label: l10n.settingsSyncLabel,
        value: l10n.settingsSyncAutomatic,
        valueColor: colorSuccess,
      ),
      MiniStatCard(
        icon: Icons.settings_outlined,
        iconColor: colorWarning,
        label: l10n.settingsLanguageModeLabel,
        value: _languageLabel(l10n, locale),
        valueColor: kPrimaryColor,
        subtitle: l10n.settingsLanguageModeSubtitle,
      ),
    ]);
  }
}

class _ComingSoonBadge extends StatelessWidget {
  const _ComingSoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorWarning.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppLocalizations.of(context)!.settingsComingSoon,
        style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: colorWarning.withAlpha(220)),
      ),
    );
  }
}

class _AccountSecurityCard extends StatelessWidget {
  const _AccountSecurityCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.settingsAccountSecurity,
      child: Column(
        children: [
          ListTile(
            onTap: () => UpdatePasswordDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.lock_outline, color: kSecondaryColor),
            title: Text(l10n.settingsChangePassword,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsChangePasswordDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            leading: const ProfileItemLeading(
                icon: Icons.mark_email_read_outlined, color: colorSuccess),
            title: Text(l10n.settingsEmailVerif,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsEmailVerifDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorSuccess.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(l10n.settingsVerified,
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colorSuccess)),
            ),
          ),
          ListTile(
            onTap: () => _PasskeyEnrollmentDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.phonelink_lock_outlined, color: kPrimaryColor),
            title: Text(l10n.settings2fa,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle:
                Text(l10n.settings2faDesc, style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}

class _PasskeyEnrollmentDialog {
  static Future<void> show(BuildContext context) async {
    if (!PasskeyPlatform.isSupported) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Passkey tersedia di CEMTrack Web pada browser modern.',
        bgColor: colorWarning,
      );
      return;
    }

    final isGoogleAccount = await _isGoogleAccount();
    if (!context.mounted) return;
    final passwordController = TextEditingController();
    var isLoading = false;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Aktifkan Passkey'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGoogleAccount
                      ? 'Konfirmasi akun Google yang sama, lalu gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.'
                      : 'Gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.',
                ),
                const SizedBox(height: 16),
                if (isGoogleAccount)
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: kPrimaryColor),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('Re-autentikasi Google diperlukan.'),
                      ),
                    ],
                  )
                else
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    enabled: !isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Password saat ini',
                      border: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed:
                    isLoading ? null : () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (!isGoogleAccount &&
                            passwordController.text.isEmpty) {
                          CommonUtils.showSnackbar(
                            context: dialogContext,
                            content: 'Masukkan password saat ini.',
                            bgColor: colorDanger,
                          );
                          return;
                        }
                        setDialogState(() => isLoading = true);
                        try {
                          final api = sl<DioClient>();
                          final reauthentication = isGoogleAccount
                              ? await _googleReauthentication()
                              : <String, dynamic>{
                                  'current_password': passwordController.text,
                                };
                          final optionsResult = await api.post(
                            endpoint: '/passkeys/registration/options',
                            body: reauthentication,
                          );
                          if (optionsResult is! Map ||
                              optionsResult['publicKey'] is! Map) {
                            throw Exception('Pilihan passkey tidak valid.');
                          }
                          final credential = await PasskeyPlatform.create(
                            Map<String, dynamic>.from(
                              optionsResult['publicKey'] as Map,
                            ),
                          );
                          await api.post(
                            endpoint: '/passkeys',
                            body: {
                              'credential': credential,
                              'name': 'Passkey perangkat ini',
                            },
                          );
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                          if (context.mounted) {
                            CommonUtils.showSnackbar(
                              context: context,
                              content:
                                  'Passkey aktif. Login berikutnya memerlukan verifikasi perangkat.',
                              bgColor: colorSuccess,
                            );
                          }
                        } catch (error) {
                          if (dialogContext.mounted) {
                            CommonUtils.showSnackbar(
                              context: dialogContext,
                              content: error
                                  .toString()
                                  .replaceFirst('Exception: ', ''),
                              bgColor: colorDanger,
                            );
                          }
                        } finally {
                          if (dialogContext.mounted) {
                            setDialogState(() => isLoading = false);
                          }
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Aktifkan'),
              ),
            ],
          ),
        ),
      );
    } finally {
      passwordController.dispose();
    }
  }

  static Future<bool> _isGoogleAccount() async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      if (saved.isEmpty) return false;
      return UserModel.fromJson(jsonDecode(saved)).provider == 'google';
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> _googleReauthentication() async {
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google tidak mengembalikan token verifikasi.');
    }
    return {'oauth_id_token': idToken};
  }
}

class _AppPreferencesCard extends StatelessWidget {
  final ThemeMode themeMode;
  final bool notifEnabled;

  const _AppPreferencesCard(
      {required this.themeMode, required this.notifEnabled});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = context.watch<LocaleCubit>().state;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);
    final isEnglish = locale.languageCode == 'en';
    final themeLabel = switch (themeMode) {
      ThemeMode.light => isEnglish ? 'Light' : 'Terang',
      ThemeMode.dark => isEnglish ? 'Dark' : 'Gelap',
      ThemeMode.system => isEnglish ? 'Follow System' : 'Ikuti Sistem',
    };

    return ProfileCardWidget(
      label: l10n.settingsAppPreferences,
      child: Column(
        children: [
          ListTile(
            leading: const ProfileItemLeading(
                icon: Icons.notifications_active_outlined,
                color: kPrimaryColor),
            title: Text(l10n.settingsTripNotif,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsTripNotifDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: Switch(
              value: notifEnabled,
              activeThumbColor: kPrimaryColor,
              onChanged: (value) =>
                  context.read<NotificationPrefsCubit>().toggle(value),
            ),
          ),
          ListTile(
            onTap: () => ThemeModeBottomSheet.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.dark_mode_outlined, color: kSecondaryColor),
            title: Text(l10n.settingsDisplayMode,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsDisplayModeCurrent(themeLabel),
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.chevron_right, size: 20),
          ),
          ListTile(
            onTap: () => CommonUtils.showSnackbar(
              context: context,
              content: l10n.settingsUnitSnackbar,
              bgColor: colorWarning,
            ),
            leading: const ProfileItemLeading(
                icon: Icons.straighten_outlined, color: colorWarning),
            title: Text(l10n.settingsUnit,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsUnitCurrent,
                style: styleTextGrey(fontSize: 15)),
            trailing: const _ComingSoonBadge(),
          ),
        ],
      ),
    );
  }
}

class _HistoryDataCard extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final bool isExporting;
  final bool isClearingCache;
  final Future<void> Function() onExport;
  final Future<void> Function() onClearCache;

  const _HistoryDataCard({
    required this.onHistoryTap,
    required this.isExporting,
    required this.isClearingCache,
    required this.onExport,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.settingsHistoryData,
      child: Column(
        children: [
          ListTile(
            onTap: onHistoryTap,
            leading: const ProfileItemLeading(
                icon: Icons.history, color: colorSuccess),
            title: Text(l10n.settingsCheckHistory,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsCheckHistoryDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: isExporting ? null : onExport,
            leading: const ProfileItemLeading(
                icon: Icons.picture_as_pdf_outlined, color: kSecondaryColor),
            title: Text(l10n.settingsExport,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsExportDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: isClearingCache ? null : onClearCache,
            leading: const ProfileItemLeading(
                icon: Icons.delete_sweep_outlined, color: colorDanger),
            title: Text(l10n.settingsClearCache,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsClearCacheDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: isClearingCache
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}

class _HelpInfoCard extends StatelessWidget {
  const _HelpInfoCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.settingsHelpInfo,
      child: Column(
        children: [
          ListTile(
            onTap: () => AboutDialogWidget.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.info_outline, color: colorWarning),
            title: Text(l10n.settingsAbout,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsAboutDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => FaqDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.help_outline, color: colorInfo),
            title: Text(l10n.settingsFaq,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle:
                Text(l10n.settingsFaqDesc, style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => PrivacyPolicyDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.privacy_tip_outlined, color: kPrimaryColor),
            title: Text(l10n.settingsPrivacy,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsPrivacyDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}

class _DangerZoneCard extends StatelessWidget {
  const _DangerZoneCard();

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: const Text(
          'Tindakan ini tidak dapat dibatalkan. Saat ini penghapusan akun '
          'perlu diproses oleh admin - lanjutkan ke Bantuan & FAQ untuk '
          'mengajukan permintaan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorDanger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      FaqDialog.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final wide = MediaQuery.sizeOf(context).width >= 640;

    final logoutButton = OutlinedButton.icon(
      onPressed: () => context.read<AuthBloc>().add(const AuthEvent.logout()),
      style: OutlinedButton.styleFrom(
        foregroundColor: colorDanger,
        side: const BorderSide(color: colorDanger),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: const Icon(Icons.exit_to_app, size: 18),
      label: Text(l10n.settingsLogout),
    );

    final deleteButton = FilledButton.icon(
      onPressed: () => _confirmDeleteAccount(context),
      style: FilledButton.styleFrom(
        backgroundColor: colorDanger,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: const Icon(Icons.delete_outline, size: 18),
      label: Text(l10n.settingsDeleteAccount),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(l10n.settingsDangerZone,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: colorDanger)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorDanger.withAlpha(isDark ? 20 : 12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorDanger.withAlpha(60)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsDangerZoneWarning,
                  style: TextStyle(color: textColor, fontSize: 15)),
              const SizedBox(height: 16),
              if (wide)
                Row(
                  children: [
                    Expanded(child: logoutButton),
                    const SizedBox(width: 12),
                    Expanded(child: deleteButton),
                  ],
                )
              else
                Column(
                  children: [
                    SizedBox(width: double.infinity, child: logoutButton),
                    const SizedBox(height: 8),
                    SizedBox(width: double.infinity, child: deleteButton),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
