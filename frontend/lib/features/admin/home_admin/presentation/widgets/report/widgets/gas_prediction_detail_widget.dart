import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class GasPredictionDetailWidget extends StatelessWidget {
  final AiReportModel data;
  const GasPredictionDetailWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;
    final dividerColor = ReportColors.divider;

    return Column(
      children: [
        _buildGasItem(
          title: l10n.adminCo2FullName,
          value: data.co2Prediction.toStringAsFixed(2),
          percentage: "0%",
          icon: Icons.cloud_outlined,
          color: const Color(0xFF10B981),
          iconBg: ReportColors.iconBg(
              const Color(0xFF10B981), const Color(0xFFECFDF5)),
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          vsLabel: l10n.adminVsPreviousPeriod,
        ),
        Divider(height: 1, color: dividerColor),
        _buildGasItem(
          title: l10n.adminCh4FullName,
          value: data.ch4Prediction.toStringAsFixed(2),
          percentage: "0%",
          icon: Icons.cloud_outlined,
          color: const Color(0xFF3B82F6),
          iconBg: ReportColors.iconBg(
              const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          vsLabel: l10n.adminVsPreviousPeriod,
        ),
        Divider(height: 1, color: dividerColor),
        _buildGasItem(
          title: l10n.adminN2oFullName,
          value: data.n2oPrediction.toStringAsFixed(2),
          percentage: "0%",
          icon: Icons.cloud_outlined,
          color: const Color(0xFF6366F1),
          iconBg: ReportColors.iconBg(
              const Color(0xFF6366F1), const Color(0xFFEEF2FF)),
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          vsLabel: l10n.adminVsPreviousPeriod,
        ),
      ],
    );
  }

  Widget _buildGasItem({
    required String title,
    required String value,
    required String percentage,
    required IconData icon,
    required Color color,
    required Color iconBg,
    required Color textPrimary,
    required Color textSecondary,
    required String vsLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextSpan(
                        text: " Kg",
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.arrow_upward,
                        size: 14, color: Color(0xFF10B981)),
                    Text(
                      " $percentage ",
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        vsLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: textSecondary, size: 20),
        ],
      ),
    );
  }
}
