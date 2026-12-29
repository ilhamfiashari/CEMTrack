import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/users/recent_user_activity_panel.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../domain/entities/security_stats_entity.dart';
import '../domain/usecases/get_security_stats_usecase.dart';
import 'widgets/active_sessions_tab.dart';
import 'widgets/login_attempts_tab.dart';
import 'widgets/roles_permissions_tab.dart';
import 'widgets/security_policy_tab.dart';

/// Halaman "Keamanan & Akses": peran, kebijakan, sesi, dan percobaan login
/// seluruh pengguna. Daftar penggunanya sendiri ada di Manajemen User, dan
/// keamanan akun admin yang sedang masuk ada di Pengaturan.
///
/// Endpoint-nya di AdminSecurityController.php.
class SecurityAccessScreen extends StatefulWidget {
  const SecurityAccessScreen({super.key});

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

    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              title: l10n.securityAccessTitle,
              subtitle: l10n.securityAccessSubtitle,
            ),
            const SizedBox(height: 22),
            _StatsRow(stats: _stats, isLoading: _loadingStats),
            const SizedBox(height: 18),
            AppTabs(
              keyPrefix: 'security-access-tab',
              index: _tabIndex,
              onChanged: (index) => setState(() => _tabIndex = index),
              labels: [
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
                final recent = RecentUserActivityPanel(
                  title: l10n.securityAccessRecentActivity,
                );

                if (constraints.maxWidth < _wideBreakpoint) {
                  return Column(
                    children: [tabContent, const SizedBox(height: 18), recent],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: tabContent),
                    const SizedBox(width: 16),
                    SizedBox(width: 320, child: recent),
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
      0 => const RolesPermissionsTab(),
      1 => SecurityPolicyTab(readOnly: !_isSuperadmin),
      2 => const ActiveSessionsTab(),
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
