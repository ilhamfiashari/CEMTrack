import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/features/emission_insight/presentation/widgets/emission_insight_carousel.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/imports.dart';

class TrackingWidget extends StatefulWidget {
  final String status;
  final bool isReadyToTrack;
  final Function(String) onStatusChanged;
  final VoidCallback? onHistoryTap;

  const TrackingWidget({
    super.key,
    required this.status,
    this.isReadyToTrack = false,
    required this.onStatusChanged,
    this.onHistoryTap,
  });

  @override
  State<TrackingWidget> createState() => _TrackingWidgetState();
}

class _TrackingWidgetState extends State<TrackingWidget> {
  Future<void> _openVehicleBottomSheet() async {
    final bloc = sl<AddVehicleBloc>();
    final selectedVehicle = await showModalBottomSheet<VehicleEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: VehiclePickerBottomSheet(
            onVehicleSelected: (vehicle) {
              context.read<DashboardBloc>().add(
                DashboardEvent.setSelectedVehicle(vehicle: vehicle),
              );

              Navigator.of(sheetContext).pop(vehicle);
            },
          ),
        );
      },
    );

    if (!mounted || selectedVehicle == null) return;

    if (mounted) {
      widget.onStatusChanged('tracking');
    }
  }

  Future<void> _onPrimaryAction(AppLocalizations l10n) async {
    if (widget.status == 'tracking') {
      widget.onStatusChanged('stopping');
      return;
    }
    if (!widget.isReadyToTrack) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.measurementWaitGpsMessage,
        bgColor: colorWarning,
      );
      return;
    }
    await _openVehicleBottomSheet();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final tracking = widget.status == 'tracking';
    final saving = !tracking && widget.status != 'idle';
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final data = state.trackingEntity;
        final vehicle = state.selectedVehicle;
        String time(DateTime? value) => value == null
            ? '--:--'
            : DateFormat('d MMM yyyy, HH:mm').format(value);
        String gram(double? value) => '${(value ?? 0).toStringAsFixed(2)} g';

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                children: [
                  AppPanel(
                    padding: const EdgeInsets.all(16),
                    child: AppFigures(
                      large: true,
                      minCellWidth: 92,
                      items: [
                        (
                          label: l10n.adminMetricDistanceLabel,
                          value:
                              '${(data.distance ?? 0).toStringAsFixed(2)} km',
                          color: null,
                        ),
                        (
                          label: l10n.measurementDurationLabel,
                          value: data.duration ?? '00:00:00',
                          color: null,
                        ),
                        (
                          label: l10n.statisticsTabSpeed,
                          value:
                              '${(data.speed ?? 0).toStringAsFixed(1)} ${l10n.overviewSpeedUnit}',
                          color: null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppPanel(
                    padding: const EdgeInsets.all(16),
                    title: l10n.measurementCurrentEmissionTitle,
                    child: AppFigures(
                      large: true,
                      minCellWidth: 92,
                      items: [
                        (label: 'CO₂', value: gram(data.co2), color: p.co2),
                        (label: 'CH₄', value: gram(data.nmvoc), color: p.ch4),
                        (label: 'N₂O', value: gram(data.n2o), color: p.n2o),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: AppDetailList(
                      items: {
                        l10n.overviewStartLocation:
                            data.startLocationName ??
                            (tracking
                                ? l10n.measurementSearchingLocation
                                : l10n.overviewNotStarted),
                        l10n.overviewEndLocation:
                            data.endLocationName ?? l10n.overviewNotFinished,
                        l10n.measurementStartTime: time(data.startTime),
                        l10n.measurementEndTime: time(data.endTime),
                        if (tracking)
                          l10n.measurementTrafficLabel: _trafficLabel(
                            l10n,
                            data.trafficCondition,
                          ),
                        l10n.overviewGpsStatus: widget.isReadyToTrack
                            ? l10n.measurementGpsActive
                            : l10n.measurementSearchingGps,
                        l10n.measurementConnectedVehicle:
                            vehicle?.vehicleName ??
                            l10n.measurementSelectAtStart,
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  const EmissionInsightCarousel(),
                ],
              ),
            ),
            // Selalu terlihat, tidak ikut bergulir bersama rinciannya.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(top: BorderSide(color: p.line)),
              ),
              child: FilledButton(
                onPressed: saving ? null : () => _onPrimaryAction(l10n),
                style: tracking ? appDangerButtonStyle(p) : null,
                child: Text(
                  saving
                      ? l10n.measurementSavingDataPlain
                      : tracking
                      ? l10n.measurementStopMeasurement
                      : l10n.overviewStartMeasurement,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Nilai trafficCondition (dari DashboardBloc._computeTraffic) tetap
  /// Bahasa Indonesia sebagai identifier internal - cuma teks yang
  /// ditampilkan yang diterjemahkan lewat fungsi ini.
  String _trafficLabel(AppLocalizations l10n, String? condition) =>
      switch (condition) {
        'Macet Parah' => l10n.measurementTrafficHeavy,
        'Macet Sedang' => l10n.measurementTrafficMedium,
        'Macet Rendah' => l10n.measurementTrafficLow,
        _ => l10n.measurementTrafficNone,
      };
}
