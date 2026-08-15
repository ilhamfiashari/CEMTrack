import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';

class ReportSummaryGridWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportSummaryGridWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.4,
        children: [
          _buildSummaryCard(
            title: "Prediksi CO₂",
            value: data.co2Prediction.toStringAsFixed(2),
            percentage: "0%",
            titleColor: const Color(0xFF10B981),
            icon: Icons.cloud_outlined,
            iconColor: const Color(0xFF10B981),
            iconBg: const Color(0xFFECFDF5),
          ),
          _buildSummaryCard(
            title: "Prediksi CH₄",
            value: data.ch4Prediction.toStringAsFixed(2),
            percentage: "0%",
            titleColor: const Color(0xFF3B82F6),
            icon: Icons.cloud_outlined,
            iconColor: const Color(0xFF3B82F6),
            iconBg: const Color(0xFFEFF6FF),
          ),
          _buildSummaryCard(
            title: "Prediksi N₂O",
            value: data.n2oPrediction.toStringAsFixed(2),
            percentage: "0%",
            titleColor: const Color(0xFF6366F1),
            icon: Icons.cloud_outlined,
            iconColor: const Color(0xFF6366F1),
            iconBg: const Color(0xFFEEF2FF),
          ),
          _buildSummaryCard(
            title: "Total Emisi Prediksi",
            value: data.totalPrediction.toStringAsFixed(2),
            percentage: "0%",
            titleColor: const Color(0xFF1E2661),
            icon: Icons.pie_chart_outline,
            iconColor: const Color(0xFF4F46E5),
            iconBg: const Color(0xFFEEF2FF),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String percentage,
    required Color titleColor,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: value,
                            style: const TextStyle(
                              color: Color(0xFF1E2661),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const TextSpan(
                            text: " Kg",
                            style: TextStyle(
                              color: Color(0xFF5A607F),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.arrow_upward,
                            size: 10, color: Color(0xFF10B981)),
                        Text(
                          " $percentage",
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      "vs periode sebelumnya",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
