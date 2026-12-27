import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../core/settings/notification_prefs_cubit.dart';
import '../../../core/settings/unit_prefs_cubit.dart';
import '../../../core/widgets/app_header_bar.dart';
import '../../../imports.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_event.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../../auth/presentation/update_password/update_password_dialog.dart';
import '../../auth/presentation/mfa/mfa_settings_dialog.dart';
import '../../bug_report/presentation/bug_report_dialog.dart';
import '../../faq/presentation/faq_dialog.dart';
import '../../home/profile/presentation/widgets/about_dialog_widget.dart';
import '../../home/profile/presentation/widgets/profile_card.dart';
import '../../../shared/domain/entities/activity_log_entity.dart';
import '../../../shared/domain/usecases/report_activity_usecase.dart';
import '../../../shared/presentation/widgets/activity_history_view.dart';
import '../../../shared/presentation/widgets/preference_dialogs.dart';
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
  bool _showActivityHistory = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotificationPrefsCubit>.value(
          value: sl<NotificationPrefsCubit>(),
        ),
        BlocProvider<UnitPrefsCubit>.value(value: sl<UnitPrefsCubit>()),
      ],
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
          showActivityHistory: _showActivityHistory,
          onActivityHistoryTap: () =>
              setState(() => _showActivityHistory = true),
          onActivityHistoryBack: () =>
              setState(() => _showActivityHistory = false),
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    var success = false;
    try {
      success = await TripPdfExporter.export();
    } catch (error, stackTrace) {
      // Tanpa ini, exception membuat tombol tersangkut "mengekspor" tanpa pesan.
      debugPrint('Ekspor riwayat perjalanan gagal: $error\n$stackTrace');
    }
    sl<ReportActivityUseCase>().call(
      type: ActivityLogType.exportReport,
      description: 'Menjalankan ekspor data riwayat perjalanan (PDF)',
      status: success ? 'success' : 'failed',
    );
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
    sl<ReportActivityUseCase>().call(
      type: ActivityLogType.cacheClear,
      description: 'Membersihkan cache aplikasi',
    );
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
  final bool showActivityHistory;
  final VoidCallback onActivityHistoryTap;
  final VoidCallback onActivityHistoryBack;

  const _SettingsBody({
    required this.onBack,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
    required this.isExporting,
    required this.isClearingCache,
    required this.onExport,
    required this.onClearCache,
    required this.showActivityHistory,
    required this.onActivityHistoryTap,
    required this.onActivityHistoryBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = AppPalette.of(context).ink;
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    final themeMode = context.watch<ThemeCubit>().state;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;

    final content = ListView(
      // + inset bawah sistem: tab ini tanpa bottom nav, jadi tanpa ini ujung
      // daftar tertutup tombol navigasi Android.
      padding:
          AppPanel.pagePadding(context) +
          EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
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
                  color: textColor,
                ),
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
        const SizedBox(height: 22),
        if (showActivityHistory)
          ActivityHistoryView(onBack: onActivityHistoryBack)
        else ...[
          _TwoColumns(
            left: [
              _AccountSecurityCard(onActivityHistoryTap: onActivityHistoryTap),
              _HistoryDataCard(
                onHistoryTap: onHistoryTap,
                isExporting: isExporting,
                isClearingCache: isClearingCache,
                onExport: onExport,
                onClearCache: onClearCache,
              ),
            ],
            right: [
              _AppPreferencesCard(
                themeMode: themeMode,
                notifEnabled: notifEnabled,
              ),
              const _HelpInfoCard(),
            ],
          ),
          const _DangerZoneCard(),
        ],
        const SizedBox(height: 24),
      ],
    );

    return ColoredBox(color: AppPalette.of(context).ground, child: content);
  }
}

/// Dua kolom yang masing-masing disusun rapat di layar lebar (>= 760); di
/// layar sempit semuanya satu kolom.
class _TwoColumns extends StatelessWidget {
  final List<Widget> left;
  final List<Widget> right;

  const _TwoColumns({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    Widget column(List<Widget> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          card,
        ],
      ],
    );
    if (MediaQuery.sizeOf(context).width < 760) {
      return column([left[0], right[0], left[1], right[1]]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(left)),
        const SizedBox(width: 16),
        Expanded(child: column(right)),
      ],
    );
  }
}

class _AccountSecurityCard extends StatelessWidget {
  final VoidCallback onActivityHistoryTap;

  const _AccountSecurityCard({required this.onActivityHistoryTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileCardWidget(
      label: l10n.settingsAccountSecurity,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.lock_outline,
            title: l10n.settingsChangePassword,
            subtitle: l10n.settingsChangePasswordDesc,
            onTap: () => UpdatePasswordDialog.show(context),
          ),
          SettingsTile(
            icon: Icons.mark_email_read_outlined,
            title: l10n.settingsEmailVerif,
            subtitle: l10n.settingsEmailVerifDesc,
            trailing: AppStatus(
              label: l10n.settingsVerified,
              color: AppPalette.of(context).accent,
            ),
          ),
          SettingsTile(
            icon: Icons.phonelink_lock_outlined,
            title: l10n.settings2fa,
            subtitle: l10n.settings2faDesc,
            onTap: () => MfaSettingsDialog.show(context),
          ),
          SettingsTile(
            icon: Icons.history_rounded,
            title: l10n.settingsActivityHistory,
            subtitle: l10n.settingsActivityHistoryDesc,
            onTap: onActivityHistoryTap,
          ),
        ],
      ),
    );
  }
}

class _AppPreferencesCard extends StatelessWidget {
  final ThemeMode themeMode;
  final bool notifEnabled;

  const _AppPreferencesCard({
    required this.themeMode,
    required this.notifEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = context.watch<LocaleCubit>().state;
    final unit = context.watch<UnitPrefsCubit>().state;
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
          SettingsTile(
            icon: Icons.notifications_active_outlined,
            title: l10n.settingsTripNotif,
            subtitle: l10n.settingsTripNotifDesc,
            trailing: Switch(
              value: notifEnabled,
              onChanged: (value) {
                context.read<NotificationPrefsCubit>().toggle(value);
                sl<ReportActivityUseCase>().call(
                  type: ActivityLogType.settingsChange,
                  description: value
                      ? 'Mengaktifkan notifikasi perjalanan'
                      : 'Menonaktifkan notifikasi perjalanan',
                );
              },
            ),
          ),
          SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: l10n.settingsDisplayMode,
            subtitle: l10n.settingsDisplayModeCurrent(themeLabel),
            onTap: () => ThemeModeDialog.show(context),
          ),
          SettingsTile(
            icon: Icons.straighten_outlined,
            title: l10n.settingsUnit,
            subtitle: unit == MeasurementUnit.metric
                ? l10n.settingsUnitCurrentMetric
                : l10n.settingsUnitCurrentImperial,
            onTap: () => MeasurementUnitDialog.show(context),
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

    return ProfileCardWidget(
      label: l10n.settingsHistoryData,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.history,
            title: l10n.settingsCheckHistory,
            subtitle: l10n.settingsCheckHistoryDesc,
            onTap: onHistoryTap,
          ),
          SettingsTile(
            icon: Icons.picture_as_pdf_outlined,
            title: l10n.settingsExport,
            subtitle: l10n.settingsExportDesc,
            onTap: isExporting ? null : onExport,
            trailing: isExporting ? const TileProgress() : null,
          ),
          SettingsTile(
            icon: Icons.delete_sweep_outlined,
            title: l10n.settingsClearCache,
            subtitle: l10n.settingsClearCacheDesc,
            onTap: isClearingCache ? null : onClearCache,
            trailing: isClearingCache ? const TileProgress() : null,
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

    return ProfileCardWidget(
      label: l10n.settingsHelpInfo,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.info_outline,
            title: l10n.settingsAbout,
            subtitle: l10n.settingsAboutDesc,
            onTap: () => AboutDialogWidget.show(context),
          ),
          SettingsTile(
            icon: Icons.help_outline,
            title: l10n.settingsFaq,
            subtitle: l10n.settingsFaqDesc,
            onTap: () => FaqDialog.show(context),
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacy,
            subtitle: l10n.settingsPrivacyDesc,
            onTap: () => PrivacyPolicyDialog.show(context),
          ),
          SettingsTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: l10n.settingsBugReport,
            subtitle: l10n.settingsBugReportDesc,
            onTap: () => BugReportDialog.show(context),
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
            style: appDangerButtonStyle(AppPalette.of(dialogContext)),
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
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: AppPanel(
        title: l10n.settingsDangerZone,
        subtitle: l10n.settingsDangerZoneWarning,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton(
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthEvent.logout()),
              child: Text(l10n.settingsLogout),
            ),
            OutlinedButton(
              onPressed: () => _confirmDeleteAccount(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: p.danger,
                side: BorderSide(color: p.danger),
              ),
              child: Text(l10n.settingsDeleteAccount),
            ),
          ],
        ),
      ),
    );
  }
}
