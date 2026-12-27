import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class XaiSectionWidget extends StatelessWidget {
  final List<XaiFeatureModel> xaiBensin;
  final List<XaiFeatureModel> xaiDiesel;

  const XaiSectionWidget({
    super.key,
    required this.xaiBensin,
    required this.xaiDiesel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildXaiCard(
          "Faktor Emisi - Kendaraan Bensin",
          xaiBensin,
          const Color(0xFF2B7FA6),
        ),
        const SizedBox(height: 20),
        _buildXaiCard(
          "Faktor Emisi - Kendaraan Diesel",
          xaiDiesel,
          const Color(0xFF1C8A4B),
        ),
      ],
    );
  }

  Widget _buildXaiCard(
    String title,
    List<XaiFeatureModel> features,
    Color color,
  ) {
    final cardBg = ReportColors.cardBg;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;
    final trackBg = ReportColors.chipBg;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Analisis fitur yang paling berpengaruh terhadap hasil prediksi emisi.",
            style: TextStyle(color: textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 24),
          ...features.map(
            (f) => _buildFeatureBar(f, color, textSecondary, trackBg),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBar(
    XaiFeatureModel feature,
    Color color,
    Color labelColor,
    Color trackBg,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  feature.feature,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "+${(feature.impact * 100).toInt()}%",
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: trackBg,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: feature.impact,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
