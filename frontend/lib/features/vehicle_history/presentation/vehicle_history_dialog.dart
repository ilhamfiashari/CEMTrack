import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';

import '../../../imports.dart';
import '../../add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import '../domain/entities/vehicle_history_summary_entity.dart';
import 'bloc/vehicle_history_bloc.dart';
import 'bloc/vehicle_history_event.dart';
import 'bloc/vehicle_history_state.dart';
import 'bloc/vehicle_trip_history_bloc.dart';
import 'bloc/vehicle_trip_history_event.dart';
import 'widgets/trend_chart_filter_section.dart';
import 'widgets/trip_history_table_section.dart';

/// Popup "Emisi Per Kendaraan", dari tombol "Riwayat" di Kendaraan Saya.
class VehicleHistoryDialog {
  static Future<void> show(BuildContext context, {required int vehicleId}) =>
      showDialog<void>(
        context: context,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<VehicleHistoryBloc>(create: (_) => sl()),
            BlocProvider<VehicleTripHistoryBloc>(create: (_) => sl()),
          ],
          child: _VehicleHistoryDialogBody(vehicleId: '$vehicleId'),
        ),
      );
}

class _VehicleHistoryDialogBody extends StatefulWidget {
  const _VehicleHistoryDialogBody({required this.vehicleId});

  final String vehicleId;

  @override
  State<_VehicleHistoryDialogBody> createState() =>
      _VehicleHistoryDialogBodyState();
}

class _VehicleHistoryDialogBodyState extends State<_VehicleHistoryDialogBody> {
  late String _vehicleId = widget.vehicleId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<VehicleHistoryBloc>().add(
    VehicleHistoryEvent.getVehicleHistory(vehicleId: _vehicleId),
  );

  /// Memuat ulang dengan periode dan rentang yang sedang dipilih.
  void _applyFilter() => context.read<VehicleHistoryBloc>().add(
    VehicleHistoryEvent.filterPeriod(vehicleId: _vehicleId),
  );

  void _pickVehicle() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => BlocProvider(
      create: (_) => AddVehicleBloc(),
      child: VehiclePickerBottomSheet(
        showInactiveVehicles: true,
        onVehicleSelected: (vehicle) {
          Navigator.of(sheetContext).pop();
          setState(() => _vehicleId = '${vehicle.id}');
          _applyFilter();
          context.read<VehicleTripHistoryBloc>().add(
            VehicleTripHistoryEvent.clearFilters(vehicleId: _vehicleId),
          );
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppDialog(
      title: l10n.vehicleHistoryDialogTitle,
      maxWidth: 760,
      child: BlocConsumer<VehicleHistoryBloc, VehicleHistoryState>(
        listener: (context, state) {
          // Tanpa data sama sekali, pesannya sudah menggantikan isi popup.
          if (state.errorMessage != null && state.summaryData.vehicle.id != 0) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        builder: (context, state) {
          final data = state.summaryData;
          final loaded = data.vehicle.id != 0;
          return AppListBody(
            isLoading: !loaded && state.errorMessage == null,
            hasError: !loaded,
            isEmpty: false,
            onRetry: _load,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _VehicleRow(vehicle: data.vehicle, onChange: _pickVehicle),
                const SizedBox(height: 22),
                Text(
                  l10n.vehicleDailyAverageTitle,
                  style: appPanelTitleStyle(AppPalette.of(context)),
                ),
                const SizedBox(height: 10),
                _DailyAverage(emissions: data.summary.emissions),
                const SizedBox(height: 28),
                TrendChartFilterSection(
                  trendChart: data.trendChart,
                  isLoading: state.isLoading,
                  onFilterChanged: _applyFilter,
                ),
                const SizedBox(height: 28),
                TripHistoryTableSection(
                  key: ValueKey(_vehicleId),
                  vehicleId: _vehicleId,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VehicleRow extends StatelessWidget {
  const _VehicleRow({required this.vehicle, required this.onChange});

  final VehicleSummaryDataEntity vehicle;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final isActive = vehicle.status == 'aktif';
    return Row(
      children: [
        AppThumbnail(
          imageUrl: vehicle.photo,
          name: vehicle.name,
          size: 52,
          radius: AppPalette.controlRadius,
          icon: Icons.directions_car_outlined,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vehicle.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appPanelTitleStyle(p),
              ),
              Text(
                [
                  vehicle.plateNumber,
                  switch (vehicle.fuelType) {
                    'Bensin' => l10n.adminFuelGasoline,
                    'Solar' => l10n.vehicleFuelSolarLabel,
                    final other => other,
                  },
                  '${vehicle.year}',
                  '${vehicle.engineCapacity} cc',
                ].join(' · '),
                style: TextStyle(color: p.inkSoft, fontSize: 13.5),
              ),
              const SizedBox(height: 3),
              AppStatus(
                label: isActive
                    ? l10n.adminStatusActive
                    : l10n.adminStatusInactive,
                color: isActive ? p.accent : p.inkFaint,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: onChange,
          child: Text(l10n.vehicleChangeButton),
        ),
      ],
    );
  }
}

class _DailyAverage extends StatelessWidget {
  const _DailyAverage({required this.emissions});

  final EmissionSummaryEntity emissions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final co2 = emissions.co2.value;
    final ch4 = emissions.ch4.value;
    final n2o = emissions.n2o.value;
    String perDay(double grams) => '${formatMass(grams)}/${l10n.perDaySuffix}';
    return AppFigures(
      minCellWidth: 150,
      items: [
        (
          label: l10n.vehicleHistoryTotalEmission,
          value: perDay(co2 + ch4 + n2o),
          color: null,
        ),
        (label: 'CO₂', value: perDay(co2), color: p.co2),
        (label: 'CH₄', value: perDay(ch4), color: p.ch4),
        (label: 'N₂O', value: perDay(n2o), color: p.n2o),
      ],
    );
  }
}
