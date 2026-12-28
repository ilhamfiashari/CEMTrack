import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/users/recent_user_activity_panel.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../domain/entities/security_stats_entity.dart';
import '../domain/usecases/get_security_stats_usecase.dart';
import 'widgets/active_sessions_tab.dart';
import 'widgets/login_attempts_tab.dart';
import 'widgets/roles_permissions_tab.dart';
import 'widgets/security_policy_tab.dart';
import 'widgets/user_list_tab.dart';

/// Halaman "Keamanan & Akses" - tab admin/superadmin baru, dipasang di
/// home_admin_screen.dart antara Profil dan Pengaturan. Lihat
/// backend/app/Http/Controllers/Api/AdminSecurityController.php untuk
/// seluruh endpoint yang dipakai layar ini.
class SecurityAccessScreen extends StatefulWidget {
  const SecurityAccessScreen({super.key, this.onBack});

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback? onBack;

  @override
  State<SecurityAccessScreen> createState() => _SecurityAccessScreenState();
}

class _SecurityAccessScreenState extends State<SecurityAccessScreen> {
  static const double _wideBreakpoint = 1000;

  int _tabIndex = 0;
  SecurityStatsEntity _stats = SecurityStatsEntity.empty();
  bool _loadingStats = true;
  bool _isSuperadmin = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadRole();
  }

  Future<void> _loadStats() async {
    final result = await sl<GetSecurityStatsUseCase>().call();
    if (!mounted) return;
    setState(() {
      _loadingStats = false;
      result.fold((_) {}, (stats) => _stats = stats);
    });
  }

  Future<void> _loadRole() async {
    final raw = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.userData,
    );
    if (raw.isEmpty || !mounted) return;
    try {
      final model = UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (mounted) setState(() => _isSuperadmin = model.role == 'superadmin');
    } catch (_) {
      // Default aman: tab Kebijakan Keamanan tetap tampil read-only.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final showBack =
        widget.onBack != null && MediaQuery.sizeOf(context).width < 1024;

    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showBack) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: widget.onBack,
                    icon: const Icon(AppIcons.arrowLeft),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: AdminPageHeader(
                    title: l10n.securityAccessTitle,
                    subtitle: l10n.securityAccessSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _StatsRow(stats: _stats, isLoading: _loadingStats),
            const SizedBox(height: 18),
            AppTabs(
              keyPrefix: 'security-access-tab',
              index: _tabIndex,
              onChanged: (index) => setState(() => _tabIndex = index),
              labels: [
                l10n.securityAccessTabUsers,
                l10n.securityAccessTabRoles,
                l10n.securityAccessTabPolicy,
                l10n.securityAccessTabSessions,
                l10n.securityAccessTabLoginAttempts,
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final tabContent = _buildTabContent();
                final sidebar = Column(
                  children: [
                    _QuickSettingsCard(
                      onSessionsTap: () => setState(() => _tabIndex = 3),
                    ),
                    const SizedBox(height: 16),
                    RecentUserActivityPanel(
                      title: l10n.securityAccessRecentActivity,
                    ),
                  ],
                );

                if (constraints.maxWidth < _wideBreakpoint) {
                  return Column(
                    children: [tabContent, const SizedBox(height: 18), sidebar],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: tabContent),
                    const SizedBox(width: 16),
                    SizedBox(width: 320, child: sidebar),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return switch (_tabIndex) {
      0 => const UserListTab(),
      1 => const RolesPermissionsTab(),
      2 => SecurityPolicyTab(readOnly: !_isSuperadmin),
      3 => const ActiveSessionsTab(),
      _ => const LoginAttemptsTab(),
    };
  }
}

class _StatsRow extends StatelessWidget {
  final SecurityStatsEntity stats;
  final bool isLoading;

  const _StatsRow({required this.stats, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String fmt(RoleStatEntity? stat) =>
        isLoading ? '-' : (stat?.total.toString() ?? '-');
    String newLabel(RoleStatEntity? stat) =>
        isLoading ? '' : l10n.securityAccessNewInDays(stat?.newLast30Days ?? 0);

    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.usersThree,
          label: l10n.securityAccessStatTotalUsers,
          value: fmt(stats.total),
          subtitle: newLabel(stats.total),
        ),
        MiniStatCard(
          icon: AppDuotone.crown,
          label: l10n.securityAccessStatSuperadmin,
          value: stats.superadmin != null ? fmt(stats.superadmin) : '-',
          subtitle: stats.superadmin != null ? newLabel(stats.superadmin) : '',
        ),
        MiniStatCard(
          icon: AppDuotone.shieldCheck,
          label: l10n.securityAccessStatAdmin,
          value: fmt(stats.admin),
          subtitle: newLabel(stats.admin),
        ),
        MiniStatCard(
          icon: AppDuotone.user,
          label: l10n.securityAccessStatUser,
          value: fmt(stats.user),
          subtitle: newLabel(stats.user),
        ),
      ],
    );
  }
}

/// Bagian halaman ini, dengan garis di bawah yang terpilih.
class _QuickSettingsCard extends StatelessWidget {
  const _QuickSettingsCard({required this.onSessionsTap});

  final VoidCallback onSessionsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ProfileCardWidget(
      label: l10n.securityAccessQuickSettings,
      child: Column(
        children: [
          SettingsTile(
            icon: AppIcons.lockKey,
            title: l10n.securityAccessChangeAdminPassword,
            subtitle: l10n.securityAccessChangeAdminPasswordDesc,
            onTap: () => UpdatePasswordDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.fingerprint,
            title: l10n.settings2fa,
            subtitle: l10n.securityAccessTwoFactorDesc,
            onTap: () => MfaSettingsDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.devices,
            title: l10n.securityAccessTabSessions,
            subtitle: l10n.securityAccessActiveSessionsDesc,
            onTap: onSessionsTap,
          ),
        ],
      ),
    );
  }
}
