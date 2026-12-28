import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import '../../../../domain/models/ai_report_model.dart';

class PredictionSectionWidget extends StatelessWidget {
  final AiReportModel data;

  const PredictionSectionWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final cardColor = isDark ? const Color(0xFF171C19) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF13211A);
    final textSecondary = isDark
        ? Colors.grey.shade400
        : const Color(0xFF66756C);
    final chipBg = isDark ? Colors.white10 : const Color(0xFFEDF1ED);
    final gridLine = isDark ? Colors.white12 : const Color(0xFFEDF1ED);
    final summaryCardBg = isDark
        ? Colors.white.withAlpha(15)
        : const Color(0xFFF5F7F5);
    final summaryCardBorder = isDark ? Colors.white12 : const Color(0xFFEDF1ED);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Prediksi Emisi 30 Hari",
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Kg CO2",
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildSummaryCard(
                "Total Prediksi",
                data.totalPrediction.toStringAsFixed(1),
                textPrimary,
                AppIcons.lightbulbFilament,
                summaryCardBg,
                summaryCardBorder,
                textSecondary,
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                "Diesel",
                data.dieselPrediction.toStringAsFixed(1),
                const Color(0xFF1C8A4B),
                AppIcons.gasPumpFill,
                summaryCardBg,
                summaryCardBorder,
                textSecondary,
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                "Bensin",
                data.bensinPrediction.toStringAsFixed(1),
                const Color(0xFF2B7FA6),
                AppIcons.carProfileFill,
                summaryCardBg,
                summaryCardBorder,
                textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: gridLine, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 7,
                      getTitlesWidget: (value, meta) => Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          "H-${value.toInt() + 1}",
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  _buildLineBar(data.dieselDaily, const Color(0xFF1C8A4B)),
                  _buildLineBar(data.bensinDaily, const Color(0xFF2B7FA6)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend(const Color(0xFF1C8A4B), "Diesel", textSecondary),
              const SizedBox(width: 24),
              _buildLegend(const Color(0xFF2B7FA6), "Bensin", textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  LineChartBarData _buildLineBar(List<double> dailyData, Color color) {
    return LineChartBarData(
      spots: dailyData
          .asMap()
          .entries
          .map((e) => FlSpot(e.key.toDouble(), e.value))
          .toList(),
      isCurved: true,
      curveSmoothness: 0.35,
      color: color,
      barWidth: 4,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    Color color,
    IconData icon,
    Color cardBg,
    Color cardBorder,
    Color labelColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: labelColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label, Color labelColor) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}
