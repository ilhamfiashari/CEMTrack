import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';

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
        _buildXaiCard("Faktor Emisi - Kendaraan Bensin", xaiBensin,
            const Color(0xFF2D74FF)),
        const SizedBox(height: 20),
        _buildXaiCard("Faktor Emisi - Kendaraan Diesel", xaiDiesel,
            const Color(0xFF00B050)),
      ],
    );
  }

  Widget _buildXaiCard(
      String title, List<XaiFeatureModel> features, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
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
            style: const TextStyle(
              color: Color(0xFF1A1A24),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Analisis fitur yang paling berpengaruh terhadap hasil prediksi emisi.",
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          ...features.map((f) => _buildFeatureBar(f, color)),
        ],
      ),
    );
  }

  Widget _buildFeatureBar(XaiFeatureModel feature, Color color) {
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
                  style: const TextStyle(
                    color: Color(0xFF475569),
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
                  color: const Color(0xFFF1F5F9),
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
