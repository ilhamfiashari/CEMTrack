import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';

import '../../../../../../imports.dart';
import '../../../../../../shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../../../../edit_vehicle/presentation/widgets/admin_edit_vehicle_dialog.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_event.dart';
import '../users/admin_list_panel.dart';
import '../admin_trips_detail.dart';
import '../../../domain/usecases/get_vehicle_trips_usecase.dart';

class VehicleListItemWidget extends StatefulWidget {
  final VehicleData vehicle;
  final Function(bool, int) onStatusChanged;
  final Function() onImageUpdated;

  /// Disusun sebagai kolom tabel, bukan ditumpuk.
  final bool wide;

  const VehicleListItemWidget({
    super.key,
    required this.vehicle,
    required this.onStatusChanged,
    required this.onImageUpdated,
    required this.wide,
  });

  @override
  State<VehicleListItemWidget> createState() => _VehicleListItemWidgetState();
}

class _VehicleListItemWidgetState extends State<VehicleListItemWidget> {
  // Baris SELALU mulai tertutup - lihat penjelasan yang sama di
  // UserListItemWidget.
  bool _expanded = false;

  VehicleData get vehicle => widget.vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final metrics = vehicle.metrics;
    return AdminListRow(
      wide: widget.wide,
      photo: vehicle.photo,
      placeholderIcon: Icons.directions_car_filled_rounded,
      title: vehicle.plateNumber,
      details: [
        vehicle.vehicleName,
        '${l10n.adminOwnerLabel}${vehicle.ownerName}',
      ],
      metrics: [
        (l10n.adminMetricCo2, metrics.co2Kg.toStringAsFixed(1)),
        (l10n.adminMetricCh4, metrics.ch4Kg.toStringAsFixed(1)),
        (l10n.adminMetricN2o, metrics.n2oKg.toStringAsFixed(2)),
        (l10n.adminMetricDistanceKm, metrics.distanceKm.toStringAsFixed(1)),
        (l10n.adminFuelTypeLabel, _fuelTypeLabel(l10n, vehicle.fuelType)),
        (l10n.adminMetricTripCount, '${metrics.tripCount}'),
      ],
      isActive: vehicle.status == 'aktif',
      onStatusChanged: (value) => widget.onStatusChanged(value, vehicle.id),
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      detailBuilder: (_) => AdminTripsDetail(
        co2Kg: metrics.co2Kg,
        ch4Kg: metrics.ch4Kg,
        n2oKg: metrics.n2oKg,
        loadTrips: () => sl<GetVehicleTripsUseCase>().call(id: vehicle.id),
        routeTitle: l10n.adminVehicleRouteDetailTitle,
        searchHint: l10n.adminSearchRouteHint,
      ),
      actions: [
        AdminRowAction(
          icon: Icons.edit_outlined,
          label: l10n.activityTypeVehicleUpdate,
          onSelected: () async {
            final saved = await AdminEditVehicleDialog.show(
              context,
              vehicleId: vehicle.id,
            );
            if (saved == true) widget.onImageUpdated();
          },
        ),
        AdminRowAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.activityTypeVehicleDelete,
          danger: true,
          onSelected: () => _showConfirmationDialog(context: context),
        ),
      ],
    );
  }

  String _fuelTypeLabel(AppLocalizations l10n, String value) => switch (value) {
    'Bensin' => l10n.adminFuelGasoline,
    'Solar' => l10n.adminFuelDiesel,
    _ => value,
  };

  _showConfirmationDialog({required BuildContext context}) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
        content: l10n.adminConfirmDeleteVehicle,
        confirmLabel: l10n.vehiclesDeleteButton,
        danger: true,
        onConfirm: () {
          context.pop();

          context.read<HomeAdminBloc>().add(
            HomeAdminEvent.deleteVehicle(id: vehicle.id),
          );
        },
      ),
    );
  }
}
