import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_user_response_model.dart';
import '../../bloc/home_admin_bloc.dart';
import 'admin_list_panel.dart';
import 'login_logs_dialog.dart';
import '../admin_trips_detail.dart';
import '../../../domain/usecases/get_user_trips_usecase.dart';

class UserListItemWidget extends StatefulWidget {
  final UserData user;
  final Function() onStatusChanged;

  /// Disusun sebagai kolom tabel, bukan ditumpuk.
  final bool wide;

  /// Hanya viewer superadmin yang boleh melihat & memakai kontrol
  /// promosi/demosi role (jadikan admin / kembalikan jadi user).
  final bool isSuperAdminViewer;

  const UserListItemWidget({
    super.key,
    required this.user,
    required this.onStatusChanged,
    required this.wide,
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
    final stats = user.stats;
    return AdminListRow(
      wide: widget.wide,
      photo: user.photo,
      title: user.name,
      tag: switch (user.role) {
        'admin' => l10n.adminRoleAdmin,
        'superadmin' => l10n.adminRoleSuperadmin,
        _ => null,
      },
      details: [user.email],
      metrics: [
        (l10n.adminMetricCo2, stats.co2Kg.toStringAsFixed(1)),
        (l10n.adminMetricCh4, stats.ch4Kg.toStringAsFixed(1)),
        (l10n.adminMetricN2o, stats.n2oKg.toStringAsFixed(1)),
        (l10n.adminMetricDistanceKm, stats.distanceKm.toStringAsFixed(1)),
        (l10n.adminMetricEcoScore, '${stats.ecoScorePct.toStringAsFixed(1)}%'),
        (l10n.adminMetricVehicleCount, '${stats.vehicleCount}'),
        (l10n.adminMetricTripCount, '${stats.tripCount}'),
      ],
      isActive: user.isActive,
      onStatusChanged: (value) {
        onStatusChanged();
        context.read<HomeAdminBloc>().add(
          HomeAdminEvent.changeStatus(id: user.id, isActive: value),
        );
      },
      expanded: _expanded,
      onToggle: _canExpand
          ? () => setState(() => _expanded = !_expanded)
          : null,
      detailBuilder: (_) => AdminTripsDetail(
        co2Kg: stats.co2Kg,
        ch4Kg: stats.ch4Kg,
        n2oKg: stats.n2oKg,
        loadTrips: () => sl<GetUserTripsUseCase>().call(id: user.id),
        routeTitle: l10n.adminUserRouteDetailTitle,
        searchHint: l10n.adminSearchRouteOrVehicleHint,
        showVehicle: true,
      ),
      actions: [
        AdminRowAction(
          icon: Icons.history_rounded,
          label: l10n.adminLoginHistory,
          onSelected: () => _showLoginLogs(context),
        ),
        if (isSuperAdminViewer)
          AdminRowAction(
            icon: _isAdmin
                ? Icons.person_remove_outlined
                : Icons.admin_panel_settings_outlined,
            label: _isAdmin ? l10n.adminMakeUser : l10n.adminMakeAdmin,
            onSelected: () => _showRoleChangeDialog(context),
          ),
        AdminRowAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.activityTypeUserDelete,
          danger: true,
          onSelected: () => _showConfirmationDialog(context: context),
        ),
      ],
    );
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
        },
      ),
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
        title: l10n.activityTypeUserDelete,
        confirmLabel: l10n.vehiclesDeleteButton,
        danger: true,
        onConfirm: () {
          context.pop();

          context.read<HomeAdminBloc>().add(
            HomeAdminEvent.deleteUser(id: user.id),
          );
        },
      ),
    );
  }

  void _showLoginLogs(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => LoginLogsDialog(userId: user.id, userName: user.name),
    );
  }
}
