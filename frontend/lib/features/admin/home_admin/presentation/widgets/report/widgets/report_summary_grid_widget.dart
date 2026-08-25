import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class ReportSummaryGridWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportSummaryGridWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cardBg = ReportColors.cardBg;
    final cardBorder = ReportColors.border;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isCompact = constraints.maxWidth < 600;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isDesktop ? 4 : 2,
            mainAxisSpacing: isDesktop ? 16 : 12,
            crossAxisSpacing: isDesktop ? 16 : 12,
            mainAxisExtent: isDesktop ? 176 : (isCompact ? 148 : 164),
            children: [
              _buildSummaryCard(
                title: "Prediksi CO₂",
                value: data.co2Prediction.toStringAsFixed(2),
                percentage: "0%",
                titleColor: const Color(0xFF10B981),
                icon: Icons.cloud_outlined,
                iconColor: const Color(0xFF10B981),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF10B981), const Color(0xFFECFDF5)),
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
              ),
              _buildSummaryCard(
                title: "Prediksi CH₄",
                value: data.ch4Prediction.toStringAsFixed(2),
                percentage: "0%",
                titleColor: const Color(0xFF3B82F6),
                icon: Icons.cloud_outlined,
                iconColor: const Color(0xFF3B82F6),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
              ),
              _buildSummaryCard(
                title: "Prediksi N₂O",
                value: data.n2oPrediction.toStringAsFixed(2),
                percentage: "0%",
                titleColor: const Color(0xFF6366F1),
                icon: Icons.cloud_outlined,
                iconColor: const Color(0xFF6366F1),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF6366F1), const Color(0xFFEEF2FF)),
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
              ),
              _buildSummaryCard(
                title: "Total Emisi Prediksi",
                value: data.totalPrediction.toStringAsFixed(2),
                percentage: "0%",
                titleColor: textPrimary,
                icon: Icons.pie_chart_outline,
                iconColor: const Color(0xFF4F46E5),
                iconBg: ReportColors.iconBg(
                    const Color(0xFF4F46E5), const Color(0xFFEEF2FF)),
                cardBg: cardBg,
                cardBorder: cardBorder,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                isDesktop: isDesktop,
              ),
            ],
          ),
        );
      },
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
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDesktop,
  }) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 20 : 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: isDesktop ? 15 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isDesktop ? 11 : 8),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: isDesktop ? 25 : 20),
              ),
              SizedBox(width: isDesktop ? 12 : 8),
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
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: isDesktop ? 23 : 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: " Kg",
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: isDesktop ? 13 : 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.arrow_upward,
                            size: 12, color: Color(0xFF10B981)),
                        Text(
                          " $percentage",
                          style: TextStyle(
                            color: const Color(0xFF10B981),
                            fontSize: isDesktop ? 12 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "vs periode sebelumnya",
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: isDesktop ? 11 : 8,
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
