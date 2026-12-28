import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../../dashboard/emission_chart_widget.dart' show fuelColors;
import '../report_format.dart';

/// Prediksi per gas untuk tiap bahan bakar, dengan total di baris akhir.
class FuelPredictionWidget extends StatelessWidget {
  final AiReportModel data;
  const FuelPredictionWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fuel = fuelColors(AppPalette.of(context));
    final total = data.bensinPrediction + data.dieselPrediction;
    final share = total > 0 ? data.bensinPrediction / total : 0.0;
    String percent(double part) => '${(part * 100).round()}%';

    return AppPanel(
      icon: AppDuotone.gasPump,
      title: l10n.adminPredictionByFuelTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (total > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 10,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: (share * 1000).round(),
                      child: ColoredBox(color: fuel.gasoline),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      flex: ((1 - share) * 1000).round(),
                      child: ColoredBox(color: fuel.diesel),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 20,
              runSpacing: 6,
              children: [
                AppLegend(
                  color: fuel.gasoline,
                  label: '${l10n.adminFuelGasoline} ${percent(share)}',
                ),
                AppLegend(
                  color: fuel.diesel,
                  label: '${l10n.adminFuelDiesel} ${percent(1 - share)}',
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          AppTable(
            minWidth: 260,
            columns: [
              const AppColumn('kg', width: 44),
              AppColumn(l10n.adminFuelGasoline, numeric: true),
              AppColumn(l10n.adminFuelDiesel, numeric: true),
            ],
            rows: [
              for (final (gas, bensin, diesel) in [
                ('CO₂', data.bensinCo2Prediction, data.dieselCo2Prediction),
                ('CH₄', data.bensinCh4Prediction, data.dieselCh4Prediction),
                ('N₂O', data.bensinN2oPrediction, data.dieselN2oPrediction),
              ])
                AppTableRow([gas, formatKg(bensin), formatKg(diesel)]),
              AppTableRow([
                l10n.statisticsTotalRowLabel,
                formatKg(data.bensinPrediction),
                formatKg(data.dieselPrediction),
              ], strong: true),
            ],
          ),
        ],
      ),
    );
  }
}
