import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class RecommendationSectionWidget extends StatelessWidget {
  final List<RecommendationModel> recommendations;

  const RecommendationSectionWidget({super.key, required this.recommendations});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 20, top: 8),
          child: Text(
            "Rekomendasi Aksi AI",
            style: TextStyle(
              color: ReportColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        ...recommendations.map((rec) => _buildRecommendationCard(rec)),
      ],
    );
  }

  Widget _buildRecommendationCard(RecommendationModel rec) {
    bool isHigh = rec.priority == "Tinggi";
    Color priorityColor = isHigh
        ? const Color(0xFFC8433A)
        : const Color(0xFFE09A2B);
    Color priorityBg = ReportColors.iconBg(
      priorityColor,
      isHigh ? const Color(0xFFF5F7F5) : const Color(0xFFEDF1ED),
    );
    final cardBg = ReportColors.cardBg;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: priorityColor, width: 6)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: priorityBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Prioritas ${rec.priority}",
                      style: TextStyle(
                        color: priorityColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    AppIcons.caretRight,
                    size: 14,
                    color: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                rec.title,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                rec.description,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 13,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    "Terapkan Aksi",
                    style: TextStyle(
                      color: Color(0xFF2B7FA6),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ReportColors.iconBg(
                        const Color(0xFF2B7FA6),
                        const Color(0xFFF5F7F5),
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.caretRight,
                      size: 16,
                      color: Color(0xFF2B7FA6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
