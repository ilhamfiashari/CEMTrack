import '../../../../../../core/widgets/charts/chart_parts.dart';
import '../../../../../../core/widgets/charts/column_chart.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';

/// Warna bahan bakar, sama di semua panel beranda admin.
({Color diesel, Color gasoline}) fuelColors(AppPalette p) =>
    (diesel: p.ch4, gasoline: p.co2);

/// Emisi diesel dan bensin dari tiga periode terakhir, untuk satu gas.
class EmissionsChartSection extends StatefulWidget {
  final EmissionsChart data;

  const EmissionsChartSection({super.key, required this.data});

  @override
  State<EmissionsChartSection> createState() => _EmissionsChartSectionState();
}

class _EmissionsChartSectionState extends State<EmissionsChartSection> {
  String _gas = 'co2';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = fuelColors(AppPalette.of(context));
    final chosen = widget.data.datasets[_gas];
    final labels = widget.data.labels;
    List<double?> values(List<double>? of) => [
      for (var i = 0; i < labels.length; i++) of?.elementAtOrNull(i) ?? 0,
    ];
    final series = [
      ChartSeries(
        label: l10n.adminFuelGasoline,
        color: colors.gasoline,
        values: values(chosen?.bensin),
      ),
      ChartSeries(
        label: 'Diesel',
        color: colors.diesel,
        values: values(chosen?.diesel),
      ),
    ];
    return AppPanel(
      icon: AppDuotone.chartLineUp,
      title: l10n.adminEmissionsChartTitle,
      subtitle: l10n.adminEmissionsChartSubtitle,
      trailing: AppSegmented<String>(
        options: const {'co2': 'CO₂', 'ch4': 'CH₄', 'n2o': 'N₂O'},
        selected: _gas,
        onChanged: (gas) => setState(() => _gas = gas),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              for (final one in series)
                AppLegend(color: one.color, label: one.label),
            ],
          ),
          const SizedBox(height: 14),
          ColumnChart(
            id: 'admin-fuel-$_gas',
            height: 230,
            labels: labels,
            series: series,
            averageLabel: l10n.chartAverage,
            format: (value) => '${chartNumber(value)} kg',
          ),
        ],
      ),
    );
  }
}
