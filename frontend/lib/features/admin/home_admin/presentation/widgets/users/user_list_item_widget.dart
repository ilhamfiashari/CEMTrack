// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_user_response_model.dart';
import '../../bloc/home_admin_bloc.dart';
import 'login_logs_bottom_sheet.dart';
import 'user_colors.dart';
import 'user_emission_detail_widget.dart';

class UserListItemWidget extends StatefulWidget {
  final UserData user;
  final Function() onStatusChanged;

  /// Hanya viewer superadmin yang boleh melihat & memakai kontrol
  /// promosi/demosi role (jadikan admin / kembalikan jadi user).
  final bool isSuperAdminViewer;

  const UserListItemWidget({
    super.key,
    required this.user,
    required this.onStatusChanged,
    this.isSuperAdminViewer = false,
  });

  @override
  State<UserListItemWidget> createState() => _UserListItemWidgetState();
}

class _UserListItemWidgetState extends State<UserListItemWidget> {
  // Baris SELALU mulai tertutup - detail emisi cuma tampil kalau ikon mata
  // ditekan langsung, bukan otomatis terbuka begitu halaman dibuka.
  bool _expanded = false;

  UserData get user => widget.user;
  Function() get onStatusChanged => widget.onStatusChanged;
  bool get isSuperAdminViewer => widget.isSuperAdminViewer;

  bool get _isAdmin => user.role == 'admin';

  /// Detail emisi (riwayat perjalanan, distribusi gas, dst.) cuma masuk
  /// akal untuk akun "user" biasa - admin/superadmin tidak melakukan
  /// pengukuran emisi lewat aplikasi, jadi baris mereka tidak bisa
  /// di-expand sama sekali.
  bool get _canExpand => user.role == 'user';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UserColors.border),
      ),
      child: Column(
        children: [
          // Baris tabel: Foto+Nama+Email | Role | Status | Aksi
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(99),
                child: WidgetNetworkImage(
                  width: 48,
                  height: 48,
                  imageUrl: user.photo,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: _canExpand
                      ? () => setState(() => _expanded = !_expanded)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // maxLines 2 (bukan 1) - nama panjang sebelumnya
                          // langsung terpotong "..." walau baris sebenarnya
                          // masih cukup ruang untuk turun ke baris kedua.
                          // Ellipsis dipertahankan sebagai jaring pengaman
                          // untuk nama yang benar-benar ekstrem panjangnya.
                          Expanded(
                            child: Text(
                              user.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          if (_canExpand) ...[
                            const SizedBox(width: 6),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 18,
                              color: UserColors.textSecondary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: TextStyle(
                            color: UserColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      _buildRoleBadge(l10n),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatusDropdown(context, l10n),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Mata = lihat (buka/tutup detail emisi 2 kolom di
                      // bawah baris ini) - sebelumnya membuka riwayat login,
                      // sekarang riwayat login dipindah ke menu "Pengaturan
                      // Admin" (ikon gerigi) supaya "mata" konsisten
                      // artinya "lihat detail" di semua menu (User &
                      // Kendaraan).
                      InkWell(
                        onTap: _canExpand
                            ? () => setState(() => _expanded = !_expanded)
                            : null,
                        child: Icon(Icons.visibility_outlined,
                            color: _canExpand
                                ? UserColors.bluePrimary
                                : UserColors.textSecondary.withOpacity(0.4),
                            size: 20),
                      ),
                      const SizedBox(width: 14),
                      InkWell(
                        onTap: () => _showAdminSettingsMenu(context),
                        child: const Icon(Icons.settings_outlined,
                            color: UserColors.bluePrimary, size: 20),
                      ),
                      const SizedBox(width: 14),
                      InkWell(
                        onTap: () => _showConfirmationDialog(context: context),
                        child: const Icon(Icons.delete_outline,
                            color: UserColors.inactiveRed, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: UserColors.border),
          const SizedBox(height: 16),

          // Row Bawah (Metrik) dari user.stats, discroll horizontal agar rapi
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildMetricItem(user.stats.co2Kg.toStringAsFixed(1),
                    l10n.adminMetricCo2, UserColors.co2Green),
                _divider(),
                _buildMetricItem(user.stats.ch4Kg.toStringAsFixed(1),
                    l10n.adminMetricCh4, UserColors.ch4Blue),
                _divider(),
                _buildMetricItem(user.stats.n2oKg.toStringAsFixed(1),
                    l10n.adminMetricN2o, UserColors.n2oPurple),
                _divider(),
                _buildMetricItem(user.stats.distanceKm.toStringAsFixed(1),
                    l10n.adminMetricDistanceKm, UserColors.distanceOrange),
                _divider(),
                _buildMetricItem(
                    '${user.stats.ecoScorePct.toStringAsFixed(1)}%',
                    l10n.adminMetricEcoScore,
                    UserColors.ecoScoreBlue),
                _divider(),
                _buildMetricItem(user.stats.vehicleCount.toString(),
                    l10n.adminMetricVehicleCount, UserColors.textPrimary,
                    isCount: true),
                _divider(),
                _buildMetricItem(user.stats.tripCount.toString(),
                    l10n.adminMetricTripCount, UserColors.textPrimary,
                    isCount: true),
              ],
            ),
          ),
          if (_canExpand && _expanded) UserEmissionDetailWidget(user: user),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(AppLocalizations l10n) {
    final Color color = switch (user.role) {
      'admin' => UserColors.adminPurple,
      'superadmin' => UserColors.superadminGold,
      _ => UserColors.textSecondary,
    };
    final String label = switch (user.role) {
      'admin' => l10n.adminRoleAdmin,
      'superadmin' => l10n.adminRoleSuperadmin,
      _ => l10n.adminRoleUser,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  // Widget Status Dropdown (Popup Menu)
  Widget _buildStatusDropdown(BuildContext context, AppLocalizations l10n) {
    Color bgColor = user.isActive
        ? UserColors.activeGreen.withOpacity(0.1)
        : UserColors.inactiveRed.withOpacity(0.1);
    Color textColor =
        user.isActive ? UserColors.activeGreen : UserColors.inactiveRed;
    String text =
        user.isActive ? l10n.adminStatusActive : l10n.adminStatusInactive;

    return PopupMenuButton<bool>(
      initialValue: user.isActive,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: TextStyle(
                  color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, color: textColor, size: 14),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.adminStatusActive,
                  style: const TextStyle(
                      color: UserColors.activeGreen,
                      fontWeight: FontWeight.bold)),
              if (user.isActive)
                const Icon(Icons.check,
                    color: UserColors.activeGreen, size: 18),
            ],
          ),
        ),
        PopupMenuItem(
          value: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.adminStatusInactive,
                  style: const TextStyle(
                      color: UserColors.inactiveRed,
                      fontWeight: FontWeight.bold)),
              if (!user.isActive)
                const Icon(Icons.check,
                    color: UserColors.inactiveRed, size: 18),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        onStatusChanged();
        context.read<HomeAdminBloc>().add(
              HomeAdminEvent.changeStatus(id: user.id, isActive: value),
            );
      },
    );
  }

  Container _divider() {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: UserColors.border,
    );
  }

  // Widget untuk kolom Metrik
  Widget _buildMetricItem(String value, String label, Color valueColor,
      {bool isCount = false}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.bold,
            fontSize: isCount ? 15 : 17,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: UserColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Menu "Pengaturan Admin" (ikon gerigi) - menggabungkan aksi yang
  /// sebelumnya tersebar di ikon terpisah: lihat riwayat login (dulu di
  /// ikon mata) untuk semua viewer, dan promosi/demosi role khusus
  /// superadmin.
  void _showAdminSettingsMenu(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(Offset.zero, ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    final l10n = AppLocalizations.of(context)!;
    final selected = await showMenu<String>(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      items: [
        PopupMenuItem(
          value: 'login_logs',
          child: Row(
            children: [
              const Icon(Icons.history_rounded,
                  size: 18, color: UserColors.bluePrimary),
              const SizedBox(width: 10),
              Text(l10n.adminLoginHistory),
            ],
          ),
        ),
        if (isSuperAdminViewer)
          PopupMenuItem(
            value: 'toggle_role',
            child: Row(
              children: [
                Icon(
                  _isAdmin
                      ? Icons.person_remove_outlined
                      : Icons.admin_panel_settings_outlined,
                  size: 18,
                  color: UserColors.bluePrimary,
                ),
                const SizedBox(width: 10),
                Text(_isAdmin ? l10n.adminMakeUser : l10n.adminMakeAdmin),
              ],
            ),
          ),
      ],
    );

    if (!context.mounted || selected == null) return;
    switch (selected) {
      case 'login_logs':
        _showLoginLogsSheet(context);
      case 'toggle_role':
        _showRoleChangeDialog(context);
    }
  }

  void _showRoleChangeDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final newRole = _isAdmin ? 'user' : 'admin';
    final content = _isAdmin
        ? l10n.adminConfirmDemoteToUser(user.name)
        : l10n.adminConfirmPromoteToAdmin(user.name);

    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content: content,
          onConfirm: () {
            context.pop();

            context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.changeUserRole(id: user.id, role: newRole),
                );
          }),
    );
  }

  void _showConfirmationDialog({required BuildContext context}) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content: _isAdmin
              ? l10n.adminConfirmDeleteAdmin
              : l10n.adminConfirmDeleteUser,
          onConfirm: () {
            context.pop();

            context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.deleteUser(id: user.id),
                );
          }),
    );
  }

  void _showLoginLogsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LoginLogsBottomSheet(
        userId: user.id,
        userName: user.name,
      ),
    );
  }
}
