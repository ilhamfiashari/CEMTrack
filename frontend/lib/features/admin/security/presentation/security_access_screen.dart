import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart'
    show activityTypeLabel;

import '../domain/entities/security_stats_entity.dart';
import '../domain/usecases/get_security_activity_usecase.dart';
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
      final model =
          UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (mounted) setState(() => _isSuperadmin = model.role == 'superadmin');
    } catch (_) {
      // Default aman: tab Kebijakan Keamanan tetap tampil read-only.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: DashboardColors.background,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            28, 22, 28, 28 + MediaQuery.paddingOf(context).bottom),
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
            _SegmentedTabBar(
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
                    const _SecurityActivityFeed(),
                  ],
                );

                if (constraints.maxWidth < _wideBreakpoint) {
                  return Column(
                    children: [
                      tabContent,
                      const SizedBox(height: 18),
                      sidebar,
                    ],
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
    String newLabel(RoleStatEntity? stat) => isLoading
        ? ''
        : l10n.securityAccessNewInDays(stat?.newLast30Days ?? 0);

    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.groups_outlined,
        iconColor: colorInfo,
        label: l10n.securityAccessStatTotalUsers,
        value: fmt(stats.total),
        valueColor: kPrimaryColor,
        subtitle: newLabel(stats.total),
      ),
      MiniStatCard(
        icon: Icons.workspace_premium_outlined,
        iconColor: colorWarning,
        label: l10n.securityAccessStatSuperadmin,
        value: stats.superadmin != null ? fmt(stats.superadmin) : '-',
        valueColor: colorWarning,
        subtitle: stats.superadmin != null ? newLabel(stats.superadmin) : '',
      ),
      MiniStatCard(
        icon: Icons.shield_outlined,
        iconColor: kSecondaryColor,
        label: l10n.securityAccessStatAdmin,
        value: fmt(stats.admin),
        valueColor: kSecondaryColor,
        subtitle: newLabel(stats.admin),
      ),
      MiniStatCard(
        icon: Icons.person_outline,
        iconColor: colorSuccess,
        label: l10n.securityAccessStatUser,
        value: fmt(stats.user),
        valueColor: colorSuccess,
        subtitle: newLabel(stats.user),
      ),
    ]);
  }
}

/// Baris pill tab kustom - tidak ada TabBar/TabController di seluruh
/// codebase ini (dicek lewat pencarian), jadi dibuat baru di sini alih-alih
/// memakai widget Material TabBar supaya gaya visualnya konsisten dengan
/// filter dropdown/kartu yang sudah ada di app ini.
class _SegmentedTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  const _SegmentedTabBar({
    required this.index,
    required this.onChanged,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: DashboardColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DashboardColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              _SegmentButton(
                key: ValueKey('security-access-tab-$i'),
                label: labels[i],
                selected: i == index,
                onTap: () => onChanged(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? Colors.white
        : DashboardColors.textSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _QuickSettingsCard extends StatelessWidget {
  final VoidCallback onSessionsTap;

  const _QuickSettingsCard({required this.onSessionsTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;

    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      // Material transparan: ripple ListTile terlihat di atas warna kartu (dan
      // Flutter 3.47 menolak ListTile di bawah DecoratedBox berwarna tanpa ini).
      child: Material(
        type: MaterialType.transparency,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Text(
              l10n.securityAccessQuickSettings,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor),
            ),
          ),
          ListTile(
            onTap: () => UpdatePasswordDialog.show(context),
            leading: const Icon(Icons.lock_outline, color: kSecondaryColor),
            title: Text(l10n.securityAccessChangeAdminPassword,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.securityAccessChangeAdminPasswordDesc,
                style: styleTextGrey(fontSize: 13)),
          ),
          ListTile(
            onTap: () => MfaSettingsDialog.show(context),
            leading: const Icon(Icons.phonelink_lock_outlined,
                color: kPrimaryColor),
            title: Text(l10n.settings2fa,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.securityAccessTwoFactorDesc,
                style: styleTextGrey(fontSize: 13)),
          ),
          ListTile(
            onTap: onSessionsTap,
            leading: const Icon(Icons.devices_outlined, color: colorInfo),
            title: Text(l10n.securityAccessTabSessions,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.securityAccessActiveSessionsDesc,
                style: styleTextGrey(fontSize: 13)),
          ),
          ListTile(
            onTap: () => CommonUtils.showSnackbar(
              context: context,
              content: l10n.settingsComingSoon,
            ),
            leading: const Icon(Icons.block_outlined, color: colorDanger),
            title: Text(l10n.securityAccessIpRestriction,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.securityAccessIpRestrictionDesc,
                style: styleTextGrey(fontSize: 13)),
          ),
        ],
      ),
      ),
    );
  }
}

class _SecurityActivityFeed extends StatefulWidget {
  const _SecurityActivityFeed();

  @override
  State<_SecurityActivityFeed> createState() => _SecurityActivityFeedState();
}

class _SecurityActivityFeedState extends State<_SecurityActivityFeed> {
  bool _isLoading = true;
  bool _hasError = false;
  List<ActivityLogEntryEntity> _items = const [];
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetSecurityActivityUseCase>().call();
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (page) => setState(() {
        _isLoading = false;
        _items = page.items;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;
    final visibleItems = _expanded ? _items : _items.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(l10n.securityAccessRecentActivity,
                    style: TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w800, color: textColor)),
              ),
              if (_items.length > 5)
                TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(_expanded
                      ? l10n.securityAccessShowLess
                      : l10n.securityAccessShowAll),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.activityHistoryLoadError,
                      style: TextStyle(color: mutedColor, fontSize: 13)),
                  TextButton(
                      onPressed: _load, child: Text(l10n.activityHistoryRetry)),
                ],
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.activityHistoryEmpty,
                  style: TextStyle(color: mutedColor, fontSize: 13)),
            )
          else
            for (final item in visibleItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: ActivityTypeMeta.of(item.type)
                            .color
                            .withAlpha(30),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(ActivityTypeMeta.of(item.type).icon,
                          size: 14, color: ActivityTypeMeta.of(item.type).color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activityTypeLabel(l10n, item.type),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: textColor)),
                          if (item.userEmail != null)
                            Text(
                              item.createdAt != null
                                  ? '${item.userEmail} · ${DateFormat('d MMM yyyy, HH:mm').format(item.createdAt!.toLocal())}'
                                  : item.userEmail!,
                              style: TextStyle(fontSize: 12, color: mutedColor),
                            ),
                          Text(item.description,
                              style: TextStyle(fontSize: 12, color: mutedColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
