import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

class _Capability {
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations)? caption;
  final bool user;
  final bool admin;
  final bool superadmin;

  const _Capability({
    required this.title,
    this.caption,
    required this.user,
    required this.admin,
    required this.superadmin,
  });
}

/// Tab "Peran & Hak Akses" - RINGKASAN BACA SAJA dari aturan middleware/
/// visibilitas peran yang SUNGGUHAN sudah ada di backend (AdminMiddleware,
/// SuperAdminMiddleware, aturan $visibleRoles di
/// AdminController/AdminSecurityController) - BUKAN sistem izin granular
/// yang bisa diedit. Membangun RBAC dinamis sungguhan (tabel permission +
/// menulis ulang pengecekan otorisasi di setiap endpoint) adalah proyek
/// terpisah yang jauh lebih besar - lihat subtitle di bawah, pengguna
/// diberi tahu secara jujur soal batasan ini alih-alih diam-diam
/// menampilkan toggle yang tidak benar-benar berpengaruh ke mana pun.
class RolesPermissionsTab extends StatelessWidget {
  const RolesPermissionsTab({super.key});

  static final List<_Capability> _capabilities = [
    _Capability(
      title: (l) => l.securityAccessCapDashboard,
      user: false,
      admin: true,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapManageUsers,
      caption: (l) => l.securityAccessCapManageUsersCaption,
      user: false,
      admin: true,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapManageVehicles,
      user: false,
      admin: true,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapRevokeSessions,
      caption: (l) => l.securityAccessCapManageUsersCaption,
      user: false,
      admin: true,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapViewPolicy,
      user: false,
      admin: true,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapEditPolicy,
      user: false,
      admin: false,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapChangeRole,
      user: false,
      admin: false,
      superadmin: true,
    ),
    _Capability(
      title: (l) => l.securityAccessCapSeeAdmins,
      user: false,
      admin: false,
      superadmin: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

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
          Text(l10n.securityAccessRolesTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.securityAccessRolesSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(flex: 3, child: SizedBox.shrink()),
              Expanded(
                  child: _ColumnHeader(l10n.adminRoleUser, kSecondaryColor)),
              Expanded(child: _ColumnHeader(l10n.adminRoleAdmin, colorInfo)),
              Expanded(
                  child: _ColumnHeader(l10n.adminRoleSuperadmin, colorWarning)),
            ],
          ),
          const Divider(height: 24),
          for (final cap in _capabilities)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cap.title(l10n),
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textColor)),
                        if (cap.caption != null)
                          Text(cap.caption!(l10n),
                              style:
                                  TextStyle(fontSize: 11.5, color: mutedColor)),
                      ],
                    ),
                  ),
                  Expanded(child: Center(child: _CapabilityMark(cap.user))),
                  Expanded(child: Center(child: _CapabilityMark(cap.admin))),
                  Expanded(
                      child: Center(child: _CapabilityMark(cap.superadmin))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  final String label;
  final Color color;

  const _ColumnHeader(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _CapabilityMark extends StatelessWidget {
  final bool allowed;

  const _CapabilityMark(this.allowed);

  @override
  Widget build(BuildContext context) {
    return Icon(
      allowed ? Icons.check_circle : Icons.remove_circle_outline,
      size: 18,
      color: allowed ? colorSuccess : DashboardColors.border,
    );
  }
}
