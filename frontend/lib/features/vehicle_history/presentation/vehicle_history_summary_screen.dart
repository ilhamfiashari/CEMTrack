import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/widgets/emission_aggregate_cards.dart';

import '../../../../../imports.dart';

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

class VehicleHistorySummaryScreen extends StatefulWidget {
  final String vehicleId;

  const VehicleHistorySummaryScreen({
    super.key,
    required this.vehicleId,
  });

  @override
  State<VehicleHistorySummaryScreen> createState() =>
      _VehicleHistorySummaryScreenState();
}

class _VehicleHistorySummaryScreenState
    extends State<VehicleHistorySummaryScreen> {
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
    return Scaffold(
      backgroundColor:
          ThemeCubit.isDarkActive ? colorBlackSolid : const Color(0xFFF5F7FB),
      appBar: PreferredSize(preferredSize: Size.zero, child: AppBar()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            // Sudah di alur Riwayat (layar ini dibuka dari situ) - cukup
            // kembali ke layar Riwayat, tidak perlu buat instance baru.
            context.pop();
            return;
          }
          // Indeks Home: Beranda 0, Riwayat 2, Statistik 3, Kendaraan 4,
          // Profil 5.
          context.go(Routes.home, extra: index == 0 ? 0 : 5);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined), label: 'Riwayat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      body: BlocConsumer<VehicleHistoryBloc, VehicleHistoryState>(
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
            return const Center(
              child: CircularProgressIndicator(),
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
                        child: const Column(
                          children: [
                            Text(
                              'Emisi Per Kendaraan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Pantau emisi kendaraan',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(left: 8, top: 80, right: 8),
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
                              color: ThemeCubit.isDarkActive
                                  ? colorDanger.withAlpha(35)
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Text(
                              state.errorMessage!,
                              style: TextStyle(
                                color: ThemeCubit.isDarkActive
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
