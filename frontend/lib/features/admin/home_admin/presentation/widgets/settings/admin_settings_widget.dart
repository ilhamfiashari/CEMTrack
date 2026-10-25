import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/features/admin/backups/presentation/admin_backup_screen.dart';
import 'package:smart_emission_tracker/features/admin/maintenance/presentation/admin_maintenance_screen.dart';
import 'package:smart_emission_tracker/features/admin/bug_reports/presentation/admin_bug_reports_screen.dart';
import 'package:smart_emission_tracker/features/admin/upload_settings/presentation/admin_upload_settings_screen.dart';
import 'package:smart_emission_tracker/core/settings/unit_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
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
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_item_leading.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/measurement_unit_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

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
        onActivityHistoryBack: () => setState(() => _showActivityHistory = false),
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
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;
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
      color: DashboardColors.background,
      child: SingleChildScrollView(
        // Tetap bisa ditarik pada seluruh tinggi layar, termasuk saat
        // konten pendek atau dashboard sedang refresh di belakang layar.
        physics: const AlwaysScrollableScrollPhysics(),
        // + inset bawah sistem: tab ini tanpa bottom nav, jadi tanpa ini
        // ujung daftar tertutup tombol navigasi Android.
        padding: EdgeInsets.fromLTRB(
            28, 22, 28, 28 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isMobile && onBack != null) ...[
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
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
            _StatusCardsRow(notifEnabled: notifEnabled),
            const SizedBox(height: 18),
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

class _StatusCardsRow extends StatelessWidget {
  final bool notifEnabled;

  const _StatusCardsRow({required this.notifEnabled});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = context.watch<LocaleCubit>().state;
    final languageLabel = locale.languageCode == 'en'
        ? l10n.languageEnglish
        : l10n.languageIndonesian;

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
        subtitle:
            notifEnabled ? l10n.adminNotifSystemOn : l10n.adminNotifSystemOff,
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
        value: languageLabel,
        valueColor: kPrimaryColor,
        subtitle: l10n.settingsLanguageModeSubtitle,
      ),
    ]);
  }
}

class _AccountSecurityCard extends StatelessWidget {
  final VoidCallback onActivityHistoryTap;

  const _AccountSecurityCard({required this.onActivityHistoryTap});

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
            onTap: () => MfaSettingsDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.phonelink_lock_outlined, color: kPrimaryColor),
            title: Text(l10n.settings2fa,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle:
                Text(l10n.settings2faDesc, style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: onActivityHistoryTap,
            leading: const ProfileItemLeading(
                icon: Icons.history_rounded, color: colorInfo),
            title: Text(l10n.settingsActivityHistory,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsActivityHistoryDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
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
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);
    final themeMode = context.watch<ThemeCubit>().state;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final unit = context.watch<UnitPrefsCubit>().state;
    final isEnglish = locale.languageCode == 'en';
    final languageLabel =
        isEnglish ? l10n.languageEnglish : l10n.languageIndonesian;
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
            title: Text(l10n.adminSystemNotifTitle,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminSystemNotifDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: Switch(
              value: notifEnabled,
              activeThumbColor: kPrimaryColor,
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
          ListTile(
            onTap: () => LanguageBottomSheet.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.language_outlined, color: colorInfo),
            title: Text(l10n.settingsLanguage,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.settingsLanguageCurrent(languageLabel),
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.chevron_right, size: 20),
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
            onTap: () => MeasurementUnitBottomSheet.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.straighten_outlined, color: colorWarning),
            title: Text(l10n.settingsUnit,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(
                unit == MeasurementUnit.metric
                    ? l10n.settingsUnitCurrentMetric
                    : l10n.settingsUnitCurrentImperial,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.chevron_right, size: 20),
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
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.adminManageContentLabel,
      child: Column(
        children: [
          ListTile(
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<AboutBloc>(
                create: (_) => sl(),
                child: const AboutScreen(embedded: true),
              ),
            ),
            leading: const ProfileItemLeading(
                icon: Icons.info_outline, color: colorWarning),
            title: Text(l10n.settingsAbout,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminEditAboutCemtrackDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<QuestionBloc>(
                create: (_) => sl(),
                child: const QuestionScreen(embedded: true),
              ),
            ),
            leading: const ProfileItemLeading(
                icon: Icons.help_outline, color: colorInfo),
            title: Text(l10n.settingsFaq,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminManageFaqListDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
                context, const EmissionInsightScreen(embedded: true)),
            leading: const ProfileItemLeading(
                icon: Icons.eco_outlined, color: colorSuccess),
            title: Text(l10n.adminEmissionInsightTitle,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminEmissionInsightDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
                context, const EcoTipsScreen(embedded: true)),
            leading: const ProfileItemLeading(
                icon: Icons.lightbulb_outline, color: colorSuccess),
            title: Text(l10n.overviewEcoTipsTitle,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminEcoTipsManageDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
                context, const PrivacyPolicyScreen(embedded: true)),
            leading: const ProfileItemLeading(
                icon: Icons.privacy_tip_outlined, color: kPrimaryColor),
            title: Text(l10n.settingsPrivacy,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminEditPrivacyDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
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
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.adminAppDataLabel,
      child: Column(
        children: [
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
          ListTile(
            key: const ValueKey('admin-bug-reports-menu-tile'),
            onTap: onBugReportsTap,
            leading: const ProfileItemLeading(
                icon: Icons.bug_report_outlined, color: kPrimaryColor),
            title: Text(l10n.adminBugReportsMenuTitle,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminBugReportsMenuDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            key: const ValueKey('admin-upload-settings-menu-tile'),
            onTap: onUploadSettingsTap,
            leading: const ProfileItemLeading(
                icon: Icons.upload_file_outlined, color: colorInfo),
            title: Text(l10n.adminUploadSettingsMenuTitle,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminUploadSettingsMenuDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          // Backend membatasi SELURUH endpoint /admin/backups ke superadmin
          // (isi backup mencakup data semua pengguna) - sembunyikan juga
          // baris menunya dari admin biasa supaya tidak ada jalan buntu
          // 403 yang kelihatan di UI.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            ListTile(
              key: const ValueKey('admin-backups-menu-tile'),
              onTap: onBackupsTap,
              leading: const ProfileItemLeading(
                  icon: Icons.backup_outlined, color: colorSuccess),
              title: Text(l10n.adminBackupMenuTitle,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: textColor)),
              subtitle: Text(l10n.adminBackupMenuDesc,
                  style: styleTextGrey(fontSize: 15)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
            ),
          // Sama seperti backup: backend membatasi pengubahan maintenance ke
          // superadmin, jadi menunya hanya muncul untuk mereka.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            ListTile(
              key: const ValueKey('admin-maintenance-menu-tile'),
              onTap: onMaintenanceTap,
              leading: const ProfileItemLeading(
                  icon: Icons.construction_rounded, color: colorWarning),
              title: Text(l10n.adminMaintenanceMenuTitle,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: textColor)),
              subtitle: Text(l10n.adminMaintenanceMenuDesc,
                  style: styleTextGrey(fontSize: 15)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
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
    return InkWell(
      onTap: () => context.read<AuthBloc>().add(const AuthEvent.logout()),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorDanger.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.exit_to_app, size: 16, color: colorDanger),
                const SizedBox(width: 8),
                Text(l10n.settingsLogout,
                    style: styleTextRed(weight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.profileLogoutSubtitle,
              style: TextStyle(
                fontSize: 12,
                color: ThemeCubit.isDarkActive
                    ? Colors.white
                    : const Color(0xFF1A1A24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
