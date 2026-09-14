import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_state.dart';
import '../../dashboard_colors.dart';

class EmissionsChartSection extends StatefulWidget {
  const EmissionsChartSection({super.key});

  @override
  State<EmissionsChartSection> createState() => _EmissionsChartSectionState();
}

class _EmissionsChartSectionState extends State<EmissionsChartSection> {
  String _selectedGas = 'co2';
  int _touchedGroupIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final chartData = state.dashboardData?.emissionsChart;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: DashboardColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DashboardColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Dropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.adminEmissionsChartTitle,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Container(
                  //   padding:
                  //       const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  //   decoration: BoxDecoration(
                  //     border: Border.all(color: Colors.grey.shade300),
                  //     borderRadius: BorderRadius.circular(8),
                  //   ),
                  //   child: const Row(
                  //     children: [
                  //       Text('7 Hari Terakhir', style: TextStyle(fontSize: 12)),
                  //       SizedBox(width: 8),
                  //       Icon(Icons.keyboard_arrow_down, size: 16),
                  //     ],
                  //   ),
                  // )
                ],
              ),
              const SizedBox(height: 16),

              // Filter Chips (CO2, CH4, N2O)
              Row(
                children: [
                  _buildFilterChip(
                    'CO₂',
                    'co2',
                    DashboardColors.co2Green,
                    _selectedGas == 'co2',
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'CH₄',
                    'ch4',
                    DashboardColors.ch4Blue,
                    _selectedGas == 'ch4',
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'N₂O',
                    'n2o',
                    DashboardColors.n2oPurple,
                    _selectedGas == 'n2o',
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Label (Kg)
              Text(
                '(Kg)',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: DashboardColors.textSecondary),
              ),
              const SizedBox(height: 16),

              // Bar Chart Area
              SizedBox(
                height: 250,
                child: _buildBarChart(
                  l10n: l10n,
                  chartData: chartData ?? EmissionsChart.empty(),
                ),
              ),
              const SizedBox(height: 24),

              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegend(DashboardColors.co2Green, 'Diesel'),
                  const SizedBox(width: 24),
                  _buildLegend(DashboardColors.ch4Blue, l10n.adminFuelGasoline),
                  // const SizedBox(width: 24),
                  // _buildLegend(DashboardColors.n2oPurple, 'N₂O'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
      String label, String gasKey, Color color, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedGas = gasKey;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          // ignore: deprecated_member_use
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Membulatkan interval sumbu-Y ke angka "rapi" (1/2/5 x 10^n) berdasarkan
  /// nilai maksimum data, supaya skala tetap terbaca baik untuk data besar
  /// (puluhan Kg) maupun kecil (0,0x Kg) — sebelumnya interval selalu tetap
  /// 2, sehingga untuk data di bawah itu sumbu-Y hanya menampilkan "0".
  double _calculateNiceInterval(double maxValue) {
    if (maxValue <= 0) return 1;

    final rawInterval = maxValue / 4;
    final magnitude =
        math.pow(10, (math.log(rawInterval) / math.ln10).floor()).toDouble();
    final normalized = rawInterval / magnitude;

    double niceNormalized;
    if (normalized <= 1) {
      niceNormalized = 1;
    } else if (normalized <= 2) {
      niceNormalized = 2;
    } else if (normalized <= 5) {
      niceNormalized = 5;
    } else {
      niceNormalized = 10;
    }

    return niceNormalized * magnitude;
  }

  String _formatAxisValue(double value, double interval) {
    if (interval < 1) {
      final decimals = (-math.log(interval) / math.ln10).ceil().clamp(1, 4);
      return value.toStringAsFixed(decimals);
    }
    return value.toInt().toString();
  }

  Widget _buildBarChart(
      {required AppLocalizations l10n, required EmissionsChart chartData}) {
    final selectedData = chartData.datasets[_selectedGas];
    double maxValue = 0;
    for (var i = 0; i < 3; i++) {
      final diesel = selectedData?.diesel[i] ?? 0;
      final bensin = selectedData?.bensin[i] ?? 0;
      maxValue = math.max(maxValue, math.max(diesel, bensin));
    }
    final interval = _calculateNiceInterval(maxValue);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: interval * (maxValue / interval).ceil() + interval,
        // Tooltip nilai kini muncul saat hover/tap batang, bukan selalu tampil.
        barTouchData: BarTouchData(
          enabled: true,
          touchCallback: (event, response) {
            final groupIndex =
                (event.isInterestedForInteractions && response?.spot != null)
                    ? response!.spot!.touchedBarGroupIndex
                    : -1;

            if (groupIndex != _touchedGroupIndex) {
              setState(() => _touchedGroupIndex = groupIndex);
            }
          },
          touchTooltipData: BarTouchTooltipData(
            // Sengaja fixed gelap (bukan DashboardColors.textPrimary, yang
            // jadi putih di mode gelap) karena teks tooltip di bawah selalu
            // putih - kalau background ikut jadi putih, teksnya hilang.
            getTooltipColor: (group) => Colors.black87,
            tooltipPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            tooltipMargin: 8,
            getTooltipItem: (group, rodIndex, rod, rodShape) {
              final gasLabel =
                  rodIndex == 0 ? 'Diesel' : l10n.adminFuelGasoline;
              return BarTooltipItem(
                '$gasLabel\n${rod.toY.toStringAsFixed(2)} Kg',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (double value, TitleMeta meta) {
                if (value < 0 || value > 2) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    chartData.labels[value.toInt()],
                    style: TextStyle(
                      color: DashboardColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: interval < 1 ? 40 : 24,
              interval: interval,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text(
                  _formatAxisValue(value, interval),
                  style: TextStyle(
                      color: DashboardColors.textSecondary, fontSize: 10),
                );
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: DashboardColors.gridLine,
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        // DI LIMIT MENJADI 3 DATA SAJA (Minggu 1, Minggu 2, Minggu 3)
        barGroups: [
          ...List.generate(
            3,
            (index) {
              return _makeGroupData(
                index,
                selectedData?.diesel[index] ?? 0,
                selectedData?.bensin[index] ?? 0,
                isTouched: index == _touchedGroupIndex,
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper dengan Bar yang diperlebar
  BarChartGroupData _makeGroupData(int x, double y1, double y2,
      {bool isTouched = false}) {
    const double width = 24;
    const double radius = 3;
    // Grup lain diredupkan saat salah satu grup sedang di-hover, supaya
    // batang yang di-hover lebih menonjol.
    final bool dim = _touchedGroupIndex != -1 && !isTouched;

    return BarChartGroupData(
      x: x,
      barsSpace: 4, // Jarak antar batang dalam satu grup minggu agar rapi
      barRods: [
        BarChartRodData(
          toY: y1,
          color: dim
              ? DashboardColors.co2Green.withAlpha(90)
              : DashboardColors.co2Green,
          width: width,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(radius)),
        ),
        BarChartRodData(
          toY: y2,
          color: dim
              ? DashboardColors.ch4Blue.withAlpha(90)
              : DashboardColors.ch4Blue,
          width: width,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(radius)),
        ),
        // BarChartRodData(
        //   toY: y3,
        //   color: DashboardColors.n2oPurple,
        //   width: width,
        //   borderRadius:
        //       const BorderRadius.vertical(top: Radius.circular(radius)),
        // ),
      ],
    );
  }
}
