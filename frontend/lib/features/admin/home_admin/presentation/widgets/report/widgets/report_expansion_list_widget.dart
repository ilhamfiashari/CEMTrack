import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';
import 'gas_prediction_detail_widget.dart';
import 'fuel_prediction_detail_widget.dart';
import 'xai_prediction_detail_widget.dart';

class ReportExpansionListWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportExpansionListWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cardBg = ReportColors.cardBg;
    final cardBorder = ReportColors.border;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              _buildExpansionTile(
                icon: Icons.directions_car_outlined,
                iconColor: const Color(0xFF4F46E5),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF4F46E5), const Color(0xFFEEF2FF)),
                title: "Prediksi Berdasarkan Gas",
                subtitle: "Lihat prediksi tiap jenis gas",
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
                child: GasPredictionDetailWidget(data: data),
              ),
              const SizedBox(height: 12),
              _buildExpansionTile(
                icon: Icons.assignment_outlined,
                iconColor: const Color(0xFF3B82F6),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
                title: "Prediksi Berdasarkan Bahan Bakar",
                subtitle: "Lihat prediksi bensin & diesel",
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
                child: FuelPredictionDetailWidget(data: data),
              ),
              const SizedBox(height: 12),
              _buildExpansionTile(
                icon: Icons.auto_awesome_outlined,
                iconColor: const Color(0xFF8B5CF6),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF8B5CF6), const Color(0xFFF5F3FF)),
                title: "Faktor Paling Berpengaruh (XAI)",
                subtitle: "Analisis faktor menggunakan SHAP",
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
                child: XaiPredictionDetailWidget(data: data),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpansionTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDesktop,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: EdgeInsets.all(isDesktop ? 11 : 8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: isDesktop ? 24 : 20),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: textPrimary,
              fontSize: isDesktop ? 16 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: textSecondary,
              fontSize: isDesktop ? 13 : 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Icon(Icons.keyboard_arrow_down,
              color: textPrimary, size: isDesktop ? 26 : 24),
          children: [child],
        ),
      ),
    );
  }
}
