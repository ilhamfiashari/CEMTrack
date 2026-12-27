import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';

import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_format.dart';

/// Nilai aktual terakhir dan empat prediksi sesudahnya, untuk satu gas.
///
/// Satu gas per grafik: CH₄ dan N₂O terlalu kecil untuk terbaca pada skala
/// CO₂.
class PredictionTrendWidget extends StatefulWidget {
  const PredictionTrendWidget({
    super.key,
    required this.data,
    required this.period,
    required this.model,
  });

  final AiReportModel data;
  final String period;
  final String model;

  @override
  State<PredictionTrendWidget> createState() => _PredictionTrendWidgetState();
}

class _PredictionTrendWidgetState extends State<PredictionTrendWidget> {
  String _gas = 'co2';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final data = widget.data;
    final (actual, forecast, color) = switch (_gas) {
      'ch4' => (data.actualCh4Daily, data.ch4Daily, p.ch4),
      'n2o' => (data.actualN2oDaily, data.n2oDaily, p.n2o),
      _ => (data.actualCo2Daily, data.co2Daily, p.co2),
    };
    // Titik terakhir data aktual adalah periode berjalan (x = 0).
    final start = actual.isEmpty ? 0 : 1 - actual.length;
    final actualSpots = [
      for (final (i, value) in actual.indexed)
        FlSpot((start + i).toDouble(), value),
    ];
    final forecastSpots = [
      ?actualSpots.lastOrNull,
      for (final (i, value) in forecast.indexed) FlSpot(i + 1, value),
    ];
    final values = [...actual, ...forecast];
    final max = values.isEmpty ? 0.0 : values.reduce(math.max);
    final interval = _niceInterval(max);

    LineChartBarData line(List<FlSpot> spots, {required bool dashed}) =>
        LineChartBarData(
          spots: spots,
          color: color,
          barWidth: 2,
          dashArray: dashed ? [5, 4] : null,
          dotData: FlDotData(
            getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
              radius: 4,
              // Prediksi berupa lingkaran kosong, aktual lingkaran penuh.
              color: spot.x > 0 ? p.surface : color,
              strokeWidth: 2,
              strokeColor: color,
            ),
          ),
        );
    final axisStyle = TextStyle(
      color: p.inkFaint,
      fontSize: 12,
      fontFeatures: AppPalette.figures,
    );
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return AppPanel(
      title: l10n.adminTrendChartTitle(switch (widget.period) {
        'weekly' => l10n.adminNext4Days,
        'yearly' => l10n.adminNext4Years,
        _ => l10n.adminNext4Months,
      }),
      trailing: AppSegmented<String>(
        options: const {'co2': 'CO₂', 'ch4': 'CH₄', 'n2o': 'N₂O'},
        selected: _gas,
        onChanged: (gas) => setState(() => _gas = gas),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              _Mark(color: color, filled: true, label: l10n.adminActualLegend),
              _Mark(
                color: color,
                filled: false,
                label: l10n.adminPredictedModelLegend(widget.model),
              ),
              Text('kg', style: TextStyle(color: p.inkFaint, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: LineChart(
              LineChartData(
                minX: math.min(0, start).toDouble() - .2,
                maxX: math.max(1, forecast.length) + .2,
                minY: 0,
                maxY: interval * math.max(1, (max / interval).ceil()),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: p.line, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: hidden,
                  rightTitles: hidden,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      interval: interval,
                      getTitlesWidget: (value, _) =>
                          Text(_axisLabel(value, interval), style: axisStyle),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, _) =>
                          value != value.roundToDouble()
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _dateLabel(value.toInt()),
                                style: axisStyle,
                              ),
                            ),
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => AppPalette.light.ink,
                    getTooltipItems: (spots) => [
                      for (final (i, spot) in spots.indexed)
                        // Titik sambungan ada di kedua garis; sebut sekali.
                        i > 0
                            ? null
                            : LineTooltipItem(
                                '${_dateLabel(spot.x.toInt())}\n${formatKg(spot.y)} kg',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                    ],
                  ),
                ),
                lineBarsData: [
                  if (forecastSpots.isNotEmpty)
                    line(forecastSpots, dashed: true),
                  if (actualSpots.isNotEmpty) line(actualSpots, dashed: false),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _dateLabel(int offset) {
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    return switch (widget.period) {
      'weekly' => DateFormat(
        'd MMM',
        locale,
      ).format(DateTime(now.year, now.month, now.day + offset)),
      'yearly' => '${now.year + offset}',
      _ => DateFormat.MMM(
        locale,
      ).format(DateTime(now.year, now.month + offset)),
    };
  }

  /// Langkah sumbu yang bulat: 1, 2 atau 5 kali pangkat sepuluh.
  static double _niceInterval(double max) {
    if (max <= 0) return 1;
    final raw = max / 4;
    final magnitude = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    final n = raw / magnitude;
    return magnitude *
        (n <= 1
            ? 1
            : n <= 2
            ? 2
            : n <= 5
            ? 5
            : 10);
  }

  static String _axisLabel(double value, double interval) {
    if (value == 0) return '0';
    if (interval >= 1) return value.toStringAsFixed(0);
    final decimals = (-math.log(interval) / math.ln10 - 1e-9).ceil();
    return value.toStringAsFixed(decimals.clamp(1, 6));
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.color, required this.filled, required this.label});

  final Color color;
  final bool filled;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? color : null,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 7),
        Text(label, style: TextStyle(color: p.inkSoft, fontSize: 13)),
      ],
    );
  }
}
