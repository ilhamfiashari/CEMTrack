import 'package:fl_chart/fl_chart.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/widgets/header_widget.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/widgets/tab_widget.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/widgets/vehicle_widget.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/widgets/weekly_card.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../home/history/domain/entities/history_entity.dart';
import 'bloc/weekly_bloc.dart';
import 'bloc/weekly_event.dart';
import 'bloc/weekly_state.dart';

/// Layar laporan mingguan.
///
/// Menampilkan ringkasan emisi, tren grafik, dan detail kendaraan aktif.
class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  String _selectedTab = 'weekly';
  final DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WeeklyBloc>(
      create: (context) =>
          sl<WeeklyBloc>()..add(const WeeklyEvent.getReport(period: 'weekly')),
      child: BlocBuilder<WeeklyBloc, WeeklyState>(
        builder: (context, state) {
          return Scaffold(
            appBar: PreferredSize(preferredSize: Size.zero, child: AppBar()),
            body: RefreshIndicator(
              onRefresh: () async => context.read<WeeklyBloc>().add(
                    WeeklyEvent.getReport(
                      period:
                          _selectedTab == 'annualy' ? 'yearly' : _selectedTab,
                      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
                    ),
                  ),
              child: ListView(
                children: [
                  HeaderWidget(selectedTab: _selectedTab),
                  Padding(
                    padding: const EdgeInsetsGeometry.all(16),
                    child: Column(
                      children: [
                        TabWidget(
                          selectedTab: _selectedTab,
                          onSelectedTab: (tab) {
                            _selectedTab = tab;
                            String apiPeriod =
                                tab == 'annualy' ? 'yearly' : tab;
                            context.read<WeeklyBloc>().add(
                                  WeeklyEvent.getReport(
                                    period: apiPeriod,
                                    date: DateFormat('yyyy-MM-dd')
                                        .format(_selectedDate),
                                  ),
                                );
                            setState(() {});
                          },
                        ),
                        Skeletonizer(
                          enabled: state.isLoading,
                          child: Column(
                            children: [
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  WeeklyCard(
                                    cardColor: colorSuccess,
                                    value:
                                        '${(state.history?.avgCo2PerDay ?? 0.0).toStringAsFixed(2)}g',
                                    label: 'Rata-rata Harian',
                                    icon: const Icon(
                                      Icons.insert_chart_outlined_rounded,
                                      color: colorWhite,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  WeeklyCard(
                                    cardColor: colorWarning,
                                    value:
                                        '${state.history?.activeVehicles ?? 0}',
                                    label: 'Kendaraan Aktif',
                                    icon: const Icon(
                                      Icons.directions_car_outlined,
                                      color: colorWhite,
                                    ),
                                  ),
                                ],
                              ),
                              Card(
                                color: colorWhite,
                                shadowColor: Colors.black12,
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadiusGeometry.circular(8),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 16, 16, 0),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            margin:
                                                const EdgeInsets.only(right: 8),
                                            decoration: BoxDecoration(
                                              color: kPrimaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.bar_chart_outlined,
                                              color: colorWhite,
                                              size: 12,
                                            ),
                                          ),
                                          Text(
                                            'Trend Emisi '
                                            '${_selectedTab == 'weekly' ? 'mingguan' : _selectedTab == 'monthly' ? 'bulanan' : 'tahunan'}',
                                            style: styleTextBlack(
                                                weight: FontWeight.w600),
                                          )
                                        ],
                                      ),
                                      Container(
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: AspectRatio(
                                          aspectRatio: 1.7,
                                          child: BarChart(
                                            BarChartData(
                                              alignment:
                                                  BarChartAlignment.spaceAround,
                                              maxY: _getMaxTrendValue(state
                                                      .history?.trendEmisiCo2) *
                                                  1.2,
                                              barTouchData: BarTouchData(
                                                enabled: false,
                                                touchTooltipData:
                                                    BarTouchTooltipData(
                                                  getTooltipColor: (group) =>
                                                      Colors.transparent,
                                                  tooltipPadding:
                                                      EdgeInsets.zero,
                                                  tooltipMargin: 8,
                                                  getTooltipItem: (group,
                                                      groupIndex,
                                                      rod,
                                                      rodIndex) {
                                                    return BarTooltipItem(
                                                      rod.toY
                                                          .toInt()
                                                          .toString(),
                                                      styleTextBlack(
                                                          fontSize: 10,
                                                          weight:
                                                              FontWeight.w600),
                                                    );
                                                  },
                                                ),
                                              ),
                                              titlesData: FlTitlesData(
                                                show: true,
                                                bottomTitles: AxisTitles(
                                                    sideTitles: SideTitles(
                                                  showTitles: true,
                                                  getTitlesWidget:
                                                      (value, meta) {
                                                    if (state.history
                                                                ?.trendEmisiCo2 ==
                                                            null ||
                                                        value.toInt() >=
                                                            state
                                                                .history!
                                                                .trendEmisiCo2!
                                                                .length) {
                                                      return const SizedBox();
                                                    }
                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 8),
                                                      child: Text(
                                                        state
                                                            .history!
                                                            .trendEmisiCo2![
                                                                value.toInt()]
                                                            .label,
                                                        style: styleTextBlack(
                                                            fontSize: 10),
                                                      ),
                                                    );
                                                  },
                                                )),
                                                leftTitles: const AxisTitles(
                                                    sideTitles: SideTitles(
                                                        showTitles: false)),
                                                topTitles: const AxisTitles(
                                                    sideTitles: SideTitles(
                                                        showTitles: false)),
                                                rightTitles: const AxisTitles(
                                                    sideTitles: SideTitles(
                                                        showTitles: false)),
                                              ),
                                              gridData:
                                                  const FlGridData(show: false),
                                              borderData:
                                                  FlBorderData(show: false),
                                              barGroups: _getBarGroups(
                                                  state.history?.trendEmisiCo2),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Card(
                                color: colorWhite,
                                shadowColor: Colors.black12,
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadiusGeometry.circular(8),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 16, 16, 0),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            margin:
                                                const EdgeInsets.only(right: 8),
                                            decoration: BoxDecoration(
                                              color: kPrimaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.directions_car_outlined,
                                              color: colorWhite,
                                              size: 12,
                                            ),
                                          ),
                                          Text(
                                            'Emisi per Kendaraan',
                                            style: styleTextBlack(
                                                weight: FontWeight.w600),
                                          )
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      if (state.history?.emisiPerKendaraan
                                              ?.isEmpty ??
                                          true)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 24),
                                          child: Text(
                                              'Tidak ada data kendaraan',
                                              style: styleTextBlack()),
                                        )
                                      else
                                        ...List.generate(
                                          state.history?.emisiPerKendaraan
                                                  ?.length ??
                                              0,
                                          (index) {
                                            final vehicle = state.history!
                                                .emisiPerKendaraan![index];
                                            return VehicleWidget(
                                              percentage: vehicle.persentase,
                                              icon: vehicle.namaKendaraan ==
                                                      'Motor'
                                                  ? Icons.motorcycle_outlined
                                                  : vehicle.namaKendaraan ==
                                                          'Mobil'
                                                      ? Icons
                                                          .directions_car_outlined
                                                      : vehicle.namaKendaraan ==
                                                              'Bus'
                                                          ? Icons
                                                              .directions_bus_outlined
                                                          : Icons
                                                              .directions_transit_outlined,
                                              vehicleName:
                                                  vehicle.namaKendaraan,
                                              subtitle:
                                                  '${vehicle.jarak.toStringAsFixed(2)} Km - ${vehicle.totalPerjalanan} Perjalanan',
                                              amount:
                                                  '${vehicle.totalCo2.toStringAsFixed(2)}g',
                                            );
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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

  /// Menyusun data grup batang untuk grafik tren emisi.
  List<BarChartGroupData> _getBarGroups(List<TrendDataEntity>? trendData) {
    if (trendData == null || trendData.isEmpty) return [];

    return trendData.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.value,
            gradient: const LinearGradient(
              colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 30,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: _getMaxTrendValue(trendData) * 1.2,
              color: Colors.transparent,
            ),
          ),
        ],
        showingTooltipIndicators: [0],
      );
    }).toList();
  }

  double _getMaxTrendValue(List<TrendDataEntity>? trendData) {
    if (trendData == null || trendData.isEmpty) return 1.0;
    double max = 1.0;
    for (var data in trendData) {
      if (data.value > max) max = data.value;
    }
    return max;
  }
}
