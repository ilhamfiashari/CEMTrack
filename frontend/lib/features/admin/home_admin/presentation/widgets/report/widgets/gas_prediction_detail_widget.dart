import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';

class GasPredictionDetailWidget extends StatelessWidget {
  final AiReportModel data;
  const GasPredictionDetailWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          _buildGasItem(
            title: "CO₂ (Karbon Dioksida)",
            value: data.co2Prediction.toStringAsFixed(2),
            percentage: "0%",
            icon: Icons.cloud_outlined,
            color: const Color(0xFF10B981),
            iconBg: const Color(0xFFECFDF5),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _buildGasItem(
            title: "CH₄ (Metana)",
            value: data.ch4Prediction.toStringAsFixed(2),
            percentage: "0%",
            icon: Icons.cloud_outlined,
            color: const Color(0xFF3B82F6),
            iconBg: const Color(0xFFEFF6FF),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _buildGasItem(
            title: "N₂O (Dinitrogen Oksida)",
            value: data.n2oPrediction.toStringAsFixed(2),
            percentage: "0%",
            icon: Icons.cloud_outlined,
            color: const Color(0xFF6366F1),
            iconBg: const Color(0xFFEEF2FF),
          ),
        ],
      ),
    );
  }

  Widget _buildGasItem({
    required String title,
    required String value,
    required String percentage,
    required IconData icon,
    required Color color,
    required Color iconBg,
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
                  style: const TextStyle(
                    color: Color(0xFF5A607F),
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
                        style: const TextStyle(
                          color: Color(0xFF1E2661),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const TextSpan(
                        text: " Kg",
                        style: TextStyle(
                          color: Color(0xFF5A607F),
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
                    const Text(
                      "vs periode sebelumnya",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 20),
        ],
      ),
    );
  }
}
