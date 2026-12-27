import '../../../../../../../core/widgets/charts/chart_parts.dart';
import '../../../../../../../core/widgets/charts/trend_chart.dart';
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
    // Titik terakhir data aktual adalah periode berjalan (offset 0).
    final start = actual.isEmpty ? 1 : 1 - actual.length;
    final values = [...actual, ...forecast];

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
            width: double.infinity,
            child: TrendChart(
              height: 260,
              labels: [
                for (var i = 0; i < values.length; i++) _dateLabel(start + i),
              ],
              series: [
                ChartSeries(label: _gas, color: color, values: values),
              ],
              forecastFrom: actual.length - 1,
              format: (value) => '${formatKg(value)} kg',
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
