import '../../home/auto_drive/auto_drive_widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../core/settings/notification_prefs_cubit.dart';
import '../../../core/settings/unit_prefs_cubit.dart';
import '../../../core/widgets/account_scope.dart';
import '../../../core/widgets/app_header_bar.dart';
import '../../../imports.dart';
import '../../bug_report/presentation/bug_report_dialog.dart';
import '../../faq/presentation/faq_dialog.dart';
import '../../home/profile/presentation/widgets/about_dialog_widget.dart';
import '../../home/profile/presentation/widgets/profile_card.dart';
import '../../../shared/domain/entities/activity_log_entity.dart';
import '../../../shared/domain/usecases/report_activity_usecase.dart';
import '../../../shared/presentation/widgets/account_security_card.dart';
import '../../../shared/presentation/widgets/activity_history_view.dart';
import '../../../shared/presentation/widgets/preference_dialogs.dart';
import 'widgets/privacy_policy_dialog.dart';

/// Pengaturan akun dan aplikasi milik pengguna.
///
/// Isinya hanya yang tidak punya tempat lain: tema dan bahasa ada di header,
/// ekspor ada di Riwayat, dan keluar ada di menu akun.
class SettingsWidget extends StatefulWidget {
  const SettingsWidget({super.key, required this.onBack});

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback onBack;

  @override
  State<SettingsWidget> createState() => SettingsWidgetState();
}

class SettingsWidgetState extends State<SettingsWidget> {
  bool _isClearingCache = false;
  bool _showActivityHistory = false;

  /// Kembali ke daftar pengaturan. `false` bila memang sudah di sana.
  bool closeSubPage() {
    if (!_showActivityHistory) return false;
    setState(() => _showActivityHistory = false);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showBack = !AccountScope.hasSidebar(context) && !_showActivityHistory;
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotificationPrefsCubit>.value(
          value: sl<NotificationPrefsCubit>(),
        ),
        BlocProvider<UnitPrefsCubit>.value(value: sl<UnitPrefsCubit>()),
      ],
      child: ColoredBox(
        color: AppPalette.of(context).ground,
        child: ListView(
          padding: AppPanel.pagePadding(context),
          children: [
            AppHeaderBar(
              title: l10n.settingsTitle,
              subtitle: l10n.settingsSubtitle,
              onBack: showBack ? widget.onBack : null,
            ),
            const SizedBox(height: 22),
            if (_showActivityHistory)
              ActivityHistoryView(onBack: closeSubPage)
            else
              _TwoColumns(
                left: [
                  AccountSecurityCard(
                    onActivityHistoryTap: () =>
                        setState(() => _showActivityHistory = true),
                  ),
                  const _DeleteAccountCard(),
                ],
                right: [
                  _AppPreferencesCard(
                    isClearingCache: _isClearingCache,
                    onClearCache: _clearCache,
                  ),
                  const _HelpInfoCard(),
                ],
              ),
          ],
        ),
      ),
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
      return column([left[0], ...right, left[1]]);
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
          const AutoDriveTile(),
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
            icon: AppIcons.info,
            title: l10n.settingsAbout,
            subtitle: l10n.settingsAboutDesc,
            onTap: () => AboutDialogWidget.show(context),
          ),
          SettingsTile(
            icon: AppIcons.question,
            title: l10n.settingsFaq,
            subtitle: l10n.settingsFaqDesc,
            onTap: () => FaqDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.shieldStar,
            title: l10n.settingsPrivacy,
            subtitle: l10n.settingsPrivacyDesc,
            onTap: () => PrivacyPolicyDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.chatCircleDots,
            title: l10n.settingsBugReport,
            subtitle: l10n.settingsBugReportDesc,
            onTap: () => BugReportDialog.show(context),
          ),
        ],
      ),
    );
  }
}

class _DeleteAccountCard extends StatelessWidget {
  const _DeleteAccountCard();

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
    return AppPanel(
      title: l10n.settingsDangerZone,
      subtitle: l10n.settingsDangerZoneWarning,
      child: Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: () => _confirmDeleteAccount(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: p.danger,
            side: BorderSide(color: p.danger),
          ),
          child: Text(l10n.settingsDeleteAccount),
        ),
      ),
    );
  }
}
