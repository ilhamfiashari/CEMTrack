import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'vehicle_list_item.dart';

/// Membuka daftar kendaraan aktif; null bila ditutup tanpa memilih.
Future<VehicleEntity?> showVehiclePicker(BuildContext context) {
  final bloc = sl<AddVehicleBloc>();
  return showModalBottomSheet<VehicleEntity>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => BlocProvider.value(
      value: bloc,
      child: VehiclePickerBottomSheet(
        onVehicleSelected: (vehicle) => Navigator.of(sheetContext).pop(vehicle),
      ),
    ),
  );
}

class VehiclePickerBottomSheet extends StatefulWidget {
  const VehiclePickerBottomSheet({
    super.key,
    required this.onVehicleSelected,
    this.showInactiveVehicles = false,
  });

  final ValueChanged<VehicleEntity> onVehicleSelected;

  /// Kendaraan nonaktif boleh dilihat riwayatnya, tetapi tidak dipakai untuk
  /// pengukuran baru.
  final bool showInactiveVehicles;

  @override
  State<VehiclePickerBottomSheet> createState() =>
      _VehiclePickerBottomSheetState();
}

class _VehiclePickerBottomSheetState extends State<VehiclePickerBottomSheet> {
  VehicleEntity? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<AddVehicleBloc>().add(const AddVehicleEvent.fetchVehicles());

  Future<void> _addVehicle() async {
    final added = await context.push<Object?>(Routes.addVehicle);
    if (added == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final selected = _selected;
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppPalette.panelRadius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: SafeArea(
          top: false,
          child: BlocBuilder<AddVehicleBloc, AddVehicleState>(
            builder: (context, state) {
              final vehicles = [
                for (final vehicle in state.vehicles)
                  if (widget.showInactiveVehicles || vehicle.status == 'aktif')
                    vehicle,
              ];
              return AppDialogFrame(
                title: l10n.vehiclePickerTitle,
                subtitle: widget.showInactiveVehicles
                    ? null
                    : l10n.vehiclePickerSubtitle,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                actions: [
                  OutlinedButton(
                    onPressed: _addVehicle,
                    child: Text(l10n.profileAddVehicle),
                  ),
                  FilledButton(
                    onPressed: selected == null
                        ? null
                        : () => widget.onVehicleSelected(selected),
                    child: Text(l10n.vehiclePickerTitle),
                  ),
                ],
                child: AppListBody(
                  isLoading: state.isLoading,
                  hasError: state.errorMessage != null,
                  isEmpty: vehicles.isEmpty,
                  emptyText: widget.showInactiveVehicles
                      ? l10n.vehiclePickerEmpty
                      : l10n.vehiclePickerEmptyActive,
                  onRetry: _load,
                  child: Column(
                    children: [
                      for (final (i, vehicle) in vehicles.indexed) ...[
                        if (i > 0) const Divider(indent: 12, endIndent: 12),
                        VehicleListItem(
                          vehicle: vehicle,
                          selected: vehicle.id == selected?.id,
                          onTap: () => setState(() => _selected = vehicle),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
