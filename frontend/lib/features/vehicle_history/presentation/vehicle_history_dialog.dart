import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/widgets/emission_aggregate_cards.dart';

import '../../../imports.dart';

import '../../add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'bloc/vehicle_history_bloc.dart';
import 'bloc/vehicle_history_event.dart';
import 'bloc/vehicle_history_state.dart';
import 'bloc/vehicle_trip_history_bloc.dart';
import 'bloc/vehicle_trip_history_event.dart';
import 'widgets/emission_detail_section.dart';
import 'widgets/trend_chart_filter_section.dart';
import 'widgets/trip_history_table_section.dart';
import 'widgets/vehicle_header_section.dart';

/// Popup "Emisi Per Kendaraan" - dibuka dari tombol "Riwayat" di kartu
/// kendaraan pada My Vehicles, MENGGANTIKAN [VehicleHistorySummaryScreen]
/// versi halaman penuh sebelumnya (yang headernya sendiri, tanpa lonceng
/// notifikasi seperti tab lain, bikin lonceng "hilang" saat halaman itu
/// dibuka). Sebagai popup, halaman di baliknya (yang sudah punya
/// AppHeaderBar+lonceng) tetap terlihat.
class VehicleHistoryDialog {
  static Future<void> show(BuildContext context, {required int vehicleId}) {
    return showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<AddVehicleBloc>(create: (context) => sl()),
          BlocProvider<VehicleHistoryBloc>(create: (context) => sl()),
          BlocProvider<VehicleTripHistoryBloc>(create: (context) => sl()),
        ],
        child: _VehicleHistoryDialogBody(vehicleId: vehicleId.toString()),
      ),
    );
  }
}

class _VehicleHistoryDialogBody extends StatefulWidget {
  final String vehicleId;

  const _VehicleHistoryDialogBody({required this.vehicleId});

  @override
  State<_VehicleHistoryDialogBody> createState() =>
      _VehicleHistoryDialogBodyState();
}

class _VehicleHistoryDialogBodyState extends State<_VehicleHistoryDialogBody> {
  late String vehicleId;

  @override
  void initState() {
    super.initState();

    vehicleId = widget.vehicleId;
    context.read<VehicleHistoryBloc>().add(
          VehicleHistoryEvent.getVehicleHistory(
            vehicleId: vehicleId,
            period: 'weekly',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;

    return Dialog(
      backgroundColor: isDark ? colorBlackSolid : const Color(0xFFF5F7FB),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BlocConsumer<VehicleHistoryBloc, VehicleHistoryState>(
            listener: (context, state) {
              if (state.errorMessage != null) {
                CommonUtils.showSnackbar(
                  context: context,
                  content: state.errorMessage!,
                  bgColor: colorDanger,
                );
              }
            },
            builder: (context, state) {
              final data = state.summaryData;

              if (state.isLoading && data.vehicle.id == 0) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<VehicleHistoryBloc>().add(
                        VehicleHistoryEvent.getVehicleHistory(
                          vehicleId: vehicleId,
                        ),
                      );
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 128,
                            color: const Color(0xFF0A369D),
                            padding: const EdgeInsets.all(24),
                            child: Stack(
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      l10n.vehicleHistoryDialogTitle,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.vehicleHistoryDialogSubtitle,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.topRight,
                                  child: InkWell(
                                    onTap: () => Navigator.of(context).pop(),
                                    child: const Icon(Icons.close,
                                        color: Colors.white, size: 20),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 8, top: 80, right: 8),
                            child: VehicleHeaderSection(
                              vehicle: data.vehicle,
                              onPressedChange: () {
                                _showVehicleBottomSheet();
                              },
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsetsGeometry.all(8),
                        child: Column(
                          children: [
                            EmissionAggregateCards(
                              emissions: state.summaryData.summary.emissions,
                            ),
                            const SizedBox(height: 16),
                            TrendChartFilterSection(
                              trendChart: data.trendChart,
                              onFilterChanged: () {
                                context.read<VehicleHistoryBloc>().add(
                                      VehicleHistoryEvent.filterPeriod(
                                        vehicleId: vehicleId,
                                      ),
                                    );
                              },
                            ),
                            const SizedBox(height: 16),
                            EmissionDetailSection(
                              emissions: data.summary.emissions,
                            ),
                            const SizedBox(height: 16),
                            TripHistoryTableSection(
                              key: ValueKey(vehicleId),
                              vehicleId: vehicleId,
                            ),
                            const SizedBox(height: 24),
                            if (state.errorMessage != null)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? colorDanger.withAlpha(35)
                                      : Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(
                                    12,
                                  ),
                                ),
                                child: Text(
                                  state.errorMessage!,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.red.shade200
                                        : Colors.red.shade700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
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

  Future<void> _showVehicleBottomSheet() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) {
        return BlocProvider(
          create: (context) => AddVehicleBloc(),
          child: VehiclePickerBottomSheet(
            showInactiveVehicles: true,
            onVehicleSelected: (vehicle) {
              vehicleId = vehicle.id.toString();
              context.pop();

              context.read<VehicleHistoryBloc>().add(
                    VehicleHistoryEvent.filterPeriod(
                      vehicleId: vehicleId,
                    ),
                  );
              context.read<VehicleTripHistoryBloc>().add(
                    VehicleTripHistoryEvent.clearFilters(
                      vehicleId: vehicleId,
                    ),
                  );
            },
          ),
        );
      },
    );
  }
}
