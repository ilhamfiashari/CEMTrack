import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/features/admin/backups/presentation/admin_backup_screen.dart';
import 'package:smart_emission_tracker/features/admin/maintenance/presentation/admin_maintenance_screen.dart';
import 'package:smart_emission_tracker/features/admin/bug_reports/presentation/admin_bug_reports_screen.dart';
import 'package:smart_emission_tracker/features/admin/upload_settings/presentation/admin_upload_settings_screen.dart';
import 'package:smart_emission_tracker/core/settings/unit_prefs_cubit.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/about_screen.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_bloc.dart';
import 'package:smart_emission_tracker/features/admin/eco_tips/presentation/eco_tips_screen.dart';
import 'package:smart_emission_tracker/features/admin/emission_insight/presentation/emission_insight_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/privacy_policy/presentation/privacy_policy_screen.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/admin/question/questions_screen.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';

import 'admin_content_popup.dart';

/// Layar "Pengaturan" sisi Admin - belum ada sebelumnya (Admin Console cuma
/// punya Profil di index 4, tanpa Pengaturan terpisah seperti sisi User).
/// Strukturnya disamakan dengan SettingsWidget milik sisi User (kartu
/// ringkasan status, Akun & Keamanan, Preferensi Aplikasi, dst.), TAPI
/// konten "Preferensi Aplikasi"/"Riwayat & Data"-nya diganti jadi relevan
/// untuk admin (bukan preferensi trip pribadi) - lihat komentar di tiap
/// kartu untuk alasannya masing-masing.
class AdminSettingsWidget extends StatefulWidget {
  final VoidCallback? onBack;

  const AdminSettingsWidget({super.key, this.onBack});

  @override
  State<AdminSettingsWidget> createState() => _AdminSettingsWidgetState();
}

class _AdminSettingsWidgetState extends State<AdminSettingsWidget> {
  bool _isClearingCache = false;
  bool _showActivityHistory = false;
  bool _showBugReports = false;
  bool _showUploadSettings = false;
  bool _showBackups = false;
  bool _showMaintenance = false;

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
      content: AppLocalizations.of(context)!.adminCacheCleared,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotificationPrefsCubit>.value(
          value: sl<NotificationPrefsCubit>(),
        ),
        BlocProvider<UnitPrefsCubit>.value(value: sl<UnitPrefsCubit>()),
      ],
      child: _SettingsBody(
        onBack: widget.onBack,
        isClearingCache: _isClearingCache,
        onClearCache: _clearCache,
        showActivityHistory: _showActivityHistory,
        onActivityHistoryTap: () => setState(() => _showActivityHistory = true),
        onActivityHistoryBack: () =>
            setState(() => _showActivityHistory = false),
        showBugReports: _showBugReports,
        onBugReportsTap: () => setState(() => _showBugReports = true),
        onBugReportsBack: () => setState(() => _showBugReports = false),
        showUploadSettings: _showUploadSettings,
        onUploadSettingsTap: () => setState(() => _showUploadSettings = true),
        onUploadSettingsBack: () => setState(() => _showUploadSettings = false),
        showBackups: _showBackups,
        onBackupsTap: () => setState(() => _showBackups = true),
        onBackupsBack: () => setState(() => _showBackups = false),
        showMaintenance: _showMaintenance,
        onMaintenanceTap: () => setState(() => _showMaintenance = true),
        onMaintenanceBack: () => setState(() => _showMaintenance = false),
      ),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  final VoidCallback? onBack;
  final bool isClearingCache;
  final Future<void> Function() onClearCache;
  final bool showActivityHistory;
  final VoidCallback onActivityHistoryTap;
  final VoidCallback onActivityHistoryBack;
  final bool showBugReports;
  final VoidCallback onBugReportsTap;
  final VoidCallback onBugReportsBack;
  final bool showUploadSettings;
  final VoidCallback onUploadSettingsTap;
  final VoidCallback onUploadSettingsBack;
  final bool showBackups;
  final VoidCallback onBackupsTap;
  final VoidCallback onBackupsBack;
  final bool showMaintenance;
  final VoidCallback onMaintenanceTap;
  final VoidCallback onMaintenanceBack;

  const _SettingsBody({
    required this.onBack,
    required this.isClearingCache,
    required this.onClearCache,
    required this.showActivityHistory,
    required this.onActivityHistoryTap,
    required this.onActivityHistoryBack,
    required this.showBugReports,
    required this.onBugReportsTap,
    required this.onBugReportsBack,
    required this.showUploadSettings,
    required this.onUploadSettingsTap,
    required this.onUploadSettingsBack,
    required this.showBackups,
    required this.onBackupsTap,
    required this.onBackupsBack,
    required this.showMaintenance,
    required this.onMaintenanceTap,
    required this.onMaintenanceBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMobile = MediaQuery.sizeOf(context).width < 1024;

    // Halaman penuh tersendiri (sama seperti mockup-nya), BUKAN ditumpuk di
    // bawah header+kartu status "Pengaturan" seperti ActivityHistoryView -
    // layar ini sudah punya AdminPageHeader + tombol back sendiri.
    if (showBugReports) {
      return AdminBugReportsScreen(onBack: onBugReportsBack);
    }
    if (showUploadSettings) {
      return AdminUploadSettingsScreen(onBack: onUploadSettingsBack);
    }
    if (showBackups) {
      return AdminBackupScreen(onBack: onBackupsBack);
    }
    if (showMaintenance) {
      return AdminMaintenanceScreen(onBack: onMaintenanceBack);
    }

    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        // Tetap bisa ditarik pada seluruh tinggi layar, termasuk saat
        // konten pendek atau dashboard sedang refresh di belakang layar.
        physics: const AlwaysScrollableScrollPhysics(),
        // + inset bawah sistem: tab ini tanpa bottom nav, jadi tanpa ini
        // ujung daftar tertutup tombol navigasi Android.
        padding: EdgeInsets.fromLTRB(
          28,
          22,
          28,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isMobile && onBack != null) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: AdminPageHeader(
                    title: l10n.navPengaturan,
                    subtitle: l10n.settingsSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (showActivityHistory)
              ActivityHistoryView(onBack: onActivityHistoryBack)
            else ...[
              _AdaptiveRow(
                left: _AccountSecurityCard(
                  onActivityHistoryTap: onActivityHistoryTap,
                ),
                right: const _AppPreferencesCard(),
              ),
              const SizedBox(height: 18),
              _AdaptiveRow(
                left: const _ContentManagementCard(),
                right: _DataSystemCard(
                  isClearingCache: isClearingCache,
                  onClearCache: onClearCache,
                  onBugReportsTap: onBugReportsTap,
                  onUploadSettingsTap: onUploadSettingsTap,
                  onBackupsTap: onBackupsTap,
                  onMaintenanceTap: onMaintenanceTap,
                ),
              ),
              const SizedBox(height: 18),
              const _AccountZoneCard(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Menyusun dua kartu bersebelahan di layar lebar (>= 760), atau ditumpuk
/// vertikal di layar sempit - sama seperti _AdaptiveRow milik SettingsWidget
/// sisi User.
class _AdaptiveRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _AdaptiveRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 760) {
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
      },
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

/// Beda dari sisi User (yang isinya preferensi trip pribadi: notifikasi
/// perjalanan, satuan jarak) - untuk admin diganti jadi preferensi yang
/// relevan buat akun operasional: notifikasi aktivitas sistem (bukan
/// notifikasi perjalanan pribadi, karena admin tidak melakukan perjalanan),
/// bahasa, mode tampilan, satuan. "Bahasa"/"Satuan" tetap "Segera hadir"
/// (BUKAN diklaim sudah ada) karena memang belum diimplementasikan sama
/// sekali di aplikasi ini, sama seperti sisi User.
class _AppPreferencesCard extends StatelessWidget {
  const _AppPreferencesCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = context.watch<ThemeCubit>().state;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final unit = context.watch<UnitPrefsCubit>().state;
    final isEnglish = locale.languageCode == 'en';
    final languageLabel = isEnglish
        ? l10n.languageEnglish
        : l10n.languageIndonesian;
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
            title: l10n.adminSystemNotifTitle,
            subtitle: l10n.adminSystemNotifDesc,
            trailing: Switch(
              value: notifEnabled,
              onChanged: (value) {
                context.read<NotificationPrefsCubit>().toggle(value);
                sl<ReportActivityUseCase>().call(
                  type: ActivityLogType.settingsChange,
                  description: value
                      ? 'Mengaktifkan notifikasi sistem'
                      : 'Menonaktifkan notifikasi sistem',
                );
              },
            ),
          ),
          SettingsTile(
            icon: Icons.language_outlined,
            title: l10n.settingsLanguage,
            subtitle: l10n.settingsLanguageCurrent(languageLabel),
            onTap: () => LanguageDialog.show(context),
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

/// Pengganti "Riwayat & Data" milik sisi User (yang isinya riwayat
/// perjalanan pribadi - tidak relevan buat admin) - berisi jalan pintas ke
/// menu CMS yang sudah ada tapi sebelumnya cuma bisa dicapai lewat halaman
/// Profil admin versi lama ("Kelola Insight Pengukuran Emisi"/"Kelola Tips
/// Ramah Lingkungan"/dst.), sekarang dikumpulkan di sini.
class _ContentManagementCard extends StatelessWidget {
  const _ContentManagementCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileCardWidget(
      label: l10n.adminManageContentLabel,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.info_outline,
            title: l10n.settingsAbout,
            subtitle: l10n.adminEditAboutCemtrackDesc,
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<AboutBloc>(
                create: (_) => sl(),
                child: const AboutScreen(embedded: true),
              ),
            ),
          ),
          SettingsTile(
            icon: Icons.help_outline,
            title: l10n.settingsFaq,
            subtitle: l10n.adminManageFaqListDesc,
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<QuestionBloc>(
                create: (_) => sl(),
                child: const QuestionScreen(embedded: true),
              ),
            ),
          ),
          SettingsTile(
            icon: Icons.eco_outlined,
            title: l10n.adminEmissionInsightTitle,
            subtitle: l10n.adminEmissionInsightDesc,
            onTap: () => AdminContentPopup.show(
              context,
              const EmissionInsightScreen(embedded: true),
            ),
          ),
          SettingsTile(
            icon: Icons.lightbulb_outline,
            title: l10n.overviewEcoTipsTitle,
            subtitle: l10n.adminEcoTipsManageDesc,
            onTap: () => AdminContentPopup.show(
              context,
              const EcoTipsScreen(embedded: true),
            ),
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacy,
            subtitle: l10n.adminEditPrivacyDesc,
            onTap: () => AdminContentPopup.show(
              context,
              const PrivacyPolicyScreen(embedded: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataSystemCard extends StatelessWidget {
  final bool isClearingCache;
  final Future<void> Function() onClearCache;
  final VoidCallback onBugReportsTap;
  final VoidCallback onUploadSettingsTap;
  final VoidCallback onBackupsTap;
  final VoidCallback onMaintenanceTap;

  const _DataSystemCard({
    required this.isClearingCache,
    required this.onClearCache,
    required this.onBugReportsTap,
    required this.onUploadSettingsTap,
    required this.onBackupsTap,
    required this.onMaintenanceTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileCardWidget(
      label: l10n.adminAppDataLabel,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.delete_sweep_outlined,
            title: l10n.settingsClearCache,
            subtitle: l10n.settingsClearCacheDesc,
            onTap: isClearingCache ? null : onClearCache,
            trailing: isClearingCache ? const TileProgress() : null,
          ),
          SettingsTile(
            key: const ValueKey('admin-bug-reports-menu-tile'),
            icon: Icons.bug_report_outlined,
            title: l10n.adminBugReportsMenuTitle,
            subtitle: l10n.adminBugReportsMenuDesc,
            onTap: onBugReportsTap,
          ),
          SettingsTile(
            key: const ValueKey('admin-upload-settings-menu-tile'),
            icon: Icons.upload_file_outlined,
            title: l10n.adminUploadSettingsMenuTitle,
            subtitle: l10n.adminUploadSettingsMenuDesc,
            onTap: onUploadSettingsTap,
          ),
          // Backend membatasi SELURUH endpoint /admin/backups ke superadmin
          // (isi backup mencakup data semua pengguna) - sembunyikan juga
          // baris menunya dari admin biasa supaya tidak ada jalan buntu
          // 403 yang kelihatan di UI.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            SettingsTile(
              key: const ValueKey('admin-backups-menu-tile'),
              icon: Icons.backup_outlined,
              title: l10n.adminBackupMenuTitle,
              subtitle: l10n.adminBackupMenuDesc,
              onTap: onBackupsTap,
            ),
          // Sama seperti backup: backend membatasi pengubahan maintenance ke
          // superadmin, jadi menunya hanya muncul untuk mereka.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            SettingsTile(
              key: const ValueKey('admin-maintenance-menu-tile'),
              icon: Icons.construction_rounded,
              title: l10n.adminMaintenanceMenuTitle,
              subtitle: l10n.adminMaintenanceMenuDesc,
              onTap: onMaintenanceTap,
            ),
        ],
      ),
    );
  }
}

/// Cuma "Keluar Akun" (BEDA dari Zona Berbahaya sisi User yang juga punya
/// tombol "Hapus Akun") - akun admin tidak punya alur hapus-akun-sendiri di
/// aplikasi ini (beda dari akun user biasa yang dihapus lewat FAQ/kontak
/// admin), dan self-service delete untuk akun admin berisiko mengunci
/// sistem kalau kebetulan itu satu-satunya admin aktif - jadi sengaja TIDAK
/// ditambahkan tombolnya di sini.
class _AccountZoneCard extends StatelessWidget {
  const _AccountZoneCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPanel(
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.profileLogoutSubtitle,
              style: TextStyle(
                color: AppPalette.of(context).inkSoft,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthEvent.logout()),
            child: Text(l10n.settingsLogout),
          ),
        ],
      ),
    );
  }
}
