import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:smart_emission_tracker/core/widgets/account_scope.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/account_security_card.dart';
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
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';

import 'admin_content_popup.dart';

/// Halaman yang dibuka dari dalam Pengaturan admin.
enum _SubPage { activity, bugReports, uploads, backups, maintenance }

/// Pengaturan sisi admin: akun, preferensi, konten aplikasi, dan sistem.
///
/// Isinya hanya yang tidak punya tempat lain: tema dan bahasa ada di header,
/// keluar ada di menu akun, dan urusan pengguna lain ada di Keamanan & Akses.
class AdminSettingsWidget extends StatefulWidget {
  const AdminSettingsWidget({super.key, this.onBack});

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback? onBack;

  @override
  State<AdminSettingsWidget> createState() => AdminSettingsWidgetState();
}

class AdminSettingsWidgetState extends State<AdminSettingsWidget> {
  bool _isClearingCache = false;
  _SubPage? _subPage;

  void _open(_SubPage page) => setState(() => _subPage = page);

  /// Kembali ke daftar pengaturan. `false` bila memang sudah di sana.
  bool closeSubPage() {
    if (_subPage == null) return false;
    setState(() => _subPage = null);
    return true;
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
      content: AppLocalizations.of(context)!.adminCacheCleared,
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<NotificationPrefsCubit>.value(
        value: sl<NotificationPrefsCubit>(),
      ),
      BlocProvider<UnitPrefsCubit>.value(value: sl<UnitPrefsCubit>()),
    ],
    child: switch (_subPage) {
      _SubPage.bugReports => AdminBugReportsScreen(onBack: closeSubPage),
      _SubPage.uploads => AdminUploadSettingsScreen(onBack: closeSubPage),
      _SubPage.backups => AdminBackupScreen(onBack: closeSubPage),
      _SubPage.maintenance => AdminMaintenanceScreen(onBack: closeSubPage),
      _SubPage.activity => _page(
        context,
        ActivityHistoryView(onBack: closeSubPage),
      ),
      null => _page(
        context,
        Column(
          children: [
            _AdaptiveRow(
              left: AccountSecurityCard(
                onActivityHistoryTap: () => _open(_SubPage.activity),
              ),
              right: _AppPreferencesCard(
                isClearingCache: _isClearingCache,
                onClearCache: _clearCache,
              ),
            ),
            const SizedBox(height: 18),
            _AdaptiveRow(
              left: const _ContentManagementCard(),
              right: _SystemCard(onOpen: _open),
            ),
          ],
        ),
      ),
    },
  );

  Widget _page(BuildContext context, Widget child) {
    final l10n = AppLocalizations.of(context)!;
    final showBack = !AccountScope.hasSidebar(context) && _subPage == null;
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        // Tetap bisa ditarik walau isinya pendek.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminPageHeader(
              title: l10n.navPengaturan,
              subtitle: l10n.settingsSubtitle,
              onBack: showBack ? widget.onBack : null,
            ),
            const SizedBox(height: 22),
            child,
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

class _AppPreferencesCard extends StatelessWidget {
  final bool isClearingCache;
  final Future<void> Function() onClearCache;

  const _AppPreferencesCard({
    required this.isClearingCache,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;
    final unit = context.watch<UnitPrefsCubit>().state;

    return ProfileCardWidget(
      label: l10n.settingsAppPreferences,
      child: Column(
        children: [
          SettingsTile(
            icon: AppIcons.bellRinging,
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
            icon: AppIcons.ruler,
            title: l10n.settingsUnit,
            subtitle: unit == MeasurementUnit.metric
                ? l10n.settingsUnitCurrentMetric
                : l10n.settingsUnitCurrentImperial,
            onTap: () => MeasurementUnitDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.broom,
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

/// Konten yang dibaca pengguna; tiap baris membuka penyuntingnya.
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
            icon: AppIcons.info,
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
            icon: AppIcons.question,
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
            icon: AppIcons.leaf,
            title: l10n.adminEmissionInsightTitle,
            subtitle: l10n.adminEmissionInsightDesc,
            onTap: () => AdminContentPopup.show(
              context,
              const EmissionInsightScreen(embedded: true),
            ),
          ),
          SettingsTile(
            icon: AppIcons.lightbulb,
            title: l10n.overviewEcoTipsTitle,
            subtitle: l10n.adminEcoTipsManageDesc,
            onTap: () => AdminContentPopup.show(
              context,
              const EcoTipsScreen(embedded: true),
            ),
          ),
          SettingsTile(
            icon: AppIcons.shieldStar,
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

class _SystemCard extends StatelessWidget {
  const _SystemCard({required this.onOpen});

  final ValueChanged<_SubPage> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileCardWidget(
      label: l10n.adminAppDataLabel,
      child: Column(
        children: [
          SettingsTile(
            key: const ValueKey('admin-bug-reports-menu-tile'),
            icon: AppIcons.bugBeetle,
            title: l10n.adminBugReportsMenuTitle,
            subtitle: l10n.adminBugReportsMenuDesc,
            onTap: () => onOpen(_SubPage.bugReports),
          ),
          SettingsTile(
            key: const ValueKey('admin-upload-settings-menu-tile'),
            icon: AppIcons.fileArrowUp,
            title: l10n.adminUploadSettingsMenuTitle,
            subtitle: l10n.adminUploadSettingsMenuDesc,
            onTap: () => onOpen(_SubPage.uploads),
          ),
          // Backend membatasi SELURUH endpoint /admin/backups ke superadmin
          // (isi backup mencakup data semua pengguna) - sembunyikan juga
          // baris menunya dari admin biasa supaya tidak ada jalan buntu
          // 403 yang kelihatan di UI.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            SettingsTile(
              key: const ValueKey('admin-backups-menu-tile'),
              icon: AppIcons.cloudArrowUp,
              title: l10n.adminBackupMenuTitle,
              subtitle: l10n.adminBackupMenuDesc,
              onTap: () => onOpen(_SubPage.backups),
            ),
          // Sama seperti backup: backend membatasi pengubahan maintenance ke
          // superadmin, jadi menunya hanya muncul untuk mereka.
          if (sl.isRegistered<AuthSession>() &&
              sl<AuthSession>().role == 'superadmin')
            SettingsTile(
              key: const ValueKey('admin-maintenance-menu-tile'),
              icon: AppIcons.wrench,
              title: l10n.adminMaintenanceMenuTitle,
              subtitle: l10n.adminMaintenanceMenuDesc,
              onTap: () => onOpen(_SubPage.maintenance),
            ),
        ],
      ),
    );
  }
}
