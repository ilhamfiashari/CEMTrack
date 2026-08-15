import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import 'gas_prediction_detail_widget.dart';
import 'fuel_prediction_detail_widget.dart';
import 'xai_prediction_detail_widget.dart';

class ReportExpansionListWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportExpansionListWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          _buildExpansionTile(
            icon: Icons.directions_car_outlined,
            iconColor: const Color(0xFF4F46E5),
            iconBg: const Color(0xFFEEF2FF),
            title: "Prediksi Berdasarkan Gas",
            subtitle: "Lihat prediksi tiap jenis gas",
            child: GasPredictionDetailWidget(data: data),
          ),
          const SizedBox(height: 12),
          _buildExpansionTile(
            icon: Icons.assignment_outlined,
            iconColor: const Color(0xFF3B82F6),
            iconBg: const Color(0xFFEFF6FF),
            title: "Prediksi Berdasarkan Bahan Bakar",
            subtitle: "Lihat prediksi bensin & diesel",
            child: FuelPredictionDetailWidget(data: data),
          ),
          const SizedBox(height: 12),
          _buildExpansionTile(
            icon: Icons.auto_awesome_outlined,
            iconColor: const Color(0xFF8B5CF6),
            iconBg: const Color(0xFFF5F3FF),
            title: "Faktor Paling Berpengaruh (XAI)",
            subtitle: "Analisis faktor menggunakan SHAP",
            child: XaiPredictionDetailWidget(data: data),
          ),
        ],
      ),
    );
  }

  Widget _buildExpansionTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1E2661),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF5A607F),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing:
              const Icon(Icons.keyboard_arrow_down, color: Color(0xFF1E2661)),
          children: [child],
        ),
      ),
    );
  }
}
