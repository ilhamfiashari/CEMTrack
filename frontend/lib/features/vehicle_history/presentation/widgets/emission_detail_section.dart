import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';

class EmissionDetailSection extends StatelessWidget {
  final EmissionSummaryEntity emissions;

  const EmissionDetailSection({
    super.key,
    required this.emissions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total =
        emissions.co2.value + emissions.ch4.value + emissions.n2o.value;

    final co2Percent = total == 0 ? 0.0 : emissions.co2.value / total;

    final ch4Percent = total == 0 ? 0.0 : emissions.ch4.value / total;

    final n2oPercent = total == 0 ? 0.0 : emissions.n2o.value / total;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF6B7280);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  // ignore: deprecated_member_use
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_outline_rounded,
                  size: 18, color: Color(0xFF2336D6)),
              const SizedBox(width: 8),
              Text(
                l10n.vehicleEmissionDetailTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.vehicleEmissionDetailSubtitle,
            style: TextStyle(
              fontSize: 12,
              color: greyColor,
            ),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: l10n.vehicleCo2FullLabel,
            value:
                '${emissions.co2.value.toStringAsFixed(2)} ${emissions.co2.unit}/${l10n.perDaySuffix}',
            percentage: co2Percent,
            color: const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: l10n.vehicleCh4FullLabel,
            value:
                '${emissions.ch4.value.toStringAsFixed(4)} ${emissions.ch4.unit}/${l10n.perDaySuffix}',
            percentage: ch4Percent,
            color: const Color(0xFF2196F3),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: l10n.vehicleN2oFullLabel,
            value:
                '${emissions.n2o.value.toStringAsFixed(4)} ${emissions.n2o.unit}/${l10n.perDaySuffix}',
            percentage: n2oPercent,
            color: const Color(0xFF7E57C2),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required String title,
    required String value,
    required double percentage,
    required Color color,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF374151);
    final valueColor = isDark ? Colors.white : const Color(0xFF111827);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: percentage.clamp(0, 1),
            backgroundColor: isDark ? Colors.white12 : const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${(percentage * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
