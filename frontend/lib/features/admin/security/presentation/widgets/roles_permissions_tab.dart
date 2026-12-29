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
    final p = AppPalette.of(context);
    Widget mark(bool allowed) => Center(
      child: allowed
          ? Icon(AppIcons.check, size: 18, color: p.accent)
          : Container(width: 10, height: 1.5, color: p.lineStrong),
    );
    Widget head(String label) => Expanded(
      child: FittedBox(
        // Nama peran tidak pernah terpenggal di layar HP.
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(color: p.inkFaint, fontSize: 12.5),
        ),
      ),
    );

    return AppPanel(
      icon: AppDuotone.key,
      title: l10n.securityAccessRolesTitle,
      subtitle: l10n.securityAccessRolesSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Spacer(flex: 2),
              head(l10n.adminRoleUser),
              head(l10n.adminRoleAdmin),
              head(l10n.adminRoleSuperadmin),
            ],
          ),
          const SizedBox(height: 9),
          for (final cap in _capabilities) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cap.title(l10n),
                          style: TextStyle(color: p.ink, fontSize: 13.5),
                        ),
                        if (cap.caption != null)
                          Text(
                            cap.caption!(l10n),
                            style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                          ),
                      ],
                    ),
                  ),
                  Expanded(child: mark(cap.user)),
                  Expanded(child: mark(cap.admin)),
                  Expanded(child: mark(cap.superadmin)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
