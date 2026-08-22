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
                          Expanded(
                            child: Text(
                              user.name,
                              maxLines: 1,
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
                      _buildRoleBadge(),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatusDropdown(context),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _showLoginLogsSheet(context),
                        child: const Icon(Icons.visibility_outlined,
                            color: UserColors.bluePrimary, size: 20),
                      ),
                      const SizedBox(width: 14),
                      if (isSuperAdminViewer) ...[
                        InkWell(
                          onTap: () => _showRoleChangeDialog(context),
                          child: Icon(
                            _isAdmin
                                ? Icons.person_remove_outlined
                                : Icons.admin_panel_settings_outlined,
                            color: UserColors.bluePrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],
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
          const SizedBox(height: 20),

          // Row Bawah (Metrik) dari user.stats, discroll horizontal agar rapi
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildMetricItem(user.stats.co2Kg.toStringAsFixed(1), 'CO₂ (g)',
                    UserColors.co2Green),
                _divider(),
                _buildMetricItem(user.stats.ch4Kg.toStringAsFixed(1), 'CH₄ (g)',
                    UserColors.ch4Blue),
                _divider(),
                _buildMetricItem(user.stats.n2oKg.toStringAsFixed(1), 'N₂O (g)',
                    UserColors.n2oPurple),
                _divider(),
                _buildMetricItem(user.stats.distanceKm.toStringAsFixed(1),
                    'Jarak (Km)', UserColors.distanceOrange),
                _divider(),
                _buildMetricItem(
                    '${user.stats.ecoScorePct.toStringAsFixed(1)}%',
                    'Eco Score',
                    UserColors.ecoScoreBlue),
                _divider(),
                _buildMetricItem(user.stats.vehicleCount.toString(),
                    'Kendaraan', UserColors.textPrimary,
                    isCount: true),
                _divider(),
                _buildMetricItem(user.stats.tripCount.toString(), 'Perjalanan',
                    UserColors.textPrimary,
                    isCount: true),
              ],
            ),
          ),
          if (_canExpand && _expanded) UserEmissionDetailWidget(user: user),
        ],
      ),
    );
  }

  Widget _buildRoleBadge() {
    final Color color = switch (user.role) {
      'admin' => UserColors.adminPurple,
      'superadmin' => UserColors.superadminGold,
      _ => UserColors.textSecondary,
    };
    final String label = switch (user.role) {
      'admin' => 'Admin',
      'superadmin' => 'Superadmin',
      _ => 'User',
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
  Widget _buildStatusDropdown(BuildContext context) {
    Color bgColor = user.isActive
        ? UserColors.activeGreen.withOpacity(0.1)
        : UserColors.inactiveRed.withOpacity(0.1);
    Color textColor =
        user.isActive ? UserColors.activeGreen : UserColors.inactiveRed;
    String text = user.isActive ? 'Aktif' : 'Nonaktif';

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
              const Text('Aktif',
                  style: TextStyle(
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
              const Text('Nonaktif',
                  style: TextStyle(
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
            fontSize: isCount ? 12 : 13,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: UserColors.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showRoleChangeDialog(BuildContext context) {
    final newRole = _isAdmin ? 'user' : 'admin';
    final content = _isAdmin
        ? 'Jadikan "${user.name}" kembali menjadi user biasa?'
        : 'Jadikan "${user.name}" sebagai admin?';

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
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content:
              'Anda yakin ingin menghapus ${_isAdmin ? "admin" : "user"} ini?',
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
