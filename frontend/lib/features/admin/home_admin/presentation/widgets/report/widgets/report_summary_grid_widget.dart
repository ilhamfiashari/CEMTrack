import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';

import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_format.dart';

/// Hasil prediksi per gas dan totalnya. Tanpa baris tren: layanan prediksi
/// tidak mengirim pembanding periode sebelumnya.
class ReportSummaryGridWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportSummaryGridWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    MiniStatCard card(String label, double value) =>
        MiniStatCard(label: label, value: formatKg(value), unit: 'kg');
    return MiniStatCardGrid(
      cards: [
        card(l10n.adminTotalPredictedEmission, data.totalPrediction),
        card(l10n.adminPredictionCo2Title, data.co2Prediction),
        card(l10n.adminPredictionCh4Title, data.ch4Prediction),
        card(l10n.adminPredictionN2oTitle, data.n2oPrediction),
      ],
    );
  }
}
