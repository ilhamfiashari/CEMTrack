import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';

/// Emisi diesel dan bensin dari tiga periode terakhir, untuk satu gas.
class EmissionsChartSection extends StatefulWidget {
  final EmissionsChart data;

  const EmissionsChartSection({super.key, required this.data});

  @override
  State<EmissionsChartSection> createState() => _EmissionsChartSectionState();
}

class _EmissionsChartSectionState extends State<EmissionsChartSection> {
  String _selectedGas = 'co2';
  int _touchedGroupIndex = -1;

  static Color _diesel(AppPalette p) => p.inkFaint;
  static Color _gasoline(AppPalette p) => p.co2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return AppPanel(
      title: l10n.adminEmissionsChartTitle,
      subtitle: l10n.adminEmissionsChartSubtitle,
      trailing: AppSegmented<String>(
        options: const {'co2': 'CO₂', 'ch4': 'CH₄', 'n2o': 'N₂O'},
        selected: _selectedGas,
        onChanged: (gas) => setState(() => _selectedGas = gas),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              AppLegend(color: _diesel(p), label: 'Diesel'),
              AppLegend(color: _gasoline(p), label: l10n.adminFuelGasoline),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: LayoutBuilder(
              builder: (context, constraints) => _buildBarChart(
                l10n: l10n,
                chartData: widget.data,
                width: constraints.maxWidth,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Membulatkan interval sumbu-Y ke angka "rapi" (1/2/5 x 10^n) berdasarkan
  /// nilai maksimum data, supaya skala tetap terbaca baik untuk data besar
  /// (puluhan Kg) maupun kecil (0,0x Kg) — sebelumnya interval selalu tetap
  /// 2, sehingga untuk data di bawah itu sumbu-Y hanya menampilkan "0".
  double _calculateNiceInterval(double maxValue) {
    if (maxValue <= 0) return 1;

    final rawInterval = maxValue / 4;
    final magnitude = math
        .pow(10, (math.log(rawInterval) / math.ln10).floor())
        .toDouble();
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

  Widget _buildBarChart({
    required AppLocalizations l10n,
    required EmissionsChart chartData,
    required double width,
  }) {
    final p = AppPalette.of(context);
    final selectedData = chartData.datasets[_selectedGas];
    double at(List<double>? values, int i) =>
        values != null && i < values.length ? values[i] : 0;
    final count = chartData.labels.length;
    final barWidth = ((width - 48) / math.max(1, count) * .32).clamp(4.0, 28.0);
    double maxValue = 0;
    for (var i = 0; i < count; i++) {
      final diesel = at(selectedData?.diesel, i);
      final bensin = at(selectedData?.bensin, i);
      maxValue = math.max(maxValue, math.max(diesel, bensin));
    }
    final interval = _calculateNiceInterval(maxValue);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: interval * math.max(1, (maxValue / interval).ceil()),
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
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            // Selalu gelap: teks di dalamnya putih di kedua tema.
            getTooltipColor: (group) => const Color(0xFF13211A),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            tooltipMargin: 8,
            getTooltipItem: (group, rodIndex, rod, rodShape) {
              final gasLabel = rodIndex == 0
                  ? 'Diesel'
                  : l10n.adminFuelGasoline;
              return BarTooltipItem(
                '$gasLabel\n${rod.toY.toStringAsFixed(2)} kg',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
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
                if (value < 0 || value >= count) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    chartData.labels[value.toInt()],
                    style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: interval < 1 ? 44 : 36,
              interval: interval,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text(
                  _formatAxisValue(value, interval),
                  style: TextStyle(
                    color: p.inkFaint,
                    fontSize: 12,
                    fontFeatures: AppPalette.figures,
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: p.line, strokeWidth: 1);
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < count; i++)
            _makeGroupData(
              p,
              i,
              at(selectedData?.diesel, i),
              at(selectedData?.bensin, i),
              barWidth,
            ),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(
    AppPalette p,
    int x,
    double diesel,
    double gasoline,
    double barWidth,
  ) {
    // Grup lain diredupkan saat salah satu grup sedang di-hover.
    final dim = _touchedGroupIndex != -1 && x != _touchedGroupIndex;
    BarChartRodData rod(double value, Color color) => BarChartRodData(
      toY: value,
      color: dim ? color.withAlpha(90) : color,
      width: barWidth,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    );
    return BarChartGroupData(
      x: x,
      barsSpace: 3,
      barRods: [rod(diesel, _diesel(p)), rod(gasoline, _gasoline(p))],
    );
  }
}
