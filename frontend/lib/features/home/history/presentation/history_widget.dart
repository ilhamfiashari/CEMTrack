import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';

import 'package:smart_emission_tracker/imports.dart';
import 'widgets/eco_speed_stat_tiles.dart';
import 'widgets/emission_summary_card.dart';
import 'widgets/insight_card.dart';
import 'widgets/insight_detail_dialog.dart';
import 'widgets/recent_trips_section.dart';
import 'widgets/travel_stats_section.dart';
import 'widgets/vehicle_list_section.dart';
import 'widgets/weekly_stats_grid.dart';

class HistoryWidget extends StatefulWidget {
  const HistoryWidget({super.key});

  @override
  State<HistoryWidget> createState() => _HistoryWidgetState();
}

class _HistoryWidgetState extends State<HistoryWidget> {
  @override
  void initState() {
    context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    // Judul polos (bold + subjudul abu-abu, tanpa banner warna) - dulu ini
    // AppBar biru solid sendiri, beda gaya dari header tab Home & Profile
    // (lihat HeaderWidget) yang sama-sama polos. Disamakan supaya ketiga
    // tab konsisten satu penulisan/gaya, bukan tiga tampilan berbeda.
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Container(
      color: isDark ? colorBlackSolid : const Color(0xFFF8FAFC),
      child: BlocConsumer<HistoryBloc, HistoryState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }

          if (state.isDeleteSuccess) {
            CommonUtils.showSnackbar(
              context: context,
              content: 'Kendaraan berhasil di hapus',
            );

            context.read<HistoryBloc>().add(
                  const HistoryEvent.fetchRecap(),
                );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());
            },
            child: SingleChildScrollView(
              child: Skeletonizer(
                enabled: state.isLoading,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rekap Emisi Kendaraan',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                            color: textColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ringkasan emisi & aktivitas kendaraan Anda',
                        style: TextStyle(color: textColor),
                      ),
                      const SizedBox(height: 16),
                      EmissionSummaryCard(
                        isDiesel: false,
                        title: 'Bensin',
                        totalEmission: state
                                .recap?.summary.bensin.rataRataHarian
                                .toStringAsFixed(1) ??
                            '',
                        co2: state.recap?.summary.bensin.co2
                                .toStringAsFixed(1) ??
                            '',
                        ch4: state.recap?.summary.bensin.ch4
                                .toStringAsFixed(1) ??
                            '',
                        n2o: state.recap?.summary.bensin.n2o
                                .toStringAsFixed(1) ??
                            '',
                        iconColor: Colors.green,
                        textColor: Colors.green.shade700,
                      ),
                      const SizedBox(height: 12),
                      EmissionSummaryCard(
                        isDiesel: true,
                        title: 'Diesel',
                        totalEmission: state
                                .recap?.summary.diesel.rataRataHarian
                                .toStringAsFixed(1) ??
                            '',
                        co2: state.recap?.summary.diesel.co2
                                .toStringAsFixed(1) ??
                            '',
                        ch4: state.recap?.summary.diesel.ch4
                                .toStringAsFixed(1) ??
                            '',
                        n2o: state.recap?.summary.diesel.n2o
                                .toStringAsFixed(1) ??
                            '',
                        iconColor: Colors.deepPurple,
                        textColor: Colors.deepPurple.shade700,
                      ),
                      const SizedBox(height: 24),
                      WeeklyStatsGrid(stats: state.recap?.weeklyStats),
                      const SizedBox(height: 24),
                      // Sengaja bukan const - lihat catatan di
                      // home_screen.dart: const di sini bikin subtree ini
                      // di-skip rebuild-nya oleh Flutter saat tema
                      // dark/light berganti, walau HistoryWidget di
                      // atasnya sudah rebuild.
                      // ignore: prefer_const_constructors
                      EcoSpeedStatTiles(),
                      const SizedBox(height: 24),
                      // ignore: prefer_const_constructors
                      VehicleListSection(),
                      const SizedBox(height: 24),
                      InsightCard(
                        insight: state.recap?.insight,
                        onDetailTap: () => InsightDetailDialog.show(
                          context,
                          insight: state.recap?.insight,
                          weeklyStats: state.recap?.weeklyStats,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // ignore: prefer_const_constructors
                      TravelStatsSection(),
                      const SizedBox(height: 24),
                      RecentTripsSection(trips: state.recap?.recentTrips ?? []),
                      const SizedBox(height: 16),

                      // Footer Disclaimer
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline,
                              size: 16,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Nilai emisi merupakan rata-rata per hari berdasarkan perjalanan Anda.',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
